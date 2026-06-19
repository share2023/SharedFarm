package com.sharedfarm.util;

/**
 * 业务层异常 — 用于 Service 层向 Servlet 传递可向用户展示的错误信息。
 *
 * <p>与 {@link SQLException} 区别：</p>
 * <ul>
 *   <li>BusinessException 携带 userMessage，可直接 flash 到页面</li>
 *   <li>SQLException 是底层错误，不应直接暴露给用户</li>
 * </ul>
 */
public class BusinessException extends RuntimeException {

    /** 关联 HTTP 状态码：400 输入非法 / 403 无权 / 404 不存在 / 409 状态冲突。0 表示沿用 servlet 框架默认。 */
    private final int httpStatus;

    public BusinessException(String userMessage) {
        super(userMessage);
        this.httpStatus = 0;
    }

    public BusinessException(int httpStatus, String userMessage) {
        super(userMessage);
        this.httpStatus = httpStatus;
    }

    public int getHttpStatus() {
        return httpStatus;
    }
}
