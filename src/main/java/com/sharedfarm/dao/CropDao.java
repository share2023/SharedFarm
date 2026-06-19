package com.sharedfarm.dao;

import com.sharedfarm.entity.Crop;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CropDao {

    public List<Crop> getAllCrops() throws SQLException {
        List<Crop> list = new ArrayList<>();
        String sql = "SELECT crop_id, crop_name, variety, growth_cycle, plant_season, organic_standard " +
                     "FROM crop ORDER BY crop_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapCrop(rs));
            }
        }
        return list;
    }

    public Crop getCropById(int cropId) throws SQLException {
        String sql = "SELECT crop_id, crop_name, variety, growth_cycle, plant_season, organic_standard " +
                     "FROM crop WHERE crop_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cropId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapCrop(rs);
            }
        }
        return null;
    }

    public List<Crop> getCropsBySeason(String season) throws SQLException {
        List<Crop> list = new ArrayList<>();
        String sql = "SELECT crop_id, crop_name, variety, growth_cycle, plant_season, organic_standard " +
                     "FROM crop WHERE plant_season LIKE ? ORDER BY crop_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + (season != null ? season.trim() : "") + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapCrop(rs));
                }
            }
        }
        return list;
    }

    private Crop mapCrop(ResultSet rs) throws SQLException {
        Crop c = new Crop();
        c.setCropId(rs.getInt("crop_id"));
        c.setCropName(rs.getString("crop_name"));
        c.setVariety(rs.getString("variety"));
        c.setGrowthCycle(rs.getInt("growth_cycle"));
        c.setPlantSeason(rs.getString("plant_season"));
        c.setOrganicStandard(rs.getString("organic_standard"));
        return c;
    }
}
