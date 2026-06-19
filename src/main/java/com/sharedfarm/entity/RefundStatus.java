package com.sharedfarm.entity;

/**
 * 退款申请状态枚举。
 *
 * <p>对应 refund_request.status 列的取值：</p>
 * <ul>
 *   <li>PENDING — 待处理（会员已提交，等待 admin 审批）</li>
 *   <li>APPROVED — 已退款（admin 批准，对应 DB "已退款"）</li>
 *   <li>REJECTED — 已拒绝（admin 拒绝，对应 DB "已拒绝"）</li>
 * </ul>
 */
public enum RefundStatus {

    PENDING("待处理"),
    APPROVED("已退款"),
    REJECTED("已拒绝");

    private final String code;

    RefundStatus(String code) {
        this.code = code;
    }

    /** 数据库存的中文值。 */
    public String getCode() {
        return code;
    }

    /** 从数据库值反查枚举；未知值返回 null。 */
    public static RefundStatus fromCode(String code) {
        if (code == null) return null;
        for (RefundStatus s : values()) {
            if (s.code.equals(code)) return s;
        }
        return null;
    }
}
