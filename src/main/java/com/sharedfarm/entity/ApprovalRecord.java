package com.sharedfarm.entity;

import java.util.Date;

public class ApprovalRecord {
    private int recordId;
    private String businessType;
    private int businessId;
    private int memberId;
    private String status;
    private String currentStep;
    private Date applyDate;
    private Date approveDate;
    private int approverId;
    private String approverComment;

    // JOIN fields
    private String memberName;
    private String businessDesc;

    // 审计日志用：申请人用户名 / 真实姓名
    private String applicantUsername;
    private String applicantRealName;
    // 审计日志用：审批人用户名 / 真实姓名
    private String approverUsername;
    private String approverRealName;

    public ApprovalRecord() {}

    public int getRecordId() { return recordId; }
    public void setRecordId(int recordId) { this.recordId = recordId; }
    public String getBusinessType() { return businessType; }
    public void setBusinessType(String businessType) { this.businessType = businessType; }
    public int getBusinessId() { return businessId; }
    public void setBusinessId(int businessId) { this.businessId = businessId; }
    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getCurrentStep() { return currentStep; }
    public void setCurrentStep(String currentStep) { this.currentStep = currentStep; }
    public Date getApplyDate() { return applyDate; }
    public void setApplyDate(Date applyDate) { this.applyDate = applyDate; }
    public Date getApproveDate() { return approveDate; }
    public void setApproveDate(Date approveDate) { this.approveDate = approveDate; }
    public int getApproverId() { return approverId; }
    public void setApproverId(int approverId) { this.approverId = approverId; }
    public String getApproverComment() { return approverComment; }
    public void setApproverComment(String approverComment) { this.approverComment = approverComment; }
    public String getMemberName() { return memberName; }
    public void setMemberName(String memberName) { this.memberName = memberName; }
    public String getBusinessDesc() { return businessDesc; }
    public void setBusinessDesc(String businessDesc) { this.businessDesc = businessDesc; }
    public String getApplicantUsername() { return applicantUsername; }
    public void setApplicantUsername(String applicantUsername) { this.applicantUsername = applicantUsername; }
    public String getApplicantRealName() { return applicantRealName; }
    public void setApplicantRealName(String applicantRealName) { this.applicantRealName = applicantRealName; }
    public String getApproverUsername() { return approverUsername; }
    public void setApproverUsername(String approverUsername) { this.approverUsername = approverUsername; }
    public String getApproverRealName() { return approverRealName; }
    public void setApproverRealName(String approverRealName) { this.approverRealName = approverRealName; }
}