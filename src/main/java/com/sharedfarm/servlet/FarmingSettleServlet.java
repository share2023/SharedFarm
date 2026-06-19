package com.sharedfarm.servlet;

import com.sharedfarm.dao.FarmingRecordDao;
import com.sharedfarm.dao.PaymentTransactionDao;
import com.sharedfarm.entity.FarmingRecord;
import com.sharedfarm.entity.PaymentTransaction;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * 耕种退押/结清 Servlet（#76）
 * URL: /operator/farming/settle
 * 仅 admin / superadmin 可访问。
 * 行为：
 *  1. 校验申请已通过
 *  2. 乐观锁将 deposit.status 从"已下单"切到"已结清"
 *  3. 写一条 N'退押' 流水（不实际退款，演示项目简化）
 */
@WebServlet("/operator/farming/settle")
public class FarmingSettleServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private FarmingRecordDao recordDao = new FarmingRecordDao();
    private PaymentTransactionDao paymentTransactionDao = new PaymentTransactionDao();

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
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限");
            return;
        }

        String recordIdStr = req.getParameter("recordId");
        if (recordIdStr == null || recordIdStr.trim().isEmpty()) {
            session.setAttribute("errorMsg", "记录ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
            return;
        }

        int recordId;
        try {
            recordId = Integer.parseInt(recordIdStr);
        } catch (NumberFormatException nfe) {
            session.setAttribute("errorMsg", "记录ID非法");
            resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
            return;
        }

        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            FarmingRecord rec = recordDao.getRecordById(recordId, conn);
            if (rec == null) {
                conn.rollback();
                session.setAttribute("errorMsg", "耕种记录不存在");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }
            if (!"已通过".equals(rec.getApprovalStatus())) {
                conn.rollback();
                session.setAttribute("errorMsg", "只有已通过的耕种申请才能结清押金");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }

            // 1. 乐观锁：仅 deposit_status='已下单' 时切到'已结清'
            int n = recordDao.forceSettleDeposit(conn, recordId);
            if (n == 0) {
                conn.rollback();
                session.setAttribute("errorMsg", "押金状态不是'已下单'，可能已结清或未迁移 deposit_status 列");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }

            // 2. 写退押流水（type=N'退押', status=N'已结清'）
            PaymentTransaction pt = new PaymentTransaction();
            pt.setOrderId(recordId);   // order_id 列复用为业务外键（FARMING_DEPOSIT 同 recordId）
            pt.setMemberId(rec.getMemberId());
            pt.setType("退押");
            pt.setAmount(rec.getDeposit() == null ? java.math.BigDecimal.ZERO : rec.getDeposit());
            pt.setPaymentMethod(null);
            pt.setStatus("已结清");
            pt.setRemark("FARMING_DEPOSIT_REFUND:" + recordId);
            paymentTransactionDao.insert(conn, pt);

            conn.commit();
            session.setAttribute("flashMsg", "耕种 #" + recordId + " 押金已结清（演示项目，不做实际退款）");

        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName())
                .log(java.util.logging.Level.SEVERE, "押金结清失败", e);
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            session.setAttribute("errorMsg", "操作失败：" + e.getMessage());
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {}
            }
        }
        resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
    }
}
