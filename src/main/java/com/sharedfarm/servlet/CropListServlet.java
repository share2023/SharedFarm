package com.sharedfarm.servlet;

import com.sharedfarm.dao.CropDao;
import com.sharedfarm.entity.Crop;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/farming/crops")
public class CropListServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private CropDao cropDao = new CropDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String season = req.getParameter("season");
            List<Crop> cropList;
            if (season != null && !season.trim().isEmpty() && !"all".equals(season)) {
                cropList = cropDao.getCropsBySeason(season);
            } else {
                cropList = cropDao.getAllCrops();
            }
            req.setAttribute("cropList", cropList);
            req.setAttribute("season", season);
            req.getRequestDispatcher("/views/farming/crop_list.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载作物列表失败", e);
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
