package com.sharedfarm.dao;

import com.sharedfarm.entity.ApprovalStatus;
import com.sharedfarm.entity.FarmingRecord;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FarmingRecordDao {

    /**
     * 新增耕种记录，使用外部连接（支持事务），返回自增主键
     */
    public int addRecord(FarmingRecord r, Connection conn) throws SQLException {
        String sql = "INSERT INTO farming_record (member_id, plot_id, farming_mode, apply_date, approval_status, " +
                     "deposit, start_date, end_date, farming_status, agreement_no, reserved) " +
                     "VALUES (?, ?, ?, GETDATE(), ?, ?, ?, ?, N'进行中', ?, N'已申请')";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getMemberId());
            ps.setInt(2, r.getPlotId());
            ps.setString(3, r.getFarmingMode());
            ps.setString(4, ApprovalStatus.PENDING.getCode());
            ps.setBigDecimal(5, r.getDeposit());
            if (r.getStartDate() != null) ps.setDate(6, new java.sql.Date(r.getStartDate().getTime())); else ps.setNull(6, Types.DATE);
            if (r.getEndDate() != null) ps.setDate(7, new java.sql.Date(r.getEndDate().getTime())); else ps.setNull(7, Types.DATE);
            ps.setString(8, r.getAgreementNo());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return -1;
    }

    /**
     * 清除 reserved 标志：reject / 取消申请时调用，释放占位提示。
     * 仅当记录处于"已拒绝"或"已取消"终态时清除，避免与进行中的"已申请"混淆。
     */
    public int clearReservedIfFinal(Connection conn, int recordId) throws SQLException {
        String sql = "UPDATE farming_record SET reserved = NULL " +
                     "WHERE record_id = ? AND approval_status IN (N'已拒绝', N'已取消')";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            return ps.executeUpdate();
        }
    }

    /**
     * #76 押金状态：仅当当前状态匹配时更新（乐观锁）。
     * 用于 FarmingApproveServlet 通过时（已是"已通过"才允许置"已下单"）
     * 以及 FarmingSettleServlet 结清时（仅当当前为"已下单"才允许置"已结清"）。
     * @return 受影响行数；0 表示状态不匹配
     */
    public int updateDepositStatusIfCurrent(Connection conn, int recordId, String newStatus) throws SQLException {
        String sql = "UPDATE farming_record SET deposit_status = ? " +
                     "WHERE record_id = ? AND (deposit_status IS NULL OR deposit_status <> ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, recordId);
            ps.setString(3, newStatus);
            return ps.executeUpdate();
        }
    }

    /**
     * #76 押金状态强制设置（用于 settle 端，只允许由"已下单"切到"已结清"）
     */
    public int forceSettleDeposit(Connection conn, int recordId) throws SQLException {
        String sql = "UPDATE farming_record SET deposit_status = N'已结清' " +
                     "WHERE record_id = ? AND deposit_status = N'已下单'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            return ps.executeUpdate();
        }
    }

    /**
     * 查询某 plot 是否已有"待审批"的耕种记录（用于申请页提示"已有人申请"）。
     */
    public boolean existsPendingForPlot(Connection conn, int plotId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM farming_record WHERE plot_id = ? AND approval_status = N'待审批'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plotId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * 统计某 plot 已有"已通过"耕种申请的数量。
     * 用于 #31 修复：拒绝一地块被多笔申请同时占用。
     * @return 已通过记录数（>=1 表示该地块已被占用）
     */
    public int countApprovedByPlotId(Connection conn, int plotId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM farming_record WHERE plot_id = ? AND approval_status = N'已通过'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plotId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public FarmingRecord getRecordById(int recordId) throws SQLException {
        return getRecordById(recordId, null);
    }

    public FarmingRecord getRecordById(int recordId, Connection conn) throws SQLException {
        String sql = "SELECT r.record_id, r.member_id, r.plot_id, r.farming_mode, r.apply_date, " +
                     "r.approval_status, r.deposit, r.start_date, r.end_date, r.farming_status, r.agreement_no, " +
                     "p.plot_name " +
                     "FROM farming_record r LEFT JOIN plot p ON r.plot_id = p.plot_id " +
                     "WHERE r.record_id = ?";
        Connection c = conn == null ? DBUtil.getConnection() : conn;
        boolean shouldClose = conn == null;
        try (PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRecord(rs);
            }
        } finally {
            if (shouldClose) try { c.close(); } catch (SQLException ignored) {}
        }
        return null;
    }

    public List<FarmingRecord> getRecordsByMemberId(int memberId) throws SQLException {
        List<FarmingRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.plot_id, r.farming_mode, r.apply_date, " +
                     "r.approval_status, r.deposit, r.start_date, r.end_date, r.farming_status, r.agreement_no, " +
                     "p.plot_name " +
                     "FROM farming_record r LEFT JOIN plot p ON r.plot_id = p.plot_id " +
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

    public List<FarmingRecord> getPendingRecords() throws SQLException {
        List<FarmingRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.plot_id, r.farming_mode, r.apply_date, " +
                     "r.approval_status, r.deposit, r.start_date, r.end_date, r.farming_status, r.agreement_no, " +
                     "p.plot_name " +
                     "FROM farming_record r LEFT JOIN plot p ON r.plot_id = p.plot_id " +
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

    public List<FarmingRecord> getAllRecords() throws SQLException {
        List<FarmingRecord> list = new ArrayList<>();
        String sql = "SELECT r.record_id, r.member_id, r.plot_id, r.farming_mode, r.apply_date, " +
                     "r.approval_status, r.deposit, r.start_date, r.end_date, r.farming_status, r.agreement_no, " +
                     "p.plot_name " +
                     "FROM farming_record r LEFT JOIN plot p ON r.plot_id = p.plot_id " +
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

    /**
     * 更新审批状态（内部获取连接）
     */
    public void updateApprovalStatus(int recordId, String status) throws SQLException {
        String sql = "UPDATE farming_record SET approval_status = ? WHERE record_id = ?";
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
        String sql = "UPDATE farming_record SET approval_status = ? WHERE record_id = ?";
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
        String sql = "UPDATE farming_record SET approval_status = ? WHERE record_id = ? AND approval_status = N'待审批'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, recordId);
            return ps.executeUpdate();
        }
    }

    private FarmingRecord mapRecord(ResultSet rs) throws SQLException {
        FarmingRecord r = new FarmingRecord();
        r.setRecordId(rs.getInt("record_id"));
        r.setMemberId(rs.getInt("member_id"));
        r.setPlotId(rs.getInt("plot_id"));
        r.setFarmingMode(rs.getString("farming_mode"));
        r.setApplyDate(rs.getTimestamp("apply_date"));
        r.setApprovalStatus(rs.getString("approval_status"));
        r.setDeposit(BigDecimal.valueOf(rs.getDouble("deposit")));
        r.setStartDate(rs.getDate("start_date"));
        r.setEndDate(rs.getDate("end_date"));
        r.setFarmingStatus(rs.getString("farming_status"));
        r.setAgreementNo(rs.getString("agreement_no"));
        try { r.setPlotName(rs.getString("plot_name")); } catch (SQLException ignored) {}
        return r;
    }

    public void deleteRecord(int recordId) throws SQLException {
        String deleteDetail = "DELETE FROM farming_crop_detail WHERE record_id = ?";
        String deleteRecord = "DELETE FROM farming_record WHERE record_id = ?";
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(deleteDetail);
                 PreparedStatement ps2 = conn.prepareStatement(deleteRecord)) {
                ps1.setInt(1, recordId);
                ps1.executeUpdate();
                ps2.setInt(1, recordId);
                ps2.executeUpdate();
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}
