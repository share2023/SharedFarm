package com.sharedfarm.dao;

import com.sharedfarm.entity.AdoptionProgressReport;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdoptionProgressReportDao {

    public void addReport(AdoptionProgressReport r) throws SQLException {
        String sql = "INSERT INTO adoption_progress_report (task_id, staff_id, report_date, farm_stage, content, image_url) " +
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

    public List<AdoptionProgressReport> getReportsByTaskId(int taskId) throws SQLException {
        List<AdoptionProgressReport> list = new ArrayList<>();
        // #58 LEFT JOIN member 拉取管护人员姓名（username 缺失时回退 real_name）
        String sql = "SELECT apr.report_id, apr.task_id, apr.staff_id, apr.report_date, apr.farm_stage, " +
                     "apr.content, apr.image_url, " +
                     "COALESCE(NULLIF(m.username, ''), m.real_name) AS staff_name " +
                     "FROM adoption_progress_report apr " +
                     "LEFT JOIN member m ON apr.staff_id = m.member_id " +
                     "WHERE apr.task_id = ? ORDER BY apr.report_date DESC";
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

    private AdoptionProgressReport mapReport(ResultSet rs) throws SQLException {
        AdoptionProgressReport r = new AdoptionProgressReport();
        r.setReportId(rs.getInt("report_id"));
        r.setTaskId(rs.getInt("task_id"));
        r.setStaffId(rs.getInt("staff_id"));
        r.setReportDate(rs.getTimestamp("report_date"));
        r.setFarmStage(rs.getString("farm_stage"));
        r.setContent(rs.getString("content"));
        r.setImageUrl(rs.getString("image_url"));
        try {
            String name = rs.getString("staff_name");
            r.setStaffName(name);
        } catch (SQLException ignored) {
            // 兼容旧版本 SQL/列缺失场景
            r.setStaffName(null);
        }
        return r;
    }
}
