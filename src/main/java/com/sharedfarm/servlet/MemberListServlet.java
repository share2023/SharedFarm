package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/operator/member/list")
public class MemberListServlet extends HttpServlet {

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
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/shop/products");
            return;
        }

        try {
            List<Member> memberList = memberDao.getAllMembers();
            req.setAttribute("memberList", memberList);
            req.getRequestDispatcher("/views/operator/member_list.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载会员列表失败", e);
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

        String action = req.getParameter("action");
        try {
            if ("delete".equals(action)) {
                String memberIdStr = req.getParameter("memberId");
                if (memberIdStr == null || memberIdStr.trim().isEmpty()) {
                    session.setAttribute("errorMsg", "会员ID不能为空");
                    resp.sendRedirect(req.getContextPath() + "/operator/member/list");
                    return;
                }
                int memberId = Integer.parseInt(memberIdStr);
                int operatorId = (Integer) memberIdObj;
                // #33: 软删代替硬删，避免 order/refund 等 FK 变孤儿；记录操作者用于审计
                memberDao.softDeleteMember(memberId, operatorId);
                session.setAttribute("flashMsg", "会员 " + memberId + " 已注销（软删）");
            }

            resp.sendRedirect(req.getContextPath() + "/operator/member/list");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "会员列表操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}