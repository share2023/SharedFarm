package com.sharedfarm.servlet;

import com.sharedfarm.dao.CartDao;
import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.entity.CartItem;
import com.sharedfarm.entity.Product;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/shop/cart")
public class CartServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private CartDao cartDao = new CartDao();
    private ProductDao productDao = new ProductDao();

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

            List<CartItem> cartList = cartDao.getCartByMemberId(memberId);

            // 计算总额
            BigDecimal total = BigDecimal.ZERO;
            for (CartItem item : cartList) {
                if (item.getProduct() != null) {
                    total = total.add(item.getProduct().getPrice().multiply(new BigDecimal(item.getQuantity())));
                }
            }

            req.setAttribute("cartList", cartList);
            req.setAttribute("totalAmount", total);
            req.getRequestDispatcher("/views/shop/cart.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载购物车失败", e);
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
        try {
            if ("add".equals(action)) {
                String productIdStr = req.getParameter("productId");
                String quantityStr = req.getParameter("quantity");
                // 修复 #P2-2: IllegalArgumentException 改为业务错误提示（之前直接 throw 会被外层 catch 当成系统错误）
                if (productIdStr == null || productIdStr.trim().isEmpty()) {
                    session.setAttribute("errorMsg", "产品ID不能为空");
                    resp.sendRedirect(req.getContextPath() + "/shop/cart");
                    return;
                }
                if (quantityStr == null || quantityStr.trim().isEmpty()) {
                    session.setAttribute("errorMsg", "数量不能为空");
                    resp.sendRedirect(req.getContextPath() + "/shop/cart");
                    return;
                }
                int productId;
                int quantity;
                try {
                    productId = Integer.parseInt(productIdStr);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "产品ID格式错误");
                    resp.sendRedirect(req.getContextPath() + "/shop/cart");
                    return;
                }
                try {
                    quantity = Integer.parseInt(quantityStr);
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "数量格式错误");
                    resp.sendRedirect(req.getContextPath() + "/shop/cart");
                    return;
                }
                if (quantity <= 0 || quantity > 9999) {
                    session.setAttribute("errorMsg", "数量必须大于0且不超过9999");
                    resp.sendRedirect(req.getContextPath() + "/shop/cart");
                    return;
                }

                // 业务规则：加车前预检商品上下架状态 + 库存（#13 #20）
                Product product;
                try {
                    product = productDao.getProductById(productId);
                } catch (java.sql.SQLException sqle) {
                    throw sqle;
                }
                if (product == null) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products?error=notfound");
                    return;
                }
                if (!"上架中".equals(product.getStatus())) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products?error=offshelf&productId=" + productId);
                    return;
                }
                if (product.getStock() < quantity) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products?error=nostock&productId=" + productId
                            + "&stock=" + product.getStock());
                    return;
                }
                // #74 单订单限购（注意：购物车层面仅能限制单次 add；每人限购在 OrderServlet.place 校验）
                int maxPerOrder = product.getMaxPerOrder() > 0 ? product.getMaxPerOrder() : 9999;
                if (quantity > maxPerOrder) {
                    resp.sendRedirect(req.getContextPath() + "/shop/products?error=limit&productId=" + productId
                            + "&max=" + maxPerOrder);
                    return;
                }
                cartDao.addToCart(memberId, productId, quantity);
                req.getSession().setAttribute("flashMsg", "已加入购物车");
            } else if ("update".equals(action)) {
                String cartIdStr = req.getParameter("cartId");
                String quantityStr = req.getParameter("quantity");
                if (cartIdStr == null || cartIdStr.trim().isEmpty()) throw new IllegalArgumentException("购物车项ID不能为空");
                if (quantityStr == null || quantityStr.trim().isEmpty()) throw new IllegalArgumentException("数量不能为空");
                int cartId = Integer.parseInt(cartIdStr);
                int quantity = Integer.parseInt(quantityStr);
                if (quantity > 0) {
                    boolean ok = cartDao.updateQuantity(cartId, memberId, quantity);
                    if (!ok) {
                        resp.sendRedirect(req.getContextPath() + "/shop/cart?error=noperm");
                        return;
                    }
                } else {
                    boolean ok = cartDao.removeFromCart(cartId, memberId);
                    if (!ok) {
                        resp.sendRedirect(req.getContextPath() + "/shop/cart?error=noperm");
                        return;
                    }
                }
            } else if ("remove".equals(action)) {
                String cartIdStr = req.getParameter("cartId");
                if (cartIdStr == null || cartIdStr.trim().isEmpty()) throw new IllegalArgumentException("购物车项ID不能为空");
                int cartId = Integer.parseInt(cartIdStr);
                boolean ok = cartDao.removeFromCart(cartId, memberId);
                if (!ok) {
                    resp.sendRedirect(req.getContextPath() + "/shop/cart?error=noperm");
                    return;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/shop/cart");
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "购物车操作失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }
}
