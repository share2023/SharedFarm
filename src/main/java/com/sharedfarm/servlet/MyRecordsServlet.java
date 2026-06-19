package com.sharedfarm.servlet;

import com.sharedfarm.dao.*;
import com.sharedfarm.entity.*;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/farming/my-records")
public class MyRecordsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private OrderDao orderDao = new OrderDao();
    private FarmingRecordDao farmingRecordDao = new FarmingRecordDao();
    private AdoptionDao adoptionDao = new AdoptionDao();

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

        try {
            // Load all records for the tabs
            List<Order> orderList = orderDao.getOrdersByMemberId(memberId);
            List<FarmingRecord> farmingList = farmingRecordDao.getRecordsByMemberId(memberId);
            List<AdoptionRecord> adoptionList = adoptionDao.getRecordsByMemberId(memberId);

            req.setAttribute("orderList", orderList);
            req.setAttribute("farmingList", farmingList);
            req.setAttribute("adoptionList", adoptionList);

            // Stats counts
            req.setAttribute("orderCount", orderList.size());
            req.setAttribute("farmingCount", farmingList.size());
            req.setAttribute("adoptionCount", adoptionList.size());

            // Flash messages
            if (session.getAttribute("successMsg") != null) {
                req.setAttribute("successMsg", session.getAttribute("successMsg"));
                session.removeAttribute("successMsg");
            }
            if (session.getAttribute("errorMsg") != null) {
                req.setAttribute("errorMsg", session.getAttribute("errorMsg"));
                session.removeAttribute("errorMsg");
            }

            req.getRequestDispatcher("/views/farming/my_records.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载我的记录失败", e);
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
        int memberId = (Integer) memberIdObj;
        String role = (String) session.getAttribute("role");

        String action = req.getParameter("action");
        if (action == null) action = "";

        try {
            if ("deleteFarming".equals(action)) {
                String recordIdStr = req.getParameter("recordId");
                if (recordIdStr != null && !recordIdStr.trim().isEmpty()) {
                    int recordId = Integer.parseInt(recordIdStr);
                    if (!(RoleUtil.isAdmin(role) || RoleUtil.isSuperAdmin(role))) {
                        FarmingRecord record = farmingRecordDao.getRecordById(recordId);
                        if (record == null || record.getMemberId() != memberId) {
                            session.setAttribute("errorMsg", "无权限删除此记录");
                            resp.sendRedirect(req.getContextPath() + "/farming/my-records");
                            return;
                        }
                    }
                    farmingRecordDao.deleteRecord(recordId);
                    session.setAttribute("successMsg", "耕种记录已删除");
                }
            } else if ("deleteAdoption".equals(action)) {
                String recordIdStr = req.getParameter("recordId");
                if (recordIdStr != null && !recordIdStr.trim().isEmpty()) {
                    int recordId = Integer.parseInt(recordIdStr);
                    if (!(RoleUtil.isAdmin(role) || RoleUtil.isSuperAdmin(role))) {
                        AdoptionRecord record = adoptionDao.getRecordById(recordId);
                        if (record == null || record.getMemberId() != memberId) {
                            session.setAttribute("errorMsg", "无权限删除此记录");
                            resp.sendRedirect(req.getContextPath() + "/farming/my-records");
                            return;
                        }
                    }
                    adoptionDao.deleteRecord(recordId);
                    session.setAttribute("successMsg", "认养记录已删除");
                }
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "删除认养记录失败", e);
            session.setAttribute("errorMsg", "操作失败，请稍后重试");
        }

        resp.sendRedirect(req.getContextPath() + "/farming/my-records");
    }
}