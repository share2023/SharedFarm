package com.sharedfarm.entity;

import java.util.Date;

public class ProgressReport {
    private int reportId;
    private int taskId;
    private int staffId;
    private Date reportDate;
    private String farmStage;
    private String content;
    private String imageUrl;

    public ProgressReport() {}

    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }
    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }
    public int getStaffId() { return staffId; }
    public void setStaffId(int staffId) { this.staffId = staffId; }
    public Date getReportDate() { return reportDate; }
    public void setReportDate(Date reportDate) { this.reportDate = reportDate; }
    public String getFarmStage() { return farmStage; }
    public void setFarmStage(String farmStage) { this.farmStage = farmStage; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
}