package com.sharedfarm.servlet;

import com.sharedfarm.dao.AdoptionDao;
import com.sharedfarm.dao.ApprovalRecordDao;
import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.AdoptionRecord;
import com.sharedfarm.entity.ApprovalRecord;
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

@WebServlet("/operator/adoption/approve")
public class AdoptionApproveServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private AdoptionDao adoptionDao = new AdoptionDao();
    private ApprovalRecordDao approvalRecordDao = new ApprovalRecordDao();
    private MemberDao memberDao = new MemberDao();

    // #55: 取会员姓名 + 手机后 4 位
    private void populateMemberInfo(AdoptionRecord r) {
        try {
            Member m = memberDao.getNameAndPhoneById(r.getMemberId());
            if (m != null) {
                r.setMemberName(m.getRealName());
                String phone = m.getPhone();
                if (phone != null && phone.length() >= 4) {
                    r.setPhoneLast4(phone.substring(phone.length() - 4));
                }
            }
        } catch (SQLException ignored) {}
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
            // #37：分桶查询，避免拉全表在内存里分桶。利用 ix_adoption_status_date 索引。
            java.util.List<AdoptionRecord> pendingList = adoptionDao.getRecordsByStatus("待审批");
            java.util.List<AdoptionRecord> approvedList = adoptionDao.getRecordsByStatus("已通过");
            java.util.List<AdoptionRecord> rejectedList = adoptionDao.getRecordsByStatus("已拒绝");

            // #55: 为每条记录补会员姓名/手机后 4 位
            for (AdoptionRecord r : pendingList) populateMemberInfo(r);
            for (AdoptionRecord r : approvedList) populateMemberInfo(r);
            for (AdoptionRecord r : rejectedList) populateMemberInfo(r);

            req.setAttribute("pendingList", pendingList);
            req.setAttribute("approvedList", approvedList);
            req.setAttribute("rejectedList", rejectedList);
            req.getRequestDispatcher("/views/operator/adoption_approve.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载认养审批列表失败", e);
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

            AdoptionRecord record = adoptionDao.getRecordById(recordId);

            if (record == null) {
                session.setAttribute("errorMsg", "认养记录不存在");
                resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");
                return;
            }

            int adminId = (Integer) memberIdObj;
            String comment = req.getParameter("comment");
            if (comment == null) comment = "";

            // #30: 提交人与审批人不能为同一人（superadmin 兜底不受限）
            if (!"superadmin".equals(role) && record.getMemberId() == adminId) {
                if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                session.setAttribute("errorMsg", "不能审批自己的申请");
                resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");
                return;
            }

            // 修复 #P1-2: 拒绝必须填写至少 5 字理由
            if ("reject".equals(action) && (comment == null || comment.trim().length() < 5)) {
                if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                session.setAttribute("errorMsg", "请填写至少 5 字拒绝理由");
                resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");
                return;
            }

            if ("approve".equals(action)) {
                int updated = adoptionDao.updateApprovalStatusIfPending(conn, recordId, "已通过");
                if (updated == 0) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("flashMsg", "该申请已被处理");
                    resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");
                    return;
                }

                // 库存已在申请阶段预占（AdoptionServlet.apply -> tryDecrementStock），
                // 此处不再重复扣减，避免双重扣减导致超卖。

                ApprovalRecord ar = new ApprovalRecord();
                ar.setBusinessType("ADOPTION");
                ar.setBusinessId(recordId);
                ar.setMemberId(record.getMemberId());
                ar.setStatus("已通过");
                ar.setCurrentStep("管理员终审");
                ar.setApproverId(adminId);
                ar.setApproverComment(comment);
                approvalRecordDao.addRecord(ar, conn);

                conn.commit();
                session.setAttribute("flashMsg", "认养申请已通过");

            } else if ("reject".equals(action)) {
                int updated = adoptionDao.updateApprovalStatusIfPending(conn, recordId, "已拒绝");
                if (updated == 0) {
                    if (conn != null) { try { conn.rollback(); } catch (SQLException ignored) {} }
                    session.setAttribute("flashMsg", "该申请已被处理");
                    resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");
                    return;
                }
                // 拒绝：恢复库存。WHERE 条件确保只对真正处于"已拒绝"状态的认养记录恢复一次，避免叠加
                adoptionDao.unlockStock(conn, recordId, record.getResourceId(), record.getQuantity());

                ApprovalRecord ar = new ApprovalRecord();
                ar.setBusinessType("ADOPTION");
                ar.setBusinessId(recordId);
                ar.setMemberId(record.getMemberId());
                ar.setStatus("已拒绝");
                ar.setCurrentStep("管理员终审");
                ar.setApproverId(adminId);
                ar.setApproverComment(comment);
                approvalRecordDao.addRecord(ar, conn);

                conn.commit();
                session.setAttribute("flashMsg", "认养申请已拒绝，库存已解锁");
            }

            resp.sendRedirect(req.getContextPath() + "/operator/adoption/approve");

        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "认养审批操作失败", e);
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); } catch (SQLException ignored) {}
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }
}