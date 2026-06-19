package com.sharedfarm.util;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 统一 API 响应结构：{ code, message, data }。
 *
 * <p>为未来 REST 接口预留；当前 JSP/Servlet 渲染仍走 error.jsp，
 * 但 GlobalErrorFilter 在写响应体（已被业务 forward 之后）会用此结构 JSON 化输出，
 * 避免半 HTML / 半 JSON 的混乱状态。</p>
 *
 * <p>序列化直接用 {@link #toJson()}（手写避免引入新依赖），与 Jackson/Gson 解耦。</p>
 */
public class ApiResponse {

    public static final int CODE_OK = 0;
    public static final int CODE_FAIL = 1;
    public static final int CODE_UNAUTHORIZED = 401;
    public static final int CODE_FORBIDDEN = 403;
    public static final int CODE_NOT_FOUND = 404;
    public static final int CODE_SERVER_ERROR = 500;

    private final int code;
    private final String message;
    private final Object data;

    private ApiResponse(int code, String message, Object data) {
        this.code = code;
        this.message = message;
        this.data = data;
    }

    public static ApiResponse ok() {
        return new ApiResponse(CODE_OK, "ok", null);
    }

    public static ApiResponse ok(Object data) {
        return new ApiResponse(CODE_OK, "ok", data);
    }

    public static ApiResponse fail(String message) {
        return new ApiResponse(CODE_FAIL, message, null);
    }

    public static ApiResponse fail(int code, String message) {
        return new ApiResponse(code, message, null);
    }

    public int getCode() { return code; }
    public String getMessage() { return message; }
    public Object getData() { return data; }

    /**
     * 序列化为最简 JSON。无依赖、转义最小集合（\ " 控制字符）。
     * 由于 data 可能是任意 Object，本实现仅安全序列化 String / Number / Boolean / Map / Iterable，
     * 其它对象走 toString（避免引入 JSON 库）。
     */
    public String toJson() {
        StringBuilder sb = new StringBuilder(64);
        sb.append('{');
        appendKv(sb, "code", code);
        sb.append(',');
        appendKv(sb, "message", escape(message));
        if (data != null) {
            sb.append(',');
            appendKv(sb, "data", serializeValue(data));
        }
        sb.append('}');
        return sb.toString();
    }

    private static void appendKv(StringBuilder sb, String key, Object value) {
        sb.append('"').append(escape(key)).append("\":");
        if (value == null) {
            sb.append("null");
        } else {
            sb.append(value);
        }
    }

    private static void appendKv(StringBuilder sb, String key, String value) {
        sb.append('"').append(escape(key)).append("\":\"")
          .append(escape(value)).append('"');
    }

    private static String serializeValue(Object v) {
        if (v == null) return "null";
        if (v instanceof String) return "\"" + escape((String) v) + "\"";
        if (v instanceof Number || v instanceof Boolean) return v.toString();
        if (v instanceof Map) {
            StringBuilder sb = new StringBuilder("{");
            boolean first = true;
            for (Map.Entry<?, ?> e : ((Map<?, ?>) v).entrySet()) {
                if (!first) sb.append(',');
                first = false;
                sb.append('"').append(escape(String.valueOf(e.getKey()))).append("\":")
                  .append(serializeValue(e.getValue()));
            }
            sb.append('}');
            return sb.toString();
        }
        if (v instanceof Iterable) {
            StringBuilder sb = new StringBuilder("[");
            boolean first = true;
            for (Object e : (Iterable<?>) v) {
                if (!first) sb.append(',');
                first = false;
                sb.append(serializeValue(e));
            }
            sb.append(']');
            return sb.toString();
        }
        return "\"" + escape(v.toString()) + "\"";
    }

    private static String escape(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length() + 8);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"' -> sb.append("\\\"");
                case '\\' -> sb.append("\\\\");
                case '\n' -> sb.append("\\n");
                case '\r' -> sb.append("\\r");
                case '\t' -> sb.append("\\t");
                case '\b' -> sb.append("\\b");
                case '\f' -> sb.append("\\f");
                default -> {
                    if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
                    else sb.append(c);
                }
            }
        }
        return sb.toString();
    }

    /** 测试/调试用。 */
    public Map<String, Object> toMap() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("code", code);
        m.put("message", message);
        m.put("data", data);
        return m;
    }
}
