package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/member/account")
public class AccountServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MemberDao memberDao = new MemberDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        Object memberIdObj = session.getAttribute("memberId");
        if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            int memberId = (Integer) memberIdObj;
            Member member = memberDao.getMemberById(memberId);
            if (member == null) {
                resp.sendRedirect(req.getContextPath() + "/member/login");
                return;
            }
            req.setAttribute("member", member);
            req.getRequestDispatcher("/views/member/account.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载账户信息失败", e);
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
        Object memberIdObj = session.getAttribute("memberId");
        if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }
        int memberId = (Integer) memberIdObj;

        String action = req.getParameter("action");
        try {
            if ("updateProfile".equals(action)) {
                String realName = req.getParameter("realName");
                String idCard = req.getParameter("idCard");
                String phone = req.getParameter("phone");
                String confirmPwd = req.getParameter("confirmPassword");

                if (realName == null || realName.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "真实姓名不能为空");
                    doGet(req, resp);
                    return;
                }
                if (realName.trim().length() > 20) {
                    req.setAttribute("errorMsg", "真实姓名不超过 20 字符");
                    doGet(req, resp);
                    return;
                }
                if (phone == null || phone.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "手机号不能为空");
                    doGet(req, resp);
                    return;
                }
                if (!phone.trim().matches("^1[3-9]\\d{9}$")) {
                    req.setAttribute("errorMsg", "手机号格式不正确");
                    doGet(req, resp);
                    return;
                }
                if (idCard != null && !idCard.trim().isEmpty()
                        && !idCard.trim().matches("^\\d{15}$|^\\d{17}[\\dXx]$")) {
                    req.setAttribute("errorMsg", "身份证号格式不正确");
                    doGet(req, resp);
                    return;
                }
                // 修复 #P2-3: 修改手机号/身份证时要求校验登录密码
                if (confirmPwd == null || confirmPwd.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "敏感资料修改需输入登录密码以确认身份");
                    doGet(req, resp);
                    return;
                }
                if (!memberDao.checkPassword(memberId, confirmPwd.trim())) {
                    req.setAttribute("errorMsg", "登录密码错误，敏感资料修改失败");
                    doGet(req, resp);
                    return;
                }

                Member member = new Member();
                member.setMemberId(memberId);
                member.setRealName(realName.trim());
                member.setIdCard(idCard != null ? idCard.trim() : "");
                member.setPhone(phone.trim());
                memberDao.updateProfile(member);

                session.setAttribute("realName", realName.trim());
                req.setAttribute("successMsg", "资料更新成功");
                doGet(req, resp);

            } else if ("updatePassword".equals(action)) {
                String oldPassword = req.getParameter("oldPassword");
                String newPassword = req.getParameter("newPassword");
                String confirmPassword = req.getParameter("confirmPassword");

                if (oldPassword == null || oldPassword.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "请输入原密码");
                    doGet(req, resp);
                    return;
                }
                if (newPassword == null || newPassword.trim().isEmpty() || newPassword.length() < 6) {
                    req.setAttribute("errorMsg", "新密码不能少于6位");
                    doGet(req, resp);
                    return;
                }
                if (newPassword.length() > 64) {
                    req.setAttribute("errorMsg", "新密码长度不能超过64位");
                    doGet(req, resp);
                    return;
                }
                if (newPassword.equals(oldPassword)) {
                    req.setAttribute("errorMsg", "新密码不能与原密码相同");
                    doGet(req, resp);
                    return;
                }
                if (!newPassword.equals(confirmPassword)) {
                    req.setAttribute("errorMsg", "两次密码输入不一致");
                    doGet(req, resp);
                    return;
                }

                if (!memberDao.checkPassword(memberId, oldPassword.trim())) {
                    req.setAttribute("errorMsg", "原密码错误");
                    doGet(req, resp);
                    return;
                }

                memberDao.updatePassword(memberId, newPassword.trim());
                req.setAttribute("successMsg", "密码修改成功");
                doGet(req, resp);

            } else if ("deleteAccount".equals(action)) {
                String password = req.getParameter("password");
                if (password == null || password.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "请输入密码以确认注销");
                    doGet(req, resp);
                    return;
                }
                if (!memberDao.checkPassword(memberId, password.trim())) {
                    req.setAttribute("errorMsg", "密码错误，注销失败");
                    doGet(req, resp);
                    return;
                }
                // 用户自注销：操作者 = 本人 memberId
                memberDao.softDeleteMember(memberId, memberId);
                session.invalidate();
                resp.sendRedirect(req.getContextPath() + "/member/login?deleted=1");
            } else {
                doGet(req, resp);
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "账户操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}