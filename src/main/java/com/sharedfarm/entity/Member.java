package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

public class Member {
    private int memberId;
    private String username;
    private String passwordHash;
    private String realName;
    private String idCard;
    private String phone;
    private String role;          // admin / member
    private String approvalStatus; // 待实名 / 已实名 / 已拒绝
    private Date createdAt;
    private Date approvedAt;
    private int approvedBy;
    private boolean isDeleted;    // 软删除标记
    private Date deletedAt;       // 注销时间
    private boolean isDisabled;   // 禁用标记（admin/superadmin 账号管理用）
    private int points;           // #72 会员积分（1元=1分）

    // JOIN display fields
    private String approvedByName;

    public Member() {}

    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }
    public String getRealName() { return realName; }
    public void setRealName(String realName) { this.realName = realName; }
    public String getIdCard() { return idCard; }
    public void setIdCard(String idCard) { this.idCard = idCard; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getApprovalStatus() { return approvalStatus; }
    public void setApprovalStatus(String approvalStatus) { this.approvalStatus = approvalStatus; }
    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }
    public Date getApprovedAt() { return approvedAt; }
    public void setApprovedAt(Date approvedAt) { this.approvedAt = approvedAt; }
    public int getApprovedBy() { return approvedBy; }
    public void setApprovedBy(int approvedBy) { this.approvedBy = approvedBy; }
    public boolean isDeleted() { return isDeleted; }
    public void setDeleted(boolean deleted) { isDeleted = deleted; }
    public Date getDeletedAt() { return deletedAt; }
    public void setDeletedAt(Date deletedAt) { this.deletedAt = deletedAt; }
    public boolean isIsDisabled() { return isDisabled; }
    public void setIsDisabled(boolean isDisabled) { this.isDisabled = isDisabled; }
    public int getPoints() { return points; }
    public void setPoints(int points) { this.points = points; }
    public String getApprovedByName() { return approvedByName; }
    public void setApprovedByName(String approvedByName) { this.approvedByName = approvedByName; }
}