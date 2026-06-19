package com.sharedfarm.dao;

import com.sharedfarm.entity.Review;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 商品评价 DAO
 * 业务规则：只有"已完成"订单对该 product 评价过才允许（#71）
 */
public class ReviewDao {

    /**
     * 添加评价。
     * @return 受影响行数，0 表示该会员已对同商品评价过（唯一索引兜底）
     */
    public int addReview(Review r) throws SQLException {
        // 业务规则前置校验：检查当前会员是否对该 product 存在"已完成"订单
        if (!hasCompletedOrder(r.getMemberId(), r.getProductId())) {
            throw new SQLException("只有已完成订单的会员才能评价此商品");
        }
        String sql = "INSERT INTO review (product_id, member_id, rating, content, review_date) " +
                     "VALUES (?, ?, ?, ?, GETDATE())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getProductId());
            ps.setInt(2, r.getMemberId());
            ps.setInt(3, r.getRating());
            ps.setString(4, r.getContent());
            return ps.executeUpdate();
        }
    }

    /**
     * 业务规则：会员对同商品评价过（任何状态）的复用检查，用于 UI 提示。
     * 数据库层有唯一过滤索引 ux_review_member_product 兜底。
     */
    public boolean hasReviewed(int memberId, int productId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM review WHERE member_id = ? AND product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setInt(2, productId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * 是否存在"已完成"订单且包含该 product。
     * 注意：order_item 表中存了 productId，因此直接 JOIN 即可，无需按数量聚合。
     */
    public boolean hasCompletedOrder(int memberId, int productId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM order_main om " +
                     "JOIN order_item oi ON om.order_id = oi.order_id " +
                     "WHERE om.member_id = ? AND oi.product_id = ? AND om.status = N'已完成'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setInt(2, productId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * 列出某商品的所有评价（按时间倒序）
     */
    public List<Review> getReviewsByProductId(int productId) throws SQLException {
        List<Review> list = new ArrayList<>();
        String sql = "SELECT r.review_id, r.product_id, r.member_id, r.rating, r.content, r.review_date, " +
                     "m.real_name AS member_name, p.product_name " +
                     "FROM review r " +
                     "LEFT JOIN member m ON r.member_id = m.member_id " +
                     "LEFT JOIN product p ON r.product_id = p.product_id " +
                     "WHERE r.product_id = ? ORDER BY r.review_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReview(rs));
                }
            }
        }
        return list;
    }

    /**
     * 计算商品平均评分（无评价时返回 0）
     */
    public BigDecimal getAverageRating(int productId) throws SQLException {
        String sql = "SELECT AVG(CAST(rating AS DECIMAL(3,2))) AS avg_rating FROM review WHERE product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal v = rs.getBigDecimal("avg_rating");
                    return v == null ? BigDecimal.ZERO : v.setScale(2, java.math.RoundingMode.HALF_UP);
                }
            }
        }
        return BigDecimal.ZERO;
    }

    /**
     * 评价总数（用于列表头部显示）
     */
    public int countByProductId(int productId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM review WHERE product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    private Review mapReview(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setReviewId(rs.getInt("review_id"));
        r.setProductId(rs.getInt("product_id"));
        r.setMemberId(rs.getInt("member_id"));
        r.setRating(rs.getInt("rating"));
        r.setContent(rs.getString("content"));
        r.setReviewDate(rs.getTimestamp("review_date"));
        try { r.setMemberName(rs.getString("member_name")); } catch (SQLException ignored) {}
        try { r.setProductName(rs.getString("product_name")); } catch (SQLException ignored) {}
        return r;
    }
}
