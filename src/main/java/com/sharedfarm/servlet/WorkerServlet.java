package com.sharedfarm.servlet;

import com.sharedfarm.dao.WorkerDao;
import com.sharedfarm.entity.Worker;
import com.sharedfarm.util.RoleUtil;
import com.sharedfarm.util.StatusWhitelists;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/operator/worker")
public class WorkerServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(WorkerServlet.class.getName());
    private final WorkerDao workerDao = new WorkerDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException, ServletException {
        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            List<Worker> workers = workerDao.getAllWorkers();
            req.setAttribute("workers", workers);
            req.getRequestDispatcher("/views/operator/worker_list.jsp").forward(req, resp);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载员工列表失败", e);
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

        String action = req.getParameter("action");
        try {
            if ("add".equals(action)) {
                String roleVal = req.getParameter("role");
                if (roleVal == null || !roleVal.matches("^(worker|staff|manager)$")) {
                    throw new IllegalArgumentException("无效的角色，仅支持 worker/staff/manager");
                }
                // #23 修复：员工添加输入校验
                String workerName = req.getParameter("workerName");
                String phone = req.getParameter("phone");
                String idCard = req.getParameter("idCard");
                if (workerName == null || workerName.trim().isEmpty()) {
                    throw new IllegalArgumentException("员工姓名不能为空");
                }
                if (workerName.trim().length() > 20) {
                    throw new IllegalArgumentException("员工姓名不能超过20字符");
                }
                if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
                    throw new IllegalArgumentException("手机号格式错误");
                }
                if (idCard == null || !(idCard.length() == 15 || idCard.length() == 18)) {
                    throw new IllegalArgumentException("身份证号长度必须为15位或18位");
                }
                Worker w = new Worker();
                w.setWorkerName(workerName.trim());
                w.setPhone(phone);
                w.setRole(roleVal);
                w.setIdCard(idCard);
                String workerStatus = req.getParameter("status");
                if (workerStatus != null && !workerStatus.isEmpty() && !StatusWhitelists.isValidWorkerStatus(workerStatus)) {
                    throw new IllegalArgumentException("无效的状态");
                }
                w.setStatus(workerStatus);
                workerDao.addWorker(w);
                req.setAttribute("successMsg", "员工添加成功");
            } else if ("edit".equals(action)) {
                String roleVal = req.getParameter("role");
                if (roleVal == null || !roleVal.matches("^(worker|staff|manager)$")) {
                    throw new IllegalArgumentException("无效的角色，仅支持 worker/staff/manager");
                }
                // #23 修复：员工编辑输入校验
                String workerName = req.getParameter("workerName");
                String phone = req.getParameter("phone");
                String idCard = req.getParameter("idCard");
                if (workerName == null || workerName.trim().isEmpty()) {
                    throw new IllegalArgumentException("员工姓名不能为空");
                }
                if (workerName.trim().length() > 20) {
                    throw new IllegalArgumentException("员工姓名不能超过20字符");
                }
                if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
                    throw new IllegalArgumentException("手机号格式错误");
                }
                if (idCard == null || !(idCard.length() == 15 || idCard.length() == 18)) {
                    throw new IllegalArgumentException("身份证号长度必须为15位或18位");
                }
                Worker w = new Worker();
                w.setWorkerId(Integer.parseInt(req.getParameter("workerId")));
                w.setWorkerName(workerName.trim());
                w.setPhone(phone);
                w.setRole(roleVal);
                w.setIdCard(idCard);
                String workerStatus = req.getParameter("status");
                if (workerStatus != null && !workerStatus.isEmpty() && !StatusWhitelists.isValidWorkerStatus(workerStatus)) {
                    throw new IllegalArgumentException("无效的状态");
                }
                w.setStatus(workerStatus);
                workerDao.updateWorker(w);
                req.setAttribute("successMsg", "员工信息已更新");
            } else if ("delete".equals(action)) {
                int workerId = Integer.parseInt(req.getParameter("workerId"));
                workerDao.deleteWorker(workerId);
                req.setAttribute("successMsg", "员工已删除");
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "员工操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
        } catch (IllegalArgumentException e) {
            LOGGER.log(Level.WARNING, "员工参数非法", e);
            req.setAttribute("errorMsg", e.getMessage());
        }
        doGet(req, resp);
    }
}