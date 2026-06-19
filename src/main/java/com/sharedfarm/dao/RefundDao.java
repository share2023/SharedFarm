package com.sharedfarm.dao;

import com.sharedfarm.entity.RefundRequest;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RefundDao {

    /**
     * 计算某订单"已退款"状态的累计金额（用于申请时校验累计不超订单总额）。
     * 注意：仅统计 status='已退款' 的记录；status='待处理' 或 '已拒绝' 不计入。
     * @return 累计金额；若该订单无任何已退款记录则返回 BigDecimal.ZERO
     */
    public BigDecimal getApprovedRefundsTotalByOrderId(int orderId) throws SQLException {
        String sql = "SELECT ISNULL(SUM(refund_amount), 0) FROM refund_request " +
                     "WHERE order_id = ? AND status = N'" + com.sharedfarm.entity.RefundStatus.APPROVED.getCode() + "'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    double v = rs.getDouble(1);
                    if (rs.wasNull()) return BigDecimal.ZERO;
                    return BigDecimal.valueOf(v);
                }
            }
        }
        return BigDecimal.ZERO;
    }

    /**
     * 检查某订单是否已有"待处理"的退款申请（防同一订单并发申请多笔）。
     * 数据库层有唯一过滤索引 ux_refund_order_pending 作为兜底（参见 sql/migration_refund_unique.sql）。
     */
    public boolean existsPendingRefundForOrder(int orderId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM refund_request WHERE order_id = ? AND status = N'" + com.sharedfarm.entity.RefundStatus.PENDING.getCode() + "'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int addRefundRequest(RefundRequest r) throws SQLException {
        // #73 退款原路返回：在 INSERT 中携带 original_payment_method / original_transaction_id
        String sql = "INSERT INTO refund_request (order_id, member_id, refund_amount, reason, status, apply_date, " +
                     "original_payment_method, original_transaction_id) " +
                     "VALUES (?, ?, ?, ?, N'" + com.sharedfarm.entity.RefundStatus.PENDING.getCode() + "', GETDATE(), ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getOrderId());
            ps.setInt(2, r.getMemberId());
            ps.setBigDecimal(3, r.getRefundAmount());
            ps.setString(4, r.getReason());
            if (r.getOriginalPaymentMethod() != null) {
                ps.setString(5, r.getOriginalPaymentMethod());
            } else {
                ps.setNull(5, Types.NVARCHAR);
            }
            if (r.getOriginalTransactionId() != null) {
                ps.setInt(6, r.getOriginalTransactionId());
            } else {
                ps.setNull(6, Types.INTEGER);
            }
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            // 列不存在时（未迁移）回退到旧版 INSERT
            String msg = e.getMessage();
            if (msg != null && (msg.contains("Invalid column name")
                    || msg.contains("original_payment_method"))) {
                return addRefundRequestLegacy(r);
            }
            throw e;
        }
        return 0;
    }

    private int addRefundRequestLegacy(RefundRequest r) throws SQLException {
        String sql = "INSERT INTO refund_request (order_id, member_id, refund_amount, reason, status, apply_date) " +
                     "VALUES (?, ?, ?, ?, N'" + com.sharedfarm.entity.RefundStatus.PENDING.getCode() + "', GETDATE())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getOrderId());
            ps.setInt(2, r.getMemberId());
            ps.setBigDecimal(3, r.getRefundAmount());
            ps.setString(4, r.getReason());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public List<RefundRequest> getRefundsByMemberId(int memberId) throws SQLException {
        List<RefundRequest> list = new ArrayList<>();
        String sql = "SELECT r.refund_id, r.order_id, r.member_id, r.refund_amount, r.reason, r.status, " +
                     "r.apply_date, r.process_date, r.process_by, " +
                     "CAST(r.order_id AS VARCHAR(20)) AS order_no " +
                     "FROM refund_request r WHERE r.member_id = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRefund(rs));
                }
            }
        }
        return list;
    }

    public List<RefundRequest> getRefundsByOrderId(int orderId) throws SQLException {
        List<RefundRequest> list = new ArrayList<>();
        String sql = "SELECT r.refund_id, r.order_id, r.member_id, r.refund_amount, r.reason, r.status, " +
                     "r.apply_date, r.process_date, r.process_by, " +
                     "CAST(r.order_id AS VARCHAR(20)) AS order_no " +
                     "FROM refund_request r WHERE r.order_id = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRefund(rs));
                }
            }
        }
        return list;
    }

    public List<RefundRequest> getPendingRefunds() throws SQLException {
        List<RefundRequest> list = new ArrayList<>();
        String sql = "SELECT r.refund_id, r.order_id, r.member_id, r.refund_amount, r.reason, r.status, " +
                     "r.apply_date, r.process_date, r.process_by, " +
                     "r.bank_account, r.bank_name, r.account_name, " +
                     "CAST(r.order_id AS VARCHAR(20)) AS order_no, " +
                     "m.real_name AS member_name " +
                     "FROM refund_request r " +
                     "LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.status = N'" + com.sharedfarm.entity.RefundStatus.PENDING.getCode() + "' ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRefund(rs));
            }
        }
        return list;
    }

    public List<RefundRequest> getAllRefunds() throws SQLException {
        List<RefundRequest> list = new ArrayList<>();
        String sql = "SELECT r.refund_id, r.order_id, r.member_id, r.refund_amount, r.reason, r.status, " +
                     "r.apply_date, r.process_date, r.process_by, " +
                     "CAST(r.order_id AS VARCHAR(20)) AS order_no, " +
                     "m.real_name AS member_name " +
                     "FROM refund_request r " +
                     "LEFT JOIN member m ON r.member_id = m.member_id " +
                     "ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRefund(rs));
            }
        }
        return list;
    }

    /**
     * @deprecated 状态机绕过漏洞——无条件 UPDATE 允许任意状态切换，
     *             包括"已退款→待处理"等逆向。请使用
     *             {@link #updateRefundStatus(Connection, int, String, int)}（带乐观锁版本）。
     */
    @Deprecated
    public void updateRefundStatus(int refundId, String status, int processBy) throws SQLException {
        String sql = "UPDATE refund_request SET status = ?, process_date = GETDATE(), process_by = ? WHERE refund_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, processBy);
            ps.setInt(3, refundId);
            ps.executeUpdate();
        }
    }

    /**
     * 事务内乐观锁更新退款状态：仅当 status='待处理' 时更新。
     * @return 受影响行数；0 表示退款申请已被处理或状态不允许
     */
    public int updateRefundStatus(Connection conn, int refundId, String status, int processBy) throws SQLException {
        String sql = "UPDATE refund_request SET status = ?, process_date = GETDATE(), process_by = ? " +
                     "WHERE refund_id = ? AND status = N'" + com.sharedfarm.entity.RefundStatus.PENDING.getCode() + "'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, processBy);
            ps.setInt(3, refundId);
            return ps.executeUpdate();
        }
    }

    public RefundRequest getRefundById(int refundId) throws SQLException {
        String sql = "SELECT r.refund_id, r.order_id, r.member_id, r.refund_amount, r.reason, r.status, " +
                     "r.apply_date, r.process_date, r.process_by, " +
                     "CAST(r.order_id AS VARCHAR(20)) AS order_no, " +
                     "m.real_name AS member_name " +
                     "FROM refund_request r " +
                     "LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.refund_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, refundId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRefund(rs);
            }
        }
        return null;
    }

    protected RefundRequest mapRefund(ResultSet rs) throws SQLException {
        RefundRequest r = new RefundRequest();
        r.setRefundId(rs.getInt("refund_id"));
        r.setOrderId(rs.getInt("order_id"));
        r.setMemberId(rs.getInt("member_id"));
        r.setRefundAmount(BigDecimal.valueOf(rs.getDouble("refund_amount")));
        r.setReason(rs.getString("reason"));
        r.setStatus(rs.getString("status"));
        r.setApplyDate(rs.getTimestamp("apply_date"));
        try { r.setProcessDate(rs.getTimestamp("process_date")); } catch (SQLException ignored) {}
        try { r.setProcessBy(rs.getInt("process_by")); } catch (SQLException e) { r.setProcessBy(0); }
        try { r.setOrderNo(rs.getString("order_no")); } catch (SQLException ignored) {}
        try { r.setMemberName(rs.getString("member_name")); } catch (SQLException ignored) {}
        // #56: 银行账户信息（列可能为后加，用 try/catch 兜底）
        try { r.setBankAccount(rs.getString("bank_account")); } catch (SQLException ignored) {}
        try { r.setBankName(rs.getString("bank_name")); } catch (SQLException ignored) {}
        try { r.setAccountName(rs.getString("account_name")); } catch (SQLException ignored) {}
        // #73 退款原路返回
        try { r.setOriginalPaymentMethod(rs.getString("original_payment_method")); } catch (SQLException ignored) {}
        try {
            int tid = rs.getInt("original_transaction_id");
            if (!rs.wasNull()) r.setOriginalTransactionId(tid);
        } catch (SQLException ignored) {}
        return r;
    }
}