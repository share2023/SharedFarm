package com.sharedfarm.servlet;

import com.sharedfarm.dao.FarmingRecordDao;
import com.sharedfarm.entity.FarmingRecord;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/farming/records")
public class FarmingRecordListServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private FarmingRecordDao recordDao = new FarmingRecordDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            HttpSession session = req.getSession();
            Object memberIdObj = session.getAttribute("memberId");
            if (memberIdObj == null) {
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }
        int memberId = (Integer) memberIdObj;

            List<FarmingRecord> recordList = recordDao.getRecordsByMemberId(memberId);
            req.setAttribute("recordList", recordList);
            req.getRequestDispatcher("/views/farming/farming_records.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载耕种记录失败", e);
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

        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            try {
                String recordIdStr = req.getParameter("recordId");
                if (recordIdStr != null && !recordIdStr.trim().isEmpty()) {
                    int recordId = Integer.parseInt(recordIdStr);
                    String role = (String) session.getAttribute("role");

                    // 非管理员只能删除自己的记录（admin/superadmin 可删任何）
                    if (!(RoleUtil.isAdmin(role) || RoleUtil.isSuperAdmin(role))) {
                        FarmingRecord record = recordDao.getRecordById(recordId);
                        if (record == null || record.getMemberId() != (Integer) memberIdObj) {
                            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限删除此记录");
                            return;
                        }
                    }
                    recordDao.deleteRecord(recordId);
                    session.setAttribute("successMsg", "耕种记录已删除");
                }
            } catch (Exception e) {
                java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "删除耕种记录失败", e);
                session.setAttribute("errorMsg", "操作失败，请稍后重试");
            }
        }

        resp.sendRedirect(req.getContextPath() + "/farming/records");
    }
}
