package com.sharedfarm.dao;

import com.sharedfarm.entity.PaymentTransaction;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PaymentTransactionDao {

    public int addTransaction(PaymentTransaction t) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return addTransaction(conn, t);
        }
    }

    /**
     * 事务内插入支付流水（外部连接）
     */
    public int addTransaction(Connection conn, PaymentTransaction t) throws SQLException {
        String sql = "INSERT INTO payment_transaction (order_id, member_id, type, amount, payment_method, status, " +
                     "transaction_date, remark) VALUES (?, ?, ?, ?, ?, ?, GETDATE(), ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, t.getOrderId());
            ps.setInt(2, t.getMemberId());
            ps.setString(3, t.getType());
            ps.setBigDecimal(4, t.getAmount());
            ps.setString(5, t.getPaymentMethod());
            ps.setString(6, t.getStatus());
            ps.setString(7, t.getRemark());
            return ps.executeUpdate();
        }
    }

    /**
     * 事务内插入押金/支付流水（使用外部连接）。
     * order_id 列承载业务外键（FARMING_DEPOSIT 时存 record_id），remark 标记业务类型以便后续区分。
     */
    public int insert(Connection conn, PaymentTransaction t) throws SQLException {
        String sql = "INSERT INTO payment_transaction (order_id, member_id, type, amount, payment_method, status, " +
                     "transaction_date, remark) VALUES (?, ?, ?, ?, ?, ?, GETDATE(), ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            if (t.getOrderId() > 0) {
                ps.setInt(1, t.getOrderId());
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            ps.setInt(2, t.getMemberId());
            ps.setString(3, t.getType());
            ps.setBigDecimal(4, t.getAmount());
            if (t.getPaymentMethod() != null) {
                ps.setString(5, t.getPaymentMethod());
            } else {
                ps.setNull(5, Types.NVARCHAR);
            }
            ps.setString(6, t.getStatus());
            ps.setString(7, t.getRemark());
            return ps.executeUpdate();
        }
    }

    public List<PaymentTransaction> getTransactionsByMemberId(int memberId) throws SQLException {
        List<PaymentTransaction> list = new ArrayList<>();
        String sql = "SELECT t.transaction_id, t.order_id, t.member_id, t.type, t.amount, t.payment_method, " +
                     "t.status, t.transaction_date, t.remark, m.real_name AS member_name " +
                     "FROM payment_transaction t LEFT JOIN member m ON t.member_id = m.member_id " +
                     "WHERE t.member_id = ? ORDER BY t.transaction_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTransaction(rs));
                }
            }
        }
        return list;
    }

    public List<PaymentTransaction> getAllTransactions() throws SQLException {
        List<PaymentTransaction> list = new ArrayList<>();
        String sql = "SELECT t.transaction_id, t.order_id, t.member_id, t.type, t.amount, t.payment_method, " +
                     "t.status, t.transaction_date, t.remark, m.real_name AS member_name " +
                     "FROM payment_transaction t LEFT JOIN member m ON t.member_id = m.member_id " +
                     "ORDER BY t.transaction_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapTransaction(rs));
            }
        }
        return list;
    }

    /**
     * 多条件筛选资金流水（#53）
     * @param type      交易类型：payment / refund / deposit；为空则不过滤
     * @param startDate 开始日期（包含），可空
     * @param endDate   结束日期（不包含），可空
     * @param username  会员名/ID 模糊匹配，可空
     */
    public List<PaymentTransaction> searchTransactions(String type, String startDate, String endDate, String username) throws SQLException {
        List<PaymentTransaction> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT t.transaction_id, t.order_id, t.member_id, t.type, t.amount, t.payment_method, " +
            "t.status, t.transaction_date, t.remark, m.real_name AS member_name " +
            "FROM payment_transaction t LEFT JOIN member m ON t.member_id = m.member_id WHERE 1=1");
        List<Object> params = new ArrayList<>();
        if (type != null && !type.isEmpty()) {
            sql.append(" AND t.type = ?");
            params.add(type);
        }
        if (startDate != null && !startDate.isEmpty()) {
            sql.append(" AND t.transaction_date >= ?");
            params.add(java.sql.Timestamp.valueOf(startDate + " 00:00:00"));
        }
        if (endDate != null && !endDate.isEmpty()) {
            sql.append(" AND t.transaction_date < ?");
            params.add(java.sql.Timestamp.valueOf(endDate + " 23:59:59"));
        }
        if (username != null && !username.trim().isEmpty()) {
            String q = username.trim();
            // 转义 LIKE 元字符（% _ \），避免用户输入 % 触发通配符注入放大匹配范围
            // 模式：先反转义 \，再转义 % 和 _；SQL 侧声明 ESCAPE '\\'
            //   例：用户输入 "50%off" -> safe = "50\\%off" -> LIKE '%50\%off%' ESCAPE '\'
            //   匹配包含字面量 "50%off" 的字段；不再被解释为通配符
            String safe = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
            sql.append(" AND (m.real_name LIKE ? ESCAPE '\\' OR m.username LIKE ? ESCAPE '\\' OR CAST(t.member_id AS NVARCHAR(20)) LIKE ? ESCAPE '\\')");
            String like = "%" + safe + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        sql.append(" ORDER BY t.transaction_date DESC");
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTransaction(rs));
                }
            }
        }
        return list;
    }

    public int updateStatus(int transactionId, String status) throws SQLException {
        String sql = "UPDATE payment_transaction SET status = ? WHERE transaction_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, transactionId);
            return ps.executeUpdate();
        }
    }

    /**
     * 乐观锁更新支付/提现状态：仅当 status=expectedStatus 时才更新。
     * 用于审批流防止并发重复审批或绕过状态机。
     * @return 受影响行数；0 表示状态已被其他操作改变或初始状态不匹配
     */
    public int updateStatusIfCurrent(int transactionId, String expectedStatus, String newStatus) throws SQLException {
        String sql = "UPDATE payment_transaction SET status = ? WHERE transaction_id = ? AND status = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, transactionId);
            ps.setString(3, expectedStatus);
            return ps.executeUpdate();
        }
    }

    /**
     * #73 退款原路返回：按 orderId + status 取第一条支付流水（按时间升序，取最早的一笔"已支付"）
     * @return PaymentTransaction 或 null
     */
    public PaymentTransaction getByOrderIdAndStatus(int orderId, String status) throws SQLException {
        String sql = "SELECT TOP 1 t.transaction_id, t.order_id, t.member_id, t.type, t.amount, t.payment_method, " +
                     "t.status, t.transaction_date, t.remark, m.real_name AS member_name " +
                     "FROM payment_transaction t LEFT JOIN member m ON t.member_id = m.member_id " +
                     "WHERE t.order_id = ? AND t.status = ? ORDER BY t.transaction_date ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setString(2, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapTransaction(rs);
            }
        }
        return null;
    }

    /**
     * 安全的状态机更新：仅当订单下流水的当前状态 ∈ 允许集合时才更新。
     * 调用方必须显式声明目标状态及合法的当前状态列表，杜绝任意状态切换。
     *
     * @param conn           外部连接（事务内调用）
     * @param orderId        订单 ID
     * @param newStatus      目标状态
     * @param expectedStatuses 允许的当前状态集合（白名单）
     * @return 受影响行数；0 表示没有匹配的合法状态
     */
    public int updateStatusByOrderId(Connection conn, int orderId, String newStatus, List<String> expectedStatuses) throws SQLException {
        if (expectedStatuses == null || expectedStatuses.isEmpty()) {
            throw new IllegalArgumentException("expectedStatuses 不可为空（安全策略：禁止无条件更新）");
        }
        StringBuilder sql = new StringBuilder("UPDATE payment_transaction SET status = ? WHERE order_id = ? AND status IN (");
        for (int i = 0; i < expectedStatuses.size(); i++) {
            sql.append(i == 0 ? "?" : ", ?");
        }
        sql.append(")");
        try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            for (int i = 0; i < expectedStatuses.size(); i++) {
                ps.setString(3 + i, expectedStatuses.get(i));
            }
            return ps.executeUpdate();
        }
    }

    /**
     * 安全的状态机更新（自管连接）。
     * 调用方必须显式声明目标状态及合法的当前状态列表。
     */
    public int updateStatusByOrderId(int orderId, String newStatus, List<String> expectedStatuses) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return updateStatusByOrderId(conn, orderId, newStatus, expectedStatuses);
        }
    }

    /**
     * 内置合法状态集合的便捷重载：按目标状态自动选择允许的当前状态。
     * 规则：
     *   - "已支付"  ← ["待支付", "支付中"]
     *   - "已超时"  ← ["待支付", "支付中"]
     *   - "已退款"  ← ["已支付"]
     *   - 其他目标状态一律拒绝（避免状态机被绕过）。
     */
    public int updateStatusByOrderId(Connection conn, int orderId, String newStatus) throws SQLException {
        List<String> allowed;
        if ("已支付".equals(newStatus)) {
            allowed = java.util.Arrays.asList("待支付", "支付中");
        } else if ("已超时".equals(newStatus)) {
            allowed = java.util.Arrays.asList("待支付", "支付中");
        } else if ("已退款".equals(newStatus)) {
            allowed = java.util.Arrays.asList("已支付");
        } else {
            throw new IllegalArgumentException(
                "updateStatusByOrderId: 目标状态 [" + newStatus + "] 未配置合法前置状态，拒绝执行（防状态机绕过）");
        }
        return updateStatusByOrderId(conn, orderId, newStatus, allowed);
    }

    public int updateStatusByOrderId(int orderId, String newStatus) throws SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return updateStatusByOrderId(conn, orderId, newStatus);
        }
    }

    public BigDecimal getTotalGMV() throws SQLException {
        String sql = "SELECT ISNULL(SUM(amount), 0) AS total FROM payment_transaction WHERE type = N'payment' AND status = N'已支付'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getBigDecimal("total");
        }
        return BigDecimal.ZERO;
    }

    public BigDecimal getMonthlyGMV(int year, int month) throws SQLException {
        String sql = "SELECT ISNULL(SUM(amount), 0) AS total FROM payment_transaction " +
                     "WHERE type = N'payment' AND status = N'已支付' " +
                     "AND YEAR(transaction_date) = ? AND MONTH(transaction_date) = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, year);
            ps.setInt(2, month);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getBigDecimal("total");
            }
        }
        return BigDecimal.ZERO;
    }

    private PaymentTransaction mapTransaction(ResultSet rs) throws SQLException {
        PaymentTransaction t = new PaymentTransaction();
        t.setTransactionId(rs.getInt("transaction_id"));
        t.setOrderId(rs.getInt("order_id"));
        t.setMemberId(rs.getInt("member_id"));
        t.setType(rs.getString("type"));
        t.setAmount(rs.getBigDecimal("amount"));
        t.setPaymentMethod(rs.getString("payment_method"));
        t.setStatus(rs.getString("status"));
        t.setTransactionDate(rs.getTimestamp("transaction_date"));
        t.setRemark(rs.getString("remark"));
        t.setMemberName(rs.getString("member_name"));
        return t;
    }
}