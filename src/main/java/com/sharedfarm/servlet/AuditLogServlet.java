package com.sharedfarm.servlet;

import com.sharedfarm.dao.ApprovalRecordDao;
import com.sharedfarm.entity.ApprovalRecord;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;

/**
 * 审计日志（仅 superadmin 可见）
 * /operator/audit
 *   GET type= 业务类型（可选 FARMING/ADOPTION/MEMBER，空或 all 视为全部）& page= 页码
 *   转发到 audit.jsp，attributes: auditList, totalCount, currentPage, pageSize, currentType
 *
 * LoginFilter 已经把 /operator/audit 限制为 superadmin，这里再校验一次防御性兜底。
 */
@WebServlet("/operator/audit")
public class AuditLogServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int DEFAULT_PAGE_SIZE = 50;

    private ApprovalRecordDao approvalRecordDao = new ApprovalRecordDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        Object role = session.getAttribute("role");
        if (!RoleUtil.isSuperAdmin(role)) {
            session.setAttribute("errorMsg", "仅超级管理员可访问");
            resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
            return;
        }

        // 读取筛选参数
        String type = req.getParameter("type");
        if (type != null) {
            type = type.trim();
            if (type.isEmpty()) type = null;
        }

        // 读取分页参数
        int currentPage = 1;
        String pageParam = req.getParameter("page");
        if (pageParam != null && !pageParam.isEmpty()) {
            try {
                currentPage = Math.max(1, Integer.parseInt(pageParam));
            } catch (NumberFormatException ignored) {
                currentPage = 1;
            }
        }
        int pageSize = DEFAULT_PAGE_SIZE;
        int offset = (currentPage - 1) * pageSize;

        List<ApprovalRecord> auditList = Collections.emptyList();
        int totalCount = 0;
        try {
            auditList = approvalRecordDao.getAuditLogs(type, offset, pageSize);
            totalCount = approvalRecordDao.countAuditLogs(type);
        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName())
                .log(java.util.logging.Level.SEVERE, "加载审计日志失败", e);
            session.setAttribute("errorMsg", "加载审计日志失败，请稍后重试");
        }

        req.setAttribute("auditList", auditList);
        req.setAttribute("totalCount", totalCount);
        req.setAttribute("currentPage", currentPage);
        req.setAttribute("pageSize", pageSize);
        req.setAttribute("currentType", type == null ? "all" : type);

        req.getRequestDispatcher("/views/operator/audit.jsp").forward(req, resp);
    }
}
