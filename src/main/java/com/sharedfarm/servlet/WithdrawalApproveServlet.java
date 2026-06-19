package com.sharedfarm.servlet;

import com.sharedfarm.dao.RefundDao;
import com.sharedfarm.entity.RefundRequest;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.util.List;

import com.sharedfarm.util.DBUtil;

@WebServlet("/operator/withdrawal/approve")
public class WithdrawalApproveServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private RefundDao refundDao = new RefundDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            List<RefundRequest> withdrawalList = refundDao.getPendingRefunds();
            req.setAttribute("withdrawalList", withdrawalList);
            req.getRequestDispatcher("/views/operator/withdrawal_approve.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载提现申请列表失败", e);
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
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/shop/products");
            return;
        }

        String action = req.getParameter("action");
        String withdrawalIdStr = req.getParameter("withdrawalId");

        if (withdrawalIdStr == null || withdrawalIdStr.trim().isEmpty()) {
            session.setAttribute("errorMsg", "提现申请ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/operator/withdrawal/approve");
            return;
        }

        try {
            int withdrawalId = Integer.parseInt(withdrawalIdStr);
            int processBy = (Integer) memberIdObj;

            if ("approve".equals(action)) {
                // 使用带乐观锁的版本：仅当当前 status='待处理' 时更新为"已通过"
                int affected = safeUpdateRefundStatus(withdrawalId, "已通过", processBy);
                if (affected == 0) {
                    session.setAttribute("errorMsg", "该申请已被处理或状态不允许");
                } else {
                    session.setAttribute("flashMsg", "提现申请已批准");
                }
            } else if ("reject".equals(action)) {
                // 修复 #P1-4: 拒绝必须填写至少 5 字理由
                String rejectReason = req.getParameter("rejectReason");
                if (rejectReason == null || rejectReason.trim().length() < 5) {
                    session.setAttribute("errorMsg", "请填写至少 5 字拒绝理由");
                    resp.sendRedirect(req.getContextPath() + "/operator/withdrawal/approve");
                    return;
                }
                int affected = safeUpdateRefundStatus(withdrawalId, "已拒绝", processBy);
                if (affected == 0) {
                    session.setAttribute("errorMsg", "该申请已被处理或状态不允许");
                } else {
                    session.setAttribute("flashMsg", "提现申请已拒绝");
                }
            }

            resp.sendRedirect(req.getContextPath() + "/operator/withdrawal/approve");

        } catch (NumberFormatException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "无效的提现申请ID", e);
            session.setAttribute("errorMsg", "无效的申请ID");
            resp.sendRedirect(req.getContextPath() + "/operator/withdrawal/approve");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "提现审批操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }

    /**
     * 带乐观锁的退款状态更新：开新连接，仅当 status='待处理' 时切换到 newStatus。
     * @return 受影响行数；0 表示已被处理或状态不允许
     */
    private int safeUpdateRefundStatus(int refundId, String newStatus, int processBy) throws java.sql.SQLException {
        try (Connection conn = DBUtil.getConnection()) {
            return refundDao.updateRefundStatus(conn, refundId, newStatus, processBy);
        }
    }
}