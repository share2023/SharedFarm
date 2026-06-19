package com.sharedfarm.dao;

import com.sharedfarm.entity.ApprovalRecord;
import com.sharedfarm.entity.ApprovalStatus;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApprovalRecordDao {

    public int addRecord(ApprovalRecord r) throws SQLException {
        String sql = "INSERT INTO approval_record (business_type, business_id, member_id, status, current_step, " +
                     "apply_date, approver_id, approver_comment) " +
                     "VALUES (?, ?, ?, ?, ?, GETDATE(), ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, r.getBusinessType());
            ps.setInt(2, r.getBusinessId());
            ps.setInt(3, r.getMemberId());
            ps.setString(4, r.getStatus());
            ps.setString(5, r.getCurrentStep());
            ps.setInt(6, r.getApproverId());
            ps.setString(7, r.getApproverComment());
            return ps.executeUpdate();
        }
    }

    /**
     * 事务版本：复用外部 Connection，与调用方同一事务
     */
    public int addRecord(ApprovalRecord r, Connection conn) throws SQLException {
        String sql = "INSERT INTO approval_record (business_type, business_id, member_id, status, current_step, " +
                     "apply_date, approver_id, approver_comment) " +
                     "VALUES (?, ?, ?, ?, ?, GETDATE(), ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, r.getBusinessType());
            ps.setInt(2, r.getBusinessId());
            ps.setInt(3, r.getMemberId());
            ps.setString(4, r.getStatus());
            ps.setString(5, r.getCurrentStep());
            ps.setInt(6, r.getApproverId());
            ps.setString(7, r.getApproverComment());
            return ps.executeUpdate();
        }
    }

    public List<ApprovalRecord> getRecordsByMemberId(int memberId) throws SQLException {
        List<ApprovalRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.business_type, r.business_id, r.member_id, r.status, r.current_step, " +
                     "r.apply_date, r.approve_date, r.approver_id, r.approver_comment, " +
                     "m.real_name AS member_name " +
                     "FROM approval_record r LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.member_id = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecord(rs));
                }
            }
        }
        return list;
    }

    public List<ApprovalRecord> getPendingRecords() throws SQLException {
        List<ApprovalRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.business_type, r.business_id, r.member_id, r.status, r.current_step, " +
                     "r.apply_date, r.approve_date, r.approver_id, r.approver_comment, " +
                     "m.real_name AS member_name " +
                     "FROM approval_record r LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.status = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ApprovalStatus.PENDING.getCode());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecord(rs));
                }
            }
        }
        return list;
    }

    public List<ApprovalRecord> getRecordsByType(String businessType) throws SQLException {
        List<ApprovalRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.business_type, r.business_id, r.member_id, r.status, r.current_step, " +
                     "r.apply_date, r.approve_date, r.approver_id, r.approver_comment, " +
                     "m.real_name AS member_name " +
                     "FROM approval_record r LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.business_type = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, businessType);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecord(rs));
                }
            }
        }
        return list;
    }

    public ApprovalRecord getRecordById(int recordId) throws SQLException {
        String sql = "SELECT r.record_id, r.business_type, r.business_id, r.member_id, r.status, r.current_step, " +
                     "r.apply_date, r.approve_date, r.approver_id, r.approver_comment, " +
                     "m.real_name AS member_name " +
                     "FROM approval_record r LEFT JOIN member m ON r.member_id = m.member_id " +
                     "WHERE r.record_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRecord(rs);
            }
        }
        return null;
    }

    /**
     * 审计日志：分页查询 approval_record，JOIN 申请人/审批人
     * @param businessType 业务类型（null/空/"all" 视为全部；其他精确匹配）
     * @param offset       分页偏移
     * @param limit        分页大小
     */
    public List<ApprovalRecord> getAuditLogs(String businessType, int offset, int limit) throws SQLException {
        List<ApprovalRecord> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT ar.record_id, ar.business_type, ar.business_id, ar.member_id, ar.status, " +
            "ar.current_step, ar.apply_date, ar.approve_date, ar.approver_id, ar.approver_comment, " +
            "m1.username AS applicant_username, m1.real_name AS applicant_real_name, " +
            "m2.username AS approver_username, m2.real_name AS approver_real_name " +
            "FROM approval_record ar " +
            "LEFT JOIN member m1 ON ar.member_id = m1.member_id " +
            "LEFT JOIN member m2 ON ar.approver_id = m2.member_id ");
        if (businessType != null && !businessType.isEmpty() && !"all".equalsIgnoreCase(businessType)) {
            sql.append("WHERE ar.business_type = ? ");
        }
        sql.append("ORDER BY ar.apply_date DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            if (businessType != null && !businessType.isEmpty() && !"all".equalsIgnoreCase(businessType)) {
                ps.setString(idx++, businessType);
            }
            ps.setInt(idx++, offset);
            ps.setInt(idx, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ApprovalRecord r = new ApprovalRecord();
                    r.setRecordId(rs.getInt("record_id"));
                    r.setBusinessType(rs.getString("business_type"));
                    r.setBusinessId(rs.getInt("business_id"));
                    r.setMemberId(rs.getInt("member_id"));
                    r.setStatus(rs.getString("status"));
                    r.setCurrentStep(rs.getString("current_step"));
                    r.setApplyDate(rs.getTimestamp("apply_date"));
                    r.setApproveDate(rs.getTimestamp("approve_date"));
                    r.setApproverId(rs.getInt("approver_id"));
                    try { r.setApproverComment(rs.getString("approver_comment")); } catch (SQLException ignored) {}
                    try { r.setApplicantUsername(rs.getString("applicant_username")); } catch (SQLException ignored) {}
                    try { r.setApplicantRealName(rs.getString("applicant_real_name")); } catch (SQLException ignored) {}
                    try { r.setApproverUsername(rs.getString("approver_username")); } catch (SQLException ignored) {}
                    try { r.setApproverRealName(rs.getString("approver_real_name")); } catch (SQLException ignored) {}
                    list.add(r);
                }
            }
        }
        return list;
    }

    /**
     * 审计日志：统计总数（按业务类型过滤）
     */
    public int countAuditLogs(String businessType) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM approval_record");
        if (businessType != null && !businessType.isEmpty() && !"all".equalsIgnoreCase(businessType)) {
            sql.append(" WHERE business_type = ?");
        }
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (businessType != null && !businessType.isEmpty() && !"all".equalsIgnoreCase(businessType)) {
                ps.setString(1, businessType);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    /**
     * 乐观锁更新审批状态：仅当当前 status=N'待审批' 时才更新。
     * @return 受影响行数；0 表示该审批已被处理
     */
    public int updateStatus(int recordId, String status, int approverId, String comment) throws SQLException {
        String sql = "UPDATE approval_record SET status=?, approve_date=GETDATE(), approver_id=?, approver_comment=? " +
                     "WHERE record_id=? AND status=N'待审批'";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, approverId);
            ps.setString(3, comment);
            ps.setInt(4, recordId);
            return ps.executeUpdate();
        }
    }

    private ApprovalRecord mapRecord(ResultSet rs) throws SQLException {
        ApprovalRecord r = new ApprovalRecord();
        r.setRecordId(rs.getInt("record_id"));
        r.setBusinessType(rs.getString("business_type"));
        r.setBusinessId(rs.getInt("business_id"));
        r.setMemberId(rs.getInt("member_id"));
        r.setStatus(rs.getString("status"));
        r.setCurrentStep(rs.getString("current_step"));
        r.setApplyDate(rs.getTimestamp("apply_date"));
        r.setApproveDate(rs.getTimestamp("approve_date"));
        r.setApproverId(rs.getInt("approver_id"));
        r.setApproverComment(rs.getString("approver_comment"));
        r.setMemberName(rs.getString("member_name"));
        return r;
    }
}