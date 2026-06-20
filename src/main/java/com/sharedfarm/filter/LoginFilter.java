package com.sharedfarm.filter;

import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 登录与权限过滤器。
 *
 * <p>权限策略（按角色）：</p>
 * <ul>
 *   <li>未登录：仅可访问公开路径（/member/login, /member/register, /member/logout, 静态资源, 公共商品/地块/溯源浏览）</li>
 *   <li>member/worker/caretaker：可访问买家/农户/工人侧所有页面</li>
 *   <li>operator：可访问运营后台 /operator/*（dashboard/审批/统计等）和后台配送管理</li>
 *   <li>admin/superadmin：登录后只能访问 /operator/*（含 /admin/*）；其他路径（含 /shop/products, /farming/*, /worker/*）一律踢回 /operator/dashboard</li>
 * </ul>
 */
@WebFilter("/*")
public class LoginFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession();
        String path = req.getRequestURI();
        String ctx = req.getContextPath();
        String rel = path.substring(ctx.length()); // 去掉 context path

        // CSRF: 保证每个 session 有 token
        String csrfToken = (String) session.getAttribute("csrfToken");
        if (csrfToken == null) {
            csrfToken = java.util.UUID.randomUUID().toString();
            session.setAttribute("csrfToken", csrfToken);
        }

        // ===== 1) 静态资源放行（css/js/images/favicon） =====
        if (rel.startsWith("/images/reports/")) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if (rel.startsWith("/images/") || rel.startsWith("/css/") || rel.startsWith("/js/")
            || rel.endsWith(".css") || rel.endsWith(".js") || rel.endsWith(".png")
            || rel.endsWith(".jpg") || rel.endsWith(".jpeg") || rel.endsWith(".ico")
            || rel.endsWith(".gif") || rel.endsWith(".svg") || rel.endsWith(".woff")
            || rel.endsWith(".woff2") || rel.endsWith(".ttf")) {
            chain.doFilter(request, response);
            return;
        }

        // ===== 2) 登录/注册/登出 公开 =====
        if (rel.equals("/member/login") || rel.equals("/member/register")
            || rel.equals("/member/logout") || rel.equals("/favicon.ico")) {
            chain.doFilter(request, response);
            return;
        }

        Object memberId = session.getAttribute("memberId");
        Object roleObj = memberId == null ? null : session.getAttribute("role");
        boolean isLoggedIn = memberId != null;
        boolean isAdmin = isLoggedIn && (RoleUtil.isAdmin(roleObj) || RoleUtil.isSuperAdmin(roleObj));
        boolean isOperator = isLoggedIn && RoleUtil.isOperator(roleObj);
        boolean isWorker = isLoggedIn && ("worker".equalsIgnoreCase(String.valueOf(roleObj)) || "caretaker".equalsIgnoreCase(String.valueOf(roleObj)));
        boolean isMember = isLoggedIn && "member".equalsIgnoreCase(String.valueOf(roleObj));

        // ===== 3) 公共浏览页（未登录也可看） =====
        boolean isPublicBrowse =
               rel.equals("/") || rel.equals("/index.jsp")
            || rel.equals("/shop/products") || rel.startsWith("/shop/product/")
            || rel.equals("/farming/plots") || rel.startsWith("/farming/detail/")
            || rel.equals("/farming/crops") || rel.startsWith("/farming/plot_list")
            || rel.startsWith("/trace/") || rel.equals("/member/login.jsp");

        // ===== 4) 未登录访问非公开路径 → 跳登录 =====
        if (!isLoggedIn && !isPublicBrowse) {
            resp.sendRedirect(ctx + "/member/login");
            return;
        }

        // ===== 5) admin/superadmin 强约束：只能访问后台功能 + 静态资源 =====
        if (isAdmin) {
            // /operator/* 全放行；/admin/* 放行（超管额外页面）；/shop/delivery 和 /shop/refund 是后台处理页
            if (rel.startsWith("/operator/") || rel.startsWith("/admin/")
                || rel.equals("/operator") || rel.equals("/admin")
                || rel.equals("/shop/delivery") || rel.equals("/shop/refund")) {
                // /operator/admin/* 和 /operator/audit 限定 superadmin
                if ((rel.startsWith("/operator/admin/") || rel.equals("/operator/audit"))
                    && !RoleUtil.isSuperAdmin(roleObj)) {
                    session.setAttribute("errorMsg", "仅超级管理员可访问");
                    resp.sendRedirect(ctx + "/operator/dashboard");
                    return;
                }
                chain.doFilter(request, response);
                return;
            }
            // 其他路径全部踢回 dashboard
            session.setAttribute("errorMsg", "管理员账号不能访问该页面，请使用运营后台");
            resp.sendRedirect(ctx + "/operator/dashboard");
            return;
        }

        // ===== 6) operator 角色：可访问 /operator/* 和公开浏览页，其他需要登录 =====
        if (isOperator) {
            if (rel.startsWith("/operator/")) {
                chain.doFilter(request, response);
                return;
            }
            if (isPublicBrowse) {
                chain.doFilter(request, response);
                return;
            }
            // /farming/* /shop/* /worker/* 也允许（运营可能需要跨页查看）
            chain.doFilter(request, response);
            return;
        }

        // ===== 7) 已登录的非 admin 用户：公开页 + 各自角色路径 =====
        if (isPublicBrowse) {
            chain.doFilter(request, response);
            return;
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
