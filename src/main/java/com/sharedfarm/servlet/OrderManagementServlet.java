package com.sharedfarm.servlet;

import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.RefundDao;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.RefundRequest;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Set;

@WebServlet("/operator/order/manage")
public class OrderManagementServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private OrderDao orderDao = new OrderDao();
    private RefundDao refundDao = new RefundDao();

    /** 订单状态白名单——仅允许置为下列值，防止 admin 写入任意字符串破坏状态机 */
    private static final String[] ALLOWED_STATUSES = {
        "待付款", "已付款", "已发货", "已完成", "已取消", "退款中", "已退款"
    };

    private static boolean isAllowedStatus(String status) {
        if (status == null) return false;
        for (String s : ALLOWED_STATUSES) {
            if (s.equals(status)) return true;
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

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
            List<Order> orderList = orderDao.getAllOrders();
            req.setAttribute("orderList", orderList);
            req.getRequestDispatcher("/views/operator/order_manage.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载订单列表失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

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
            if (action == null || !Set.of("delete", "updateStatus").contains(action)) {
                session.setAttribute("errorMsg", "参数格式错误");
                resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
                return;
            }
            if ("delete".equals(action)) {
                String orderIdStr = req.getParameter("orderId");
                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    throw new IllegalArgumentException("订单ID不能为空");
                }
                int orderId;
                try {
                    orderId = Integer.parseInt(orderIdStr);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
                    return;
                }
                // #32: 订单有退款记录则禁止硬删（避免 refund_request 变孤儿）
                List<RefundRequest> refunds = refundDao.getRefundsByOrderId(orderId);
                if (refunds != null && !refunds.isEmpty()) {
                    session.setAttribute("errorMsg", "订单存在退款记录，无法删除；请先处理退款");
                    resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
                    return;
                }
                orderDao.deleteOrderWithItems(orderId);
                req.getSession().setAttribute("flashMsg", "订单 " + orderId + " 已删除");
            } else if ("updateStatus".equals(action)) {
                String orderIdStr = req.getParameter("orderId");
                String status = req.getParameter("status");
                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    throw new IllegalArgumentException("订单ID不能为空");
                }
                if (status == null || status.trim().isEmpty()) {
                    throw new IllegalArgumentException("订单状态不能为空");
                }
                if (!isAllowedStatus(status)) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
                    return;
                }
                int orderId;
                try {
                    orderId = Integer.parseInt(orderIdStr);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
                    return;
                }
                // 防止 admin 绕过状态机：先读当前状态，再用乐观锁条件更新。
                // 若读不到订单直接拒绝；若并发已被改，0 行影响也算失败。
                com.sharedfarm.entity.Order current = orderDao.getOrderById(orderId);
                if (current == null) {
                    throw new IllegalArgumentException("订单不存在或已被删除");
                }
                int affected = orderDao.updateOrderStatusIfCurrent(orderId, current.getStatus(), status);
                if (affected == 0) {
                    throw new IllegalStateException("订单状态已被其他操作修改，请刷新后重试");
                }
                req.getSession().setAttribute("flashMsg", "订单 " + orderId + " 状态已更新为 " + status);
            }
            resp.sendRedirect(req.getContextPath() + "/operator/order/manage");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "订单管理操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}