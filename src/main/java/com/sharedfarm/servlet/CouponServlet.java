package com.sharedfarm.servlet;

import com.sharedfarm.dao.CouponDao;
import com.sharedfarm.entity.Coupon;
import com.sharedfarm.entity.MemberCoupon;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import java.util.Set;

/**
 * 优惠券 Servlet（#72）
 * - /operator/coupon  : admin 增删改查
 * - /shop/coupon      : 用户查看可用
 */
@WebServlet({"/operator/coupon", "/shop/coupon"})
public class CouponServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private CouponDao couponDao = new CouponDao();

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
        String role = (String) session.getAttribute("role");

        String servletPath = req.getServletPath();
        String action = req.getParameter("action");

        try {
            if (servletPath.startsWith("/operator/")) {
                if (!RoleUtil.isAdminOrAbove(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权访问");
                    return;
                }
                // admin 列表 + 错误信息回显
                Object flash = session.getAttribute("flashMsg"); if (flash != null) { req.setAttribute("successMsg", flash); session.removeAttribute("flashMsg"); }
                Object err = session.getAttribute("errorMsg"); if (err != null) { req.setAttribute("errorMsg", err); session.removeAttribute("errorMsg"); }
                List<Coupon> list = couponDao.getAllCoupons();
                req.setAttribute("couponList", list);
                req.getRequestDispatcher("/views/operator/coupon_manage.jsp").forward(req, resp);
            } else {
                // /shop/coupon — 列出当前会员可领 / 已领
                List<Coupon> all = couponDao.getAllCoupons();
                List<MemberCoupon> mine = couponDao.getAvailableByMember(memberId);
                Object flash = session.getAttribute("flashMsg"); if (flash != null) { req.setAttribute("successMsg", flash); session.removeAttribute("flashMsg"); }
                Object err = session.getAttribute("errorMsg"); if (err != null) { req.setAttribute("errorMsg", err); session.removeAttribute("errorMsg"); }
                req.setAttribute("allCoupons", all);
                req.setAttribute("myCoupons", mine);
                req.getRequestDispatcher("/views/shop/coupon_list.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "加载优惠券失败", e);
            req.setAttribute("errorMsg", "操作失败：" + e.getMessage());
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
        String role = (String) session.getAttribute("role");
        String servletPath = req.getServletPath();
        String action = req.getParameter("action");

        try {
            if (servletPath.startsWith("/operator/")) {
                if (!RoleUtil.isAdminOrAbove(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "无权访问");
                    return;
                }
                if ("create".equals(action)) {
                    Coupon c = new Coupon();
                    c.setCode(req.getParameter("code"));
                    c.setName(req.getParameter("name"));
                    String typeParam = req.getParameter("type");
                    if (typeParam != null && !Set.of("满减", "折扣").contains(typeParam)) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    c.setType(typeParam == null ? "满减" : typeParam);
                    try {
                        c.setDiscountAmount(new BigDecimal(req.getParameter("discountAmount")));
                        String min = req.getParameter("minOrderAmount");
                        c.setMinOrderAmount(min == null || min.isEmpty() ? BigDecimal.ZERO : new BigDecimal(min));
                        String total = req.getParameter("totalQuantity");
                        c.setTotalQuantity(total == null || total.isEmpty() ? 100 : Integer.parseInt(total));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    String statusParam = req.getParameter("status");
                    if (statusParam != null && !Set.of("启用", "禁用").contains(statusParam)) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    c.setStatus(statusParam == null ? "启用" : statusParam);
                    if (c.getCode() == null || c.getCode().trim().isEmpty()) {
                        session.setAttribute("errorMsg", "优惠码不能为空");
                    } else {
                        couponDao.createCoupon(c);
                        session.setAttribute("flashMsg", "优惠券已创建");
                    }
                } else if ("delete".equals(action)) {
                    int couponId;
                    try {
                        couponId = Integer.parseInt(req.getParameter("couponId"));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    couponDao.deleteCoupon(couponId);
                    session.setAttribute("flashMsg", "优惠券已删除");
                } else if ("update".equals(action)) {
                    Coupon c = new Coupon();
                    try {
                        c.setCouponId(Integer.parseInt(req.getParameter("couponId")));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    c.setName(req.getParameter("name"));
                    String typeParam = req.getParameter("type");
                    if (typeParam != null && !Set.of("满减", "折扣").contains(typeParam)) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    c.setType(typeParam == null ? "满减" : typeParam);
                    try {
                        c.setDiscountAmount(new BigDecimal(req.getParameter("discountAmount")));
                        String min = req.getParameter("minOrderAmount");
                        c.setMinOrderAmount(min == null || min.isEmpty() ? BigDecimal.ZERO : new BigDecimal(min));
                        String total = req.getParameter("totalQuantity");
                        c.setTotalQuantity(total == null || total.isEmpty() ? 100 : Integer.parseInt(total));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    String statusParam = req.getParameter("status");
                    if (statusParam != null && !Set.of("启用", "禁用").contains(statusParam)) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/operator/coupon");
                        return;
                    }
                    c.setStatus(statusParam == null ? "启用" : statusParam);
                    couponDao.updateCoupon(c);
                    session.setAttribute("flashMsg", "优惠券已更新");
                }
                resp.sendRedirect(req.getContextPath() + "/operator/coupon");
            } else {
                // /shop/coupon
                if ("claim".equals(action)) {
                    int couponId;
                    try {
                        couponId = Integer.parseInt(req.getParameter("couponId"));
                    } catch (NumberFormatException nfe) {
                        session.setAttribute("errorMsg", "参数格式错误");
                        resp.sendRedirect(req.getContextPath() + "/shop/coupon");
                        return;
                    }
                    int result = couponDao.claimCoupon(memberId, couponId);
                    if (result > 0) {
                        session.setAttribute("flashMsg", "领取成功");
                    } else if (result == -1) {
                        session.setAttribute("errorMsg", "您已领取过该优惠券");
                    } else if (result == -2) {
                        session.setAttribute("errorMsg", "该优惠券当前不可领取");
                    } else {
                        session.setAttribute("errorMsg", "领取失败");
                    }
                }
                resp.sendRedirect(req.getContextPath() + "/shop/coupon");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "优惠券操作失败", e);
            session.setAttribute("errorMsg", "操作失败：" + e.getMessage());
            if (servletPath.startsWith("/operator/")) {
                resp.sendRedirect(req.getContextPath() + "/operator/coupon");
            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/coupon");
            }
        }
    }
}
