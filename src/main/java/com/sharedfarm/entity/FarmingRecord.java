package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

public class FarmingRecord {
    private int recordId;
    private int memberId;
    private int plotId;
    private String farmingMode;
    private Date applyDate;
    private String approvalStatus;
    private BigDecimal deposit;
    private Date startDate;
    private Date endDate;
    private String farmingStatus;
    private String agreementNo;

    // JOIN display fields
    private String plotName;
    // #55: 审批列表展示会员姓名/手机后 4 位（transient，不映射 DB）
    private transient String memberName;
    private transient String phoneLast4;
    // #76 押金状态：已下单 / 已结清
    private String depositStatus;

    public FarmingRecord() {}

    public int getRecordId() { return recordId; }
    public void setRecordId(int recordId) { this.recordId = recordId; }
    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }
    public int getPlotId() { return plotId; }
    public void setPlotId(int plotId) { this.plotId = plotId; }
    public String getFarmingMode() { return farmingMode; }
    public void setFarmingMode(String farmingMode) { this.farmingMode = farmingMode; }
    public Date getApplyDate() { return applyDate; }
    public void setApplyDate(Date applyDate) { this.applyDate = applyDate; }
    public String getApprovalStatus() { return approvalStatus; }
    public void setApprovalStatus(String approvalStatus) { this.approvalStatus = approvalStatus; }
    public BigDecimal getDeposit() { return deposit; }
    public void setDeposit(BigDecimal deposit) { this.deposit = deposit; }
    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }
    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }
    public String getFarmingStatus() { return farmingStatus; }
    public void setFarmingStatus(String farmingStatus) { this.farmingStatus = farmingStatus; }
    public String getAgreementNo() { return agreementNo; }
    public void setAgreementNo(String agreementNo) { this.agreementNo = agreementNo; }
    public String getPlotName() { return plotName; }
    public void setPlotName(String plotName) { this.plotName = plotName; }
    public String getMemberName() { return memberName; }
    public void setMemberName(String memberName) { this.memberName = memberName; }
    public String getPhoneLast4() { return phoneLast4; }
    public void setPhoneLast4(String phoneLast4) { this.phoneLast4 = phoneLast4; }
    public String getDepositStatus() { return depositStatus; }
    public void setDepositStatus(String depositStatus) { this.depositStatus = depositStatus; }
}
