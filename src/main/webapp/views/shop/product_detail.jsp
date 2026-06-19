<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${product.productName}"/> - 产品详情</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif; background: #FEFAE0; color: #2C3E50; min-height: 100vh; }
a { text-decoration: none; color: inherit; }

/* Nav */
.nav { position: sticky; top: 0; z-index: 1000; background: #2D6A4F; height: 64px; display: flex; align-items: center; padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15); }
.nav-logo { font-size: 20px; font-weight: 700; color: #fff; margin-right: 40px; display: flex; align-items: center; gap: 8px; }
.nav-links { display: flex; gap: 28px; }
.nav-links a { color: rgba(255,255,255,0.85); font-size: 15px; font-weight: 500; transition: color 0.2s, border-bottom 0.2s; padding-bottom: 4px; border-bottom: 2px solid transparent; }
.nav-links a:hover, .nav-links a.active { color: #fff; border-bottom-color: #95D5B2; }

/* Container */
.container { max-width: 1100px; margin: 0 auto; padding: 32px 24px; }

/* Detail layout */
.detail-row { display: flex; gap: 40px; align-items: flex-start; flex-wrap: wrap; }
.detail-left { flex: 0 0 40%; min-width: 300px; }
.detail-right { flex: 1 1 55%; min-width: 320px; }

.detail-image { width: 100%; border-radius: 16px; overflow: hidden; box-shadow: 0 2px 12px rgba(0,0,0,0.06); background: linear-gradient(135deg, #D8F3DC, #B7E4C7); }
.detail-image img { width: 100%; height: 360px; object-fit: cover; display: block; }
.detail-image .placeholder { background: linear-gradient(135deg, #D8F3DC, #B7E4C7); width: 100%; height: 360px; display: flex; align-items: center; justify-content: center; color: #95D5B2; font-size: 80px; }
.detail-image .emoji-hero { width: 100%; height: 360px; display: flex; align-items: center; justify-content: center; font-size: 160px; line-height: 1; }

.detail-right { display: flex; flex-direction: column; gap: 20px; }
.detail-name { font-size: 26px; font-weight: 700; color: #2C3E50; }
.badge-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge-green { background: #D4EDDA; color: #155724; }
.badge-blue { background: #D1ECF1; color: #0C5460; }
.price-big { margin: 4px 0; }
.price { color: #D8A48F; font-size: 22px; font-weight: 700; }
.price-unit { font-size: 14px; color: #7F8C8D; font-weight: 400; }
.stock-text { font-size: 15px; font-weight: 600; }
.stock-ok { color: #27AE60; }
.stock-out { color: #E74C3C; }
.detail-desc { font-size: 14px; color: #7F8C8D; line-height: 1.7; }
.detail-info { font-size: 14px; color: #2C3E50; display: flex; align-items: center; gap: 6px; }
.detail-info a { color: #2D6A4F; font-weight: 600; text-decoration: underline; }

/* Form */
.qty-group { display: flex; align-items: center; gap: 12px; }
.qty-input { width: 70px; padding: 10px 12px; border: 2px solid #E8E8E8; border-radius: 10px; text-align: center; font-size: 15px; outline: none; }
.qty-input:focus { border-color: #2D6A4F; }

/* Buttons */
.btn { padding: 12px 28px; border-radius: 10px; font-size: 14px; font-weight: 600; cursor: pointer; border: none; transition: all 0.2s; display: inline-flex; align-items: center; gap: 8px; text-decoration: none; }
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; font-size: 15px; }
.btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(45,106,79,0.3); }
.btn-link { color: #2D6A4F; font-weight: 600; font-size: 14px; text-decoration: underline; }
.btn-link:hover { color: #40916C; }
.link-row { display: flex; gap: 24px; flex-wrap: wrap; }
.review-block { background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); padding: 28px; margin-top: 32px; }
.review-head { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-bottom: 18px; flex-wrap: wrap; }
.review-title { font-size: 18px; color: #2D6A4F; font-weight: 700; display: flex; align-items: center; gap: 8px; }
.review-score { color: #D8A48F; font-size: 18px; font-weight: 800; }
.review-actions { display: flex; gap: 10px; flex-wrap: wrap; }
.review-list { display: flex; flex-direction: column; gap: 12px; }
.review-item { border: 1px solid #F0F0F0; border-radius: 12px; padding: 16px; background: #F8FFF8; }
.review-item-head { display: flex; justify-content: space-between; gap: 12px; margin-bottom: 8px; flex-wrap: wrap; }
.reviewer { font-weight: 700; color: #2D6A4F; }
.stars { color: #D8A48F; }
.review-content { color: #2C3E50; line-height: 1.7; white-space: pre-wrap; }
.review-empty { color: #7F8C8D; text-align: center; padding: 28px 0; }
.review-note { color: #7F8C8D; font-size: 13px; }
</style>
</head>
<body>

<nav class="nav">
  <a href="${pageContext.request.contextPath}/" class="nav-logo">&#127793; 共享农庄</a>
  <div class="nav-links">
    <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
    <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
    <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
    <a href="${pageContext.request.contextPath}/shop/products" class="active">有机商城</a>
    <a href="${pageContext.request.contextPath}/shop/coupon">优惠券</a>
    <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
  </div>
</nav>

<div class="container">

  <div class="detail-row">

    <div class="detail-left">
      <div class="detail-image">
        <c:choose>
          <c:when test="${not empty product.imageUrl}">
            <c:set var="imgUrl" value="${product.imageUrl}"/>
            <c:choose>
              <%-- 完整 URL（http/https 开头）直接用，不再拼 ctx --%>
              <c:when test="${imgUrl.startsWith('http://') || imgUrl.startsWith('https://') || imgUrl.startsWith('/')}">
                <img src="<c:out value='${imgUrl}'/>" alt="<c:out value='${product.productName}'/>" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="placeholder" style="display:none;"><i class="fas fa-box-open"></i></div>
              </c:when>
              <%-- 否则当作 emoji 字符渲染（大图背景色 + 居中） --%>
              <c:otherwise>
                <div class="emoji-hero"><c:out value="${imgUrl}"/></div>
              </c:otherwise>
            </c:choose>
          </c:when>
          <c:otherwise>
            <div class="placeholder"><i class="fas fa-box-open"></i></div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <div class="detail-right">
      <h2 class="detail-name"><c:out value="${product.productName}"/></h2>

      <div class="badge-row">
        <span class="badge badge-green"><c:out value="${product.category}"/></span>
        <c:if test="${not empty product.organicCert}">
          <span class="badge badge-blue"><i class="fas fa-leaf"></i> <c:out value="${product.organicCert}"/></span>
        </c:if>
      </div>

      <div class="price-big">
        <span class="price"><c:out value="${product.price}"/></span>
        <span class="price-unit"> /<c:out value="${product.unit}"/></span>
      </div>

      <div class="stock-text <c:out value="${product.stock > 0 ? 'stock-ok' : 'stock-out'}"/>">
        <c:choose>
          <c:when test="${product.stock > 0}"><i class="fas fa-check-circle"></i> 有货</c:when>
          <c:otherwise><i class="fas fa-times-circle"></i> 缺货</c:otherwise>
        </c:choose>
      </div>

      <p class="detail-desc"><c:out value="${product.description}"/></p>

      <div class="detail-info"><i class="fas fa-map-marker-alt"></i> 产地: <c:out value="${product.plotName}"/></div>

      <div class="detail-info">
        <i class="fas fa-qrcode"></i> 溯源码: <c:out value="${product.traceCode}"/>
        <a href="${pageContext.request.contextPath}/trace?code=<c:out value="${product.traceCode}"/>" style="margin-left:4px;">查看溯源</a>
      </div>

      <c:if test="${product.stock > 0}">
        <form action="${pageContext.request.contextPath}/shop/cart" method="post">
          <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
          <input type="hidden" name="action" value="add">
          <input type="hidden" name="productId" value="<c:out value="${product.productId}"/>">
          <div class="qty-group" style="margin-bottom:16px;">
            <span style="font-weight:600;">数量:</span>
            <input type="number" name="quantity" value="1" min="1" max="<c:out value="${product.stock}"/>" class="qty-input">
          </div>
          <button type="submit" class="btn btn-primary"><i class="fas fa-cart-plus"></i> 加入购物车</button>
        </form>
      </c:if>

      <div class="link-row">
        <a href="${pageContext.request.contextPath}/shop/products" class="btn-link">继续购物</a>
        <a href="${pageContext.request.contextPath}/trace?code=<c:out value="${product.traceCode}"/>" class="btn-link">查看溯源</a>
      </div>
    </div>

  </div>

  <section class="review-block">
    <div class="review-head">
      <div>
        <h3 class="review-title"><i class="fas fa-star"></i> 商品评价</h3>
        <div class="review-score">
          <i class="fas fa-star"></i>
          <fmt:formatNumber value="${avgRating}" pattern="0.00"/>
          <span class="review-note"> · <c:out value="${reviewCount}"/> 条评价</span>
        </div>
      </div>
      <div class="review-actions">
        <a class="btn btn-secondary"
           href="${pageContext.request.contextPath}/shop/review?action=list&productId=<c:out value="${product.productId}"/>">
          查看全部
        </a>
        <c:choose>
          <c:when test="${canReview}">
            <a class="btn btn-primary"
               href="${pageContext.request.contextPath}/shop/review?action=form&productId=<c:out value="${product.productId}"/>">
              <i class="fas fa-pen"></i> 写评价
            </a>
          </c:when>
          <c:when test="${alreadyReviewed}">
            <span class="review-note">你已评价过该商品</span>
          </c:when>
          <c:otherwise>
            <span class="review-note">完成购买后可评价</span>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <c:choose>
      <c:when test="${not empty reviews}">
        <div class="review-list">
          <c:forEach items="${reviews}" var="review">
            <article class="review-item">
              <div class="review-item-head">
                <div>
                  <div class="reviewer"><c:out value="${empty review.memberName ? '农庄会员' : review.memberName}"/></div>
                  <div class="review-note"><fmt:formatDate value="${review.reviewDate}" pattern="yyyy-MM-dd HH:mm"/></div>
                </div>
                <div class="stars">
                  <c:forEach begin="1" end="5" var="i">
                    <c:choose>
                      <c:when test="${i <= review.rating}"><i class="fas fa-star"></i></c:when>
                      <c:otherwise><i class="far fa-star"></i></c:otherwise>
                    </c:choose>
                  </c:forEach>
                </div>
              </div>
              <p class="review-content"><c:out value="${review.content}"/></p>
            </article>
          </c:forEach>
        </div>
      </c:when>
      <c:otherwise>
        <div class="review-empty"><i class="far fa-comment-dots"></i> 暂无评价</div>
      </c:otherwise>
    </c:choose>
  </section>
</div>

<script>
function showToast(msg, isError) {
    var d = document.createElement('div');
    d.textContent = msg;
    d.style.cssText = 'position:fixed;top:24px;right:24px;z-index:9999;padding:14px 24px;border-radius:10px;color:#fff;font-weight:600;box-shadow:0 4px 12px rgba(0,0,0,0.2);transition:opacity 0.5s;background:'+(isError?'#E74C3C':'#27AE60');
    document.body.appendChild(d);
    setTimeout(function(){ d.style.opacity='0'; setTimeout(function(){ d.remove(); },500); },3000);
}
window.addEventListener('DOMContentLoaded', function(){
    <c:if test="${not empty successMsg}">showToast('<c:out value="${successMsg}"/>', false);</c:if>
    <c:if test="${not empty errorMsg}">showToast('<c:out value="${errorMsg}"/>', true);</c:if>
});
</script>

</body>
</html>
