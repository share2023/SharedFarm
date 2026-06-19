package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.List;

import static com.sharedfarm.util.RoleUtil.isSuperAdmin;

/**
 * 管理员账号管理（仅 superadmin 可见）
 * /operator/admin/manage
 *   GET            -> 列出 admin / superadmin 账号
 *   POST action=add     -> 新增 admin 账号（BCrypt 哈希密码）
 *   POST action=toggle  -> 切换 is_disabled
 */
@WebServlet("/operator/admin/manage")
public class AdminManageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String PHONE_REGEX = "^1[3-9]\\d{9}$";

    private final MemberDao memberDao = new MemberDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        // 双重保险：LoginFilter 已拦截，仅 superadmin 可达
        if (!isSuperAdmin(session.getAttribute("role"))) {
            session.setAttribute("errorMsg", "仅超级管理员可访问");
            resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
            return;
        }

        try {
            List<Member> adminList = memberDao.getAdminsAndSuperAdmins();
            req.setAttribute("adminList", adminList);
            req.getRequestDispatcher("/views/operator/admin_manage.jsp").forward(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName())
                .log(java.util.logging.Level.SEVERE, "加载管理员列表失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        if (!isSuperAdmin(session.getAttribute("role"))) {
            session.setAttribute("errorMsg", "仅超级管理员可访问");
            resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
            return;
        }

        // CSRF 校验（CsrfFilter 已做全局校验，这里再独立校验一次作为业务层兜底）
        String sessionToken = (String) session.getAttribute("csrfToken");
        String formToken = req.getParameter("csrfToken");
        if (sessionToken == null || formToken == null || !sessionToken.equals(formToken)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "CSRF token 校验失败");
            return;
        }

        String action = req.getParameter("action");
        try {
            if ("add".equals(action)) {
                handleAdd(req, session);
            } else if ("toggle".equals(action)) {
                handleToggle(req, session);
            } else {
                session.setAttribute("errorMsg", "未知操作");
            }
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName())
                .log(java.util.logging.Level.SEVERE, "管理员操作失败", e);
            session.setAttribute("errorMsg", "操作失败，请稍后重试");
        } catch (NumberFormatException e) {
            session.setAttribute("errorMsg", "参数格式错误");
        }

        resp.sendRedirect(req.getContextPath() + "/operator/admin/manage");
    }

    private void handleAdd(HttpServletRequest req, HttpSession session) throws SQLException {
        String username = trim(req.getParameter("username"));
        String password = req.getParameter("password");
        String realName = trim(req.getParameter("realName"));
        String phone    = trim(req.getParameter("phone"));
        String newRole  = req.getParameter("role");

        // 校验
        if (username == null || username.isEmpty()) {
            session.setAttribute("errorMsg", "用户名不能为空");
            return;
        }
        if (password == null || password.length() < 6) {
            session.setAttribute("errorMsg", "密码至少 6 位");
            return;
        }
        if (realName == null || realName.isEmpty()) {
            session.setAttribute("errorMsg", "真实姓名不能为空");
            return;
        }
        if (phone == null || !phone.matches(PHONE_REGEX)) {
            session.setAttribute("errorMsg", "手机号格式不正确");
            return;
        }
        if (!RoleUtil.isAdmin(newRole) && !RoleUtil.isSuperAdmin(newRole)) {
            session.setAttribute("errorMsg", "角色仅支持 admin 或 superadmin");
            return;
        }
        if (memberDao.isUsernameTaken(username)) {
            session.setAttribute("errorMsg", "用户名已存在");
            return;
        }

        Member m = new Member();
        m.setUsername(username);
        // 修复 #P0-1: register 内部会再做一次 BCrypt 哈希，这里只传明文避免双重哈希
        m.setPasswordHash(password);
        m.setRealName(realName);
        m.setPhone(phone);
        m.setRole(newRole.toLowerCase());
        m.setIdCard(""); // 管理员无需身份证
        m.setApprovalStatus("已实名");

        // 修复 #P0-2: superadmin 唯一性 — 限制只能创建普通 admin，不能再造超管
        if ("superadmin".equalsIgnoreCase(newRole)) {
            int existingSuper = memberDao.countByRole("superadmin");
            if (existingSuper > 0) {
                session.setAttribute("errorMsg", "系统仅允许存在 1 个超级管理员，已存在 " + existingSuper + " 个");
                return;
            }
        }

        memberDao.register(m);
        session.setAttribute("successMsg", "管理员 " + username + " 创建成功");
    }

    private void handleToggle(HttpServletRequest req, HttpSession session) throws SQLException {
        int memberId = Integer.parseInt(req.getParameter("memberId"));
        Object selfIdObj = session.getAttribute("memberId");
        if (selfIdObj instanceof Integer && ((Integer) selfIdObj) == memberId) {
            session.setAttribute("errorMsg", "不能禁用自己的账号");
            return;
        }
        toggleDisabled(memberId);
        session.setAttribute("successMsg", "账号状态已更新");
    }

    /** 切换 is_disabled；只对 admin / superadmin 生效 */
    private void toggleDisabled(int memberId) throws SQLException {
        String sql = "UPDATE member SET is_disabled = 1 - is_disabled " +
                     "WHERE member_id = ? AND role IN ('admin', 'superadmin')";
        try (Connection conn = com.sharedfarm.util.DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, memberId);
            ps.executeUpdate();
        }
    }

    private static String trim(String s) {
        return s == null ? null : s.trim();
    }
}
