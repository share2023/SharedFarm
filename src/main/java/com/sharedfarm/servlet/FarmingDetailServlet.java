package com.sharedfarm.servlet;

import com.sharedfarm.dao.*;
import com.sharedfarm.entity.*;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/farming/detail")
public class FarmingDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private FarmingRecordDao recordDao = new FarmingRecordDao();
    private PlotDao plotDao = new PlotDao();
    private FarmingCropDetailDao detailDao = new FarmingCropDetailDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String recordIdStr = req.getParameter("recordId");
            if (recordIdStr == null || recordIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/farming/records");
                return;
            }
            int recordId = Integer.parseInt(recordIdStr);

            FarmingRecord record = recordDao.getRecordById(recordId);
            if (record == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "耕种记录不存在");
                return;
            }

            // IDOR 防护：只有申请人本人、admin、superadmin 可以查看
            HttpSession session = req.getSession();
            Object memberIdObj = session.getAttribute("memberId");
            int sessionMemberId = (memberIdObj instanceof Integer) ? (Integer) memberIdObj : 0;
            String role = (String) session.getAttribute("role");
            if (record.getMemberId() != sessionMemberId && !RoleUtil.isAdminOrAbove(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看他人耕种记录");
                return;
            }

            Plot plot = plotDao.getPlotById(record.getPlotId());
            List<FarmingCropDetail> details = detailDao.getDetailsByRecordId(recordId);

            // #76 押金状态：单独读 deposit_status（列可能后加），缺省置为"已下单"
            String depositStatus = "已下单";
            try (Connection conn = com.sharedfarm.util.DBUtil.getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                     "SELECT ISNULL(deposit_status, N'已下单') AS ds FROM farming_record WHERE record_id = ?")) {
                ps.setInt(1, recordId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String s = rs.getString("ds");
                        if (s != null && !s.isEmpty()) depositStatus = s;
                    }
                }
            } catch (SQLException dsEx) {
                String msg = dsEx.getMessage();
                if (msg != null && (msg.contains("Invalid column name") || msg.contains("deposit_status"))) {
                    // 未迁移 deposit_status 列：保持默认"已下单"
                } else {
                    java.util.logging.Logger.getLogger(getClass().getName())
                        .log(java.util.logging.Level.WARNING, "读取 deposit_status 失败", dsEx);
                }
            }
            record.setDepositStatus(depositStatus);

            req.setAttribute("record", record);
            req.setAttribute("plot", plot);
            req.setAttribute("details", details);
            req.getRequestDispatcher("/views/farming/farming_detail.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载耕种详情失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        doGet(req, resp);
    }
}
