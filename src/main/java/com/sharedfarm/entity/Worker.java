package com.sharedfarm.entity;

import java.util.Date;

public class Worker {
    private int workerId;
    private String workerName;
    private String phone;
    private String role;        // worker/staff/manager
    private String idCard;
    private Date createdAt;
    private String status;     // 在职/离职
    private Integer assignedPlotId;  // 分配的地块 id，可空（未分配）

    public Worker() {}

    public int getWorkerId() { return workerId; }
    public void setWorkerId(int workerId) { this.workerId = workerId; }
    public String getWorkerName() { return workerName; }
    public void setWorkerName(String workerName) { this.workerName = workerName; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getIdCard() { return idCard; }
    public void setIdCard(String idCard) { this.idCard = idCard; }
    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Integer getAssignedPlotId() { return assignedPlotId; }
    public void setAssignedPlotId(Integer assignedPlotId) { this.assignedPlotId = assignedPlotId; }
}