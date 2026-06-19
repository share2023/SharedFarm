<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>商品评价 - 共享农庄</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body {
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
  background: #FEFAE0; color: #2C3E50; min-height: 100vh;
}
a { color: inherit; text-decoration: none; }
.nav {
  background: #2D6A4F; min-height: 64px; display: flex; align-items: center; padding: 0 40px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.15);
}
.nav-logo { color: #fff; font-size: 20px; font-weight: 700; margin-right: 40px; }
.nav-links { display: flex; gap: 28px; flex-wrap: wrap; }
.nav-links a { color: rgba(255,255,255,0.85); font-size: 15px; font-weight: 500; }
.nav-links a.active, .nav-links a:hover { color: #fff; }
.container { max-width: 920px; margin: 0 auto; padding: 36px 24px; }
.summary {
  background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06);
  padding: 24px; margin-bottom: 20px; display: flex; justify-content: space-between; gap: 20px; flex-wrap: wrap;
}
.title { font-size: 24px; font-weight: 800; color: #2D6A4F; margin-bottom: 6px; }
.muted { color: #7F8C8D; }
.rating { color: #D8A48F; font-size: 22px; font-weight: 800; }
.review-list { display: flex; flex-direction: column; gap: 14px; }
.review-item { background: #fff; border-radius: 14px; box-shadow: 0 2px 12px rgba(0,0,0,0.05); padding: 20px; }
.review-head { display: flex; justify-content: space-between; gap: 12px; margin-bottom: 10px; flex-wrap: wrap; }
.reviewer { font-weight: 700; color: #2D6A4F; }
.stars { color: #D8A48F; }
.review-content { color: #2C3E50; line-height: 1.7; white-space: pre-wrap; }
.empty { background: #fff; border-radius: 16px; padding: 56px 20px; text-align: center; color: #7F8C8D; }
.empty i { display: block; font-size: 42px; margin-bottom: 12px; opacity: 0.5; }
.btn {
  padding: 10px 18px; border-radius: 10px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;
}
.btn-secondary { background: #fff; color: #2D6A4F; border: 2px solid #95D5B2; }
@media (max-width: 720px) {
  .nav { padding: 14px 20px; flex-direction: column; align-items: flex-start; gap: 12px; }
}
</style>
</head>
<body>

<nav class="nav">
  <a href="${pageContext.request.contextPath}/" class="nav-logo">&#127793; 共享农庄</a>
  <div class="nav-links">
    <a href="${pageContext.request.contextPath}/shop/products" class="active">有机商城</a>
    <a href="${pageContext.request.contextPath}/shop/coupon">优惠券</a>
    <a href="${pageContext.request.contextPath}/shop/order">我的订单</a>
  </div>
</nav>

<div class="container">
  <section class="summary">
    <div>
      <h1 class="title"><c:out value="${product.productName}"/> 的评价</h1>
      <p class="muted">共 <c:out value="${reviewCount}"/> 条评价</p>
    </div>
    <div>
      <div class="rating"><i class="fas fa-star"></i> <fmt:formatNumber value="${avgRating}" pattern="0.00"/></div>
      <a class="btn btn-secondary mt-2"
         href="${pageContext.request.contextPath}/shop/product/detail?productId=<c:out value="${product.productId}"/>">
        返回商品详情
      </a>
    </div>
  </section>

  <c:choose>
    <c:when test="${not empty reviews}">
      <div class="review-list">
        <c:forEach items="${reviews}" var="review">
          <article class="review-item">
            <div class="review-head">
              <div>
                <div class="reviewer"><c:out value="${empty review.memberName ? '农庄会员' : review.memberName}"/></div>
                <div class="muted"><fmt:formatDate value="${review.reviewDate}" pattern="yyyy-MM-dd HH:mm"/></div>
              </div>
              <div class="stars">
                <c:forEach begin="1" end="5" var="i">
                  <i class="<c:out value="${i <= review.rating ? 'fas' : 'far'}"/> fa-star"></i>
                </c:forEach>
              </div>
            </div>
            <p class="review-content"><c:out value="${review.content}"/></p>
          </article>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="empty"><i class="far fa-comment-dots"></i> 暂无评价</div>
    </c:otherwise>
  </c:choose>
</div>

</body>
</html>
