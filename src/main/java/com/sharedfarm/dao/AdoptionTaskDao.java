package com.sharedfarm.dao;

import com.sharedfarm.entity.AdoptionTaskNode;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdoptionTaskDao {

    public int addTask(AdoptionTaskNode t) throws SQLException {
        String sql = "INSERT INTO adoption_task (adoption_record_id, task_name, task_stage, planned_date, staff_id, task_status) " +
                     "OUTPUT INSERTED.task_id VALUES (?, ?, ?, ?, ?, N'待执行')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, t.getAdoptionRecordId());
            ps.setString(2, t.getTaskName());
            ps.setString(3, t.getTaskStage());
            if (t.getPlannedDate() != null) ps.setDate(4, new java.sql.Date(t.getPlannedDate().getTime())); else ps.setNull(4, Types.DATE);
            ps.setInt(5, t.getStaffId());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("task_id");
            }
        }
        throw new SQLException("插入认养任务失败");
    }

    public void updateTaskStatus(int taskId, String status, Timestamp actualDate) throws SQLException {
        String sql = "UPDATE adoption_task SET task_status = ?, actual_date = ? WHERE task_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            if (actualDate != null) ps.setTimestamp(2, actualDate); else ps.setNull(2, Types.TIMESTAMP);
            ps.setInt(3, taskId);
            ps.executeUpdate();
        }
    }

    public void deleteTask(int taskId) throws SQLException {
        String sql = "DELETE FROM adoption_task WHERE task_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ps.executeUpdate();
        }
    }

    public List<AdoptionTaskNode> getTasksByAdoptionRecordId(int adoptionRecordId) throws SQLException {
        List<AdoptionTaskNode> list = new ArrayList<>();
        String sql = "SELECT task_id, adoption_record_id, task_name, task_stage, planned_date, actual_date, staff_id, task_status " +
                     "FROM adoption_task WHERE adoption_record_id = ? ORDER BY planned_date ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, adoptionRecordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTask(rs));
                }
            }
        }
        return list;
    }

    private AdoptionTaskNode mapTask(ResultSet rs) throws SQLException {
        AdoptionTaskNode t = new AdoptionTaskNode();
        t.setTaskId(rs.getInt("task_id"));
        t.setAdoptionRecordId(rs.getInt("adoption_record_id"));
        t.setTaskName(rs.getString("task_name"));
        t.setTaskStage(rs.getString("task_stage"));
        t.setPlannedDate(rs.getDate("planned_date"));
        t.setActualDate(rs.getTimestamp("actual_date"));
        t.setStaffId(rs.getInt("staff_id"));
        t.setStatus(rs.getString("task_status"));
        return t;
    }
}
