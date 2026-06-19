package com.sharedfarm.dao;

import com.sharedfarm.entity.Coupon;
import com.sharedfarm.entity.MemberCoupon;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * 优惠券 DAO（#72）
 */
public class CouponDao {

    /* ============ Coupon CRUD（admin） ============ */

    public int createCoupon(Coupon c) throws SQLException {
        String sql = "INSERT INTO coupon (code, name, type, discount_amount, min_order_amount, " +
                     "start_date, end_date, total_quantity, used_quantity, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, c.getCode());
            ps.setString(2, c.getName());
            ps.setString(3, c.getType() == null ? "满减" : c.getType());
            ps.setBigDecimal(4, c.getDiscountAmount());
            ps.setBigDecimal(5, c.getMinOrderAmount() == null ? BigDecimal.ZERO : c.getMinOrderAmount());
            ps.setTimestamp(6, c.getStartDate() == null ? null : new Timestamp(c.getStartDate().getTime()));
            ps.setTimestamp(7, c.getEndDate() == null ? null : new Timestamp(c.getEndDate().getTime()));
            ps.setInt(8, c.getTotalQuantity());
            ps.setString(9, c.getStatus() == null ? "启用" : c.getStatus());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public List<Coupon> getAllCoupons() throws SQLException {
        List<Coupon> list = new ArrayList<>();
        String sql = "SELECT coupon_id, code, name, type, discount_amount, min_order_amount, " +
                     "start_date, end_date, total_quantity, used_quantity, status " +
                     "FROM coupon ORDER BY coupon_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapCoupon(rs));
        }
        return list;
    }

    public Coupon getCouponByCode(String code) throws SQLException {
        String sql = "SELECT coupon_id, code, name, type, discount_amount, min_order_amount, " +
                     "start_date, end_date, total_quantity, used_quantity, status " +
                     "FROM coupon WHERE code = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapCoupon(rs);
            }
        }
        return null;
    }

    public void updateCoupon(Coupon c) throws SQLException {
        String sql = "UPDATE coupon SET name = ?, type = ?, discount_amount = ?, min_order_amount = ?, " +
                     "start_date = ?, end_date = ?, total_quantity = ?, status = ? WHERE coupon_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getName());
            ps.setString(2, c.getType());
            ps.setBigDecimal(3, c.getDiscountAmount());
            ps.setBigDecimal(4, c.getMinOrderAmount() == null ? BigDecimal.ZERO : c.getMinOrderAmount());
            ps.setTimestamp(5, c.getStartDate() == null ? null : new Timestamp(c.getStartDate().getTime()));
            ps.setTimestamp(6, c.getEndDate() == null ? null : new Timestamp(c.getEndDate().getTime()));
            ps.setInt(7, c.getTotalQuantity());
            ps.setString(8, c.getStatus());
            ps.setInt(9, c.getCouponId());
            ps.executeUpdate();
        }
    }

    public void deleteCoupon(int couponId) throws SQLException {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM coupon WHERE coupon_id = ?")) {
            ps.setInt(1, couponId);
            ps.executeUpdate();
        }
    }

    /* ============ 会员可用优惠券 ============ */

    /**
     * 列出某会员的"未使用"优惠券（带 coupon JOIN）。
     * 业务规则：仅显示未过期、状态=启用、未使用、未超总量的。
     */
    public List<MemberCoupon> getAvailableByMember(int memberId) throws SQLException {
        List<MemberCoupon> list = new ArrayList<>();
        String sql = "SELECT mc.member_coupon_id, mc.member_id, mc.coupon_id, mc.status, " +
                     "mc.claim_date, mc.used_date, " +
                     "c.code, c.name, c.type, c.discount_amount, c.min_order_amount, " +
                     "c.start_date, c.end_date, c.total_quantity, c.used_quantity, c.status AS coupon_status " +
                     "FROM member_coupon mc " +
                     "JOIN coupon c ON mc.coupon_id = c.coupon_id " +
                     "WHERE mc.member_id = ? AND mc.status = N'未使用' " +
                     "AND c.status = N'启用' " +
                     "AND (c.start_date IS NULL OR c.start_date <= GETDATE()) " +
                     "AND (c.end_date IS NULL OR c.end_date >= GETDATE()) " +
                     "AND c.used_quantity < c.total_quantity " +
                     "ORDER BY mc.claim_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapMemberCoupon(rs));
            }
        }
        return list;
    }

    /**
     * 会员领取一张优惠券。
     *
     * @return 正数=member_coupon_id，-1=已领取，-2=优惠券不可领取
     */
    public int claimCoupon(int memberId, int couponId) throws SQLException {
        // 业务规则：同一会员对同 coupon 仅可领 1 张
        if (alreadyClaimed(memberId, couponId)) {
            return -1;
        }

        String sql = "INSERT INTO member_coupon (member_id, coupon_id, status, claim_date) " +
                     "SELECT ?, coupon_id, N'未使用', GETDATE() " +
                     "FROM coupon " +
                     "WHERE coupon_id = ? " +
                     "AND status = N'启用' " +
                     "AND (start_date IS NULL OR start_date <= GETDATE()) " +
                     "AND (end_date IS NULL OR end_date >= GETDATE()) " +
                     "AND used_quantity < total_quantity";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, memberId);
            ps.setInt(2, couponId);
            int affected = ps.executeUpdate();
            if (affected == 0) {
                return -2;
            }
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public boolean alreadyClaimed(int memberId, int couponId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM member_coupon WHERE member_id = ? AND coupon_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.setInt(2, couponId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * 事务内使用优惠券：仅当 status='未使用' 时切换为'已使用'，并原子地 +1 used_quantity。
     * @return 0=失败（已使用/不存在），1=成功
     */
    public int useCoupon(Connection conn, int memberCouponId) throws SQLException {
        // 1. 切换 member_coupon 状态
        String upd = "UPDATE member_coupon SET status = N'已使用', used_date = GETDATE() " +
                     "WHERE member_coupon_id = ? AND status = N'未使用'";
        int updated;
        try (PreparedStatement ps = conn.prepareStatement(upd)) {
            ps.setInt(1, memberCouponId);
            updated = ps.executeUpdate();
        }
        if (updated == 0) return 0;

        // 2. 扣减 coupon 总量（仅在 used_quantity < total_quantity 时）
        String upd2 = "UPDATE coupon SET used_quantity = used_quantity + 1 " +
                      "WHERE coupon_id = (SELECT coupon_id FROM member_coupon WHERE member_coupon_id = ?) " +
                      "AND used_quantity < total_quantity";
        try (PreparedStatement ps = conn.prepareStatement(upd2)) {
            ps.setInt(1, memberCouponId);
            ps.executeUpdate();
        }
        return 1;
    }

    /**
     * 业务回滚：取消订单时回退优惠券。
     */
    public void refundCoupon(Connection conn, int memberCouponId) throws SQLException {
        // 1. 切回未使用
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE member_coupon SET status = N'未使用', used_date = NULL " +
                "WHERE member_coupon_id = ? AND status = N'已使用'")) {
            ps.setInt(1, memberCouponId);
            ps.executeUpdate();
        }
        // 2. 减 used_quantity
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE coupon SET used_quantity = used_quantity - 1 " +
                "WHERE used_quantity > 0 " +
                "AND coupon_id = (SELECT coupon_id FROM member_coupon WHERE member_coupon_id = ?)")) {
            ps.setInt(1, memberCouponId);
            ps.executeUpdate();
        }
    }

    /* ============ mappers ============ */

    private Coupon mapCoupon(ResultSet rs) throws SQLException {
        Coupon c = new Coupon();
        c.setCouponId(rs.getInt("coupon_id"));
        c.setCode(rs.getString("code"));
        c.setName(rs.getString("name"));
        c.setType(rs.getString("type"));
        c.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        try { c.setMinOrderAmount(rs.getBigDecimal("min_order_amount")); } catch (SQLException ignored) {}
        try { c.setStartDate(rs.getTimestamp("start_date")); } catch (SQLException ignored) {}
        try { c.setEndDate(rs.getTimestamp("end_date")); } catch (SQLException ignored) {}
        c.setTotalQuantity(rs.getInt("total_quantity"));
        try { c.setUsedQuantity(rs.getInt("used_quantity")); } catch (SQLException ignored) {}
        c.setStatus(rs.getString("status"));
        return c;
    }

    private MemberCoupon mapMemberCoupon(ResultSet rs) throws SQLException {
        MemberCoupon mc = new MemberCoupon();
        mc.setMemberCouponId(rs.getInt("member_coupon_id"));
        mc.setMemberId(rs.getInt("member_id"));
        mc.setCouponId(rs.getInt("coupon_id"));
        mc.setStatus(rs.getString("status"));
        try { mc.setClaimDate(rs.getTimestamp("claim_date")); } catch (SQLException ignored) {}
        try { mc.setUsedDate(rs.getTimestamp("used_date")); } catch (SQLException ignored) {}
        try {
            Coupon c = new Coupon();
            c.setCouponId(rs.getInt("coupon_id"));
            c.setCode(rs.getString("code"));
            c.setName(rs.getString("name"));
            c.setType(rs.getString("type"));
            c.setDiscountAmount(rs.getBigDecimal("discount_amount"));
            try { c.setMinOrderAmount(rs.getBigDecimal("min_order_amount")); } catch (SQLException ignored) {}
            try { c.setStartDate(rs.getTimestamp("start_date")); } catch (SQLException ignored) {}
            try { c.setEndDate(rs.getTimestamp("end_date")); } catch (SQLException ignored) {}
            c.setTotalQuantity(rs.getInt("total_quantity"));
            try { c.setUsedQuantity(rs.getInt("used_quantity")); } catch (SQLException ignored) {}
            c.setStatus(rs.getString("coupon_status"));
            mc.setCoupon(c);
        } catch (SQLException ignored) {}
        return mc;
    }
}
