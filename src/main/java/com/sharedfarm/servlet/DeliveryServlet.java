package com.sharedfarm.servlet;

import com.sharedfarm.dao.DeliveryDao;
import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.entity.Delivery;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/shop/delivery")
public class DeliveryServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private DeliveryDao deliveryDao = new DeliveryDao();
    private OrderDao orderDao = new OrderDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        // 权限校验：后台角色可访问
        String role = (String) req.getSession().getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限访问");
            return;
        }

        try {
            List<Delivery> list = deliveryDao.getAllDeliveries();
            req.setAttribute("deliveryList", list);
            req.getRequestDispatcher("/views/shop/delivery.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载配送方式失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        // 权限校验：后台角色可操作
        String role = (String) req.getSession().getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限操作");
            return;
        }

        String action = req.getParameter("action");
        if (action == null) action = "";

        try {
            switch (action) {
                case "list": {
                    List<Delivery> list = deliveryDao.getActiveDeliveries();
                    StringBuilder json = new StringBuilder("[");
                    for (int i = 0; i < list.size(); i++) {
                        Delivery d = list.get(i);
                        if (i > 0) json.append(",");
                        json.append("{")
                            .append("\"deliveryId\":").append(d.getDeliveryId()).append(",")
                            .append("\"deliveryName\":\"").append(escapeJson(d.getDeliveryName())).append("\",")
                            .append("\"description\":\"").append(escapeJson(d.getDescription() != null ? d.getDescription() : "")).append("\",")
                            .append("\"price\":").append(d.getPrice()).append(",")
                            .append("\"estimatedDays\":").append(d.getEstimatedDays())
                            .append("}");
                    }
                    json.append("]");
                    resp.getWriter().write(json.toString());
                    break;
                }
                case "add": {
                    String name = req.getParameter("deliveryName");
                    String desc = req.getParameter("description");
                    String priceStr = req.getParameter("price");
                    String daysStr = req.getParameter("estimatedDays");

                    if (name == null || name.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称不能为空\"}");
                        return;
                    }
                    // #25 修复：名称长度 1-30 + 拒绝 XSS 字符
                    if (name.trim().length() > 30) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称不能超过30字符\"}");
                        return;
                    }
                    if (containsXssChars(name)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称包含非法字符\"}");
                        return;
                    }
                    // #25 修复：描述长度 0-200 + 拒绝 XSS 字符
                    if (desc != null && desc.length() > 200) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"描述不能超过200字符\"}");
                        return;
                    }
                    if (desc != null && containsXssChars(desc)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"描述包含非法字符\"}");
                        return;
                    }
                    if (priceStr == null || priceStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"价格不能为空\"}");
                        return;
                    }
                    BigDecimal price;
                    try {
                        price = new BigDecimal(priceStr);
                    } catch (NumberFormatException nfe) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"价格格式不正确\"}");
                        return;
                    }
                    // #25 修复：价格范围 0.01-9999.99
                    BigDecimal priceMin = new BigDecimal("0.01");
                    BigDecimal priceMax = new BigDecimal("9999.99");
                    if (price.compareTo(priceMin) < 0 || price.compareTo(priceMax) > 0) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"价格必须在0.01-9999.99之间\"}");
                        return;
                    }
                    if (daysStr == null || daysStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"预计天数不能为空\"}");
                        return;
                    }
                    int daysInt;
                    try {
                        daysInt = Integer.parseInt(daysStr.trim());
                        if (daysInt < 0 || daysInt > 365) {
                            resp.getWriter().write("{\"success\":false,\"message\":\"预计天数必须在 0-365 之间\"}");
                            return;
                        }
                    } catch (NumberFormatException nfe) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"预计天数必须为整数\"}");
                        return;
                    }

                    Delivery d = new Delivery();
                    d.setDeliveryName(name.trim());
                    d.setDescription(desc != null ? desc.trim() : "");
                    d.setPrice(price);
                    d.setEstimatedDays(daysInt);
                    d.setStatus("启用");

                    int id = deliveryDao.addDelivery(d);
                    resp.getWriter().write("{\"success\":true,\"message\":\"新增成功\",\"id\":" + id + "}");
                    break;
                }
                case "update": {
                    String idStr = req.getParameter("deliveryId");
                    String name = req.getParameter("deliveryName");
                    String desc = req.getParameter("description");
                    String priceStr = req.getParameter("price");
                    String daysStr = req.getParameter("estimatedDays");
                    String status = req.getParameter("status");

                    if (idStr == null || idStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式ID不能为空\"}");
                        return;
                    }
                    if (name == null || name.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称不能为空\"}");
                        return;
                    }
                    if (name.trim().length() > 30) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称不能超过30字符\"}");
                        return;
                    }
                    if (containsXssChars(name)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式名称包含非法字符\"}");
                        return;
                    }
                    if (desc != null && desc.length() > 200) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"描述不能超过200字符\"}");
                        return;
                    }
                    if (desc != null && containsXssChars(desc)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"描述包含非法字符\"}");
                        return;
                    }
                    BigDecimal price = null;
                    if (priceStr != null && !priceStr.trim().isEmpty()) {
                        try {
                            price = new BigDecimal(priceStr);
                        } catch (NumberFormatException nfe) {
                            resp.getWriter().write("{\"success\":false,\"message\":\"价格格式不正确\"}");
                            return;
                        }
                        BigDecimal priceMin = new BigDecimal("0.01");
                        BigDecimal priceMax = new BigDecimal("9999.99");
                        if (price.compareTo(priceMin) < 0 || price.compareTo(priceMax) > 0) {
                            resp.getWriter().write("{\"success\":false,\"message\":\"价格必须在0.01-9999.99之间\"}");
                            return;
                        }
                    }

                    // 修复 #P0-5: status 白名单 — 防止 admin 写入任意字符串
                    String safeStatus = (status == null) ? "启用" : status.trim();
                    if (!"启用".equals(safeStatus) && !"禁用".equals(safeStatus)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"状态仅支持 启用 / 禁用\"}");
                        return;
                    }
                    if (daysStr == null || daysStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"预计天数不能为空\"}");
                        return;
                    }
                    int daysInt;
                    try {
                        daysInt = Integer.parseInt(daysStr.trim());
                        if (daysInt < 0 || daysInt > 365) {
                            resp.getWriter().write("{\"success\":false,\"message\":\"预计天数必须在 0-365 之间\"}");
                            return;
                        }
                    } catch (NumberFormatException nfe) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"预计天数必须为整数\"}");
                        return;
                    }

                    Delivery d = new Delivery();
                    d.setDeliveryId(Integer.parseInt(idStr));
                    d.setDeliveryName(name.trim());
                    d.setDescription(desc != null ? desc.trim() : "");
                    d.setPrice(price != null ? price : BigDecimal.ZERO);
                    d.setEstimatedDays(daysInt);
                    d.setStatus(safeStatus);

                    deliveryDao.updateDelivery(d);
                    resp.getWriter().write("{\"success\":true,\"message\":\"更新成功\"}");
                    break;
                }
                case "delete": {
                    String idStr = req.getParameter("deliveryId");
                    if (idStr == null || idStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式ID不能为空\"}");
                        return;
                    }
                    int deliveryId = Integer.parseInt(idStr);
                    // #34: 删除前校验是否被订单引用，避免 FK 变孤儿
                    int refCount = orderDao.countByDeliveryId(deliveryId);
                    if (refCount > 0) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"该配送方式被 " + refCount + " 笔订单引用，无法删除\"}");
                        return;
                    }
                    deliveryDao.deleteDelivery(deliveryId);
                    resp.getWriter().write("{\"success\":true,\"message\":\"删除成功\"}");
                    break;
                }
                case "toggleStatus": {
                    String idStr = req.getParameter("deliveryId");
                    String status = req.getParameter("status");
                    if (idStr == null || idStr.trim().isEmpty()) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"配送方式ID不能为空\"}");
                        return;
                    }
                    // 修复 #P0-5: status 白名单 — 防止 admin 写入任意字符串
                    String safeStatus = status == null ? "" : status.trim();
                    if (!"启用".equals(safeStatus) && !"禁用".equals(safeStatus)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"状态仅支持 启用 / 禁用\"}");
                        return;
                    }
                    deliveryDao.updateStatus(Integer.parseInt(idStr), safeStatus);
                    resp.getWriter().write("{\"success\":true,\"message\":\"状态更新成功\"}");
                    break;
                }
                default: {
                    resp.getWriter().write("{\"success\":false,\"message\":\"未知操作\"}");
                }
            }
        } catch (NumberFormatException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "配送方式参数格式错误", e);
            try { resp.getWriter().write("{\"success\":false,\"message\":\"参数格式错误\"}"); } catch (IOException ignored) {}
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "配送方式操作失败", e);
            try { resp.getWriter().write("{\"success\":false,\"message\":\"操作失败，请稍后重试\"}"); } catch (IOException ignored) {}
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }

    // #25 修复：XSS 危险字符检测
    private boolean containsXssChars(String s) {
        if (s == null) return false;
        return s.indexOf('<') >= 0 || s.indexOf('>') >= 0
                || s.indexOf('"') >= 0 || s.indexOf('\'') >= 0
                || s.indexOf('&') >= 0;
    }
}
