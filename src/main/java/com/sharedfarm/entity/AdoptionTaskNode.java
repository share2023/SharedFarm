package com.sharedfarm.entity;

import java.sql.Timestamp;
import java.util.Date;
import java.util.Objects;

public class AdoptionTaskNode {
    private int taskId;
    private int adoptionRecordId;
    private String taskName;
    private String taskStage;
    private Date plannedDate;
    private Timestamp actualDate;
    private int staffId;
    private String status;

    public AdoptionTaskNode() {}

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }
    public int getAdoptionRecordId() { return adoptionRecordId; }
    public void setAdoptionRecordId(int adoptionRecordId) { this.adoptionRecordId = adoptionRecordId; }
    public String getTaskName() { return taskName; }
    public void setTaskName(String taskName) { this.taskName = taskName; }
    public String getTaskStage() { return taskStage; }
    public void setTaskStage(String taskStage) { this.taskStage = taskStage; }
    public Date getPlannedDate() { return plannedDate; }
    public void setPlannedDate(Date plannedDate) { this.plannedDate = plannedDate; }
    public Timestamp getActualDate() { return actualDate; }
    public void setActualDate(Timestamp actualDate) { this.actualDate = actualDate; }
    public int getStaffId() { return staffId; }
    public void setStaffId(int staffId) { this.staffId = staffId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        AdoptionTaskNode that = (AdoptionTaskNode) o;
        return taskId == that.taskId;
    }

    @Override
    public int hashCode() {
        return Objects.hash(taskId);
    }
}
