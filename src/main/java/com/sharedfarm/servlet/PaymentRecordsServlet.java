package com.sharedfarm.servlet;

import com.sharedfarm.dao.PaymentTransactionDao;
import com.sharedfarm.entity.PaymentTransaction;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/operator/payment/records")
public class PaymentRecordsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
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
            List<PaymentTransaction> transactions;
            String action = req.getParameter("action");
            if ("search".equals(action)) {
                String type = req.getParameter("type");
                String startDate = req.getParameter("startDate");
                String endDate = req.getParameter("endDate");
                String username = req.getParameter("username");
                transactions = transactionDao.searchTransactions(type, startDate, endDate, username);
            } else {
                transactions = transactionDao.getAllTransactions();
            }
            req.setAttribute("transactions", transactions);
            req.getRequestDispatcher("/views/operator/payment_records.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载资金流水失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}