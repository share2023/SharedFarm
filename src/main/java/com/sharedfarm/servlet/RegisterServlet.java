package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/member/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MemberDao memberDao = new MemberDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");
        req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String realName = req.getParameter("realName");
        String idCard = req.getParameter("idCard");
        String phone = req.getParameter("phone");

        if (username == null || username.trim().isEmpty()) {
            req.setAttribute("errorMsg", "用户名不能为空");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        // #24 修复：用户名长度 4-30，字符集 字母数字下划线
        String usernameTrim = username.trim();
        if (usernameTrim.length() < 4 || usernameTrim.length() > 30) {
            req.setAttribute("errorMsg", "用户名长度必须为4-30位");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (!usernameTrim.matches("^[a-zA-Z0-9_]{4,30}$")) {
            req.setAttribute("errorMsg", "用户名仅支持字母、数字、下划线");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (password == null || password.length() < 8 || password.length() > 30
                || !password.matches(".*[a-zA-Z].*") || !password.matches(".*[0-9].*")) {
            req.setAttribute("errorMsg", "密码至少 8 位，且必须包含字母和数字");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (!password.equals(confirmPassword)) {
            req.setAttribute("errorMsg", "两次密码输入不一致");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (realName == null || realName.trim().isEmpty()) {
            req.setAttribute("errorMsg", "真实姓名不能为空");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (idCard == null || idCard.trim().isEmpty()) {
            req.setAttribute("errorMsg", "身份证号不能为空");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (!idCard.matches("^\\d{15}$|^\\d{17}[\\dXx]$")) {
            req.setAttribute("errorMsg", "身份证号格式不正确");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (phone == null || phone.trim().isEmpty()) {
            req.setAttribute("errorMsg", "手机号不能为空");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }
        if (!phone.matches("^1[3-9]\\d{9}$")) {
            req.setAttribute("errorMsg", "手机号格式不正确");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (memberDao.isUsernameTaken(username.trim())) {
                req.setAttribute("errorMsg", "用户名已被注册");
                req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
                return;
            }

            Member member = new Member();
            member.setUsername(username.trim());
            member.setPasswordHash(password.trim());
            member.setRealName(realName.trim());
            member.setIdCard(idCard.trim());
            member.setPhone(phone.trim());

            int memberId = memberDao.register(member);

            // #42 注册成功自动登录：写 session + redirect（防 session fixation：先失效旧 session）
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) oldSession.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("memberId", memberId);
            session.setAttribute("username", member.getUsername());
            session.setAttribute("realName", member.getRealName());
            session.setAttribute("role", member.getRole() != null ? member.getRole() : "member");
            session.setAttribute("approvalStatus", member.getApprovalStatus() != null ? member.getApprovalStatus() : "待实名");
            session.setAttribute("flashMsg", "注册成功，欢迎!");

            resp.sendRedirect(req.getContextPath() + "/shop/products");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "注册失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/member/register.jsp").forward(req, resp);
        }
    }
}