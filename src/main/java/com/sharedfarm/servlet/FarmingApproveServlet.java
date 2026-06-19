package com.sharedfarm.servlet;

import com.sharedfarm.dao.ApprovalRecordDao;
import com.sharedfarm.dao.FarmingRecordDao;
import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.entity.ApprovalRecord;
import com.sharedfarm.entity.FarmingRecord;
import com.sharedfarm.entity.Member;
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
import java.util.List;

@WebServlet("/operator/farming/approve")
public class FarmingApproveServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private FarmingRecordDao farmingRecordDao = new FarmingRecordDao();
    private PlotDao plotDao = new PlotDao();
    private ApprovalRecordDao approvalRecordDao = new ApprovalRecordDao();
    private MemberDao memberDao = new MemberDao();
    private com.sharedfarm.dao.PaymentTransactionDao paymentTransactionDao = new com.sharedfarm.dao.PaymentTransactionDao();

    // #55: 取会员姓名 + 手机后 4 位（缺失字段容错）
    private void populateMemberInfo(FarmingRecord r) {
        try {
            Member m = memberDao.getNameAndPhoneById(r.getMemberId());
            if (m != null) {
                r.setMemberName(m.getRealName());
                String phone = m.getPhone();
                if (phone != null && phone.length() >= 4) {
                    r.setPhoneLast4(phone.substring(phone.length() - 4));
                }
            }
        } catch (SQLException ignored) {
            // 静默：单条记录取不到不影响列表渲染
        }
    }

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
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/shop/products");
            return;
        }

        try {
            List<FarmingRecord> allRecords = farmingRecordDao.getAllRecords();

            java.util.List<FarmingRecord> pendingList = new java.util.ArrayList<>();
            java.util.List<FarmingRecord> approvedList = new java.util.ArrayList<>();
            java.util.List<FarmingRecord> rejectedList = new java.util.ArrayList<>();

            for (FarmingRecord record : allRecords) {
                populateMemberInfo(record);
                String status = record.getApprovalStatus();
                if ("待审批".equals(status)) {
                    pendingList.add(record);
                } else if ("已通过".equals(status)) {
                    approvedList.add(record);
                } else if ("已拒绝".equals(status)) {
                    rejectedList.add(record);
                }
            }

            req.setAttribute("pendingList", pendingList);
            req.setAttribute("approvedList", approvedList);
            req.setAttribute("rejectedList", rejectedList);
            req.getRequestDispatcher("/views/operator/farming_approve.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载耕种审批列表失败", e);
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
        String role = (String) session.getAttribute("role");
        if (!RoleUtil.isAdminOrAbove(role)) {
            resp.sendRedirect(req.getContextPath() + "/shop/products");
            return;
        }

        String action = req.getParameter("action");
        Connection conn = null;
        try {
            int recordId = Integer.parseInt(req.getParameter("recordId"));

            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            FarmingRecord record = farmingRecordDao.getRecordById(recordId, conn);

            if (record == null) {
                session.setAttribute("errorMsg", "申请记录不存在");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }

            int adminId = (Integer) memberIdObj;
            String comment = req.getParameter("comment");
            if (comment == null) comment = "";

            // #30: 提交人与审批人不能为同一人（superadmin 兜底不受限）
            if (!"superadmin".equals(role) && record.getMemberId() == adminId) {
                if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                session.setAttribute("errorMsg", "不能审批自己的申请");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }

            // 修复 #P1-3: 拒绝必须填写至少 5 字理由
            if ("reject".equals(action) && (comment == null || comment.trim().length() < 5)) {
                if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                session.setAttribute("errorMsg", "请填写至少 5 字拒绝理由");
                resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                return;
            }

            if ("approve".equals(action)) {
                // #31: 一地块最多一笔"已通过"耕种申请；存在则拒绝本次审批
                int approvedCount = farmingRecordDao.countApprovedByPlotId(conn, record.getPlotId());
                if (approvedCount > 0) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("errorMsg", "该地块已被其他申请占用");
                    resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                    return;
                }

                int updated = farmingRecordDao.updateApprovalStatusIfPending(conn, recordId, "已通过");
                if (updated == 0) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("flashMsg", "该申请已被处理");
                    resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                    return;
                }
                // 申请已通过，reserved 标志已无意义，清除以便 UI 不再展示"已申请"
                farmingRecordDao.clearReservedIfFinal(conn, recordId);
                // #31 进一步：原子占位（仅当 plot.status = 空闲 时才置占用）
                boolean occupied = plotDao.tryOccupyPlot(conn, record.getPlotId());
                if (!occupied) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("errorMsg", "地块已被其他申请占用，无法通过");
                    resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                    return;
                }

                ApprovalRecord ar = new ApprovalRecord();
                ar.setBusinessType("FARMING");
                ar.setBusinessId(recordId);
                ar.setMemberId(record.getMemberId());
                ar.setStatus("已通过");
                ar.setCurrentStep("管理员终审");
                ar.setApproverId(adminId);
                ar.setApproverComment(comment);
                approvalRecordDao.addRecord(ar, conn);

                // #76 押金状态：申请通过后置为"已下单"（业务规则：deposit.status 保持 N'已下单'）
                try {
                    farmingRecordDao.updateDepositStatusIfCurrent(conn, recordId, "已下单");
                } catch (SQLException ex) {
                    // 列不存在时静默退化（旧库）
                    java.util.logging.Logger.getLogger(getClass().getName())
                        .log(java.util.logging.Level.WARNING, "deposit_status 列不存在，跳过", ex);
                }

                conn.commit();
                session.setAttribute("flashMsg", "耕种申请已通过，地块状态已更新为占用");

            } else if ("reject".equals(action)) {
                int updated = farmingRecordDao.updateApprovalStatusIfPending(conn, recordId, "已拒绝");
                if (updated == 0) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("flashMsg", "该申请已被处理");
                    resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");
                    return;
                }
                // 释放 reserved 占位标志（#14 修复），让其他会员可继续申请该地块
                farmingRecordDao.clearReservedIfFinal(conn, recordId);
                // #29: 乐观锁释放地块——仅当 plot 当前状态为"占用"时才回退到"空闲"
                int released = plotDao.updatePlotStatusIfCurrent(conn, record.getPlotId(), "占用", "空闲");
                if (released == 0) {
                    // 地块状态已变更（可能已被其他流程或人工干预），跳过回退但仍记录拒绝
                    java.util.logging.Logger.getLogger(getClass().getName())
                        .log(java.util.logging.Level.WARNING, "reject: 地块 {0} 状态非占用，跳过回退", record.getPlotId());
                    session.setAttribute("errorMsg", "地块状态已变更，跳过");
                }

                ApprovalRecord ar = new ApprovalRecord();
                ar.setBusinessType("FARMING");
                ar.setBusinessId(recordId);
                ar.setMemberId(record.getMemberId());
                ar.setStatus("已拒绝");
                ar.setCurrentStep("管理员终审");
                ar.setApproverId(adminId);
                ar.setApproverComment(comment);
                approvalRecordDao.addRecord(ar, conn);

                conn.commit();
                session.setAttribute("flashMsg", "耕种申请已拒绝，地块已释放为空闲");
            }

            resp.sendRedirect(req.getContextPath() + "/operator/farming/approve");

        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "耕种审批操作失败", e);
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {}
            }
        }
    }
}