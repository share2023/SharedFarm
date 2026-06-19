package com.sharedfarm.dao;

import com.sharedfarm.entity.Plot;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PlotDao {

    /**
     * 查询可用地块（状态=空闲），支持筛选和排序
     */
    public List<Plot> getAvailablePlots(String soilType, Double minArea, Double maxArea, String sortBy) throws SQLException {
        List<Plot> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT plot_id, plot_name, location, area, soil_type, facilities, rent_price, status, farm_id " +
            "FROM plot WHERE status = N'空闲'");

        List<Object> params = new ArrayList<>();

        if (soilType != null && !soilType.trim().isEmpty()) {
            sql.append(" AND soil_type = ?");
            params.add(soilType.trim());
        }
        if (minArea != null) {
            sql.append(" AND area >= ?");
            params.add(minArea);
        }
        if (maxArea != null) {
            sql.append(" AND area <= ?");
            params.add(maxArea);
        }

        if (sortBy != null) {
            switch (sortBy) {
                case "area_asc":  sql.append(" ORDER BY area ASC"); break;
                case "area_desc": sql.append(" ORDER BY area DESC"); break;
                case "price_asc": sql.append(" ORDER BY rent_price ASC"); break;
                case "price_desc":sql.append(" ORDER BY rent_price DESC"); break;
                case "name_asc":  sql.append(" ORDER BY plot_name ASC"); break;
                case "name_desc": sql.append(" ORDER BY plot_name DESC"); break;
                default:          sql.append(" ORDER BY plot_id DESC"); break;
            }
        } else {
            sql.append(" ORDER BY plot_id DESC");
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapPlot(rs));
                }
            }
        }
        return list;
    }

    public Plot getPlotById(int plotId) throws SQLException {
        String sql = "SELECT plot_id, plot_name, location, area, soil_type, facilities, rent_price, status, farm_id " +
                     "FROM plot WHERE plot_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plotId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapPlot(rs);
            }
        }
        return null;
    }

    public List<Plot> getAllPlots() throws SQLException {
        List<Plot> list = new ArrayList<>();
        String sql = "SELECT plot_id, plot_name, location, area, soil_type, facilities, rent_price, status, farm_id " +
                     "FROM plot ORDER BY plot_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapPlot(rs));
            }
        }
        return list;
    }

    public Plot addPlot(Plot p) throws SQLException {
        String sql = "INSERT INTO plot (plot_name, location, area, soil_type, facilities, rent_price, status, farm_id) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, p.getPlotName());
            ps.setString(2, p.getLocation());
            ps.setDouble(3, p.getArea());
            ps.setString(4, p.getSoilType());
            ps.setString(5, p.getFacilities());
            ps.setBigDecimal(6, p.getRentPrice());
            ps.setString(7, p.getStatus());
            ps.setInt(8, p.getFarmId());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    p.setPlotId(keys.getInt(1));
                }
            }
            return p;
        }
    }

    public int updatePlot(Plot p) throws SQLException {
        String sql = "UPDATE plot SET plot_name=?, location=?, area=?, soil_type=?, facilities=?, rent_price=?, status=?, farm_id=? " +
                     "WHERE plot_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getPlotName());
            ps.setString(2, p.getLocation());
            ps.setDouble(3, p.getArea());
            ps.setString(4, p.getSoilType());
            ps.setString(5, p.getFacilities());
            ps.setBigDecimal(6, p.getRentPrice());
            ps.setString(7, p.getStatus());
            ps.setInt(8, p.getFarmId());
            ps.setInt(9, p.getPlotId());
            return ps.executeUpdate();
        }
    }

    public int deletePlot(int plotId) throws SQLException {
        String sql = "DELETE FROM plot WHERE plot_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plotId);
            return ps.executeUpdate();
        }
    }

    /**
     * 更新地块状态（内部获取连接）
     */
    public void updatePlotStatus(int plotId, String status) throws SQLException {
        String sql = "UPDATE plot SET status = ? WHERE plot_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, plotId);
            ps.executeUpdate();
        }
    }

    /**
     * 更新地块状态（使用外部连接，支持事务）
     */
    public void updatePlotStatus(Connection conn, int plotId, String status) throws SQLException {
        String sql = "UPDATE plot SET status = ? WHERE plot_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, plotId);
            ps.executeUpdate();
        }
    }

    /**
     * 乐观锁更新地块状态：仅当当前状态为 expectedStatus 时才更新。
     * @return 受影响行数；0 表示状态已被其他操作改变
     */
    public int updatePlotStatusIfCurrent(Connection conn, int plotId, String expectedStatus, String newStatus) throws SQLException {
        String sql = "UPDATE plot SET status = ? WHERE plot_id = ? AND status = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, plotId);
            ps.setString(3, expectedStatus);
            return ps.executeUpdate();
        }
    }

    /**
     * 原子占用地块：仅当 status=空闲 时才置为"占用"，返回是否成功。
     * 必须在同一事务的 Connection 中调用，依赖行级锁防止并发双占。
     */
    public boolean tryOccupyPlot(Connection conn, int plotId) throws SQLException {
        String sql = "UPDATE plot SET status = N'占用' WHERE plot_id = ? AND status = N'空闲'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, plotId);
            return ps.executeUpdate() > 0;
        }
    }

    private Plot mapPlot(ResultSet rs) throws SQLException {
        Plot p = new Plot();
        p.setPlotId(rs.getInt("plot_id"));
        p.setPlotName(rs.getString("plot_name"));
        p.setLocation(rs.getString("location"));
        p.setArea(rs.getDouble("area"));
        p.setSoilType(rs.getString("soil_type"));
        p.setFacilities(rs.getString("facilities"));
        p.setRentPrice(BigDecimal.valueOf(rs.getDouble("rent_price")));
        p.setStatus(rs.getString("status"));
        p.setFarmId(rs.getInt("farm_id"));
        return p;
    }

    public int countAllPlots() throws SQLException {
        String sql = "SELECT COUNT(*) FROM plot";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }
}
