package com.sharedfarm.service;

import com.sharedfarm.dao.CartDao;
import com.sharedfarm.dao.CouponDao;
import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.entity.CartItem;
import com.sharedfarm.entity.Coupon;
import com.sharedfarm.entity.MemberCoupon;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.OrderItem;
import com.sharedfarm.entity.Product;
import com.sharedfarm.util.BusinessException;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.OrderLockManager;
import com.sharedfarm.util.TransactionTemplate;

import jakarta.servlet.http.HttpServletRequest;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Date;
import java.util.List;
import java.util.concurrent.locks.ReentrantLock;
import java.util.regex.Pattern;

/**
 * 订单业务层 — 把 OrderServlet 中的业务逻辑（参数解析 + 业务规则 + 事务）抽出来。
 *
 * <p>设计原则：</p>
 * <ul>
 *   <li>方法接收 {@link HttpServletRequest}，内部自行解参数 — 避免 service 暴露 8 个入参</li>
 *   <li>业务规则失败抛 {@link BusinessException}，由 servlet 统一捕获并渲染</li>
 *   <li>数据库错误抛 {@link SQLException}，由 servlet 统一 catch</li>
 *   <li>并发控制（按 orderId 锁 + 事务）封装在 service 内，servlet 不感知</li>
 * </ul>
 *
 * <p>当前最小版：仅包含 place / cancel / confirmReceive 三个动作。后续可继续把
 * 支付/退款/发货等迁入。</p>
 */
public class OrderService {

    private static final Pattern PHONE_RE = Pattern.compile("^1[3-9]\\d{9}$");
    private static final int ADDR_MAX = 200;
    private static final int NAME_MIN = 1;
    private static final int NAME_MAX = 20;

    private final OrderDao orderDao = new OrderDao();
    private final CartDao cartDao = new CartDao();
    private final ProductDao productDao = new ProductDao();

    /**
     * 提交订单：从购物车生成订单，事务内扣库存 + 清购物车。
     * @return 新订单 ID
     * @throws BusinessException 输入非法 / 购物车空 / 商品下架 / 库存不足
     */
    public int place(HttpServletRequest req, int memberId) throws SQLException {
        String shippingAddress = req.getParameter("shippingAddress");
        String receiverName = req.getParameter("receiverName");
        String receiverPhone = req.getParameter("receiverPhone");
        String couponCode = req.getParameter("couponCode"); // #72 优惠码（可空）

        // --- 输入校验 ---
        if (shippingAddress == null || shippingAddress.trim().isEmpty() || shippingAddress.length() > ADDR_MAX) {
            throw new BusinessException(400, "收货地址不能为空且长度不超过" + ADDR_MAX + "字符");
        }
        if (containsHtmlMeta(shippingAddress)) {
            throw new BusinessException(400, "收货地址含非法字符");
        }
        if (receiverName == null) {
            throw new BusinessException("收货人姓名不能为空");
        }
        String receiverNameTrimmed = receiverName.trim();
        if (receiverNameTrimmed.isEmpty()) {
            throw new BusinessException("收货人姓名不能为空");
        }
        if (receiverNameTrimmed.length() < NAME_MIN || receiverNameTrimmed.length() > NAME_MAX) {
            throw new BusinessException("收货人姓名长度需在" + NAME_MIN + "-" + NAME_MAX + "字符之间");
        }
        if (containsHtmlMeta(receiverNameTrimmed)) {
            throw new BusinessException("收货人姓名含非法字符");
        }
        if (receiverPhone == null || !PHONE_RE.matcher(receiverPhone).matches()) {
            throw new BusinessException(400, "手机号格式错误");
        }

        // --- 购物车预检：上架中 + 库存充足 + #74 限购 ---
        List<CartItem> cartList = cartDao.getCartByMemberId(memberId);
        if (cartList == null || cartList.isEmpty()) {
            throw new BusinessException("购物车为空，无法提交订单");
        }
        BigDecimal cartTotal = BigDecimal.ZERO;
        for (CartItem ci : cartList) {
            Product p = productDao.getProductById(ci.getProductId());
            if (p == null || !"上架中".equals(p.getStatus())) {
                String name = (p != null) ? p.getProductName() : ("商品#" + ci.getProductId());
                throw new BusinessException(name + " 已下架，无法提交订单，请从购物车移除后重试");
            }
            if (p.getStock() < ci.getQuantity()) {
                throw new BusinessException(p.getProductName() + " 库存仅剩 " + p.getStock() + " 件，无法提交订单");
            }
            // #74 单订单限购
            int maxPerOrder = p.getMaxPerOrder() > 0 ? p.getMaxPerOrder() : 9999;
            if (ci.getQuantity() > maxPerOrder) {
                throw new BusinessException(p.getProductName() + " 单次最多购买 " + maxPerOrder + " 件");
            }
            // #74 每人限购
            int maxPerMember = p.getMaxPerMember() > 0 ? p.getMaxPerMember() : 9999;
            int alreadyBought = orderDao.getMemberPurchasedQuantity(memberId, p.getProductId());
            if (alreadyBought + ci.getQuantity() > maxPerMember) {
                throw new BusinessException(p.getProductName() + " 每人限购 " + maxPerMember + " 件，您已购 " + alreadyBought + " 件");
            }
            cartTotal = cartTotal.add(p.getPrice().multiply(new BigDecimal(ci.getQuantity())));
        }

        // --- #72 优惠券校验 ---
        Order order = new Order();
        order.setShippingAddress(shippingAddress.trim());
        order.setReceiverName(receiverNameTrimmed);
        order.setReceiverPhone(receiverPhone.trim());

        CouponDao couponDao = new CouponDao();
        MemberCoupon appliedMc = null;
        if (couponCode != null && !couponCode.trim().isEmpty()) {
            String trimmedCode = couponCode.trim();
            Coupon c = couponDao.getCouponByCode(trimmedCode);
            if (c == null) {
                throw new BusinessException("优惠码无效");
            }
            if (!"启用".equals(c.getStatus())) {
                throw new BusinessException("该优惠券已禁用");
            }
            Date now = new Date();
            if (c.getStartDate() != null && c.getStartDate().after(now)) {
                throw new BusinessException("该优惠券尚未开始");
            }
            if (c.getEndDate() != null && c.getEndDate().before(now)) {
                throw new BusinessException("该优惠券已过期");
            }
            if (c.getUsedQuantity() >= c.getTotalQuantity()) {
                throw new BusinessException("该优惠券已被领完");
            }
            if (c.getMinOrderAmount() != null && cartTotal.compareTo(c.getMinOrderAmount()) < 0) {
                throw new BusinessException("订单金额未达优惠券使用门槛 " + c.getMinOrderAmount() + " 元");
            }
            // 必须已领取
            List<MemberCoupon> mine = couponDao.getAvailableByMember(memberId);
            for (MemberCoupon mc : mine) {
                if (mc.getCouponId() == c.getCouponId()) { appliedMc = mc; break; }
            }
            if (appliedMc == null) {
                throw new BusinessException("您尚未领取该优惠券，请先到优惠券中心领取");
            }
            order.setCouponId(c.getCouponId());
            order.setDiscountAmount(c.getDiscountAmount());
        }

        // --- 落库 ---
        int orderId = orderDao.createOrder(order, memberId);
        // 重新读 totalAmount（DAO 内已钳制）
        Order created = orderDao.getOrderById(orderId);
        BigDecimal finalTotal = created == null ? order.getTotalAmount() : created.getTotalAmount();

        // --- 优惠券使用 + 积分（事务）---
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                if (appliedMc != null) {
                    int n = couponDao.useCoupon(conn, appliedMc.getMemberCouponId());
                    if (n == 0) {
                        java.util.logging.Logger.getLogger(getClass().getName())
                            .log(java.util.logging.Level.WARNING, "useCoupon 返回 0，订单已创建但优惠券使用失败");
                    }
                }
                // #72 积分：1元=1分（基于最终金额）
                int points = finalTotal == null ? 0 : finalTotal.intValue();
                if (points > 0) {
                    new MemberDao().addPoints(conn, memberId, points);
                }
                conn.commit();
            } catch (Exception ex) {
                try { conn.rollback(); } catch (SQLException ignored) {}
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
        return orderId;
    }

    /**
     * 取消订单：事务内做 ownership + 状态校验 + 乐观锁更新 + 恢复库存。
     * @throws BusinessException 404/403/409
     */
    public void cancel(HttpServletRequest req, int memberId) throws SQLException {
        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            throw new BusinessException("订单ID不能为空");
        }
        int orderId = Integer.parseInt(orderIdStr);

        ReentrantLock orderLock = OrderLockManager.getLock(orderId);
        orderLock.lock();
        try {
            final int fMemberId = memberId;
            final int fOrderId = orderId;
            CancelOutcome outcome = TransactionTemplate.execute(conn -> {
                Order order = orderDao.getOrderById(conn, fOrderId);
                if (order == null) return CancelOutcome.NOT_FOUND;
                if (order.getMemberId() != fMemberId) return CancelOutcome.FORBIDDEN;
                if (!"待付款".equals(order.getStatus())) return CancelOutcome.WRONG_STATUS;
                int updated = orderDao.updateOrderStatusIfCurrent(conn, fOrderId, "待付款", "已取消");
                if (updated == 0) return CancelOutcome.RACE_LOST;
                // 恢复库存
                List<OrderItem> items = orderDao.getOrderItems(conn, fOrderId);
                for (OrderItem item : items) {
                    productDao.incrementStock(conn, item.getProductId(), item.getQuantity());
                }
                return CancelOutcome.OK;
            });

            switch (outcome) {
                case NOT_FOUND -> throw new BusinessException(404, "订单不存在");
                case FORBIDDEN -> throw new BusinessException(403, "无权取消此订单");
                case WRONG_STATUS -> throw new BusinessException(409, "订单已无法取消（当前状态非待付款）");
                case RACE_LOST -> throw new BusinessException(409, "订单已无法取消（可能已付款或已发货）");
                case OK -> { /* success */ }
            }
        } finally {
            orderLock.unlock();
        }
    }

    /**
     * 确认收货：仅"已发货"订单允许此操作。
     * @return true=状态变更；false=状态不允许（已为其他状态）
     */
    public boolean confirmReceive(HttpServletRequest req, int memberId) throws SQLException {
        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            throw new BusinessException("订单ID不能为空");
        }
        int orderId = Integer.parseInt(orderIdStr);

        Order order = orderDao.getOrderById(orderId);
        if (order == null) throw new BusinessException(404, "订单不存在");
        if (order.getMemberId() != memberId) throw new BusinessException(403, "无权操作他人订单");

        int updated = orderDao.updateOrderStatusIfCurrent(orderId, "已发货", "已完成");
        return updated > 0;
    }

    private static boolean containsHtmlMeta(String s) {
        return s.indexOf('<') >= 0 || s.indexOf('>') >= 0
            || s.indexOf('&') >= 0 || s.indexOf('\'') >= 0
            || s.indexOf('"') >= 0;
    }

    private enum CancelOutcome { OK, NOT_FOUND, FORBIDDEN, WRONG_STATUS, RACE_LOST }
}
