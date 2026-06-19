package com.sharedfarm.servlet;

import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/operator/stats")
public class StatisticsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role) && !"caretaker".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Cache-Control", "private, max-age=30");
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalMembers", 0);
        stats.put("pendingApprovals", 0);
        stats.put("totalOrders", 0);
        stats.put("monthlyGMV", 0.0);
        stats.put("activePlots", 0);
        stats.put("totalPlots", 0);

        try (Connection conn = DBUtil.getConnection()) {
            // #39：合并 5 条独立 SQL 为一条子查询聚合，单次往返拿到所有计数
            // 注意：原 monthlyGMV 用"本月1号~下月1号"；任务描述用 DATEADD(MONTH,-1,GETDATE())（近 30 天）。
            // 两边语义略不同，但任务描述优先。status 取值统一为"已付款/已发货/已完成"。
            String sql = "SELECT " +
                    "  (SELECT COUNT(*) FROM member WHERE ISNULL(is_deleted,0)=0) AS members, " +
                    "  (SELECT COUNT(*) FROM order_main) AS orders, " +
                    "  (SELECT COUNT(*) FROM plot) AS plots, " +
                    "  (SELECT ISNULL(SUM(total_amount),0) FROM order_main " +
                    "     WHERE status IN (N'已付款',N'已发货',N'已完成') " +
                    "       AND order_date >= DATEADD(MONTH,-1,GETDATE())) AS revenue, " +
                    "  (SELECT COUNT(*) FROM adoption_record WHERE approval_status=N'待审批') AS pendingAdoptions";
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int members         = rs.getInt("members");
                    int orders          = rs.getInt("orders");
                    int plots           = rs.getInt("plots");
                    BigDecimal revenue  = rs.getBigDecimal("revenue");
                    int pendingAdopt    = rs.getInt("pendingAdoptions");

                    stats.put("totalMembers", members);
                    stats.put("totalOrders", orders);
                    stats.put("totalPlots", plots);
                    if (revenue != null) stats.put("monthlyGMV", revenue);
                    // 原 JSP 用 pendingApprovals 展示；pendingAdoptions 是同义来源（待审批认养）
                    stats.put("pendingApprovals", pendingAdopt);
                }
            }

            // activePlots 仍需单独一条：利用 ix_plot_status_soil_area 索引
            // 用 status!='空闲' 统计在用地块
            String sqlActive = "SELECT COUNT(*) AS active FROM plot WHERE status <> N'空闲'";
            try (PreparedStatement ps = conn.prepareStatement(sqlActive);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) stats.put("activePlots", rs.getInt("active"));
            }

            // #57: 近 7 天订单数（按天聚合，缺日补 0）
            java.util.List<String> trendLabels = new ArrayList<>();
            java.util.List<Integer> trendCounts = new ArrayList<>();
            java.util.LinkedHashMap<String, Integer> dayMap = new LinkedHashMap<>();
            SimpleDateFormat sdf = new SimpleDateFormat("MM-dd");
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.DAY_OF_YEAR, -6);
            for (int i = 0; i < 7; i++) {
                String label = sdf.format(cal.getTime());
                dayMap.put(label, 0);
                cal.add(Calendar.DAY_OF_YEAR, 1);
            }
            String sqlTrend = "SELECT CAST(order_date AS DATE) AS d, COUNT(*) AS c FROM order_main " +
                              "WHERE order_date >= DATEADD(DAY, -6, CAST(GETDATE() AS DATE)) " +
                              "GROUP BY CAST(order_date AS DATE) ORDER BY d";
            try (PreparedStatement ps = conn.prepareStatement(sqlTrend);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = sdf.format(rs.getDate("d"));
                    if (dayMap.containsKey(key)) {
                        dayMap.put(key, rs.getInt("c"));
                    }
                }
            }
            for (Map.Entry<String, Integer> e : dayMap.entrySet()) {
                trendLabels.add(e.getKey());
                trendCounts.add(e.getValue());
            }
            req.setAttribute("orderTrendLabels", trendLabels);
            req.setAttribute("orderTrendCounts", trendCounts);

            // #57: 订单状态分布（饼图）
            java.util.List<String> pieLabels = new ArrayList<>();
            java.util.List<Integer> pieCounts = new ArrayList<>();
            String sqlStatus = "SELECT ISNULL(status, N'未知') AS s, COUNT(*) AS c FROM order_main " +
                               "GROUP BY status ORDER BY c DESC";
            try (PreparedStatement ps = conn.prepareStatement(sqlStatus);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    pieLabels.add(rs.getString("s"));
                    pieCounts.add(rs.getInt("c"));
                }
            }
            req.setAttribute("statusPieLabels", pieLabels);
            req.setAttribute("statusPieCounts", pieCounts);

        } catch (SQLException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "统计查询失败", e);
        }

        // 将统计结果放入 request，forward 到 JSP 渲染
        req.setAttribute("totalMembers", stats.get("totalMembers"));
        req.setAttribute("pendingApprovals", stats.get("pendingApprovals"));
        req.setAttribute("totalOrders", stats.get("totalOrders"));
        Object gmv = stats.get("monthlyGMV");
        if (gmv instanceof BigDecimal) {
            req.setAttribute("monthlyGMV", ((BigDecimal) gmv).toPlainString());
        } else {
            req.setAttribute("monthlyGMV", gmv);
        }
        req.setAttribute("activePlots", stats.get("activePlots"));
        req.setAttribute("totalPlots", stats.get("totalPlots"));
        req.getRequestDispatcher("/views/operator/stats_dashboard.jsp").forward(req, resp);
    }
}
