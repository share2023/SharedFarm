package com.sharedfarm.servlet;

import com.sharedfarm.dao.TaskNodeDao;
import com.sharedfarm.entity.TaskNode;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/worker/task")
public class WorkerTaskServlet extends HttpServlet {

    private final TaskNodeDao taskNodeDao = new TaskNodeDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        Integer memberId = (Integer) session.getAttribute("memberId");
        if (memberId == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            List<TaskNode> allTasks = taskNodeDao.getTasksByAssigneeId(memberId);
            req.setAttribute("taskList", allTasks);
            req.getRequestDispatcher("/views/worker/task_list.jsp").forward(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载任务列表失败", e);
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
            // 修复 #P0-4: IDOR 防护 — 验证 task 归属于当前 worker（admin/superadmin 豁免）
            String role = (String) session.getAttribute("role");
            boolean isAdmin = RoleUtil.isAdmin(role) || RoleUtil.isSuperAdmin(role);
            if (!isAdmin) {
                TaskNode task = taskNodeDao.getTaskById(taskId);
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

            if ("accept".equals(action)) {
                taskNodeDao.updateTaskStatus(taskId, "进行中", null);
                req.setAttribute("successMsg", "任务接单成功");
            } else if ("complete".equals(action)) {
                taskNodeDao.updateTaskStatus(taskId, "已完成", new java.util.Date());
                req.setAttribute("successMsg", "任务已完成");
            }
            doGet(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "任务操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}