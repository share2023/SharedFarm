<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>我的优惠券 - 共享农庄</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
  background: #FEFAE0; color: #2C3E50; min-height: 100vh;
}
a { text-decoration: none; color: inherit; }
.nav {
  position: sticky; top: 0; z-index: 1000; background: #2D6A4F; min-height: 64px;
  display: flex; align-items: center; padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15);
}
.nav-logo { font-size: 20px; font-weight: 700; color: #fff; margin-right: 40px; display: flex; gap: 8px; }
.nav-links { display: flex; gap: 28px; flex-wrap: wrap; }
.nav-links a {
  color: rgba(255,255,255,0.85); font-size: 15px; font-weight: 500; padding-bottom: 4px;
  border-bottom: 2px solid transparent;
}
.nav-links a:hover, .nav-links a.active { color: #fff; border-bottom-color: #95D5B2; }
.container { max-width: 1100px; margin: 0 auto; padding: 32px 24px; }
.page-title { font-size: 26px; font-weight: 700; margin-bottom: 8px; color: #2D6A4F; }
.page-subtitle { color: #6C757D; margin-bottom: 28px; }
.section-title { font-size: 18px; color: #2D6A4F; margin: 28px 0 16px; display: flex; align-items: center; gap: 8px; }
.coupon-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 18px; }
.coupon-card {
  background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06);
  padding: 22px; border: 1px solid rgba(45,106,79,0.08);
}
.coupon-card.owned { border-color: #95D5B2; background: #F8FFF8; }
.coupon-code { font-size: 18px; font-weight: 800; color: #2D6A4F; letter-spacing: 0.04em; margin-bottom: 4px; }
.coupon-name { font-size: 14px; color: #2C3E50; font-weight: 600; margin-bottom: 14px; }
.coupon-value { color: #D8A48F; font-size: 24px; font-weight: 800; margin-bottom: 8px; }
.coupon-meta { color: #7F8C8D; font-size: 13px; line-height: 1.7; }
.badge {
  display: inline-flex; align-items: center; gap: 5px; border-radius: 999px; padding: 4px 10px;
  font-size: 12px; font-weight: 700; margin-bottom: 12px;
}
.badge-green { background: #D4EDDA; color: #155724; }
.badge-gray { background: #ECEFF1; color: #546E7A; }
.btn {
  margin-top: 16px; padding: 10px 18px; border-radius: 10px; border: none; cursor: pointer;
  font-weight: 700; display: inline-flex; align-items: center; gap: 8px;
}
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
.btn-disabled { background: #ECEFF1; color: #78909C; cursor: default; }
.alert {
  border-radius: 12px; padding: 14px 18px; margin-bottom: 18px; font-size: 14px;
}
.alert-success { background: #D4EDDA; color: #155724; }
.alert-danger { background: #F8D7DA; color: #721C24; }
.empty-state { background: #fff; border-radius: 16px; padding: 48px 20px; text-align: center; color: #7F8C8D; }
.empty-state i { font-size: 42px; display: block; margin-bottom: 12px; opacity: 0.5; }
@media (max-width: 760px) {
  .nav { padding: 14px 20px; align-items: flex-start; flex-direction: column; gap: 12px; }
  .nav-links { gap: 16px; }
}
</style>
</head>
<body>

<nav class="nav">
  <a href="${pageContext.request.contextPath}/" class="nav-logo">&#127793; 共享农庄</a>
  <div class="nav-links">
    <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
    <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
    <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
    <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
    <a href="${pageContext.request.contextPath}/shop/coupon" class="active">优惠券</a>
    <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
  </div>
</nav>

<div class="container">
  <h1 class="page-title"><i class="fas fa-ticket-alt"></i> 我的优惠券</h1>
  <p class="page-subtitle">领取优惠券后，在购物车结算页输入优惠码即可抵扣订单金额。</p>

  <c:if test="${not empty successMsg}">
    <div class="alert alert-success"><i class="fas fa-check-circle"></i> <c:out value="${successMsg}"/></div>
  </c:if>
  <c:if test="${not empty errorMsg}">
    <div class="alert alert-danger"><i class="fas fa-exclamation-circle"></i> <c:out value="${errorMsg}"/></div>
  </c:if>

  <h2 class="section-title"><i class="fas fa-wallet"></i> 已领取</h2>
  <c:choose>
    <c:when test="${not empty myCoupons}">
      <div class="coupon-grid">
        <c:forEach items="${myCoupons}" var="mc">
          <c:set var="coupon" value="${mc.coupon}"/>
          <article class="coupon-card owned">
            <span class="badge badge-green"><i class="fas fa-check"></i> <c:out value="${mc.status}"/></span>
            <div class="coupon-code"><c:out value="${coupon.code}"/></div>
            <div class="coupon-name"><c:out value="${coupon.name}"/></div>
            <div class="coupon-value">¥<fmt:formatNumber value="${coupon.discountAmount}" pattern="#,##0.00"/></div>
            <div class="coupon-meta">
              满 ¥<fmt:formatNumber value="${coupon.minOrderAmount}" pattern="#,##0.00"/> 可用<br>
              领取时间：<fmt:formatDate value="${mc.claimDate}" pattern="yyyy-MM-dd HH:mm"/>
            </div>
          </article>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="empty-state"><i class="fas fa-ticket-alt"></i> 暂无已领取优惠券</div>
    </c:otherwise>
  </c:choose>

  <h2 class="section-title"><i class="fas fa-gift"></i> 可领取</h2>
  <c:choose>
    <c:when test="${not empty allCoupons}">
      <div class="coupon-grid">
        <c:forEach items="${allCoupons}" var="coupon">
          <c:set var="claimed" value="false"/>
          <c:forEach items="${myCoupons}" var="mc">
            <c:if test="${mc.couponId == coupon.couponId}">
              <c:set var="claimed" value="true"/>
            </c:if>
          </c:forEach>
          <article class="coupon-card">
            <c:choose>
              <c:when test="${coupon.status eq '启用'}">
                <span class="badge badge-green"><i class="fas fa-circle"></i> 启用</span>
              </c:when>
              <c:otherwise>
                <span class="badge badge-gray"><i class="fas fa-ban"></i> 暂不可用</span>
              </c:otherwise>
            </c:choose>
            <div class="coupon-code"><c:out value="${coupon.code}"/></div>
            <div class="coupon-name"><c:out value="${coupon.name}"/></div>
            <div class="coupon-value">¥<fmt:formatNumber value="${coupon.discountAmount}" pattern="#,##0.00"/></div>
            <div class="coupon-meta">
              满 ¥<fmt:formatNumber value="${coupon.minOrderAmount}" pattern="#,##0.00"/> 可用<br>
              剩余 <c:out value="${coupon.totalQuantity - coupon.usedQuantity}"/> 张
            </div>
            <c:choose>
              <c:when test="${claimed}">
                <button class="btn btn-disabled" type="button"><i class="fas fa-check"></i> 已领取</button>
              </c:when>
              <c:when test="${coupon.status eq '启用' && coupon.usedQuantity lt coupon.totalQuantity}">
                <form method="post" action="${pageContext.request.contextPath}/shop/coupon">
                  <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                  <input type="hidden" name="action" value="claim">
                  <input type="hidden" name="couponId" value="<c:out value="${coupon.couponId}"/>">
                  <button class="btn btn-primary" type="submit"><i class="fas fa-plus"></i> 领取</button>
                </form>
              </c:when>
              <c:otherwise>
                <button class="btn btn-disabled" type="button"><i class="fas fa-ban"></i> 不可领取</button>
              </c:otherwise>
            </c:choose>
          </article>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="empty-state"><i class="fas fa-store-slash"></i> 暂无优惠券</div>
    </c:otherwise>
  </c:choose>
</div>

</body>
</html>
