package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/operator/dashboard")
public class OperatorDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MemberDao memberDao = new MemberDao();
    private OrderDao orderDao = new OrderDao();
    private PlotDao plotDao = new PlotDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        // defense in depth: role guard
        HttpSession session = req.getSession(false);
        String role = session != null ? (String) session.getAttribute("role") : null;
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        resp.setHeader("Cache-Control", "private, max-age=30");

        try {
            int totalMembers = memberDao.countAllMembers();
            int totalOrders = orderDao.countAllOrders();
            int totalPlots = plotDao.countAllPlots();
            BigDecimal monthlyRevenue = orderDao.getMonthlyRevenue();

            req.setAttribute("totalMembers", totalMembers);
            req.setAttribute("totalOrders", totalOrders);
            req.setAttribute("totalPlots", totalPlots);
            req.setAttribute("monthlyRevenue", monthlyRevenue);

            // 用 Logger 替代 System.out，便于日志分级与收集（不再污染 stdout）
            java.util.logging.Logger.getLogger(OperatorDashboardServlet.class.getName())
                .log(java.util.logging.Level.INFO, "Loaded stats: members={0}, orders={1}, plots={2}, revenue={3}",
                     new Object[] { totalMembers, totalOrders, totalPlots, monthlyRevenue });
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "[OperatorDashboard] Failed to load stats", e);
            // 设置默认值避免显示 --
            req.setAttribute("totalMembers", 0);
            req.setAttribute("totalOrders", 0);
            req.setAttribute("totalPlots", 0);
            req.setAttribute("monthlyRevenue", BigDecimal.ZERO);
        }

        req.getRequestDispatcher("/views/operator/dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}