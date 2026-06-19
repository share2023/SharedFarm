package com.sharedfarm.servlet;

import com.sharedfarm.dao.ApprovalFlowDao;
import com.sharedfarm.entity.ApprovalFlow;
import com.sharedfarm.util.RoleUtil;
import com.sharedfarm.util.StatusWhitelists;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/operator/approval/flow")
public class ApprovalFlowServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER = Logger.getLogger(ApprovalFlowServlet.class.getName());
    private ApprovalFlowDao flowDao = new ApprovalFlowDao();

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
            List<ApprovalFlow> flows = flowDao.getAllFlows();
            req.setAttribute("flows", flows);
            req.getRequestDispatcher("/views/operator/approval/flow_def.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载审批流程失败", e);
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
        try {
            if ("add".equals(action)) {
                String businessType = req.getParameter("businessType");
                if (businessType != null && !businessType.isEmpty() && !StatusWhitelists.isValidBusinessType(businessType)) {
                    LOGGER.log(Level.WARNING, "非法业务类型: {0}", businessType);
                    req.setAttribute("errorMsg", "无效的业务类型");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                String statusVal = req.getParameter("status");
                if (statusVal != null && !statusVal.isEmpty() && !StatusWhitelists.isValidApprovalFlowStatus(statusVal)) {
                    LOGGER.log(Level.WARNING, "非法状态: {0}", statusVal);
                    req.setAttribute("errorMsg", "无效的状态");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                String flowSteps = req.getParameter("flowSteps");
                if (flowSteps != null && !flowSteps.isEmpty() && !StatusWhitelists.isValidFlowStepsJson(flowSteps)) {
                    LOGGER.log(Level.WARNING, "非法流程步骤: 长度={0}", flowSteps.length());
                    req.setAttribute("errorMsg", "流程步骤必须为 JSON 数组");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                ApprovalFlow f = new ApprovalFlow();
                f.setFlowName(req.getParameter("flowName"));
                f.setBusinessType(businessType);
                f.setFlowSteps(flowSteps);
                f.setCreatedBy((Integer) memberIdObj);
                f.setStatus(statusVal);
                flowDao.addFlow(f);
                req.getSession().setAttribute("flashMsg", "审批流程添加成功");
            } else if ("edit".equals(action)) {
                String businessType = req.getParameter("businessType");
                if (businessType != null && !businessType.isEmpty() && !StatusWhitelists.isValidBusinessType(businessType)) {
                    LOGGER.log(Level.WARNING, "非法业务类型: {0}", businessType);
                    req.setAttribute("errorMsg", "无效的业务类型");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                String statusVal = req.getParameter("status");
                if (statusVal != null && !statusVal.isEmpty() && !StatusWhitelists.isValidApprovalFlowStatus(statusVal)) {
                    LOGGER.log(Level.WARNING, "非法状态: {0}", statusVal);
                    req.setAttribute("errorMsg", "无效的状态");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                String flowSteps = req.getParameter("flowSteps");
                if (flowSteps != null && !flowSteps.isEmpty() && !StatusWhitelists.isValidFlowStepsJson(flowSteps)) {
                    LOGGER.log(Level.WARNING, "非法流程步骤: 长度={0}", flowSteps.length());
                    req.setAttribute("errorMsg", "流程步骤必须为 JSON 数组");
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    doGet(req, resp);
                    return;
                }
                ApprovalFlow f = new ApprovalFlow();
                f.setFlowId(Integer.parseInt(req.getParameter("flowId")));
                f.setFlowName(req.getParameter("flowName"));
                f.setBusinessType(businessType);
                f.setFlowSteps(flowSteps);
                f.setStatus(statusVal);
                flowDao.updateFlow(f);
                req.getSession().setAttribute("flashMsg", "审批流程更新成功");
            } else if ("delete".equals(action)) {
                int flowId = Integer.parseInt(req.getParameter("flowId"));
                flowDao.deleteFlow(flowId);
                req.getSession().setAttribute("flashMsg", "审批流程删除成功");
            }
            resp.sendRedirect(req.getContextPath() + "/operator/approval/flow");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "审批流程操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}