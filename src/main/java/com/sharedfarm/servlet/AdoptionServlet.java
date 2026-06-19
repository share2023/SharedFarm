package com.sharedfarm.servlet;

import com.sharedfarm.dao.*;
import com.sharedfarm.entity.*;
import com.sharedfarm.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.util.List;

@WebServlet(urlPatterns = {"/farming/adoption/list", "/farming/adoption/apply", "/farming/adoption/records"})
public class AdoptionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private AdoptionDao adoptionDao = new AdoptionDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        String path = req.getRequestURI();
        HttpSession session = req.getSession();
        Object memberIdObj = session.getAttribute("memberId");
        if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }
        int memberId = (Integer) memberIdObj;

        try {
            if (path.endsWith("/list")) {
                // 展示可认养资源列表
                String sql = "SELECT resource_id, resource_name, resource_type, price, stock, description " +
                             "FROM adoption_resource WHERE stock > 0 ORDER BY resource_id";
                List<AdoptionResource> resourceList = new java.util.ArrayList<>();
                try (Connection conn = DBUtil.getConnection();
                     PreparedStatement ps = conn.prepareStatement(sql);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        AdoptionResource ar = new AdoptionResource();
                        ar.setResourceId(rs.getInt("resource_id"));
                        ar.setResourceName(rs.getString("resource_name"));
                        ar.setResourceType(rs.getString("resource_type"));
                        ar.setPrice(BigDecimal.valueOf(rs.getDouble("price")));
                        ar.setStock(rs.getInt("stock"));
                        ar.setDescription(rs.getString("description"));
                        resourceList.add(ar);
                    }
                }
                req.setAttribute("resourceList", resourceList);
                req.getRequestDispatcher("/views/farming/adoption_list.jsp").forward(req, resp);

            } else if (path.endsWith("/records")) {
                List<AdoptionRecord> recordList = adoptionDao.getRecordsByMemberId(memberId);
                req.setAttribute("recordList", recordList);
                req.getRequestDispatcher("/views/farming/adoption_records.jsp").forward(req, resp);

            } else {
                resp.sendRedirect(req.getContextPath() + "/farming/adoption/list");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载认养页面失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        String path = req.getRequestURI();
        HttpSession session = req.getSession();
        Object memberIdObj = session.getAttribute("memberId");
        if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }
        int memberId = (Integer) memberIdObj;

        if ("delete".equals(req.getParameter("action"))) {
            try {
                String recordIdStr = req.getParameter("recordId");
                if (recordIdStr == null || recordIdStr.trim().isEmpty()) {
                    throw new IllegalArgumentException("记录ID不能为空");
                }
                int recordId = Integer.parseInt(recordIdStr);
                String role = (String) session.getAttribute("role");

                // 修复 #P1-1: 用 isAdminOrAbove 判定（admin + superadmin 都可删他人记录）
                if (!com.sharedfarm.util.RoleUtil.isAdminOrAbove(role)) {
                    AdoptionRecord record = adoptionDao.getRecordById(recordId);
                    if (record == null || record.getMemberId() != memberId) {
                        resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限删除此记录");
                        return;
                    }
                }
                adoptionDao.deleteRecord(recordId);
            } catch (Exception e) {
                java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "删除认养记录失败", e);
                req.setAttribute("errorMsg", "操作失败，请稍后重试");
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/farming/adoption/records");
            return;
        }

        if (path.endsWith("/apply")) {
            Connection conn = null;
            try {
                String resourceIdStr = req.getParameter("resourceId");
                String quantityStr = req.getParameter("quantity");
                if (resourceIdStr == null || resourceIdStr.trim().isEmpty()) throw new IllegalArgumentException("请选择认养资源");
                if (quantityStr == null || quantityStr.trim().isEmpty()) throw new IllegalArgumentException("请输入认养数量");
                int resourceId = Integer.parseInt(resourceIdStr);
                int quantity = Integer.parseInt(quantityStr);
                if (quantity <= 0) throw new IllegalArgumentException("认养数量必须大于 0");

                // 价格必须从数据库读，绝不信任客户端传过来的 price 字段
                BigDecimal price = null;
                try (Connection priceConn = DBUtil.getConnection();
                     PreparedStatement ps = priceConn.prepareStatement("SELECT price FROM adoption_resource WHERE resource_id = ?")) {
                    ps.setInt(1, resourceId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            price = BigDecimal.valueOf(rs.getDouble("price"));
                        } else {
                            throw new IllegalArgumentException("认养资源不存在");
                        }
                    }
                }
                if (price == null || price.signum() <= 0) {
                    throw new IllegalArgumentException("资源价格异常");
                }
                BigDecimal totalPrice = price.multiply(new BigDecimal(quantity));

                AdoptionRecord r = new AdoptionRecord();
                r.setMemberId(memberId);
                r.setResourceId(resourceId);
                r.setQuantity(quantity);
                r.setTotalPrice(totalPrice);

                conn = DBUtil.getConnection();
                conn.setAutoCommit(false);

                // 业务规则：申请时即预占库存（#14 修复）。同一资源并发申请按 resourceId 加应用层锁；
                // SQL 的 WHERE stock >= ? 作为数据库层兜底。
                int decremented;
                synchronized ("adoption-resource-lock-" + resourceId) {
                    decremented = adoptionDao.tryDecrementStock(conn, resourceId, quantity);
                }
                if (decremented == 0) {
                    conn.rollback();
                    req.setAttribute("errorMsg", "库存不足，无法提交认养申请");
                    req.getRequestDispatcher("/views/farming/adoption_list.jsp").forward(req, resp);
                    return;
                }

                adoptionDao.applyAdoption(r, conn);
                conn.commit();

                resp.sendRedirect(req.getContextPath() + "/farming/adoption/records");
            } catch (Exception e) {
                java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "认养申请失败", e);
                if (conn != null) {
                    try { conn.rollback(); } catch (Exception ex) { java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.FINE, "资源清理失败", ex); }
                }
                req.setAttribute("errorMsg", "操作失败，请稍后重试");
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
            } finally {
                if (conn != null) {
                    try { conn.setAutoCommit(true); } catch (Exception ex) { java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.FINE, "资源清理失败", ex); }
                    try { conn.close(); } catch (Exception ex) { java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.FINE, "资源清理失败", ex); }
                }
            }
        } else {
            doGet(req, resp);
        }
    }
}
