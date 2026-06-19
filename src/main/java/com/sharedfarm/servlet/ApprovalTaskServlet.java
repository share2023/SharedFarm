package com.sharedfarm.servlet;

import com.sharedfarm.dao.ApprovalRecordDao;
import com.sharedfarm.entity.ApprovalRecord;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/operator/approval/task")
public class ApprovalTaskServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ApprovalRecordDao recordDao = new ApprovalRecordDao();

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
            List<ApprovalRecord> pendingList = recordDao.getPendingRecords();
            req.setAttribute("pendingList", pendingList);
            req.getRequestDispatcher("/views/operator/approval/task_list.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载审批任务失败", e);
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

        int approverId = (Integer) memberIdObj;
        String action = req.getParameter("action");
        try {
            int recordId = Integer.parseInt(req.getParameter("recordId"));
            String comment = req.getParameter("approverComment");

            if ("approve".equals(action)) {
                int updated = recordDao.updateStatus(recordId, "已通过", approverId, comment);
                if (updated == 0) {
                    req.getSession().setAttribute("errorMsg", "该审批已被处理");
                } else {
                    req.getSession().setAttribute("flashMsg", "审批已通过");
                }
            } else if ("reject".equals(action)) {
                int updated = recordDao.updateStatus(recordId, "已拒绝", approverId, comment);
                if (updated == 0) {
                    req.getSession().setAttribute("errorMsg", "该审批已被处理");
                } else {
                    req.getSession().setAttribute("flashMsg", "审批已拒绝");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/operator/approval/task");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "审批任务操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}