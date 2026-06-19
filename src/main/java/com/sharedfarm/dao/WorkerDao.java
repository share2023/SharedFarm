package com.sharedfarm.dao;

import com.sharedfarm.entity.Worker;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class WorkerDao {

    public List<Worker> getAllWorkers() throws SQLException {
        List<Worker> list = new ArrayList<>();
        String sql = "SELECT worker_id, worker_name, phone, role, id_card, created_at, status, assigned_plot_id FROM worker ORDER BY created_at DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapWorker(rs));
            }
        }
        return list;
    }

    public Worker getWorkerById(int id) throws SQLException {
        String sql = "SELECT worker_id, worker_name, phone, role, id_card, created_at, status, assigned_plot_id FROM worker WHERE worker_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapWorker(rs);
            }
        }
        return null;
    }

    public List<Worker> getWorkersByStatus(String status) throws SQLException {
        List<Worker> list = new ArrayList<>();
        String sql = "SELECT worker_id, worker_name, phone, role, id_card, created_at, status, assigned_plot_id FROM worker WHERE status = ? ORDER BY created_at DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapWorker(rs));
                }
            }
        }
        return list;
    }

    public int addWorker(Worker w) throws SQLException {
        String sql = "INSERT INTO worker (worker_name, phone, role, id_card, created_at, status) VALUES (?, ?, ?, ?, GETDATE(), ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, w.getWorkerName());
            ps.setString(2, w.getPhone());
            ps.setString(3, w.getRole());
            ps.setString(4, w.getIdCard());
            ps.setString(5, w.getStatus());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        throw new SQLException("添加员工失败，无法获取自增主键");
    }

    public void updateWorker(Worker w) throws SQLException {
        String sql = "UPDATE worker SET worker_name = ?, phone = ?, role = ?, id_card = ?, status = ? WHERE worker_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, w.getWorkerName());
            ps.setString(2, w.getPhone());
            ps.setString(3, w.getRole());
            ps.setString(4, w.getIdCard());
            ps.setString(5, w.getStatus());
            ps.setInt(6, w.getWorkerId());
            ps.executeUpdate();
        }
    }

    public void deleteWorker(int id) throws SQLException {
        String sql = "DELETE FROM worker WHERE worker_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    /**
     * 给指定员工分配地块（plotId 为 null 表示取消分配）
     */
    public void assignPlot(int workerId, Integer plotId) throws SQLException {
        String sql = "UPDATE worker SET assigned_plot_id = ? WHERE worker_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (plotId == null) {
                ps.setNull(1, Types.INTEGER);
            } else {
                ps.setInt(1, plotId);
            }
            ps.setInt(2, workerId);
            ps.executeUpdate();
        }
    }

    /**
     * 获取所有"空闲"地块的 id 和 name 列表，供分配下拉框使用
     * 返回 List<Object[]>，每行 [plotId(int), plotName(String)]
     */
    public List<Object[]> getAvailablePlots() throws SQLException {
        List<Object[]> list = new ArrayList<>();
        String sql = "SELECT plot_id, plot_name FROM plot WHERE status = N'空闲' ORDER BY plot_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[] { rs.getInt("plot_id"), rs.getString("plot_name") });
            }
        }
        return list;
    }

    private Worker mapWorker(ResultSet rs) throws SQLException {
        Worker w = new Worker();
        w.setWorkerId(rs.getInt("worker_id"));
        w.setWorkerName(rs.getString("worker_name"));
        w.setPhone(rs.getString("phone"));
        w.setRole(rs.getString("role"));
        w.setIdCard(rs.getString("id_card"));
        w.setCreatedAt(rs.getTimestamp("created_at"));
        w.setStatus(rs.getString("status"));
        // assigned_plot_id 允许 NULL，用 getObject 拿包装类型
        Object ap = rs.getObject("assigned_plot_id");
        w.setAssignedPlotId(ap == null ? null : ((Number) ap).intValue());
        return w;
    }
}