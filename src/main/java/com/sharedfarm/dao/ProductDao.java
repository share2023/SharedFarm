package com.sharedfarm.dao;

import com.sharedfarm.entity.Product;
import com.sharedfarm.util.DBUtil;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDao {

    public List<Product> getAllProducts() throws SQLException {
        List<Product> list = new ArrayList<>();
        // 业务规则：前台商品列表只展示"上架中"商品，已下架商品不应对会员可见
        // 上架中 = offline_at IS NULL；已下架 = offline_at NOT NULL
        String sql = "SELECT p.product_id, p.plot_id, p.product_name, p.category, p.price, p.stock, " +
                     "p.unit, p.description, p.image_url, p.organic_cert, p.trace_code, p.offline_at, pl.plot_name " +
                     "FROM product p LEFT JOIN plot pl ON p.plot_id = pl.plot_id " +
                     "WHERE p.offline_at IS NULL ORDER BY p.product_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapProduct(rs));
            }
        }
        return list;
    }

    /**
     * #54: admin 后台商品管理 — 列出全部商品（含已下架），用于上下架/编辑/删除
     */
    public List<Product> getAllProductsForAdmin() throws SQLException {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT p.product_id, p.plot_id, p.product_name, p.category, p.price, p.stock, " +
                     "p.unit, p.description, p.image_url, p.organic_cert, p.trace_code, p.offline_at, pl.plot_name " +
                     "FROM product p LEFT JOIN plot pl ON p.plot_id = pl.plot_id " +
                     "ORDER BY p.product_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapProduct(rs));
            }
        }
        return list;
    }

    /**
     * #54: 更新商品状态（上下架）
     * #75: 同时维护 offlineAt 字段——下架时设 GETDATE()，上架时设 NULL
     */
    public int updateStatus(int productId, String newStatus) throws SQLException {
        // product 表没有 status 列，用 offline_at 表达上下架（NULL=上架，NOT NULL=下架）
        String sql;
        if ("上架中".equals(newStatus)) {
            sql = "UPDATE product SET offline_at = NULL WHERE product_id = ?";
        } else {
            sql = "UPDATE product SET offline_at = ISNULL(offline_at, GETDATE()) WHERE product_id = ?";
        }
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            return ps.executeUpdate();
        }
    }

    public List<Product> getProductsByCategory(String category) throws SQLException {
        List<Product> list = new ArrayList<>();
        // 业务规则：分类页也只展示上架中商品
        String sql = "SELECT p.product_id, p.plot_id, p.product_name, p.category, p.price, p.stock, " +
                     "p.unit, p.description, p.image_url, p.organic_cert, p.trace_code, p.offline_at, pl.plot_name " +
                     "FROM product p LEFT JOIN plot pl ON p.plot_id = pl.plot_id " +
                     "WHERE p.category = ? AND p.offline_at IS NULL ORDER BY p.product_id DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProduct(rs));
                }
            }
        }
        return list;
    }

    public Product getProductById(int productId) throws SQLException {
        // 详情页：admin 也要能查看已下架商品以排查/恢复，所以这里不过滤
        String sql = "SELECT p.product_id, p.plot_id, p.product_name, p.category, p.price, p.stock, " +
                     "p.unit, p.description, p.image_url, p.organic_cert, p.trace_code, p.offline_at, pl.plot_name " +
                     "FROM product p LEFT JOIN plot pl ON p.plot_id = pl.plot_id WHERE p.product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapProduct(rs);
            }
        }
        return null;
    }

    public Product getProductByTraceCode(String traceCode) throws SQLException {
        // 溯源码查询（公开）只看上架中商品
        String sql = "SELECT p.product_id, p.plot_id, p.product_name, p.category, p.price, p.stock, " +
                     "p.unit, p.description, p.image_url, p.organic_cert, p.trace_code, p.offline_at, pl.plot_name " +
                     "FROM product p LEFT JOIN plot pl ON p.plot_id = pl.plot_id WHERE p.trace_code = ? AND p.offline_at IS NULL";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, traceCode);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapProduct(rs);
            }
        }
        return null;
    }

    /**
     * 扣减库存（外部连接，事务支持）
     */
    public void updateStock(Connection conn, int productId, int quantity) throws SQLException {
        String sql = "UPDATE product SET stock = stock - ? WHERE product_id = ? AND stock >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, productId);
            ps.setInt(3, quantity);
            int rows = ps.executeUpdate();
            if (rows == 0) {
                throw new SQLException("库存不足，扣减失败 (product_id=" + productId + ")");
            }
        }
    }

    /**
     * 恢复库存（外部连接，事务支持）
     */
    public void incrementStock(Connection conn, int productId, int quantity) throws SQLException {
        String sql = "UPDATE product SET stock = stock + ? WHERE product_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, productId);
            ps.executeUpdate();
        }
    }

    /**
     * 恢复库存（独立连接，无外部事务）。
     * 用于后台定时任务等无法嵌入调用方事务的场景。
     */
    public void incrementStock(int productId, int quantity) throws SQLException {
        String sql = "UPDATE product SET stock = stock + ? WHERE product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, productId);
            ps.executeUpdate();
        }
    }

    private Product mapProduct(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setPlotId(rs.getInt("plot_id"));
        p.setProductName(rs.getString("product_name"));
        p.setCategory(rs.getString("category"));
        p.setPrice(BigDecimal.valueOf(rs.getDouble("price")));
        p.setStock(rs.getInt("stock"));
        p.setUnit(rs.getString("unit"));
        p.setDescription(rs.getString("description"));
        p.setImageUrl(rs.getString("image_url"));
        p.setOrganicCert(rs.getString("organic_cert"));
        p.setTraceCode(rs.getString("trace_code"));
        // status 字段映射：offline_at IS NULL → "上架中"，否则 → "已下架"
        try {
            java.sql.Timestamp offlineAt = rs.getTimestamp("offline_at");
            p.setStatus(offlineAt == null ? "上架中" : "已下架");
        } catch (SQLException ignored) {}
        try { p.setPlotName(rs.getString("plot_name")); } catch (SQLException ignored) {}
        // #74 限购字段
        try { p.setMaxPerOrder(rs.getInt("max_per_order")); } catch (SQLException ignored) {}
        try { p.setMaxPerMember(rs.getInt("max_per_member")); } catch (SQLException ignored) {}
        // #75 下架时间
        try { p.setOfflineAt(rs.getTimestamp("offline_at")); } catch (SQLException ignored) {}
        return p;
    }

    public void addProduct(Product p) throws SQLException {
        // product 表 schema: product_name, category, price, unit, stock, organic_cert, description, image_url
        String sql = "INSERT INTO product (product_name, category, price, unit, stock, organic_cert, description, image_url) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getProductName());
            ps.setString(2, p.getCategory());
            ps.setBigDecimal(3, p.getPrice());
            ps.setString(4, p.getUnit());
            ps.setInt(5, p.getStock());
            ps.setString(6, p.getOrganicCert());
            ps.setString(7, p.getDescription());
            ps.setString(8, p.getImageUrl());
            ps.executeUpdate();
        }
    }

    public void updateProduct(Product p) throws SQLException {
        String sql = "UPDATE product SET product_name = ?, category = ?, price = ?, unit = ?, stock = ?, " +
                     "organic_cert = ?, description = ?, image_url = ? WHERE product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getProductName());
            ps.setString(2, p.getCategory());
            ps.setBigDecimal(3, p.getPrice());
            ps.setString(4, p.getUnit());
            ps.setInt(5, p.getStock());
            ps.setString(6, p.getOrganicCert());
            ps.setString(7, p.getDescription());
            ps.setString(8, p.getImageUrl());
            ps.setInt(9, p.getProductId());
            ps.executeUpdate();
        }
    }

    public void deleteProduct(int productId) throws SQLException {
        String sql = "DELETE FROM product WHERE product_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.executeUpdate();
        }
    }
}
