package com.sharedfarm.servlet;

import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.entity.Order;
import com.sharedfarm.service.OrderService;
import com.sharedfarm.util.BusinessException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/shop/order")
public class OrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private OrderDao orderDao = new OrderDao();
    private OrderService orderService = new OrderService();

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
        int memberId = (Integer) memberIdObj;

        String action = req.getParameter("action");

        try {
            if ("detail".equals(action)) {
                String orderIdStr = req.getParameter("orderId");
                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/shop/order");
                    return;
                }
                int orderId;
                try {
                    orderId = Integer.parseInt(orderIdStr);
                } catch (NumberFormatException nfe) {
                    // 非数字 orderId 视为无效请求，跳回列表
                    resp.sendRedirect(req.getContextPath() + "/shop/order");
                    return;
                }
                Order order = orderDao.getOrderById(orderId);
                if (order == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
                    return;
                }
                if (order.getMemberId() != memberId) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看他人订单");
                    return;
                }
                req.setAttribute("order", order);
                req.getRequestDispatcher("/views/shop/order_detail.jsp").forward(req, resp);
            } else {
                List<Order> orderList = orderDao.getOrdersByMemberId(memberId);
                req.setAttribute("orderList", orderList);

                Object flashMsg = req.getSession().getAttribute("flashMsg");
                if (flashMsg != null) {
                    req.setAttribute("successMsg", flashMsg);
                    req.getSession().removeAttribute("flashMsg");
                }

                req.getRequestDispatcher("/views/shop/order_list.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载订单失败", e);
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
        int memberId = (Integer) memberIdObj;

        String action = req.getParameter("action");
        try {
            if ("place".equals(action)) {
                try {
                    int orderId = orderService.place(req, memberId);
                    req.getSession().setAttribute("flashMsg", "订单提交成功，订单编号：" + orderId);
                    resp.sendRedirect(req.getContextPath() + "/shop/order");
                } catch (BusinessException be) {
                    // 维持原行为：place 校验失败时回到购物车页（不重定向到订单列表）
                    int status = be.getHttpStatus();
                    if (status == 400) req.setAttribute("httpStatus", 400);
                    req.setAttribute("errorMsg", be.getMessage());
                    req.getRequestDispatcher("/views/shop/cart.jsp").forward(req, resp);
                }

            } else if ("cancel".equals(action)) {
                orderService.cancel(req, memberId);
                // 取 orderId 用于 flash
                String orderIdStr = req.getParameter("orderId");
                req.getSession().setAttribute("flashMsg", "订单" + orderIdStr + " 已取消");
                resp.sendRedirect(req.getContextPath() + "/shop/order");

            } else if ("confirmReceive".equals(action)) {
                boolean ok = orderService.confirmReceive(req, memberId);
                if (ok) {
                    req.getSession().setAttribute("flashMsg", "已确认收货，欢迎评价！");
                } else {
                    req.getSession().setAttribute("flashMsg", "订单状态不允许确认收货（需为已发货）");
                }
                resp.sendRedirect(req.getContextPath() + "/shop/order");

            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/order");
            }
        } catch (BusinessException be) {
            int status = be.getHttpStatus();
            if (status >= 400 && status < 600) {
                resp.sendError(status, be.getMessage());
            } else {
                req.setAttribute("errorMsg", be.getMessage());
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "订单操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}
