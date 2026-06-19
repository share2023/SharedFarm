package com.sharedfarm.servlet;

import com.sharedfarm.dao.ProgressReportDao;
import com.sharedfarm.dao.TaskNodeDao;
import com.sharedfarm.entity.ProgressReport;
import com.sharedfarm.entity.TaskNode;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/worker/harvest")
public class HarvestServlet extends HttpServlet {

    private final TaskNodeDao taskNodeDao = new TaskNodeDao();
    private final ProgressReportDao progressReportDao = new ProgressReportDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        Integer memberId = (Integer) session.getAttribute("memberId");
        if (memberId == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            List<TaskNode> harvestTasks = taskNodeDao.getHarvestTasksByAssigneeId(memberId);
            List<ProgressReport> harvestHistory = progressReportDao.getReportsByWorker(memberId);
            req.setAttribute("harvestTasks", harvestTasks);
            req.setAttribute("harvestHistory", harvestHistory);
            req.getRequestDispatcher("/views/worker/harvest.jsp").forward(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载采收任务失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        Integer memberId = (Integer) session.getAttribute("memberId");
        if (memberId == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        String action = req.getParameter("action");
        String taskIdStr = req.getParameter("taskId");
        if (taskIdStr == null || taskIdStr.trim().isEmpty()) {
            req.setAttribute("errorMsg", "任务ID不能为空");
            doGet(req, resp);
            return;
        }
        int taskId = Integer.parseInt(taskIdStr);

        try {
            // 修复 #P0-3: IDOR 防护 — 验证 task 归属于当前 worker
            String role = (String) session.getAttribute("role");
            boolean isAdmin = RoleUtil.isAdmin(role) || RoleUtil.isSuperAdmin(role);
            if (!isAdmin) {
                com.sharedfarm.entity.TaskNode task = taskNodeDao.getTaskById(taskId);
                if (task == null) {
                    req.setAttribute("errorMsg", "任务不存在");
                    doGet(req, resp);
                    return;
                }
                if (task.getAssigneeId() != memberId) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权操作他人任务");
                    return;
                }
            }

            if ("confirm".equals(action)) {
                taskNodeDao.updateTaskStatus(taskId, "已完成", new java.util.Date());
                req.setAttribute("successMsg", "采收确认成功");
            } else if ("report".equals(action)) {
                String content = req.getParameter("content");
                if (content == null || content.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "采收报告内容不能为空");
                    doGet(req, resp);
                    return;
                }
                if (content.length() > 1000) {
                    req.setAttribute("errorMsg", "采收报告内容不超过 1000 字符");
                    doGet(req, resp);
                    return;
                }
                ProgressReport report = new ProgressReport();
                report.setTaskId(taskId);
                report.setStaffId(memberId);
                report.setContent(content.trim());
                report.setReportDate(new java.util.Date());
                progressReportDao.addReport(report);
                req.setAttribute("successMsg", "采收报告已提交");
            }
            doGet(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "采收操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}