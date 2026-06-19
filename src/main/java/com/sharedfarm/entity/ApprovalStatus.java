package com.sharedfarm.entity;

public enum ApprovalStatus {
    PENDING("待审批"),
    APPROVED("已通过"),
    REJECTED("已拒绝"),
    CANCELLED("已取消");

    private final String code;
    ApprovalStatus(String code) { this.code = code; }
    public String getCode() { return code; }

    public static ApprovalStatus fromCode(String code) {
        if (code == null) return null;
        for (ApprovalStatus s : values()) {
            if (s.code.equals(code)) return s;
        }
        return null;
    }
}
