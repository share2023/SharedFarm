package com.sharedfarm.dao;

import com.sharedfarm.entity.ApprovalFlow;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApprovalFlowDao {

    public List<ApprovalFlow> getAllFlows() throws SQLException {
        List<ApprovalFlow> list = new ArrayList<>();
        String sql = "SELECT flow_id, flow_name, business_type, flow_steps, created_at, created_by, status " +
                    "FROM approval_flow ORDER BY flow_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapFlow(rs));
            }
        }
        return list;
    }

    public ApprovalFlow getFlowByBusinessType(String type) throws SQLException {
        String sql = "SELECT flow_id, flow_name, business_type, flow_steps, created_at, created_by, status " +
                    "FROM approval_flow WHERE business_type = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, type);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapFlow(rs);
            }
        }
        return null;
    }

    public ApprovalFlow getFlowById(int flowId) throws SQLException {
        String sql = "SELECT flow_id, flow_name, business_type, flow_steps, created_at, created_by, status " +
                    "FROM approval_flow WHERE flow_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, flowId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapFlow(rs);
            }
        }
        return null;
    }

    public int addFlow(ApprovalFlow f) throws SQLException {
        String sql = "INSERT INTO approval_flow (flow_name, business_type, flow_steps, created_at, created_by, status) " +
                    "VALUES (?, ?, ?, GETDATE(), ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, f.getFlowName());
            ps.setString(2, f.getBusinessType());
            ps.setString(3, f.getFlowSteps());
            ps.setInt(4, f.getCreatedBy());
            ps.setString(5, f.getStatus());
            return ps.executeUpdate();
        }
    }

    public int updateFlow(ApprovalFlow f) throws SQLException {
        String sql = "UPDATE approval_flow SET flow_name=?, business_type=?, flow_steps=?, status=? WHERE flow_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, f.getFlowName());
            ps.setString(2, f.getBusinessType());
            ps.setString(3, f.getFlowSteps());
            ps.setString(4, f.getStatus());
            ps.setInt(5, f.getFlowId());
            return ps.executeUpdate();
        }
    }

    public int deleteFlow(int flowId) throws SQLException {
        String sql = "DELETE FROM approval_flow WHERE flow_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, flowId);
            return ps.executeUpdate();
        }
    }

    private ApprovalFlow mapFlow(ResultSet rs) throws SQLException {
        ApprovalFlow f = new ApprovalFlow();
        f.setFlowId(rs.getInt("flow_id"));
        f.setFlowName(rs.getString("flow_name"));
        f.setBusinessType(rs.getString("business_type"));
        f.setFlowSteps(rs.getString("flow_steps"));
        f.setCreatedAt(rs.getTimestamp("created_at"));
        f.setCreatedBy(rs.getInt("created_by"));
        f.setStatus(rs.getString("status"));
        return f;
    }
}