package com.sharedfarm.servlet;

import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.entity.Product;
import com.sharedfarm.util.SimpleCache;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/shop/products")
public class ProductListServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProductDao productDao = new ProductDao();

    // #38 缓存 TTL：30 秒
    private static final long CACHE_TTL_MS = 30_000L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String category = req.getParameter("category");
            List<Product> productList;
            if (category != null && !category.trim().isEmpty() && !"all".equals(category)) {
                // 分类页不过滤 key 冲突；为简化暂不缓存分类页
                productList = productDao.getProductsByCategory(category);
            } else {
                // #38：全量商品列表走 SimpleCache，30s TTL
                productList = SimpleCache.getOrLoad("products:all", CACHE_TTL_MS, () -> {
                    try {
                        return productDao.getAllProducts();
                    } catch (Exception e) {
                        throw new RuntimeException(e);
                    }
                });
            }
            req.setAttribute("productList", productList);
            req.setAttribute("category", category);
            req.getRequestDispatcher("/views/shop/product_list.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载产品列表失败", e);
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
