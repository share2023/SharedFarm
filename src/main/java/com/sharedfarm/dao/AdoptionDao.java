package com.sharedfarm.dao;

import com.sharedfarm.entity.AdoptionRecord;
import com.sharedfarm.entity.ApprovalStatus;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdoptionDao {

    /**
     * 插入认养记录（使用外部连接，支持事务）。
     * 注意：不再立即扣减库存——避免申请到批准之间造成超卖或长时间占用。
     * 库存扣减在 admin approve 时由 unlockStock 的反向操作（lockStock）完成。
     */
    public void applyAdoption(AdoptionRecord r, Connection conn) throws SQLException {
        String sql = "INSERT INTO adoption_record (member_id, resource_id, quantity, total_price, apply_date, approval_status) " +
                     "VALUES (?, ?, ?, ?, GETDATE(), ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getMemberId());
            ps.setInt(2, r.getResourceId());
            ps.setInt(3, r.getQuantity());
            ps.setBigDecimal(4, r.getTotalPrice());
            ps.setString(5, ApprovalStatus.PENDING.getCode());
            ps.executeUpdate();
        }
    }

    public List<AdoptionRecord> getRecordsByMemberId(int memberId) throws SQLException {
        List<AdoptionRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.resource_id, r.quantity, r.total_price, " +
                     "r.apply_date, r.approval_status, a.resource_name " +
                     "FROM adoption_record r LEFT JOIN adoption_resource a ON r.resource_id = a.resource_id " +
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

    public List<AdoptionRecord> getPendingRecords() throws SQLException {
        List<AdoptionRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.resource_id, r.quantity, r.total_price, " +
                     "r.apply_date, r.approval_status, a.resource_name " +
                     "FROM adoption_record r LEFT JOIN adoption_resource a ON r.resource_id = a.resource_id " +
                     "WHERE r.approval_status = ? ORDER BY r.apply_date DESC";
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

    public AdoptionRecord getRecordById(int recordId) throws SQLException {
        String sql = "SELECT r.record_id, r.member_id, r.resource_id, r.quantity, r.total_price, " +
                     "r.apply_date, r.approval_status, a.resource_name " +
                     "FROM adoption_record r LEFT JOIN adoption_resource a ON r.resource_id = a.resource_id " +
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

    public void deleteRecord(int recordId) throws SQLException {
        String sql = "DELETE FROM adoption_record WHERE record_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            ps.executeUpdate();
        }
    }

    public void updateApprovalStatus(int recordId, String status) throws SQLException {
        String sql = "UPDATE adoption_record SET approval_status = ? WHERE record_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, recordId);
            ps.executeUpdate();
        }
    }

    /**
     * 更新审批状态（外部连接，事务支持）
     */
    public void updateApprovalStatus(Connection conn, int recordId, String status) throws SQLException {
        String sql = "UPDATE adoption_record SET approval_status = ? WHERE record_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, recordId);
            ps.executeUpdate();
        }
    }

    /**
     * 乐观锁更新审批状态：仅当当前状态为"待审批"时更新。返回受影响行数，0 表示已被处理。
     */
    public int updateApprovalStatusIfPending(Connection conn, int recordId, String newStatus) throws SQLException {
        String sql = "UPDATE adoption_record SET approval_status = ? WHERE record_id = ? AND approval_status = N'待审批'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, recordId);
            return ps.executeUpdate();
        }
    }

    /**
     * 解锁库存（事务支持）。
     * 加 WHERE 条件：仅当对应认养记录当前状态为"已拒绝"时才恢复库存，避免重复叠加。
     * @return 受影响行数，0 表示该记录状态不正确或已处理过
     */
    public int unlockStock(Connection conn, int recordId, int resourceId, int quantity) throws SQLException {
        String sql = "UPDATE adoption_resource SET stock = stock + ? " +
                     "WHERE resource_id = ? " +
                     "AND EXISTS (SELECT 1 FROM adoption_record WHERE record_id = ? AND approval_status = N'已拒绝')";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, resourceId);
            ps.setInt(3, recordId);
            return ps.executeUpdate();
        }
    }

    /**
     * 扣减库存（事务支持）—— admin 通过认养申请时调用。
     * @return 受影响行数，0 表示库存不足
     */
    public int lockStock(Connection conn, int resourceId, int quantity) throws SQLException {
        String sql = "UPDATE adoption_resource SET stock = stock - ? WHERE resource_id = ? AND stock >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, resourceId);
            ps.setInt(3, quantity);
            return ps.executeUpdate();
        }
    }

    /**
     * 申请阶段预占库存（事务支持）—— 申请提交时即扣减，避免申请到审批之间造成超卖。
     * @return 受影响行数，0 表示库存不足（业务侧应回滚事务并提示"库存不足"）
     */
    public int tryDecrementStock(Connection conn, int resourceId, int quantity) throws SQLException {
        String sql = "UPDATE adoption_resource SET stock = stock - ? WHERE resource_id = ? AND stock >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, resourceId);
            ps.setInt(3, quantity);
            return ps.executeUpdate();
        }
    }

    /**
     * 解锁库存（拒绝认养申请时恢复库存）
     */
    public void unlockStock(int resourceId, int quantity) throws SQLException {
        String sql = "UPDATE adoption_resource SET stock = stock + ? WHERE resource_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, resourceId);
            ps.executeUpdate();
        }
    }

    /**
     * 按状态查询认养记录（#37 全表分桶优化：避免拉全表再在内存里过滤）
     */
    public List<AdoptionRecord> getRecordsByStatus(String status) throws SQLException {
        List<AdoptionRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.resource_id, r.quantity, r.total_price, " +
                     "r.apply_date, r.approval_status, a.resource_name " +
                     "FROM adoption_record r LEFT JOIN adoption_resource a ON r.resource_id = a.resource_id " +
                     "WHERE r.approval_status = ? ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecord(rs));
                }
            }
        }
        return list;
    }

    public List<AdoptionRecord> getAllRecords() throws SQLException {
        List<AdoptionRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.resource_id, r.quantity, r.total_price, " +
                     "r.apply_date, r.approval_status, a.resource_name " +
                     "FROM adoption_record r LEFT JOIN adoption_resource a ON r.resource_id = a.resource_id " +
                     "ORDER BY r.apply_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRecord(rs));
            }
        }
        return list;
    }

    private AdoptionRecord mapRecord(ResultSet rs) throws SQLException {
        AdoptionRecord r = new AdoptionRecord();
        r.setRecordId(rs.getInt("record_id"));
        r.setMemberId(rs.getInt("member_id"));
        r.setResourceId(rs.getInt("resource_id"));
        r.setQuantity(rs.getInt("quantity"));
        r.setTotalPrice(BigDecimal.valueOf(rs.getDouble("total_price")));
        r.setApplyDate(rs.getTimestamp("apply_date"));
        r.setApprovalStatus(rs.getString("approval_status"));
        try { r.setResourceName(rs.getString("resource_name")); } catch (SQLException ignored) {}
        return r;
    }
}
