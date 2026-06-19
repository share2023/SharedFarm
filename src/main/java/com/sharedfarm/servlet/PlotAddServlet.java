package com.sharedfarm.servlet;

import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.entity.Plot;
import com.sharedfarm.util.RoleUtil;
import com.sharedfarm.util.StatusWhitelists;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/farming/plot/add")
public class PlotAddServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger LOG = Logger.getLogger(PlotAddServlet.class.getName());
    private PlotDao plotDao = new PlotDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");
        if (!RoleUtil.isBackOffice(req.getSession().getAttribute("role"))) {
            LOG.log(Level.WARNING, "doGet 拒绝：非后台角色 memberId={0} role={1}",
                new Object[]{req.getSession().getAttribute("memberId"), req.getSession().getAttribute("role")});
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限访问");
            return;
        }
        req.getRequestDispatcher("/views/farming/plot_form.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        boolean isAjax = "XMLHttpRequest".equals(req.getHeader("X-Requested-With"));
        if (isAjax) {
            resp.setContentType("application/json;charset=UTF-8");
        } else {
            resp.setContentType("text/html;charset=UTF-8");
        }

        if (!RoleUtil.isBackOffice(req.getSession().getAttribute("role"))) {
            LOG.log(Level.WARNING, "doPost 拒绝：非后台角色 memberId={0} role={1}",
                new Object[]{req.getSession().getAttribute("memberId"), req.getSession().getAttribute("role")});
            if (isAjax) {
                writeJson(resp, "{\"success\":false,\"error\":\"无权限访问\"}", HttpServletResponse.SC_FORBIDDEN);
            } else {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权限访问");
            }
            return;
        }

        // CSRF: 校验 token（POST 必查；GET 不需，因只读视图）
        String sessionToken = (String) req.getSession().getAttribute("csrfToken");
        String formToken = req.getParameter("csrfToken");
        if (sessionToken == null || formToken == null || !sessionToken.equals(formToken)) {
            LOG.log(Level.WARNING, "doPost 拒绝：CSRF 不匹配 session={0} form={1}",
                new Object[]{sessionToken, formToken});
            if (isAjax) {
                writeJson(resp, "{\"success\":false,\"error\":\"CSRF token 校验失败\"}", HttpServletResponse.SC_FORBIDDEN);
            } else {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "CSRF token 校验失败");
            }
            return;
        }

        try {
            String plotName = req.getParameter("plotName");
            String location = req.getParameter("location");
            String areaStr = req.getParameter("area");
            String soilType = req.getParameter("soilType");
            String facilities = req.getParameter("facilities");
            String rentPriceStr = req.getParameter("rentPrice");
            String status = req.getParameter("status");
            String farmIdStr = req.getParameter("farmId");

            if (plotName == null || plotName.trim().isEmpty()) throw new IllegalArgumentException("请输入地块名称");
            if (location == null || location.trim().isEmpty()) throw new IllegalArgumentException("请输入位置");
            if (areaStr == null || areaStr.trim().isEmpty()) throw new IllegalArgumentException("请输入面积");
            if (soilType == null || soilType.trim().isEmpty()) throw new IllegalArgumentException("请选择土壤类型");
            if (rentPriceStr == null || rentPriceStr.trim().isEmpty()) throw new IllegalArgumentException("请输入租金");
            if (farmIdStr == null || farmIdStr.trim().isEmpty()) throw new IllegalArgumentException("请输入农场编号");

            // #26 修复：面积 / 租金数值合法性 + 范围校验（try-catch 包好）
            double area;
            try {
                area = Double.parseDouble(areaStr);
            } catch (NumberFormatException nfe) {
                throw new IllegalArgumentException("面积必须为有效数字");
            }
            if (area <= 0 || area > 10000) {
                throw new IllegalArgumentException("面积必须在 0-10000 之间");
            }
            BigDecimal rentPrice;
            try {
                rentPrice = new BigDecimal(rentPriceStr);
            } catch (NumberFormatException nfe) {
                throw new IllegalArgumentException("租金必须为有效数字");
            }
            if (rentPrice.compareTo(BigDecimal.ZERO) < 0 || rentPrice.compareTo(new BigDecimal("999999")) > 0) {
                throw new IllegalArgumentException("租金必须在 0-999999 之间");
            }
            int farmId;
            try {
                farmId = Integer.parseInt(farmIdStr);
            } catch (NumberFormatException nfe) {
                throw new IllegalArgumentException("农场编号必须为有效整数");
            }

            Plot p = new Plot();
            p.setPlotName(plotName.trim());
            p.setLocation(location.trim());
            p.setArea(area);
            p.setSoilType(soilType.trim());
            p.setFacilities(facilities != null ? facilities.trim() : "");
            p.setRentPrice(rentPrice);
            String normalizedStatus = (status != null && !status.trim().isEmpty()) ? status.trim() : "空闲";
            if (!StatusWhitelists.isValidPlotStatus(normalizedStatus)) {
                throw new IllegalArgumentException("无效的地块状态");
            }
            p.setStatus(normalizedStatus);
            p.setFarmId(farmId);

            plotDao.addPlot(p);

            if (isAjax) {
                writeJson(resp,
                    "{\"success\":true,\"plot\":{"
                    + "\"plotId\":" + p.getPlotId()
                    + ",\"plotName\":\"" + esc(p.getPlotName())
                    + "\",\"location\":\"" + esc(p.getLocation())
                    + "\",\"area\":" + p.getArea()
                    + ",\"soilType\":\"" + esc(p.getSoilType())
                    + "\",\"facilities\":\"" + esc(p.getFacilities())
                    + "\",\"rentPrice\":" + p.getRentPrice()
                    + ",\"status\":\"" + esc(p.getStatus())
                    + "\",\"farmId\":" + p.getFarmId()
                    + "}}", HttpServletResponse.SC_OK);
            } else {
                resp.sendRedirect(req.getContextPath() + "/farming/plots");
            }
        } catch (IllegalArgumentException e) {
            LOG.log(java.util.logging.Level.WARNING, "添加地块参数非法", e);
            if (isAjax) {
                writeJson(resp, "{\"success\":false,\"error\":\"" + esc(e.getMessage()) + "\"}",
                    HttpServletResponse.SC_BAD_REQUEST);
            } else {
                req.setAttribute("errorMsg", e.getMessage());
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            LOG.log(java.util.logging.Level.SEVERE, "添加地块失败", e);
            if (isAjax) {
                writeJson(resp, "{\"success\":false,\"error\":\"操作失败，请稍后重试\"}",
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            } else {
                req.setAttribute("errorMsg", "操作失败，请稍后重试");
                req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
            }
        }
    }

    private void writeJson(HttpServletResponse resp, String json, int status) throws IOException {
        resp.setStatus(status);
        PrintWriter out = resp.getWriter();
        out.write(json);
        out.flush();
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
