package com.sharedfarm.servlet;

import com.sharedfarm.dao.PlotDao;
import com.sharedfarm.entity.Plot;
import com.sharedfarm.util.SimpleCache;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/farming/plots")
public class PlotListServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private PlotDao plotDao = new PlotDao();

    // #38 缓存 TTL：30 秒
    private static final long CACHE_TTL_MS = 30_000L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String soilType = req.getParameter("soilType");
            String minAreaStr = req.getParameter("minArea");
            String maxAreaStr = req.getParameter("maxArea");
            String sortBy = req.getParameter("sortBy");

            boolean hasFilter = (soilType != null && !soilType.trim().isEmpty())
                    || (minAreaStr != null && !minAreaStr.trim().isEmpty())
                    || (maxAreaStr != null && !maxAreaStr.trim().isEmpty());

            List<Plot> plotList;
            if (!hasFilter) {
                // #38：无筛选时走 SimpleCache，30s TTL
                plotList = SimpleCache.getOrLoad("plots:available", CACHE_TTL_MS, () -> {
                    try {
                        return plotDao.getAvailablePlots(null, null, null, sortBy);
                    } catch (Exception e) {
                        throw new RuntimeException(e);
                    }
                });
            } else {
                Double minArea = (minAreaStr != null && !minAreaStr.trim().isEmpty()) ? Double.parseDouble(minAreaStr) : null;
                Double maxArea = (maxAreaStr != null && !maxAreaStr.trim().isEmpty()) ? Double.parseDouble(maxAreaStr) : null;
                plotList = plotDao.getAvailablePlots(soilType, minArea, maxArea, sortBy);
            }
            req.setAttribute("plotList", plotList);
            req.setAttribute("soilType", soilType);
            req.setAttribute("minArea", minAreaStr);
            req.setAttribute("maxArea", maxAreaStr);
            req.setAttribute("sortBy", sortBy);

            req.getRequestDispatcher("/views/farming/plot_list.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载地块列表失败", e);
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
