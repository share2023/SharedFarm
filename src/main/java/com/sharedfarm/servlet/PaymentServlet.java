package com.sharedfarm.servlet;

import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.PaymentTransactionDao;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.PaymentTransaction;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.OrderLockManager;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Calendar;
import java.util.concurrent.locks.ReentrantLock;

@WebServlet("/shop/payment")
public class PaymentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private OrderDao orderDao = new OrderDao();
    private PaymentTransactionDao transactionDao = new PaymentTransactionDao();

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

        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/shop/order");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdStr);
            Order order = orderDao.getOrderById(orderId);

            if (order == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
                return;
            }
            if (order.getMemberId() != memberId) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权访问此订单");
                return;
            }

            // 如果订单已是"支付中"，检查是否超时（超过30分钟）
            if ("支付中".equals(order.getStatus())) {
                Timestamp orderDate = (Timestamp) order.getOrderDate();
                if (orderDate != null) {
                    Calendar cal = Calendar.getInstance();
                    cal.setTime(orderDate);
                    cal.add(Calendar.MINUTE, 30);
                    Timestamp deadline = new Timestamp(cal.getTimeInMillis());
                    Timestamp now = new Timestamp(System.currentTimeMillis());
                    if (now.after(deadline)) {
                        // 超时：恢复订单状态为"待付款"
                        orderDao.updateOrderStatusIfCurrent(orderId, "支付中", "待付款");
                        // 安全更新：超时仅允许从 ["待支付","支付中"] 切换到 "已超时"（白名单由 DAO 强制）
                        transactionDao.updateStatusByOrderId(orderId, "已超时");
                        req.setAttribute("errorMsg", "订单支付超时，已自动取消，请重新发起支付");
                        req.getRequestDispatcher("/views/shop/payment.jsp").forward(req, resp);
                        return;
                    }
                }
                req.setAttribute("order", order);
                req.getRequestDispatcher("/views/shop/payment_processing.jsp").forward(req, resp);
                return;
            }

            req.setAttribute("order", order);
            req.getRequestDispatcher("/views/shop/payment.jsp").forward(req, resp);
        } catch (NumberFormatException e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "订单ID格式错误", e);
            req.setAttribute("errorMsg", "订单ID格式错误");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载支付页面失败", e);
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
            if ("init".equals(action)) {
                // --- Phase 1: 初始化支付，创建支付流水，订单进入"支付中" ---
                String orderIdStr = req.getParameter("orderId");
                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "订单ID不能为空");
                    resp.sendRedirect(req.getContextPath() + "/shop/order");
                    return;
                }

                int orderId = Integer.parseInt(orderIdStr);

                // 应用层锁：锁住同一 orderId 的并发支付/取消
                // 用 OrderLockManager 替代字符串锁，不同订单可真正并发
                ReentrantLock orderLock = OrderLockManager.getLock(orderId);
                orderLock.lock();
                try {
                    // 读订单（用新连接快速预检 + 取展示数据，不进入主事务）
                    Order order = orderDao.getOrderById(orderId);

                    if (order == null) {
                        resp.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
                        return;
                    }
                    if (order.getMemberId() != memberId) {
                        resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权操作此订单");
                        return;
                    }
                    if (!"待付款".equals(order.getStatus())) {
                        req.setAttribute("errorMsg", "订单状态不是待付款，当前状态：" + order.getStatus());
                        req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
                        return;
                    }

                    // 事务：原子更新订单状态 + 创建支付流水
                    Connection conn = null;
                    try {
                        conn = DBUtil.getConnection();
                        conn.setAutoCommit(false);

                        int updated = orderDao.updateOrderStatusIfCurrent(conn, orderId, "待付款", "支付中");
                        if (updated == 0) {
                            conn.rollback();
                            req.setAttribute("errorMsg", "订单已被处理或状态异常，无法发起支付");
                            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
                            return;
                        }

                        PaymentTransaction t = new PaymentTransaction();
                        t.setOrderId(orderId);
                        t.setMemberId(memberId);
                        t.setType("payment");
                        t.setAmount(order.getTotalAmount());
                        t.setPaymentMethod("模拟支付");
                        t.setStatus("待支付");
                        t.setRemark("模拟支付");
                        transactionDao.addTransaction(conn, t);

                        conn.commit();
                    } catch (SQLException e) {
                        if (conn != null) {
                            try { conn.rollback(); } catch (SQLException ignored) {}
                        }
                        java.util.logging.Logger.getLogger(getClass().getName())
                            .log(java.util.logging.Level.SEVERE, "初始化支付事务失败", e);
                        throw e;
                    } finally {
                        if (conn != null) {
                            try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                            try { conn.close(); } catch (SQLException ignored) {}
                        }
                    }
                } finally {
                    orderLock.unlock();
                }

                // 锁外：重新读一次订单（取最新 status 用于页面展示）
                Order order = orderDao.getOrderById(orderId);
                req.setAttribute("order", order);
                req.getRequestDispatcher("/views/shop/payment_processing.jsp").forward(req, resp);

            } else if ("simulate".equals(action)) {
                // --- Phase 2: 模拟支付完成（由 processing.jsp 自动触发） ---
                String orderIdStr = req.getParameter("orderId");
                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "订单ID不能为空");
                    resp.sendRedirect(req.getContextPath() + "/shop/order");
                    return;
                }

                int orderId = Integer.parseInt(orderIdStr);
                Order order = orderDao.getOrderById(orderId);

                if (order == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
                    return;
                }
                if (order.getMemberId() != memberId) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权操作此订单");
                    return;
                }

                // 应用层锁：与 OrderServlet.cancel 互斥，防库存双重扣减
                boolean statusChanged = false;
                ReentrantLock simLock = OrderLockManager.getLock(orderId);
                simLock.lock();
                try {
                    // #28 修复：simulate 事务 try-catch 包好，失败回滚 + 错误页
                    Connection simConn = null;
                    try {
                        simConn = DBUtil.getConnection();
                        simConn.setAutoCommit(false);
                        // 防止非"支付中"状态被重复触发
                        int updated = orderDao.updateOrderStatusIfCurrent(simConn, orderId, "支付中", "已付款");
                        if (updated == 0) {
                            // 状态已经不是"支付中"，说明已完成或已取消，不再重复处理
                            simConn.rollback();
                            statusChanged = false;
                        } else {
                            // 安全更新：支付成功仅允许从 ["待支付","支付中"] 切换到 "已支付"（白名单由 DAO 强制）
                            transactionDao.updateStatusByOrderId(simConn, orderId, "已支付");
                            simConn.commit();
                            statusChanged = true;
                        }
                    } catch (Exception innerEx) {
                        if (simConn != null) {
                            try { simConn.rollback(); } catch (SQLException ignored) {}
                        }
                        java.util.logging.Logger.getLogger(getClass().getName())
                            .log(java.util.logging.Level.SEVERE, "模拟支付事务失败", innerEx);
                        req.setAttribute("errorMsg", "支付失败，请稍后重试");
                        req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
                        return;
                    } finally {
                        if (simConn != null) {
                            try { simConn.setAutoCommit(true); } catch (SQLException ignored) {}
                            try { simConn.close(); } catch (SQLException ignored) {}
                        }
                    }
                } finally {
                    simLock.unlock();
                }

                // 锁外重读最新订单给页面
                order = orderDao.getOrderById(orderId);
                req.setAttribute("order", order);
                if (statusChanged) {
                    req.setAttribute("successMsg", "支付成功！订单编号：" + orderId);
                }
                req.getRequestDispatcher("/views/shop/payment.jsp").forward(req, resp);

            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/order");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "支付操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}