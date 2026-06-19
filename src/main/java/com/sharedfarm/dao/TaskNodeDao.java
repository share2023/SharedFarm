package com.sharedfarm.dao;

import com.sharedfarm.entity.TaskNode;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class TaskNodeDao {

    public void addTask(TaskNode t) throws SQLException {
        String sql = "INSERT INTO farming_task (record_id, task_type, task_stage, plan_date, staff_id, task_status) " +
                     "VALUES (?, ?, ?, ?, ?, N'未开始')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, t.getRecordId());
            ps.setString(2, t.getTaskName());
            ps.setString(3, t.getTaskStage());
            if (t.getPlannedDate() != null) ps.setDate(4, new java.sql.Date(t.getPlannedDate().getTime())); else ps.setNull(4, Types.DATE);
            ps.setInt(5, t.getAssigneeId());
            ps.executeUpdate();
        }
    }

    public void updateTaskStatus(int taskId, String status, Date actualDate) throws SQLException {
        String sql = "UPDATE farming_task SET task_status = ?, actual_date = ? WHERE task_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            if (actualDate != null) ps.setTimestamp(2, new java.sql.Timestamp(actualDate.getTime())); else ps.setNull(2, Types.TIMESTAMP);
            ps.setInt(3, taskId);
            ps.executeUpdate();
        }
    }

    public void deleteTask(int taskId) throws SQLException {
        String sql = "DELETE FROM farming_task WHERE task_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            ps.executeUpdate();
        }
    }

    public List<TaskNode> getTasksByRecordId(int recordId) throws SQLException {
        List<TaskNode> list = new ArrayList<>();
        String sql = "SELECT task_id, record_id, task_type, task_stage, plan_date, actual_date, staff_id, task_status " +
                     "FROM farming_task WHERE record_id = ? ORDER BY plan_date ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTask(rs));
                }
            }
        }
        return list;
    }

    public List<TaskNode> getTasksByAssigneeId(int assigneeId) throws SQLException {
        List<TaskNode> list = new ArrayList<>();
        String sql = "SELECT task_id, record_id, task_type, task_stage, plan_date, actual_date, staff_id, task_status " +
                     "FROM farming_task WHERE staff_id = ? ORDER BY plan_date ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, assigneeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTask(rs));
                }
            }
        }
        return list;
    }

    /**
     * 修复 #P0-3: 按 ID 查询单条任务，用于 IDOR 校验。
     */
    public TaskNode getTaskById(int taskId) throws SQLException {
        String sql = "SELECT task_id, record_id, task_type, task_stage, plan_date, actual_date, staff_id, task_status " +
                     "FROM farming_task WHERE task_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapTask(rs);
            }
        }
        return null;
    }

    public List<TaskNode> getHarvestTasksByAssigneeId(int assigneeId) throws SQLException {
        List<TaskNode> list = new ArrayList<>();
        String sql = "SELECT task_id, record_id, task_type, task_stage, plan_date, actual_date, staff_id, task_status " +
                     "FROM farming_task WHERE staff_id = ? AND task_type IN (N'采收', N'采收任务') AND task_status = N'进行中' ORDER BY plan_date ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, assigneeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTask(rs));
                }
            }
        }
        return list;
    }

    private TaskNode mapTask(ResultSet rs) throws SQLException {
        TaskNode t = new TaskNode();
        t.setTaskId(rs.getInt("task_id"));
        t.setRecordId(rs.getInt("record_id"));
        t.setTaskName(rs.getString("task_type"));
        t.setTaskStage(rs.getString("task_stage"));
        t.setPlannedDate(rs.getDate("plan_date"));
        t.setActualDate(rs.getTimestamp("actual_date"));
        t.setAssigneeId(rs.getInt("staff_id"));
        t.setStatus(rs.getString("task_status"));
        return t;
    }
}
