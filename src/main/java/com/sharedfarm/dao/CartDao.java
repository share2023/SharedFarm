package com.sharedfarm.dao;

import com.sharedfarm.entity.CartItem;
import com.sharedfarm.entity.Product;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDao {

    /**
     * 加入购物车：已存在则数量累加，否则新增（事务保护，防止竞态）
     */
    public void addToCart(int memberId, int productId, int quantity) throws SQLException {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            try {
                String sql = "UPDATE cart SET quantity = quantity + ? WHERE member_id = ? AND product_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, quantity);
                    ps.setInt(2, memberId);
                    ps.setInt(3, productId);
                    int rows = ps.executeUpdate();
                    if (rows == 0) {
                        String insertSql = "INSERT INTO cart (member_id, product_id, quantity) VALUES (?, ?, ?)";
                        try (PreparedStatement ps2 = conn.prepareStatement(insertSql)) {
                            ps2.setInt(1, memberId);
                            ps2.setInt(2, productId);
                            ps2.setInt(3, quantity);
                            ps2.executeUpdate();
                        }
                    }
                }
                conn.commit();
            } catch (SQLException e) {
                if (conn != null) conn.rollback();
                throw e;
            } finally {
                if (conn != null) conn.setAutoCommit(true);
            }
        } finally {
            if (conn != null) conn.close();
        }
    }

    public void updateQuantity(int cartId, int quantity) throws SQLException {
        String sql = "UPDATE cart SET quantity = ? WHERE cart_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, cartId);
            ps.executeUpdate();
        }
    }

    public boolean updateQuantity(int cartId, int memberId, int quantity) throws SQLException {
        String sql = "UPDATE cart SET quantity = ? WHERE cart_id = ? AND member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, cartId);
            ps.setInt(3, memberId);
            return ps.executeUpdate() > 0;
        }
    }

    public void removeFromCart(int cartId) throws SQLException {
        String sql = "DELETE FROM cart WHERE cart_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    public boolean removeFromCart(int cartId, int memberId) throws SQLException {
        String sql = "DELETE FROM cart WHERE cart_id = ? AND member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.setInt(2, memberId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * 查询某会员的购物车（含产品信息）
     */
    public List<CartItem> getCartByMemberId(int memberId) throws SQLException {
        List<CartItem> list = new ArrayList<>();
        String sql = "SELECT c.cart_id, c.member_id, c.product_id, c.quantity, " +
                     "p.product_name, p.category, p.price, p.stock, p.unit, p.description, " +
                     "p.image_url, p.organic_cert, p.trace_code, p.plot_id, pl.plot_name " +
                     "FROM cart c " +
                     "JOIN product p ON c.product_id = p.product_id " +
                     "LEFT JOIN plot pl ON p.plot_id = pl.plot_id " +
                     "WHERE c.member_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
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

                    list.add(item);
                }
            }
        }
        return list;
    }

    /**
     * 清空购物车（外部连接，事务支持）
     */
    public void clearCart(Connection conn, int memberId) throws SQLException {
        String sql = "DELETE FROM cart WHERE member_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.executeUpdate();
        }
    }
}
