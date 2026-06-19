package com.sharedfarm.servlet;

import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.dao.WorkerDao;
import com.sharedfarm.entity.Worker;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/operator/worker/assign")
public class WorkerAssignServlet extends HttpServlet {

    private final WorkerDao workerDao = new WorkerDao();
    private final PlotDao plotDao = new PlotDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            // 在职员工列表
            List<Worker> workers = workerDao.getWorkersByStatus("在职");
            req.setAttribute("workers", workers);

            // 当前分配的地块名（assignedPlotId -> plotName），用于列表展示
            Map<Integer, String> plotNameMap = new HashMap<>();
            for (Worker w : workers) {
                if (w.getAssignedPlotId() != null) {
                    var p = plotDao.getPlotById(w.getAssignedPlotId());
                    if (p != null) {
                        plotNameMap.put(w.getAssignedPlotId(), p.getPlotName());
                    }
                }
            }
            req.setAttribute("plotNameMap", plotNameMap);

            // 如果带了 workerId，加载该员工和空闲地块列表
            String workerIdParam = req.getParameter("workerId");
            if (workerIdParam != null && !workerIdParam.isEmpty()) {
                int workerId = Integer.parseInt(workerIdParam);
                Worker target = workerDao.getWorkerById(workerId);
                req.setAttribute("targetWorker", target);
                req.setAttribute("availablePlots", workerDao.getAvailablePlots());
            }

            req.getRequestDispatcher("/views/operator/worker_assign.jsp").forward(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载人员分配页失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        // 防御性 CSRF 校验（CsrfFilter 已经会拦一道，这里再验一次以防配置变更）
        String sessionToken = (String) session.getAttribute("csrfToken");
        String formToken = req.getParameter("csrfToken");
        if (sessionToken == null || !sessionToken.equals(formToken)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "CSRF token 校验失败");
            return;
        }

        String action = req.getParameter("action");
        if (!"assign".equals(action)) {
            resp.sendRedirect(req.getContextPath() + "/operator/worker/assign");
            return;
        }

        try {
            int workerId = Integer.parseInt(req.getParameter("workerId"));
            String plotIdRaw = req.getParameter("plotId");
            Integer plotId = (plotIdRaw == null || plotIdRaw.isEmpty()) ? null : Integer.parseInt(plotIdRaw);
            workerDao.assignPlot(workerId, plotId);
            session.setAttribute("successMsg", plotId == null ? "已取消该员工的地块分配" : "地块分配成功");
        } catch (NumberFormatException e) {
            session.setAttribute("errorMsg", "参数格式错误");
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "分配地块失败", e);
            session.setAttribute("errorMsg", "操作失败，请稍后重试");
        }

        resp.sendRedirect(req.getContextPath() + "/operator/worker/assign");
    }
}
