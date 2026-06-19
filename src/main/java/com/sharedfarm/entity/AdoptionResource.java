package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

public class AdoptionResource {
    private int resourceId;
    private String resourceName;
    private String resourceType;
    private BigDecimal price;
    private int stock;
    private String description;
    private Date offlineAt; // #75 下架时间戳

    public AdoptionResource() {}

    public int getResourceId() { return resourceId; }
    public void setResourceId(int resourceId) { this.resourceId = resourceId; }
    public String getResourceName() { return resourceName; }
    public void setResourceName(String resourceName) { this.resourceName = resourceName; }
    public String getResourceType() { return resourceType; }
    public void setResourceType(String resourceType) { this.resourceType = resourceType; }
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public Date getOfflineAt() { return offlineAt; }
    public void setOfflineAt(Date offlineAt) { this.offlineAt = offlineAt; }
}
