package com.sharedfarm.servlet;

import com.sharedfarm.dao.*;
import com.sharedfarm.entity.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/trace")
public class TraceabilityServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProductDao productDao = new ProductDao();
    private PlotDao plotDao = new PlotDao();
    private ProgressReportDao reportDao = new ProgressReportDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String traceCode = req.getParameter("code");
            if (traceCode == null || traceCode.trim().isEmpty()) {
                req.setAttribute("errorMsg", "请输入溯源码");
                req.getRequestDispatcher("/views/trace/traceability.jsp").forward(req, resp);
                return;
            }

            Product product = productDao.getProductByTraceCode(traceCode.trim());
            if (product == null) {
                req.setAttribute("errorMsg", "未找到该溯源码对应的产品");
                req.getRequestDispatcher("/views/trace/traceability.jsp").forward(req, resp);
                return;
            }

            Plot plot = null;
            if (product.getPlotId() > 0) {
                plot = plotDao.getPlotById(product.getPlotId());
            }

            List<ProgressReport> reports = reportDao.getReportsByTraceCode(traceCode.trim());

            req.setAttribute("product", product);
            req.setAttribute("plot", plot);
            req.setAttribute("reports", reports);
            req.setAttribute("traceCode", traceCode);

            req.getRequestDispatcher("/views/trace/traceability.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "溯源查询失败", e);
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
