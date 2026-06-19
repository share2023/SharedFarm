package com.sharedfarm.servlet;

import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.entity.Product;
import com.sharedfarm.util.RoleUtil;
import com.sharedfarm.util.StatusWhitelists;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/operator/product/manage")
public class ProductManageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER = Logger.getLogger(ProductManageServlet.class.getName());
    private static final BigDecimal MAX_PRICE = new BigDecimal("1000000");
    private static final int MAX_STOCK = 1_000_000;
    private ProductDao productDao = new ProductDao();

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
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        String action = req.getParameter("action");
        try {
            if ("new".equals(action) || "edit".equals(action)) {
                Product p = null;
                if ("edit".equals(action)) {
                    String pidStr = req.getParameter("productId");
                    if (pidStr != null && !pidStr.isEmpty()) {
                        try {
                            p = productDao.getProductById(Integer.parseInt(pidStr));
                        } catch (NumberFormatException ignored) {}
                    }
                }
                req.setAttribute("product", p);
                req.getRequestDispatcher("/views/operator/product_form.jsp").forward(req, resp);
                return;
            }
            // admin 商品管理：列出所有商品（含下架）
            List<Product> allProducts = productDao.getAllProductsForAdmin();
            req.setAttribute("productList", allProducts);
            req.getRequestDispatcher("/views/operator/product_manage.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载商品列表失败", e);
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
            resp.sendRedirect(req.getContextPath() + "/member/login");
            return;
        }

        String action = req.getParameter("action");
        try {
            if ("toggleStatus".equals(action)) {
                int productId;
                try {
                    productId = Integer.parseInt(req.getParameter("productId"));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                Product p = productDao.getProductById(productId);
                if (p == null) {
                    LOGGER.log(Level.WARNING, "商品不存在: productId={0}", productId);
                    session.setAttribute("errorMsg", "商品不存在");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                String currentStatus = p.getStatus();
                String newStatus = "上架中".equals(currentStatus) ? "已下架" : "上架中";
                productDao.updateStatus(productId, newStatus);
                session.setAttribute("flashMsg", "商品 " + productId + " 已" + ("上架中".equals(newStatus) ? "上架" : "下架"));
            } else if ("delete".equals(action)) {
                int productId;
                try {
                    productId = Integer.parseInt(req.getParameter("productId"));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                productDao.deleteProduct(productId);
                session.setAttribute("flashMsg", "商品 " + productId + " 已删除");
            } else if ("add".equals(action) || "update".equals(action)) {
                Product p = new Product();
                if ("update".equals(action)) {
                    try {
                        p.setProductId(Integer.parseInt(req.getParameter("productId")));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                        return;
                    }
                }
                p.setProductName(req.getParameter("productName"));
                p.setCategory(req.getParameter("category"));
                String priceStr = req.getParameter("price");
                String stockStr = req.getParameter("stock");
                try {
                    p.setPrice(priceStr == null || priceStr.isEmpty() ? BigDecimal.ZERO : new BigDecimal(priceStr));
                    p.setStock(stockStr == null || stockStr.isEmpty() ? 0 : Integer.parseInt(stockStr));
                } catch (NumberFormatException nfe) {
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                if (p.getPrice().compareTo(MAX_PRICE) > 0) {
                    LOGGER.log(Level.WARNING, "商品价格超限: {0}", p.getPrice());
                    session.setAttribute("errorMsg", "价格不能超过 1000000");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                if (p.getStock() < 0 || p.getStock() > MAX_STOCK) {
                    LOGGER.log(Level.WARNING, "商品库存超限: {0}", p.getStock());
                    session.setAttribute("errorMsg", "库存必须在 0-1000000 之间");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                p.setUnit(req.getParameter("unit"));
                p.setOrigin(req.getParameter("origin"));
                p.setOrganicCert(req.getParameter("organicCert"));
                p.setDescription(req.getParameter("description"));
                p.setImageUrl(req.getParameter("imageUrl"));
                String productStatus = req.getParameter("status");
                if (productStatus != null && !StatusWhitelists.isValidProductStatus(productStatus)) {
                    LOGGER.log(Level.WARNING, "非法商品状态: {0}", productStatus);
                    session.setAttribute("errorMsg", "参数格式错误");
                    resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
                    return;
                }
                p.setStatus(productStatus == null ? "上架中" : productStatus);

                if ("add".equals(action)) {
                    productDao.addProduct(p);
                    session.setAttribute("flashMsg", "商品已添加");
                } else {
                    productDao.updateProduct(p);
                    session.setAttribute("flashMsg", "商品 " + p.getProductId() + " 已更新");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
        } catch (NumberFormatException e) {
            session.setAttribute("errorMsg", "参数格式错误");
            resp.sendRedirect(req.getContextPath() + "/operator/product/manage");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "商品管理操作失败", e);
            req.setAttribute("errorMsg", "操作失败：" + e.getMessage());
            doGet(req, resp);
        }
    }
}
