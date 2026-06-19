package com.sharedfarm.entity;

import java.util.Date;

public class ApprovalFlow {
    private int flowId;
    private String flowName;
    private String businessType;
    private String flowSteps;
    private Date createdAt;
    private int createdBy;
    private String status;

    public ApprovalFlow() {}

    public int getFlowId() { return flowId; }
    public void setFlowId(int flowId) { this.flowId = flowId; }
    public String getFlowName() { return flowName; }
    public void setFlowName(String flowName) { this.flowName = flowName; }
    public String getBusinessType() { return businessType; }
    public void setBusinessType(String businessType) { this.businessType = businessType; }
    public String getFlowSteps() { return flowSteps; }
    public void setFlowSteps(String flowSteps) { this.flowSteps = flowSteps; }
    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }
    public int getCreatedBy() { return createdBy; }
    public void setCreatedBy(int createdBy) { this.createdBy = createdBy; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}