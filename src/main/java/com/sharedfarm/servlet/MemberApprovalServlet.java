package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Set;

@WebServlet("/operator/member/approve")
public class MemberApprovalServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MemberDao memberDao = new MemberDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/shop/products");
            return;
        }

        try {
            List<Member> pendingList = memberDao.getPendingMembers();
            req.setAttribute("pendingList", pendingList);
            req.getRequestDispatcher("/views/operator/member_approval.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载待审核会员列表失败", e);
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
        int approverId = (Integer) memberIdObj;

        String action = req.getParameter("action");
        try {
            if (action == null || !Set.of("approve", "reject", "delete").contains(action)) {
                session.setAttribute("errorMsg", "参数格式错误");
                resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                return;
            }
            String memberIdStr = req.getParameter("memberId");
            if (memberIdStr == null || memberIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                return;
            }
            int memberId;
            try {
                memberId = Integer.parseInt(memberIdStr);
            } catch (NumberFormatException nfe) {
                session.setAttribute("errorMsg", "参数格式错误");
                resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                return;
            }

            // 修复 #P0-6: 自审防护 — 操作人不能审批/拒绝自己（superadmin 兜底不受限）
            String role = (String) session.getAttribute("role");
            if (!RoleUtil.isSuperAdmin(role) && memberId == approverId
                    && ("approve".equals(action) || "reject".equals(action))) {
                session.setAttribute("errorMsg", "不能审批自己的实名申请");
                resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                return;
            }

            if ("approve".equals(action)) {
                int rows = memberDao.approveMember(memberId, approverId, "已实名");
                if (rows == 0) {
                    // 该会员已被审批/状态已变更，不当作成功；重新渲染审批页
                    req.setAttribute("errorMsg", "该会员已被审批/状态已变更，请刷新后重试");
                    List<Member> pendingList = memberDao.getPendingMembers();
                    req.setAttribute("pendingList", pendingList);
                    req.getRequestDispatcher("/views/operator/member_approval.jsp").forward(req, resp);
                    return;
                }
                req.getSession().setAttribute("flashMsg", "会员 " + memberId + " 实名认证已通过");
            } else if ("reject".equals(action)) {
                String rejectReason = req.getParameter("rejectReason");
                if (rejectReason == null || rejectReason.trim().length() < 10) {
                    session.setAttribute("errorMsg", "请填写至少 10 字拒绝理由");
                    resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                    return;
                }
                if (rejectReason.trim().length() > 500) {
                    session.setAttribute("errorMsg", "拒绝理由不能超过 500 字符");
                    resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
                    return;
                }
                int rows = memberDao.approveMember(memberId, approverId, "已拒绝");
                if (rows == 0) {
                    // 该会员已被审批/状态已变更，不当作成功；重新渲染审批页
                    req.setAttribute("errorMsg", "该会员已被审批/状态已变更，请刷新后重试");
                    List<Member> pendingList = memberDao.getPendingMembers();
                    req.setAttribute("pendingList", pendingList);
                    req.getRequestDispatcher("/views/operator/member_approval.jsp").forward(req, resp);
                    return;
                }
                // 拒绝理由暂存到 session，admin 可在审计时查看；TODO: 后续可加 reject_reason 字段持久化
                session.setAttribute("lastRejectReason", "会员 " + memberId + "：" + rejectReason.trim());
                req.getSession().setAttribute("flashMsg", "会员 " + memberId + " 实名认证已拒绝");
            } else if ("delete".equals(action)) {
                // #33: 软删代替硬删，避免 order/refund 等 FK 变孤儿；approverId 即操作者
                memberDao.softDeleteMember(memberId, approverId);
                req.getSession().setAttribute("flashMsg", "会员 " + memberId + " 已注销（软删）");
            }

            resp.sendRedirect(req.getContextPath() + "/operator/member/approve");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "会员审批操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}