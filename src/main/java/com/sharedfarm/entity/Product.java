package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

public class Product {
    private int productId;
    private int plotId;
    private String productName;
    private String category;
    private BigDecimal price;
    private int stock;
    private String unit;
    private String description;
    private String imageUrl;
    private String organicCert;
    private String traceCode;
    private String origin;
    private String status;
    private int maxPerOrder = 9999;   // #74 单订单限购
    private int maxPerMember = 9999; // #74 每人限购
    private Date offlineAt;          // #75 下架时间戳

    // JOIN display fields
    private String plotName;

    public Product() {}

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    public int getPlotId() { return plotId; }
    public void setPlotId(int plotId) { this.plotId = plotId; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getOrganicCert() { return organicCert; }
    public void setOrganicCert(String organicCert) { this.organicCert = organicCert; }
    public String getTraceCode() { return traceCode; }
    public void setTraceCode(String traceCode) { this.traceCode = traceCode; }
    public String getPlotName() { return plotName; }
    public void setPlotName(String plotName) { this.plotName = plotName; }
    public String getOrigin() { return origin; }
    public void setOrigin(String origin) { this.origin = origin; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public int getMaxPerOrder() { return maxPerOrder; }
    public void setMaxPerOrder(int maxPerOrder) { this.maxPerOrder = maxPerOrder; }
    public int getMaxPerMember() { return maxPerMember; }
    public void setMaxPerMember(int maxPerMember) { this.maxPerMember = maxPerMember; }
    public Date getOfflineAt() { return offlineAt; }
    public void setOfflineAt(Date offlineAt) { this.offlineAt = offlineAt; }
}
