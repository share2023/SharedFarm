package com.sharedfarm.entity;

import java.math.BigDecimal;
import java.util.Date;

public class RefundRequest {
    private int refundId;
    private int orderId;
    private int memberId;
    private BigDecimal refundAmount;
    private String reason;
    private String status;
    private Date applyDate;
    private Date processDate;
    private int processBy;

    // JOIN fields
    private String orderNo;
    private String memberName;
    // #56: 提现申请填写的银行账户信息（admin 审批时直接展示）
    private String bankAccount;
    private String bankName;
    private String accountName;
    // #73 退款原路返回
    private String originalPaymentMethod;
    private Integer originalTransactionId;

    public RefundRequest() {}

    public int getRefundId() { return refundId; }
    public void setRefundId(int refundId) { this.refundId = refundId; }

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }

    public BigDecimal getRefundAmount() { return refundAmount; }
    public void setRefundAmount(BigDecimal refundAmount) { this.refundAmount = refundAmount; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getApplyDate() { return applyDate; }
    public void setApplyDate(Date applyDate) { this.applyDate = applyDate; }

    public Date getProcessDate() { return processDate; }
    public void setProcessDate(Date processDate) { this.processDate = processDate; }

    public int getProcessBy() { return processBy; }
    public void setProcessBy(int processBy) { this.processBy = processBy; }

    public String getOrderNo() { return orderNo; }
    public void setOrderNo(String orderNo) { this.orderNo = orderNo; }

    public String getMemberName() { return memberName; }
    public void setMemberName(String memberName) { this.memberName = memberName; }

    public String getBankAccount() { return bankAccount; }
    public void setBankAccount(String bankAccount) { this.bankAccount = bankAccount; }
    public String getBankName() { return bankName; }
    public void setBankName(String bankName) { this.bankName = bankName; }
    public String getAccountName() { return accountName; }
    public void setAccountName(String accountName) { this.accountName = accountName; }
    // #73 退款原路返回
    public String getOriginalPaymentMethod() { return originalPaymentMethod; }
    public void setOriginalPaymentMethod(String originalPaymentMethod) { this.originalPaymentMethod = originalPaymentMethod; }
    public Integer getOriginalTransactionId() { return originalTransactionId; }
    public void setOriginalTransactionId(Integer originalTransactionId) { this.originalTransactionId = originalTransactionId; }
    // #73 field declarations
}