package com.sharedfarm.entity;

import java.util.Date;
import java.util.Objects;

public class TaskNode {
    private int taskId;
    private int recordId;
    private String taskName;
    private String taskStage;
    private Date plannedDate;
    private Date actualDate;
    private int assigneeId;
    private String status;

    public TaskNode() {}

    public int getTaskId() { return taskId; }
    public void setTaskId(int taskId) { this.taskId = taskId; }
    public int getRecordId() { return recordId; }
    public void setRecordId(int recordId) { this.recordId = recordId; }
    public String getTaskName() { return taskName; }
    public void setTaskName(String taskName) { this.taskName = taskName; }
    public String getTaskStage() { return taskStage; }
    public void setTaskStage(String taskStage) { this.taskStage = taskStage; }
    public Date getPlannedDate() { return plannedDate; }
    public void setPlannedDate(Date plannedDate) { this.plannedDate = plannedDate; }
    public Date getActualDate() { return actualDate; }
    public void setActualDate(Date actualDate) { this.actualDate = actualDate; }
    public int getAssigneeId() { return assigneeId; }
    public void setAssigneeId(int assigneeId) { this.assigneeId = assigneeId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        TaskNode taskNode = (TaskNode) o;
        return taskId == taskNode.taskId;
    }

    @Override
    public int hashCode() {
        return Objects.hash(taskId);
    }
}
