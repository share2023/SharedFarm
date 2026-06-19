package com.sharedfarm.entity;

import java.util.Date;

/**
 * 会员优惠券关联实体（#72）
 * 对应 SQL Server 表 member_coupon
 * 记录"会员领取/使用优惠券"的状态
 */
public class MemberCoupon {
    private int memberCouponId;
    private int memberId;
    private int couponId;
    private String status;       // 未使用 / 已使用
    private Date claimDate;      // 领取时间
    private Date usedDate;       // 使用时间

    // JOIN display
    private Coupon coupon;

    public MemberCoupon() {}

    public int getMemberCouponId() { return memberCouponId; }
    public void setMemberCouponId(int memberCouponId) { this.memberCouponId = memberCouponId; }
    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }
    public int getCouponId() { return couponId; }
    public void setCouponId(int couponId) { this.couponId = couponId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Date getClaimDate() { return claimDate; }
    public void setClaimDate(Date claimDate) { this.claimDate = claimDate; }
    public Date getUsedDate() { return usedDate; }
    public void setUsedDate(Date usedDate) { this.usedDate = usedDate; }
    public Coupon getCoupon() { return coupon; }
    public void setCoupon(Coupon coupon) { this.coupon = coupon; }
}
