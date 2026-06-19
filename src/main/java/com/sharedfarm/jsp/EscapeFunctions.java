package com.sharedfarm.jsp;

/**
 * JSP EL 转义函数集合。
 * <p>
 * 在 JSP 中通过 taglib 指令 <code>&lt;%@ taglib prefix="sf" uri="/WEB-INF/tlds/sharedfarm-fn.tld" %&gt;</code>
 * 引入，然后 <code>${sf:jsString(x)}</code> 把任意字符串转义成可以安全嵌入
 * JavaScript 单引号字符串字面量的形式（' → \'，\ → \\，换行 → \n，</script> 闭合符 → <\/script>）。
 * <p>
 * 供各管理页 onclick/onsubmit/showToast 等位置使用，替代直接拼接
 * <code>&lt;c:out value="${x}"/&gt;</code> 进 JS 字符串。
 * 注意：&lt;c:out&gt; 默认仅做 XML 转义，对单引号、反斜杠、换行、&lt;/script&gt; 不处理，
 * 在 JS 字符串字面量场景下不安全。
 */
public final class EscapeFunctions {

    private EscapeFunctions() {}

    /**
     * 将任意字符串转义为可安全嵌入 JS 单引号字符串字面量的形式。
     * 处理：反斜杠、单引号、双引号、换行、回车、制表符、控制字符、HTML script 闭合符。
     * 输出始终可放在 <code>'…'</code> 内，不会破坏外层 JS 语法。
     */
    public static String jsString(Object value) {
        if (value == null) return "";
        String s = value.toString();
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '\'': sb.append("\\'"); break;
                case '"':  sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                case '<':
                    // 防止 </script 提前闭合：统一写为 <
                    if (i + 1 < s.length() && (s.charAt(i + 1) == '/' || s.charAt(i + 1) == 's' || s.charAt(i + 1) == 'S')) {
                        sb.append("\\u003C");
                    } else {
                        sb.append(c);
                    }
                    break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04X", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    /**
     * 将字符串转义为可安全嵌入 HTML 属性（双引号属性）的形式。
     * 比 &lt;c:out&gt; 多做一次属性边界保护：' 也转 &amp;#39;，
     * 防止被 &lt;script&gt; 注入或 attribute breakout。
     */
    public static String attr(Object value) {
        if (value == null) return "";
        return value.toString()
            .replace("&", "&amp;")
            .replace("\"", "&quot;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("'", "&#39;");
    }
}
