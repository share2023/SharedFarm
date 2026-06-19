package com.sharedfarm.dao;

import com.sharedfarm.entity.Crop;
import com.sharedfarm.entity.FarmingCropDetail;
import com.sharedfarm.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FarmingCropDetailDao {

    /**
     * 插入耕种作物明细（使用外部连接，支持事务）
     */
    public void addDetail(FarmingCropDetail d, Connection conn) throws SQLException {
        String sql = "INSERT INTO farming_crop_detail (record_id, crop_id, plant_area, sow_date, expected_harvest_date) " +
                     "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, d.getRecordId());
            ps.setInt(2, d.getCropId());
            ps.setDouble(3, d.getPlantArea());
            if (d.getSowDate() != null) ps.setDate(4, new java.sql.Date(d.getSowDate().getTime())); else ps.setNull(4, Types.DATE);
            if (d.getExpectedHarvestDate() != null) ps.setDate(5, new java.sql.Date(d.getExpectedHarvestDate().getTime())); else ps.setNull(5, Types.DATE);
            ps.executeUpdate();
        }
    }

    /**
     * 查询某条耕种记录的所有明细（含作物信息）
     */
    public List<FarmingCropDetail> getDetailsByRecordId(int recordId) throws SQLException {
        List<FarmingCropDetail> list = new ArrayList<>();
        String sql = "SELECT d.record_id, d.crop_id, d.plant_area, d.sow_date, d.expected_harvest_date, " +
                     "c.crop_name, c.variety, c.growth_cycle, c.plant_season, c.organic_standard " +
                     "FROM farming_crop_detail d LEFT JOIN crop c ON d.crop_id = c.crop_id " +
                     "WHERE d.record_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FarmingCropDetail d = new FarmingCropDetail();
                    d.setRecordId(rs.getInt("record_id"));
                    d.setCropId(rs.getInt("crop_id"));
                    d.setPlantArea(rs.getDouble("plant_area"));
                    d.setSowDate(rs.getDate("sow_date"));
                    d.setExpectedHarvestDate(rs.getDate("expected_harvest_date"));

                    Crop c = new Crop();
                    c.setCropId(rs.getInt("crop_id"));
                    c.setCropName(rs.getString("crop_name"));
                    c.setVariety(rs.getString("variety"));
                    c.setGrowthCycle(rs.getInt("growth_cycle"));
                    c.setPlantSeason(rs.getString("plant_season"));
                    c.setOrganicStandard(rs.getString("organic_standard"));
                    d.setCrop(c);

                    list.add(d);
                }
            }
        }
        return list;
    }
}
