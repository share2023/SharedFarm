package com.sharedfarm.servlet;

import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.RefundDao;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.RefundRequest;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.sharedfarm.util.TransactionTemplate;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/shop/refund")
public class RefundServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private RefundDao refundDao = new RefundDao();
    private OrderDao orderDao = new OrderDao();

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
        String role = (String) session.getAttribute("role");

        String action = req.getParameter("action");

        try {
            // admin 查看所有退款
            if ("detail".equals(action)) {
                String refundIdStr = req.getParameter("refundId");
                if (refundIdStr == null || refundIdStr.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/shop/refund");
                    return;
                }
                int refundId = Integer.parseInt(refundIdStr);
                RefundRequest refund = refundDao.getRefundById(refundId);
                if (refund == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "退款申请不存在");
                    return;
                }
                // IDOR 防护：只有退款人本人、admin、superadmin 可以查看
                if (refund.getMemberId() != memberId && !RoleUtil.isAdminOrAbove(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看他人退款申请");
                    return;
                }
                req.setAttribute("refund", refund);
                req.getRequestDispatcher("/views/shop/refund_detail.jsp").forward(req, resp);
            } else if ("pending".equals(action) && RoleUtil.isAdminOrAbove(role)) {
                // admin 查看待处理退款
                List<RefundRequest> list = refundDao.getPendingRefunds();
                req.setAttribute("refundList", list);
                req.setAttribute("isAdminView", true);
                req.setAttribute("prefillOrder", loadPrefillOrder(req, role, memberId));
                req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
            } else {
                // 会员查看自己的退款
                if (memberId == 0) {
                    resp.sendRedirect(req.getContextPath() + "/member/login");
                    return;
                }
                List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                req.setAttribute("refundList", list);
                req.setAttribute("isAdminView", false);
                req.setAttribute("prefillOrder", loadPrefillOrder(req, role, memberId));
                // #48 加载该会员可申请退款的订单（下拉选项源）
                try {
                    List<Order> refundable = orderDao.getRefundableOrdersByMemberId(memberId);
                    java.util.Map<Integer, BigDecimal> refundableRemaining = new java.util.HashMap<>();
                    for (Order o : refundable) {
                        BigDecimal refunded = refundDao.getApprovedRefundsTotalByOrderId(o.getOrderId());
                        if (refunded == null) refunded = BigDecimal.ZERO;
                        BigDecimal remaining = o.getTotalAmount().subtract(refunded);
                        if (remaining.compareTo(BigDecimal.ZERO) > 0) {
                            refundableRemaining.put(o.getOrderId(), remaining);
                        }
                    }
                    req.setAttribute("refundableOrders", refundable);
                    req.setAttribute("refundableRemaining", refundableRemaining);
                } catch (Exception ex) {
                    java.util.logging.Logger.getLogger(getClass().getName())
                        .log(java.util.logging.Level.WARNING, "加载可退款订单失败", ex);
                }
                req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载退款申请失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 若 URL 带 ?orderId=xxx，加载该订单并以 prefillOrder 暴露给 JSP。
     * 非空订单需归当前 memberId 所有（admin 不限），用于在退款 modal 预填订单号 + 展示订单总额。
     */
    private Order loadPrefillOrder(HttpServletRequest req, String role, int memberId) {
        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            return null;
        }
        int orderId;
        try {
            orderId = Integer.parseInt(orderIdStr.trim());
        } catch (NumberFormatException e) {
            return null;
        }
        try {
            Order order = orderDao.getOrderById(orderId);
            if (order == null) return null;
            // IDOR 防护：非 admin 只能加载自己的订单
            if (!RoleUtil.isAdminOrAbove(role) && order.getMemberId() != memberId) {
                return null;
            }
            return order;
        } catch (Exception e) {
            return null;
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
        String role = (String) session.getAttribute("role");

        String action = req.getParameter("action");

        try {
            if ("apply".equals(action)) {
                // 买家发起退款申请
                String orderIdStr = req.getParameter("orderId");
                String reason = req.getParameter("reason");
                String refundAmountStr = req.getParameter("refundAmount");

                if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "请选择要退款的订单");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }
                if (reason == null || reason.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "请填写退款原因");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                int orderId = Integer.parseInt(orderIdStr);
                Order order = orderDao.getOrderById(orderId);
                if (order == null) {
                    req.setAttribute("errorMsg", "订单不存在");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }
                if (order.getMemberId() != memberId) {
                    req.setAttribute("errorMsg", "无权操作此订单");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                // 业务规则：仅"已付款 / 已发货 / 已完成"订单允许发起退款
                String orderStatus = order.getStatus();
                if (!"已付款".equals(orderStatus) && !"已发货".equals(orderStatus) && !"已完成".equals(orderStatus)) {
                    req.setAttribute("errorMsg", "仅已付款/已发货/已完成订单可申请退款（当前状态：" + orderStatus + "）");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                // 退款金额：接受表单参数（支持部分退款）。默认/缺省 = 订单全额。
                BigDecimal refundAmount;
                if (refundAmountStr == null || refundAmountStr.trim().isEmpty()) {
                    refundAmount = order.getTotalAmount();
                } else {
                    try {
                        refundAmount = new BigDecimal(refundAmountStr.trim());
                    } catch (NumberFormatException nfe) {
                        req.setAttribute("errorMsg", "退款金额必须为有效数字");
                        List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                        req.setAttribute("refundList", list);
                        req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                        return;
                    }
                    if (refundAmount.compareTo(BigDecimal.ZERO) <= 0
                            || refundAmount.compareTo(order.getTotalAmount()) > 0) {
                        req.setAttribute("errorMsg", "退款金额必须在 0 到 " + order.getTotalAmount() + " 之间");
                        List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                        req.setAttribute("refundList", list);
                        req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                        return;
                    }
                }

                // 业务规则：同一订单累计已退款金额（含已退款/已通过审批）+ 本次申请 <= 订单总额
                BigDecimal alreadyRefunded = refundDao.getApprovedRefundsTotalByOrderId(orderId);
                if (alreadyRefunded == null) alreadyRefunded = BigDecimal.ZERO;
                if (alreadyRefunded.add(refundAmount).compareTo(order.getTotalAmount()) > 0) {
                    BigDecimal remaining = order.getTotalAmount().subtract(alreadyRefunded);
                    String msg = "退款金额超出剩余可退额度（已退 " + alreadyRefunded
                            + "，本次最多可退 " + remaining + "）";
                    req.setAttribute("errorMsg", msg);
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                // 业务规则：同一订单同时只能有一条"待处理"退款申请
                if (refundDao.existsPendingRefundForOrder(orderId)) {
                    req.setAttribute("errorMsg", "该订单已有待处理的退款申请，请等待处理完成");
                    List<RefundRequest> list = refundDao.getRefundsByMemberId(memberId);
                    req.setAttribute("refundList", list);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                RefundRequest refund = new RefundRequest();
                refund.setOrderId(orderId);
                refund.setMemberId(memberId);
                refund.setRefundAmount(refundAmount);
                refund.setReason(reason.trim());

                // #73 退款原路返回：查找该订单最早的"已支付"流水
                try {
                    com.sharedfarm.dao.PaymentTransactionDao ptDao = new com.sharedfarm.dao.PaymentTransactionDao();
                    com.sharedfarm.entity.PaymentTransaction original = ptDao.getByOrderIdAndStatus(orderId, "已支付");
                    if (original != null) {
                        refund.setOriginalPaymentMethod(original.getPaymentMethod());
                        refund.setOriginalTransactionId(original.getTransactionId());
                    }
                } catch (Exception lookupEx) {
                    // 查找原路返回信息失败不影响退款申请主流程
                    java.util.logging.Logger.getLogger(getClass().getName())
                        .log(java.util.logging.Level.WARNING, "查找原路支付流水失败", lookupEx);
                }

                int refundId = refundDao.addRefundRequest(refund);
                req.getSession().setAttribute("flashMsg", "退款申请提交成功，退款单号：" + refundId);
                resp.sendRedirect(req.getContextPath() + "/shop/refund");

            } else if ("process".equals(action)) {
                // admin 处理退款
                if (!RoleUtil.isAdminOrAbove(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限操作");
                    return;
                }
                String refundIdStr = req.getParameter("refundId");
                String status = req.getParameter("status");

                if (refundIdStr == null || refundIdStr.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "退款ID不能为空");
                    List<RefundRequest> list = refundDao.getAllRefunds();
                    req.setAttribute("refundList", list);
                    req.setAttribute("isAdminView", true);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }
                if (status == null || (!status.equals("已退款") && !status.equals("已拒绝"))) {
                    req.setAttribute("errorMsg", "请选择正确的处理结果");
                    List<RefundRequest> list = refundDao.getAllRefunds();
                    req.setAttribute("refundList", list);
                    req.setAttribute("isAdminView", true);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                int refundId = Integer.parseInt(refundIdStr);
                Object adminIdObj = session.getAttribute("memberId");
                if (adminIdObj == null) {
                    resp.sendRedirect(req.getContextPath() + "/member/login");
                    return;
                }
                int adminId = (Integer) adminIdObj;

                // 先检查是否已处理，防止重复提交
                RefundRequest existing = refundDao.getRefundById(refundId);
                if (existing == null) {
                    req.setAttribute("errorMsg", "退款申请不存在");
                    List<RefundRequest> list = refundDao.getAllRefunds();
                    req.setAttribute("refundList", list);
                    req.setAttribute("isAdminView", true);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }
                if ("已退款".equals(existing.getStatus()) || "已拒绝".equals(existing.getStatus())) {
                    req.setAttribute("errorMsg", "退款已处理，请勿重复提交");
                    List<RefundRequest> list = refundDao.getAllRefunds();
                    req.setAttribute("refundList", list);
                    req.setAttribute("isAdminView", true);
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }

                // 使用事务：同时更新退款状态和订单状态
                final int fRefundId = refundId;
                final int fAdminId = adminId;
                final int fOrderId = existing.getOrderId();
                final String fStatus = status;
                // 0 = 已被处理（乐观锁未生效），1 = 处理成功；
                // 抛 RuntimeException 表示订单状态不允许退款（事务已回滚）
                int outcome = TransactionTemplate.execute(conn -> {
                    // 乐观锁：仅在 status='待处理' 时更新，0 行表示已被处理
                    int n = refundDao.updateRefundStatus(conn, fRefundId, fStatus, fAdminId);
                    if (n == 0) {
                        return 0;
                    }
                    // 如果批准退款，同步更新订单状态（在同一事务中）。
                    // 允许从"已付款 / 已发货 / 已完成"任一状态改成"已退款"，
                    // 与申请时 (doPost "apply") 允许的状态范围一致。
                    if ("已退款".equals(fStatus)) {
                        int orderUpdated = orderDao.updateOrderStatusIfCurrentIn(
                            conn, fOrderId,
                            new String[] { "已付款", "已发货", "已完成" },
                            "已退款");
                        if (orderUpdated == 0) {
                            throw new IllegalStateException("订单当前状态不在允许退款的范围（已付款/已发货/已完成），无法处理");
                        }
                    }
                    return 1;
                });

                if (outcome == 0) {
                    req.setAttribute("errorMsg", "退款已处理，请勿重复提交");
                    req.getRequestDispatcher("/views/shop/refund.jsp").forward(req, resp);
                    return;
                }
                req.getSession().setAttribute("flashMsg", "退款申请已处理为：" + fStatus);
                resp.sendRedirect(req.getContextPath() + "/shop/refund?action=pending");

            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/refund");
            }
        } catch (IllegalStateException ise) {
            // 退款业务前置条件失败（订单状态不允许退款等），展示真实原因
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.WARNING, "退款业务校验失败", ise);
            req.setAttribute("errorMsg", ise.getMessage() != null ? ise.getMessage() : "退款业务校验失败");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "退款操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}
