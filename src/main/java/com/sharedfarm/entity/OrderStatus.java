package com.sharedfarm.entity;

/**
 * 订单状态机枚举。
 *
 * <p>数据库 order_main.status 列存的是中文（"待付款" 等），业务层推荐用本枚举，
 * 通过 {@link #getCode()} 拿到中文写入 SQL，通过 {@link #fromCode(String)} 反向解析数据库值。</p>
 *
 * <p>状态机流向（白名单校验时使用）：</p>
 * <pre>
 *   PENDING ──pay──&gt; PAYING ──paid──&gt; PAID ──ship──&gt; SHIPPED ──confirm──&gt; COMPLETED
 *      │                                  │                │                  │
 *      │                                  └──refund─&gt; REFUNDED              │
 *      └────cancel──&gt; CANCELLED                                              │
 * </pre>
 */
public enum OrderStatus {

    PENDING("待付款"),
    PAYING("支付中"),
    PAID("已付款"),
    SHIPPED("已发货"),
    COMPLETED("已完成"),
    CANCELLED("已取消"),
    REFUNDED("已退款");

    private final String code;

    OrderStatus(String code) {
        this.code = code;
    }

    /** 数据库存的中文值（用于 SQL 拼接或与 DB 返回值比较）。 */
    public String getCode() {
        return code;
    }

    /** 从数据库值反查枚举；未知值返回 null（不抛异常，调用方决定 fallback）。 */
    public static OrderStatus fromCode(String code) {
        if (code == null) return null;
        for (OrderStatus s : values()) {
            if (s.code.equals(code)) return s;
        }
        return null;
    }
}
