package com.sharedfarm.servlet;

import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.dao.ReviewDao;
import com.sharedfarm.entity.Product;
import com.sharedfarm.entity.Review;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/shop/product/detail")
public class ProductDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProductDao productDao = new ProductDao();
    private ReviewDao reviewDao = new ReviewDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String productIdStr = req.getParameter("productId");
            if (productIdStr == null || productIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/shop/products");
                return;
            }
            int productId = Integer.parseInt(productIdStr);
            Product product = productDao.getProductById(productId);
            if (product == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "产品不存在");
                return;
            }

            // #71: 加载评价列表 + 平均分 + 数量
            List<Review> reviews = reviewDao.getReviewsByProductId(productId);
            BigDecimal avgRating = reviewDao.getAverageRating(productId);
            int reviewCount = reviewDao.countByProductId(productId);

            // 当前会员是否可评价（已登录 + 存在"已完成"订单 + 未评价过）
            HttpSession session = req.getSession();
            Object memberIdObj = session.getAttribute("memberId");
            boolean canReview = false;
            boolean alreadyReviewed = false;
            if (memberIdObj != null) {
                int memberId = (Integer) memberIdObj;
                alreadyReviewed = reviewDao.hasReviewed(memberId, productId);
                canReview = !alreadyReviewed && reviewDao.hasCompletedOrder(memberId, productId);
            }

            req.setAttribute("product", product);
            req.setAttribute("reviews", reviews);
            req.setAttribute("avgRating", avgRating);
            req.setAttribute("reviewCount", reviewCount);
            req.setAttribute("canReview", canReview);
            req.setAttribute("alreadyReviewed", alreadyReviewed);

            // flash messages
            Object flashMsg = session.getAttribute("flashMsg");
            if (flashMsg != null) {
                req.setAttribute("successMsg", flashMsg);
                session.removeAttribute("flashMsg");
            }
            Object errorMsg = session.getAttribute("errorMsg");
            if (errorMsg != null) {
                req.setAttribute("errorMsg", errorMsg);
                session.removeAttribute("errorMsg");
            }

            req.getRequestDispatcher("/views/shop/product_detail.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载产品详情失败", e);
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
