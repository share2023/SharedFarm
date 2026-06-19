package com.sharedfarm.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebFilter("/*")
public class CsrfFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest http = (HttpServletRequest) req;
        HttpServletResponse httpResp = (HttpServletResponse) resp;
        HttpSession session = http.getSession(true);

        // 1) 任何请求都确保 session 有 csrfToken
        String token = (String) session.getAttribute("csrfToken");
        if (token == null) {
            token = UUID.randomUUID().toString();
            session.setAttribute("csrfToken", token);
        }

        // 2) 对 admin、member、shop、farming、worker 区域下的 POST 校验
        String uri = http.getRequestURI();
        String ctx = http.getContextPath();
        String path = uri.substring(ctx.length());
        boolean isProtectedPost = "POST".equalsIgnoreCase(http.getMethod())
                && (path.startsWith("/operator/")
                    || path.startsWith("/member/")
                    || path.startsWith("/shop/")
                    || path.startsWith("/farming/")
                    || path.startsWith("/worker/")
                    || path.startsWith("/operator/admin/"));

        if (isProtectedPost) {
            // 登出是幂等的，且旧登出链接可能不带 token，放行
            String[] exemptPaths = { "/member/logout" };
            boolean exempt = false;
            for (String p : exemptPaths) {
                if (path.equals(p)) { exempt = true; break; }
            }
            if (!exempt) {
                String submitted = http.getParameter("csrfToken");
                if (submitted == null || !submitted.equals(token)) {
                    httpResp.sendError(HttpServletResponse.SC_FORBIDDEN, "CSRF token 校验失败");
                    return;
                }
            }
        }

        chain.doFilter(req, resp);
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void destroy() {
    }
}
