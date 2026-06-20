package com.sharedfarm.dao;

import com.sharedfarm.entity.ProgressReport;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProgressReportDao {

    public void addReport(ProgressReport r) throws SQLException {
        String sql = "INSERT INTO progress_report (task_id, staff_id, report_date, farm_stage, content, image_url) " +
                     "VALUES (?, ?, GETDATE(), ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, r.getTaskId());
            ps.setInt(2, r.getStaffId());
            ps.setString(3, r.getFarmStage());
            ps.setString(4, r.getContent());
            ps.setString(5, r.getImageUrl());
            ps.executeUpdate();
        }
    }

    public List<ProgressReport> getReportsByTaskId(int taskId) throws SQLException {
        List<ProgressReport> list = new ArrayList<>();
        String sql = "SELECT report_id, task_id, staff_id, report_date, farm_stage, content, image_url " +
                     "FROM progress_report WHERE task_id = ? ORDER BY report_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, taskId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReport(rs));
                }
            }
        }
        return list;
    }

    public List<ProgressReport> getReportsByWorker(int workerId) throws SQLException {
        List<ProgressReport> list = new ArrayList<>();
        String sql = "SELECT report_id, task_id, staff_id, report_date, farm_stage, content, image_url " +
                     "FROM progress_report WHERE staff_id = ? ORDER BY report_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, workerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReport(rs));
                }
            }
        }
        return list;
    }

    /**
     * 通过溯源码多表 JOIN 查询进度报告
     */
    public List<ProgressReport> getReportsByTraceCode(String traceCode) throws SQLException {
        List<ProgressReport> list = new ArrayList<>();
        // 通过 plot 关联：product → plot → farming_record → farming_task → progress_report
        String sql = "SELECT pr.report_id, pr.task_id, pr.staff_id, pr.report_date, pr.farm_stage, pr.content, pr.image_url " +
                     "FROM progress_report pr " +
                     "JOIN farming_task ft ON pr.task_id = ft.task_id " +
                     "JOIN farming_record fr ON ft.record_id = fr.record_id " +
                     "JOIN plot pl ON fr.plot_id = pl.plot_id " +
                     "JOIN product p ON pl.plot_id = p.plot_id " +
                     "WHERE p.trace_code = ? " +
                     "ORDER BY pr.report_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, traceCode);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapReport(rs));
                }
            }
        }
        return list;
    }

    public ProgressReport getReportByStoredFileName(String fileName) throws SQLException {
        String legacyReference = "images/reports/" + fileName;
        String sql = "SELECT report_id, task_id, staff_id, report_date, farm_stage, content, image_url " +
                "FROM progress_report WHERE image_url = ? OR image_url = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fileName);
            ps.setString(2, legacyReference);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapReport(rs) : null;
            }
        }
    }

    private ProgressReport mapReport(ResultSet rs) throws SQLException {
        ProgressReport r = new ProgressReport();
        r.setReportId(rs.getInt("report_id"));
        r.setTaskId(rs.getInt("task_id"));
        r.setStaffId(rs.getInt("staff_id"));
        r.setReportDate(rs.getTimestamp("report_date"));
        r.setFarmStage(rs.getString("farm_stage"));
        r.setContent(rs.getString("content"));
        r.setImageUrl(rs.getString("image_url"));
        return r;
    }
}
