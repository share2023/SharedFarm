package com.sharedfarm.entity;

import java.sql.Timestamp;

public class AdoptionProgressReport {
    private int reportId;
    private int taskId;
    private int staffId;
    private Timestamp reportDate;
    private String farmStage;
    private String content;
    private String imageUrl;
    // #58 JOIN display field: 管护人员姓名（来自 member.username）
    private transient String staffName;

    public AdoptionProgressReport() {}

    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }
    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }
    public int getStaffId() { return staffId; }
    public void setStaffId(int staffId) { this.staffId = staffId; }
    public Timestamp getReportDate() { return reportDate; }
    public void setReportDate(Timestamp reportDate) { this.reportDate = reportDate; }
    public String getFarmStage() { return farmStage; }
    public void setFarmStage(String farmStage) { this.farmStage = farmStage; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getStaffName() { return staffName; }
    public void setStaffName(String staffName) { this.staffName = staffName; }
}
