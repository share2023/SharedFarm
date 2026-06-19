<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>发表评价 - 共享农庄</title>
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
.container { max-width: 760px; margin: 0 auto; padding: 36px 24px; }
.panel { background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); padding: 28px; }
.page-title { color: #2D6A4F; font-size: 26px; font-weight: 700; margin-bottom: 8px; }
.product-line { display: flex; align-items: center; gap: 12px; color: #6C757D; margin-bottom: 24px; }
.rating-group { display: flex; gap: 8px; margin: 10px 0 22px; flex-wrap: wrap; }
.rating-option input { position: absolute; opacity: 0; }
.rating-option span {
  display: inline-flex; align-items: center; gap: 6px; padding: 10px 14px; border-radius: 10px;
  border: 2px solid #E8E8E8; cursor: pointer; font-weight: 700; color: #6C757D;
}
.rating-option input:checked + span { border-color: #D8A48F; color: #B56B35; background: #FFF4EA; }
.form-label { display: block; font-weight: 700; margin-bottom: 8px; color: #2D6A4F; }
textarea {
  width: 100%; min-height: 150px; resize: vertical; border: 2px solid #E8E8E8;
  border-radius: 12px; padding: 14px; font: inherit; line-height: 1.6; outline: none;
}
textarea:focus { border-color: #2D6A4F; }
.actions { display: flex; gap: 12px; margin-top: 22px; flex-wrap: wrap; }
.btn {
  padding: 12px 24px; border-radius: 10px; border: none; cursor: pointer;
  font-weight: 700; display: inline-flex; align-items: center; gap: 8px;
}
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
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
  <div class="panel">
    <h1 class="page-title"><i class="fas fa-star"></i> 发表评价</h1>
    <div class="product-line">
      <i class="fas fa-box-open"></i>
      <span><c:out value="${product.productName}"/></span>
    </div>

    <form method="post" action="${pageContext.request.contextPath}/shop/review">
      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
      <input type="hidden" name="action" value="add">
      <input type="hidden" name="productId" value="<c:out value="${product.productId}"/>">

      <label class="form-label">评分</label>
      <div class="rating-group">
        <c:forEach begin="1" end="5" var="i">
          <label class="rating-option">
            <input type="radio" name="rating" value="${i}" <c:if test="${i == 5}">checked</c:if>>
            <span><i class="fas fa-star"></i> ${i}</span>
          </label>
        </c:forEach>
      </div>

      <label class="form-label" for="content">评价内容</label>
      <textarea id="content" name="content" maxlength="500" required
                placeholder="写下商品品质、包装、配送或复购体验"></textarea>

      <div class="actions">
        <button type="submit" class="btn btn-primary"><i class="fas fa-paper-plane"></i> 提交评价</button>
        <a class="btn btn-secondary"
           href="${pageContext.request.contextPath}/shop/product/detail?productId=<c:out value="${product.productId}"/>">
          返回详情
        </a>
      </div>
    </form>
  </div>
</div>

</body>
</html>
