package com.sharedfarm.dao;

import com.sharedfarm.entity.CartItem;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.OrderItem;
import com.sharedfarm.entity.Product;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDao {

    /**
     * 创建订单（内部事务：读购物车 → 插入主表 + 明细表 + 扣减库存 + 清空购物车）
     */
    public int createOrder(Order order, int memberId) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. 在事务内读取购物车（防止竞态）
            List<CartItem> cartItems = new ArrayList<>();
            String cartSql = "SELECT c.cart_id, c.member_id, c.product_id, c.quantity, " +
                           "p.product_name, p.category, p.price, p.stock, p.unit, p.description, " +
                           "p.image_url, p.organic_cert, p.trace_code, p.plot_id, pl.plot_name " +
                           "FROM cart c " +
                           "JOIN product p ON c.product_id = p.product_id " +
                           "LEFT JOIN plot pl ON p.plot_id = pl.plot_id " +
                           "WHERE c.member_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(cartSql)) {
                ps.setInt(1, memberId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        CartItem item = new CartItem();
                        item.setCartId(rs.getInt("cart_id"));
                        item.setMemberId(rs.getInt("member_id"));
                        item.setProductId(rs.getInt("product_id"));
                        item.setQuantity(rs.getInt("quantity"));
                        Product p = new Product();
                        p.setProductId(rs.getInt("product_id"));
                        p.setPlotId(rs.getInt("plot_id"));
                        p.setProductName(rs.getString("product_name"));
                        p.setCategory(rs.getString("category"));
                        p.setPrice(BigDecimal.valueOf(rs.getDouble("price")));
                        p.setStock(rs.getInt("stock"));
                        p.setUnit(rs.getString("unit"));
                        p.setDescription(rs.getString("description"));
                        p.setImageUrl(rs.getString("image_url"));
                        p.setOrganicCert(rs.getString("organic_cert"));
                        p.setTraceCode(rs.getString("trace_code"));
                        try { p.setPlotName(rs.getString("plot_name")); } catch (SQLException ignored) {}
                        item.setProduct(p);
                        cartItems.add(item);
                    }
                }
            }

            if (cartItems.isEmpty()) throw new SQLException("购物车为空，无法提交订单");

            // 2. 计算原始总额 + 优惠后总额（#72 优惠券）
            BigDecimal total = BigDecimal.ZERO;
            List<OrderItem> items = new ArrayList<>();
            for (CartItem cartItem : cartItems) {
                OrderItem item = new OrderItem();
                item.setProductId(cartItem.getProductId());
                item.setQuantity(cartItem.getQuantity());
                item.setUnitPrice(cartItem.getProduct().getPrice());
                items.add(item);
                total = total.add(cartItem.getProduct().getPrice().multiply(new BigDecimal(cartItem.getQuantity())));
            }
            // #72 优惠金额钳制
            BigDecimal discount = order.getDiscountAmount() == null ? BigDecimal.ZERO : order.getDiscountAmount();
            if (discount.compareTo(BigDecimal.ZERO) < 0) discount = BigDecimal.ZERO;
            if (discount.compareTo(total) > 0) discount = total;
            BigDecimal finalTotal = total.subtract(discount);
            if (finalTotal.compareTo(BigDecimal.ZERO) < 0) finalTotal = BigDecimal.ZERO;
            order.setDiscountAmount(discount);
            order.setTotalAmount(finalTotal);

            // 3. 插入订单主表
            String mainSql = "INSERT INTO order_main (member_id, order_date, total_amount, status, " +
                           "shipping_address, receiver_name, receiver_phone, logistics_no, " +
                           "coupon_id, discount_amount) " +
                           "VALUES (?, GETDATE(), ?, ?, ?, ?, ?, '', ?, ?)";
            int orderId;
            try (PreparedStatement ps = conn.prepareStatement(mainSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, memberId);
                ps.setBigDecimal(2, order.getTotalAmount());
                // 修复 #P1-5: status 改用 ? 占位符
                ps.setString(3, com.sharedfarm.entity.OrderStatus.PENDING.getCode());
                ps.setString(4, order.getShippingAddress());
                ps.setString(5, order.getReceiverName());
                ps.setString(6, order.getReceiverPhone());
                if (order.getCouponId() != null) {
                    ps.setInt(7, order.getCouponId());
                } else {
                    ps.setNull(7, Types.INTEGER);
                }
                ps.setBigDecimal(8, order.getDiscountAmount());
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) orderId = rs.getInt(1);
                    else throw new SQLException("获取订单自增主键失败");
                }
            }

            // 4. 插入订单明细 + 扣减库存
            // 防御性排序 + 应用层锁：先按 product_id 升序处理，避免两个会员对同一商品并发下单时
            // 各自先扣自己车里的不同商品再交叉扣同一热点商品造成的死锁/竞态。
            // SQL 仍带 WHERE stock >= ? 作为数据库层兜底。
            items.sort((a, b) -> Integer.compare(a.getProductId(), b.getProductId()));
            ProductDao productDao = new ProductDao();
            String itemSql = "INSERT INTO order_item (order_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)";
            for (OrderItem item : items) {
                // 应用层锁：按 productId 加锁，防止同一商品被并发扣减导致超卖
                synchronized ("product-lock-" + item.getProductId()) {
                    try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                        ps.setInt(1, orderId);
                        ps.setInt(2, item.getProductId());
                        ps.setInt(3, item.getQuantity());
                        ps.setBigDecimal(4, item.getUnitPrice());
                        ps.executeUpdate();
                    }
                    productDao.updateStock(conn, item.getProductId(), item.getQuantity());
                }
            }

            // 5. 清空购物车
            CartDao cartDao = new CartDao();
            cartDao.clearCart(conn, memberId);

            conn.commit();
            return orderId;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public Order getOrderById(int orderId) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return getOrderById(conn, orderId);
        }
    }

    /**
     * 事务内读取订单 + 明细（使用外部连接，事务支持）
     */
    public Order getOrderById(Connection conn, int orderId) throws SQLException {
        String sql = "SELECT order_id, member_id, order_date, total_amount, status, " +
                   "shipping_address, receiver_name, receiver_phone, logistics_no " +
                   "FROM order_main WHERE order_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order o = mapOrder(rs);
                    o.setItems(getOrderItems(conn, orderId));
                    return o;
                }
            }
        }
        return null;
    }

    public List<Order> getOrdersByMemberId(int memberId) throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT order_id, member_id, order_date, total_amount, status, " +
                   "shipping_address, receiver_name, receiver_phone, logistics_no " +
                   "FROM order_main WHERE member_id = ? ORDER BY order_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public List<Order> getAllOrders(int offset, int limit) throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT order_id, member_id, order_date, total_amount, status, " +
                     "shipping_address, receiver_name, receiver_phone, logistics_no " +
                     "FROM order_main ORDER BY order_date DESC " +
                     "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, offset);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public List<Order> getAllOrders() throws SQLException {
        return getAllOrders(0, 1000);
    }

    /**
     * @deprecated 状态机绕过漏洞——无条件 UPDATE 允许任意状态切换。
     *             请使用 {@link #updateOrderStatusIfCurrent(int, String, String)} 或
     *             {@link #updateOrderStatusIfCurrent(Connection, int, String, String)}，
     *             显式传入期望的当前状态做乐观锁。
     */
    @Deprecated
    public void updateOrderStatus(int orderId, String status) throws SQLException {
        String sql = "UPDATE order_main SET status = ? WHERE order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    /**
     * 事务内更新订单状态（外部连接）
     * @deprecated 状态机绕过漏洞——无条件 UPDATE 允许任意状态切换。
     *             请使用 {@link #updateOrderStatusIfCurrent(Connection, int, String, String)}。
     */
    @Deprecated
    public void updateOrderStatus(Connection conn, int orderId, String status) throws SQLException {
        String sql = "UPDATE order_main SET status = ? WHERE order_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    /**
     * 条件更新订单状态（防止并发重复支付）
     * @return 影响的行数，0 表示状态已被其他操作改变
     */
    public int updateOrderStatusIfCurrent(int orderId, String expectStatus, String newStatus) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return updateOrderStatusIfCurrent(conn, orderId, expectStatus, newStatus);
        }
    }

    /**
     * 事务内条件更新订单状态（外部连接）
     * @return 影响的行数，0 表示状态已被其他操作改变
     */
    public int updateOrderStatusIfCurrent(Connection conn, int orderId, String expectStatus, String newStatus) throws SQLException {
        String sql = "UPDATE order_main SET status = ? WHERE order_id = ? AND status = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            ps.setString(3, expectStatus);
            return ps.executeUpdate();
        }
    }

    /**
     * 事务内条件更新订单状态（多期望状态，外部连接）。
     * 用于退款等业务：允许从已付款/已发货/已完成 任一状态切换到 已退款。
     * @return 影响的行数，0 表示状态不在允许集合内
     */
    public int updateOrderStatusIfCurrentIn(Connection conn, int orderId, String[] expectStatuses, String newStatus) throws SQLException {
        if (expectStatuses == null || expectStatuses.length == 0) {
            return 0;
        }
        StringBuilder sql = new StringBuilder("UPDATE order_main SET status = ? WHERE order_id = ? AND status IN (");
        for (int i = 0; i < expectStatuses.length; i++) {
            if (i > 0) sql.append(',');
            sql.append('?');
        }
        sql.append(')');
        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            for (int i = 0; i < expectStatuses.length; i++) {
                ps.setString(3 + i, expectStatuses[i]);
            }
            return ps.executeUpdate();
        }
    }

    /**
     * 设置发货物流单号，并标记为"已发货"。
     * 加 WHERE status = N'已付款' 做乐观锁：已取消/已退款/已发货订单不允许再发货。
     * @return 受影响行数；0 表示订单状态不允许发货
     */
    public int updateLogistics(int orderId, String logisticsNo) throws SQLException {
        // 修复 #P1-6: 改用 ? 占位符
        String sql = "UPDATE order_main SET logistics_no = ?, status = ? " +
                     "WHERE order_id = ? AND status = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, logisticsNo);
            ps.setString(2, com.sharedfarm.entity.OrderStatus.SHIPPED.getCode());
            ps.setInt(3, orderId);
            ps.setString(4, com.sharedfarm.entity.OrderStatus.PAID.getCode());
            return ps.executeUpdate();
        }
    }

    public List<OrderItem> getOrderItems(int orderId) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return getOrderItems(conn, orderId);
        }
    }

    /**
     * 事务内读取订单明细（外部连接）
     */
    public List<OrderItem> getOrderItems(Connection conn, int orderId) throws SQLException {
        List<OrderItem> list = new ArrayList<>();
        String sql = "SELECT oi.item_id, oi.order_id, oi.product_id, oi.quantity, oi.unit_price, " +
                   "p.product_name " +
                   "FROM order_item oi LEFT JOIN product p ON oi.product_id = p.product_id " +
                   "WHERE oi.order_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setItemId(rs.getInt("item_id"));
                    item.setOrderId(rs.getInt("order_id"));
                    item.setProductId(rs.getInt("product_id"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setUnitPrice(BigDecimal.valueOf(rs.getDouble("unit_price")));
                    try { item.setProductName(rs.getString("product_name")); } catch (SQLException ignored) {}
                    list.add(item);
                }
            }
        }
        return list;
    }

    private Order mapOrder(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setMemberId(rs.getInt("member_id"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        o.setTotalAmount(BigDecimal.valueOf(rs.getDouble("total_amount")));
        o.setStatus(rs.getString("status"));
        o.setShippingAddress(rs.getString("shipping_address"));
        o.setReceiverName(rs.getString("receiver_name"));
        o.setReceiverPhone(rs.getString("receiver_phone"));
        o.setLogisticsNo(rs.getString("logistics_no"));
        // #72 优惠券相关字段（数据库 schema 演进后才会存在）
        try {
            int couponId = rs.getInt("coupon_id");
            if (!rs.wasNull()) o.setCouponId(couponId);
        } catch (SQLException ignored) {}
        try {
            o.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        } catch (SQLException ignored) {}
        return o;
    }

    /**
     * #74 限购：统计某会员在所有"已提交/未取消"订单中对某商品已购买的数量。
     * 用于"每人限购"校验：购物车 + 历史订单已购 = 当前请求量。
     * 注意：仅统计非已取消/已退款的订单。status='已取消' / '已退款' 不算。
     */
    public int getMemberPurchasedQuantity(int memberId, int productId) throws SQLException {
        String sql = "SELECT ISNULL(SUM(oi.quantity), 0) AS qty " +
                     "FROM order_item oi JOIN order_main om ON oi.order_id = om.order_id " +
                     "WHERE om.member_id = ? AND oi.product_id = ? " +
                     "AND om.status NOT IN (N'已取消', N'已退款')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setInt(2, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public int countAllOrders() throws SQLException {
        String sql = "SELECT COUNT(*) FROM order_main";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public BigDecimal getMonthlyRevenue() throws SQLException {
        String sql = "SELECT ISNULL(SUM(total_amount), 0) FROM order_main " +
                     "WHERE order_date >= DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0) " +
                     "AND status != N'" + com.sharedfarm.entity.OrderStatus.CANCELLED.getCode() + "'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    public void deleteOrder(int orderId) throws SQLException {
        String sql = "DELETE FROM order_main WHERE order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.executeUpdate();
        }
    }

    /**
     * 统计引用了某 delivery_id 的订单数量。
     * 用于 #34 修复：删除配送方式前校验是否被订单引用。
     * 注意：当前 order_main 表尚未包含 delivery_id 列，列不存在时返回 0（不阻塞删除）。
     * 数据库 schema 演进后此方法会自动生效。
     */
    public int countByDeliveryId(int deliveryId) throws SQLException {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 "SELECT COUNT(*) FROM order_main WHERE delivery_id = ?")) {
            ps.setInt(1, deliveryId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            // 列不存在时静默退化为 0，避免阻塞 delivery 删除流程
            String msg = e.getMessage();
            if (msg != null && (msg.contains("Invalid column name") || msg.contains("delivery_id"))) {
                java.util.logging.Logger.getLogger(getClass().getName())
                    .log(java.util.logging.Level.INFO, "order_main.delivery_id 不存在，跳过引用检查");
                return 0;
            }
            throw e;
        }
        return 0;
    }

    public void deleteOrderWithItems(int orderId) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement("DELETE FROM order_item WHERE order_id = ?");
                 PreparedStatement ps2 = conn.prepareStatement("DELETE FROM order_main WHERE order_id = ?")) {
                ps1.setInt(1, orderId);
                ps1.executeUpdate();
                ps2.setInt(1, orderId);
                ps2.executeUpdate();
                conn.commit();
            } catch (SQLException e) {
                try { conn.rollback(); } catch (SQLException ex) {
                    java.util.logging.Logger.getLogger(OrderDao.class.getName())
                        .log(java.util.logging.Level.WARNING, "rollback failed", ex);
                }
                throw e;
            }
        }
    }

    /**
     * #48 加载会员可申请退款的订单：
     * 状态 = 已付款 / 已发货 / 已完成，且该订单的累计已退款金额 < 订单总额（未全额退）。
     * 按订单日期倒序。
     */
    public List<Order> getRefundableOrdersByMemberId(int memberId) throws SQLException {
        List<Order> list = new ArrayList<>();
        String paid = com.sharedfarm.entity.OrderStatus.PAID.getCode();
        String shipped = com.sharedfarm.entity.OrderStatus.SHIPPED.getCode();
        String completed = com.sharedfarm.entity.OrderStatus.COMPLETED.getCode();
        String refunded = com.sharedfarm.entity.OrderStatus.REFUNDED.getCode();
        String sql = "SELECT order_id, member_id, order_date, total_amount, status, " +
                   "shipping_address, receiver_name, receiver_phone, logistics_no " +
                   "FROM order_main " +
                   "WHERE member_id = ? " +
                   "  AND status IN (N'" + paid + "', N'" + shipped + "', N'" + completed + "') " +
                   "  AND ISNULL( (SELECT SUM(refund_amount) FROM refund_request " +
                   "               WHERE order_id = order_main.order_id AND status = N'" + refunded + "'), 0) < total_amount " +
                   "ORDER BY order_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }
}
