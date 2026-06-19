package com.sharedfarm.servlet;

import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.entity.Plot;
import com.sharedfarm.util.RoleUtil;
import com.sharedfarm.util.StatusWhitelists;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/operator/plot/manage")
public class PlotManageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private PlotDao plotDao = new PlotDao();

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
            List<Plot> plotList = plotDao.getAllPlots();
            req.setAttribute("plotList", plotList);
            req.getRequestDispatcher("/views/operator/plot_manage.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载地块管理列表失败", e);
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

        try {
            if ("add".equals(action)) {
                // 修复 #P2-1: 面积/租金范围校验
                String areaRaw = req.getParameter("area");
                String rentRaw = req.getParameter("rentPrice");
                if (areaRaw == null || areaRaw.trim().isEmpty()) {
                    session.setAttribute("errorMsg", "面积不能为空");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                double area;
                BigDecimal rentPrice;
                try {
                    area = Double.parseDouble(areaRaw);
                    rentPrice = new BigDecimal(rentRaw == null || rentRaw.isEmpty() ? "0" : rentRaw);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                if (area <= 0 || area > 1000000) {
                    session.setAttribute("errorMsg", "面积必须在 0-1000000 之间");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                if (rentPrice.compareTo(BigDecimal.ZERO) < 0 || rentPrice.compareTo(new BigDecimal("9999999.99")) > 0) {
                    session.setAttribute("errorMsg", "租金必须在 0-9999999.99 之间");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                String plotStatus = req.getParameter("status");
                if (plotStatus != null && !StatusWhitelists.isValidPlotStatus(plotStatus)) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                Plot p = new Plot();
                p.setPlotName(req.getParameter("plotName"));
                p.setLocation(req.getParameter("location"));
                p.setArea(area);
                p.setSoilType(req.getParameter("soilType"));
                p.setFacilities(req.getParameter("facilities"));
                p.setRentPrice(rentPrice);
                p.setStatus(plotStatus != null ? plotStatus : "空闲");
                p.setFarmId(1);

                plotDao.addPlot(p);
                session.setAttribute("flashMsg", "地块添加成功");

            } else if ("update".equals(action) || "edit".equals(action)) {
                // 修复 #P2-1: 面积/租金范围校验
                String areaRaw = req.getParameter("area");
                String rentRaw = req.getParameter("rentPrice");
                double area;
                BigDecimal rentPrice;
                try {
                    area = Double.parseDouble(areaRaw);
                    rentPrice = new BigDecimal(rentRaw == null || rentRaw.isEmpty() ? "0" : rentRaw);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                if (area <= 0 || area > 1000000) {
                    session.setAttribute("errorMsg", "面积必须在 0-1000000 之间");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                if (rentPrice.compareTo(BigDecimal.ZERO) < 0 || rentPrice.compareTo(new BigDecimal("9999999.99")) > 0) {
                    session.setAttribute("errorMsg", "租金必须在 0-9999999.99 之间");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                Plot p = new Plot();
                int plotId;
                try {
                    plotId = Integer.parseInt(req.getParameter("plotId"));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                p.setPlotId(plotId);
                p.setPlotName(req.getParameter("plotName"));
                p.setLocation(req.getParameter("location"));
                p.setArea(area);
                p.setSoilType(req.getParameter("soilType"));
                p.setFacilities(req.getParameter("facilities"));
                p.setRentPrice(rentPrice);
                String plotStatus = req.getParameter("status");
                if (plotStatus != null && !StatusWhitelists.isValidPlotStatus(plotStatus)) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                p.setStatus(plotStatus);
                p.setFarmId(1);

                plotDao.updatePlot(p);
                session.setAttribute("flashMsg", "地块更新成功");

            } else if ("delete".equals(action)) {
                int plotId;
                try {
                    plotId = Integer.parseInt(req.getParameter("plotId"));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                Plot plot = plotDao.getPlotById(plotId);
                if (plot != null && !"空闲".equals(plot.getStatus())) {
                    session.setAttribute("errorMsg", "只有空闲状态的地块可以删除");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                plotDao.deletePlot(plotId);
                session.setAttribute("flashMsg", "地块删除成功");

            } else if ("toggleStatus".equals(action)) {
                int plotId;
                try {
                    plotId = Integer.parseInt(req.getParameter("plotId"));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");
                    return;
                }
                Plot plot = plotDao.getPlotById(plotId);
                if (plot != null) {
                    String currentStatus = plot.getStatus();
                    String newStatus;
                    if ("空闲".equals(currentStatus)) {
                        newStatus = "占用";
                    } else if ("占用".equals(currentStatus)) {
                        newStatus = "维护中";
                    } else {
                        newStatus = "空闲";
                    }
                    // 乐观锁：仅当 DB 中 status 仍为读出的 currentStatus 时才更新
                    int updated;
                    try (java.sql.Connection conn = com.sharedfarm.util.DBUtil.getConnection()) {
                        updated = plotDao.updatePlotStatusIfCurrent(conn, plotId, currentStatus, newStatus);
                    }
                    if (updated == 0) {
                        session.setAttribute("errorMsg", "地块状态已变更，请刷新");
                    } else {
                        session.setAttribute("flashMsg", "地块状态已更新为：" + newStatus);
                    }
                }
            }

            resp.sendRedirect(req.getContextPath() + "/operator/plot/manage");

        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "地块管理操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            doGet(req, resp);
        }
    }
}