package com.sharedfarm.servlet;

import com.sharedfarm.dao.PaymentTransactionDao;
import com.sharedfarm.entity.PaymentTransaction;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/operator/withdrawal")
public class WithdrawalServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String TYPE_WITHDRAWAL = "withdrawal";
    private PaymentTransactionDao transactionDao = new PaymentTransactionDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        try {
            List<PaymentTransaction> withdrawalList = transactionDao.getAllTransactions();
            withdrawalList.removeIf(t -> !TYPE_WITHDRAWAL.equals(t.getType()));
            req.setAttribute("withdrawalList", withdrawalList);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "提现列表查询失败", e);
            req.setAttribute("withdrawalList", java.util.Collections.emptyList());
        }
        req.getRequestDispatcher("/views/operator/withdrawal_approve.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        HttpSession session = req.getSession();
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        String action = req.getParameter("action");
        String withdrawalId = req.getParameter("withdrawalId");
        try {
            if ("apply".equals(action)) {
                // 修复 #9：管理员/超管不能发起提现申请（避免运营账号资金滥用）
                if (RoleUtil.isAdminOrAbove(role)) {
                    req.getSession().setAttribute("errorMsg", "管理员账号不能申请提现");
                    resp.sendRedirect(req.getContextPath() + "/operator/withdrawal");
                    return;
                }

                // IDOR 防护：忽略客户端 memberId，强制从 session 取当前用户
                Object applyMemberIdObj = session.getAttribute("memberId");
                if (applyMemberIdObj == null) {
                    resp.sendRedirect(req.getContextPath() + "/member/login");
                    return;
                }
                int memberId = (Integer) applyMemberIdObj;

                // 修复 #6：提现金额校验（下限 > 0，上限 ≤ 100000）+ 数字格式异常捕获
                BigDecimal amount;
                String amountStr = req.getParameter("amount");
                try {
                    if (amountStr == null || amountStr.trim().isEmpty()) {
                        throw new NumberFormatException("金额为空");
                    }
                    amount = new BigDecimal(amountStr.trim());
                } catch (NumberFormatException nfe) {
                    req.getSession().setAttribute("errorMsg", "提现金额格式错误，请输入合法的数字");
                    resp.sendRedirect(req.getContextPath() + "/operator/withdrawal");
                    return;
                }
                if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                    req.getSession().setAttribute("errorMsg", "提现金额必须大于 0");
                    resp.sendRedirect(req.getContextPath() + "/operator/withdrawal");
                    return;
                }
                BigDecimal MAX_WITHDRAWAL = new BigDecimal("100000");
                if (amount.compareTo(MAX_WITHDRAWAL) > 0) {
                    req.getSession().setAttribute("errorMsg", "单笔提现金额不能超过 100000 元");
                    resp.sendRedirect(req.getContextPath() + "/operator/withdrawal");
                    return;
                }

                PaymentTransaction t = new PaymentTransaction();
                t.setMemberId(memberId);
                t.setType(TYPE_WITHDRAWAL);
                t.setAmount(amount);
                t.setStatus("待处理");
                t.setRemark("member withdrawal application");
                transactionDao.addTransaction(t);
                req.getSession().setAttribute("flashMsg", "提现申请已提交");
            } else if ("approve".equals(action)) {
                // 修复 #2：使用乐观锁，仅当 status='待处理' 时才能置为"已完成"，防止重复审批
                int affected = transactionDao.updateStatusIfCurrent(parseInt(withdrawalId), "待处理", "已完成");
                if (affected == 0) {
                    req.getSession().setAttribute("errorMsg", "该申请已被处理或状态不允许");
                } else {
                    req.getSession().setAttribute("flashMsg", "提现申请 " + withdrawalId + " 已批准");
                }
            } else if ("reject".equals(action)) {
                int affected = transactionDao.updateStatusIfCurrent(parseInt(withdrawalId), "待处理", "已拒绝");
                if (affected == 0) {
                    req.getSession().setAttribute("errorMsg", "该申请已被处理或状态不允许");
                } else {
                    req.getSession().setAttribute("flashMsg", "提现申请 " + withdrawalId + " 已拒绝");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/operator/withdrawal");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "提现申请失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }

    private static int parseInt(String s) {
        return (s == null || s.isEmpty()) ? 0 : Integer.parseInt(s);
    }
}