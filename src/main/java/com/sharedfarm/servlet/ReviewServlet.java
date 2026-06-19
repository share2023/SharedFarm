package com.sharedfarm.servlet;

import com.sharedfarm.dao.ReviewDao;
import com.sharedfarm.entity.Review;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

/**
 * 商品评价 Servlet（#71）
 * POST: action=add 添加评价
 */
@WebServlet("/shop/review")
public class ReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ReviewDao reviewDao = new ReviewDao();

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

        String action = req.getParameter("action");
        try {
            if ("form".equals(action)) {
                String productIdStr = req.getParameter("productId");
                if (productIdStr == null || productIdStr.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products");
                    return;
                }
                int productId = Integer.parseInt(productIdStr);
                com.sharedfarm.dao.ProductDao productDao = new com.sharedfarm.dao.ProductDao();
                com.sharedfarm.entity.Product product = productDao.getProductById(productId);
                if (product == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "商品不存在");
                    return;
                }
                if (reviewDao.hasReviewed(memberId, productId)) {
                    session.setAttribute("errorMsg", "您已对该商品评价过");
                    resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                    return;
                }
                if (!reviewDao.hasCompletedOrder(memberId, productId)) {
                    session.setAttribute("errorMsg", "只有已完成订单的会员才能评价");
                    resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                    return;
                }
                req.setAttribute("product", product);
                req.getRequestDispatcher("/views/shop/review_form.jsp").forward(req, resp);
            } else if ("list".equals(action)) {
                String productIdStr = req.getParameter("productId");
                if (productIdStr == null || productIdStr.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products");
                    return;
                }
                int productId = Integer.parseInt(productIdStr);
                com.sharedfarm.dao.ProductDao productDao = new com.sharedfarm.dao.ProductDao();
                com.sharedfarm.entity.Product product = productDao.getProductById(productId);
                if (product == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "商品不存在");
                    return;
                }
                java.util.List<Review> reviews = reviewDao.getReviewsByProductId(productId);
                java.math.BigDecimal avgRating = reviewDao.getAverageRating(productId);
                int reviewCount = reviewDao.countByProductId(productId);
                req.setAttribute("product", product);
                req.setAttribute("reviews", reviews);
                req.setAttribute("avgRating", avgRating);
                req.setAttribute("reviewCount", reviewCount);
                req.getRequestDispatcher("/views/shop/review_list.jsp").forward(req, resp);
            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/products");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载评价失败", e);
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
        int memberId = (Integer) memberIdObj;

        String action = req.getParameter("action");
        if (!"add".equals(action)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "未知的 action");
            return;
        }

        try {
            int productId = Integer.parseInt(req.getParameter("productId"));
            int rating = Integer.parseInt(req.getParameter("rating"));
            String content = req.getParameter("content");

            // 输入校验
            if (rating < 1 || rating > 5) {
                session.setAttribute("errorMsg", "评分必须在 1-5 之间");
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                return;
            }
            if (content == null || content.trim().isEmpty()) {
                session.setAttribute("errorMsg", "评价内容不能为空");
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                return;
            }
            String trimmed = content.trim();
            if (trimmed.length() > 500) {
                session.setAttribute("errorMsg", "评价内容不超过 500 字符");
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                return;
            }
            if (trimmed.contains("<") || trimmed.contains(">")) {
                session.setAttribute("errorMsg", "评价内容含非法字符");
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                return;
            }

            // 防重复评价
            if (reviewDao.hasReviewed(memberId, productId)) {
                session.setAttribute("errorMsg", "您已对该商品评价过，无法重复提交");
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
                return;
            }

            Review r = new Review();
            r.setProductId(productId);
            r.setMemberId(memberId);
            r.setRating(rating);
            r.setContent(trimmed);
            reviewDao.addReview(r);

            session.setAttribute("flashMsg", "评价提交成功，感谢您的反馈！");
            resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productId);
        } catch (NumberFormatException nfe) {
            session.setAttribute("errorMsg", "参数错误");
            resp.sendRedirect(req.getContextPath() + "/shop/products");
        } catch (SQLException e) {
            // 唯一索引冲突或业务规则校验失败
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.WARNING, "评价提交失败", e);
            String msg = e.getMessage();
            String productIdStr = req.getParameter("productId");
            if (msg != null && msg.contains("已完成订单")) {
                session.setAttribute("errorMsg", "只有已完成订单的会员才能评价此商品");
            } else if (msg != null && msg.contains("UNIQUE") || (msg != null && msg.contains("ux_review"))) {
                session.setAttribute("errorMsg", "您已对该商品评价过");
            } else {
                session.setAttribute("errorMsg", "评价提交失败：" + msg);
            }
            if (productIdStr != null) {
                resp.sendRedirect(req.getContextPath() + "/shop/product/detail?productId=" + productIdStr);
            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/products");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "评价操作失败", e);
            session.setAttribute("errorMsg", "操作失败，请稍后重试");
            resp.sendRedirect(req.getContextPath() + "/shop/products");
        }
    }
}
