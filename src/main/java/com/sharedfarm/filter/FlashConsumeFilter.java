package com.sharedfarm.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Flash 消息消费过滤器。
 *
 * <p>Servlet 写入 sessionScope.flashMsg / errorMsg 用于跨重定向显示一次性的提示。
 * 该过滤器在每个 GET 请求进入 JSP 之前，把 session 里的 flash / error 复制为 request
 * 属性并立即从 session 移除，JSP 只需读取 requestScope.flashMsg 即可，避免在
 * 页面里使用 &lt;% session.removeAttribute(...) %&gt; 这种脚本片段。</p>
 *
 * <p>该过滤器需要保证 session 已经存在，所以执行顺序晚于 LoginFilter。
 * 由于两个过滤器都映射 /*，通过类名排序保证 FlashConsumeFilter 晚于 LoginFilter
 * （F 在 L 后）；其他同类过滤器按 Tomcat 默认顺序。</p>
 */
@WebFilter("/*")
public class FlashConsumeFilter implements Filter {

    private static final String[] FLASH_KEYS = { "flashMsg", "errorMsg" };

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        // 仅在 GET 请求上消费 flash（POST 后通常会重定向到 GET）
        if ("GET".equalsIgnoreCase(req.getMethod())) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                for (String key : FLASH_KEYS) {
                    Object val = session.getAttribute(key);
                    if (val != null) {
                        req.setAttribute(key, val);
                        session.removeAttribute(key);
                    }
                }
            }
        }
        chain.doFilter(request, response);
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void destroy() {
    }
}
