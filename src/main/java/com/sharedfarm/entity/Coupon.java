package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 优惠券实体（#72）
 * 对应 SQL Server 表 coupon
 */
public class Coupon {
    private int couponId;
    private String code;             // 优惠码（用户输入的字符串）
    private String name;             // 名称
    private String type;             // 类型：满减 / 折扣
    private BigDecimal discountAmount; // 满减值
    private BigDecimal minOrderAmount; // 最低订单金额
    private Date startDate;
    private Date endDate;
    private int totalQuantity;       // 总量
    private int usedQuantity;        // 已用
    private String status;           // 启用 / 禁用

    public Coupon() {}

    public int getCouponId() { return couponId; }
    public void setCouponId(int couponId) { this.couponId = couponId; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public BigDecimal getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(BigDecimal discountAmount) { this.discountAmount = discountAmount; }
    public BigDecimal getMinOrderAmount() { return minOrderAmount; }
    public void setMinOrderAmount(BigDecimal minOrderAmount) { this.minOrderAmount = minOrderAmount; }
    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }
    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }
    public int getTotalQuantity() { return totalQuantity; }
    public void setTotalQuantity(int totalQuantity) { this.totalQuantity = totalQuantity; }
    public int getUsedQuantity() { return usedQuantity; }
    public void setUsedQuantity(int usedQuantity) { this.usedQuantity = usedQuantity; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
