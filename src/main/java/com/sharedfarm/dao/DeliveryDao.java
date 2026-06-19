package com.sharedfarm.dao;

import com.sharedfarm.entity.Delivery;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DeliveryDao {

    public List<Delivery> getAllDeliveries() throws SQLException {
        List<Delivery> list = new ArrayList<>();
        String sql = "SELECT delivery_id, delivery_name, description, price, estimated_days, status, created_at " +
                     "FROM delivery ORDER BY delivery_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapDelivery(rs));
            }
        }
        return list;
    }

    /**
     * 获取所有启用的配送方式
     */
    public List<Delivery> getActiveDeliveries() throws SQLException {
        List<Delivery> list = new ArrayList<>();
        String sql = "SELECT delivery_id, delivery_name, description, price, estimated_days, status, created_at " +
                     "FROM delivery WHERE status = N'启用' ORDER BY delivery_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapDelivery(rs));
            }
        }
        return list;
    }

    public Delivery getDeliveryById(int id) throws SQLException {
        String sql = "SELECT delivery_id, delivery_name, description, price, estimated_days, status, created_at " +
                     "FROM delivery WHERE delivery_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapDelivery(rs);
            }
        }
        return null;
    }

    public int addDelivery(Delivery d) throws SQLException {
        String sql = "INSERT INTO delivery (delivery_name, description, price, estimated_days, status, created_at) " +
                     "VALUES (?, ?, ?, ?, ?, GETDATE())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, d.getDeliveryName());
            ps.setString(2, d.getDescription());
            ps.setBigDecimal(3, d.getPrice());
            ps.setInt(4, d.getEstimatedDays());
            ps.setString(5, d.getStatus() != null ? d.getStatus() : "启用");
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public void updateDelivery(Delivery d) throws SQLException {
        String sql = "UPDATE delivery SET delivery_name = ?, description = ?, price = ?, " +
                     "estimated_days = ?, status = ? WHERE delivery_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, d.getDeliveryName());
            ps.setString(2, d.getDescription());
            ps.setBigDecimal(3, d.getPrice());
            ps.setInt(4, d.getEstimatedDays());
            ps.setString(5, d.getStatus());
            ps.setInt(6, d.getDeliveryId());
            ps.executeUpdate();
        }
    }

    public void deleteDelivery(int id) throws SQLException {
        String sql = "DELETE FROM delivery WHERE delivery_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE delivery SET status = ? WHERE delivery_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            ps.executeUpdate();
        }
    }

    private Delivery mapDelivery(ResultSet rs) throws SQLException {
        Delivery d = new Delivery();
        d.setDeliveryId(rs.getInt("delivery_id"));
        d.setDeliveryName(rs.getString("delivery_name"));
        d.setDescription(rs.getString("description"));
        d.setPrice(BigDecimal.valueOf(rs.getDouble("price")));
        d.setEstimatedDays(rs.getInt("estimated_days"));
        d.setStatus(rs.getString("status"));
        d.setCreatedAt(rs.getTimestamp("created_at"));
        return d;
    }
}