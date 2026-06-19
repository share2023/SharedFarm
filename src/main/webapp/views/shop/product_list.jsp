<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>有机商城 - 共享农庄</title>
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
.container { max-width: 1200px; margin: 0 auto; padding: 32px 24px; }
.page-title { font-size: 26px; font-weight: 700; margin-bottom: 24px; display: flex; align-items: center; gap: 12px; color: #2D6A4F; }

/* Category tabs */
.category-tabs { display: flex; gap: 12px; margin-bottom: 32px; flex-wrap: wrap; }
.category-tabs a { padding: 10px 24px; border-radius: 24px; font-size: 14px; font-weight: 500; background: #fff; color: #2C3E50; border: 2px solid #E8E8E8; transition: all 0.2s; }
.category-tabs a:hover { border-color: #95D5B2; color: #2D6A4F; }
.category-tabs a.active { background: #2D6A4F; color: #fff; border-color: #2D6A4F; }

/* Card grid */
.card-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 24px; }
.card { background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); overflow: hidden; display: flex; flex-direction: column; transition: transform 0.2s, box-shadow 0.2s; }
.card:hover { transform: translateY(-4px); box-shadow: 0 8px 24px rgba(0,0,0,0.1); }
.card-image { width: 100%; height: 200px; display: flex; align-items: center; justify-content: center; overflow: hidden; background: linear-gradient(135deg, #D8F3DC, #B7E4C7); }
.card-image img { width: 100%; height: 100%; object-fit: cover; }
.card-image .placeholder { background: linear-gradient(135deg, #D8F3DC, #B7E4C7); width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; color: #95D5B2; font-size: 48px; }
.card-image .emoji-hero { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 88px; line-height: 1; }
.card-body { padding: 20px; flex: 1; display: flex; flex-direction: column; gap: 12px; }
.card-name { font-size: 18px; font-weight: 700; color: #2C3E50; }
.card-meta { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge-green { background: #D4EDDA; color: #155724; }
.badge-blue { background: #D1ECF1; color: #0C5460; }
.card-plot { font-size: 13px; color: #7F8C8D; display: flex; align-items: center; gap: 4px; }
.card-desc { font-size: 13px; color: #7F8C8D; line-height: 1.5; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.price { color: #D8A48F; font-size: 22px; font-weight: 700; }
.price-unit { font-size: 14px; color: #7F8C8D; font-weight: 400; }
.card-actions { display: flex; align-items: center; gap: 8px; margin-top: auto; padding-top: 12px; border-top: 1px solid #F0F0F0; flex-wrap: wrap; }
.card-cart-form { display: flex; align-items: center; gap: 6px; margin-top: 8px; }
.btn { padding: 8px 16px; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; border: none; transition: all 0.2s; display: inline-flex; align-items: center; gap: 6px; }
.btn-sm { padding: 6px 12px; font-size: 12px; }
.btn-secondary { background: #fff; color: #2D6A4F; border: 2px solid #95D5B2; }
.btn-secondary:hover { background: #D8F3DC; }
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
.btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(45,106,79,0.3); }
.qty-input { width: 50px; padding: 6px 8px; border: 2px solid #E8E8E8; border-radius: 8px; text-align: center; font-size: 13px; outline: none; }
.qty-input:focus { border-color: #2D6A4F; }

/* Empty state */
.empty-state { text-align: center; padding: 80px 20px; color: #7F8C8D; }
.empty-state i { font-size: 56px; margin-bottom: 16px; display: block; }
.empty-state p { font-size: 18px; margin-bottom: 16px; }
.empty-state a { color: #2D6A4F; font-weight: 600; text-decoration: underline; }

/* User menu */
.user-menu { margin-left: auto; position: relative; }
.user-name { color: rgba(255,255,255,0.9); font-size: 14px; font-weight: 500; cursor: pointer; padding: 8px 16px; border-radius: 20px; transition: background 0.2s; }
.user-name:hover { background: rgba(255,255,255,0.1); }
.user-dropdown { display: none; position: absolute; top: 100%; right: 0; background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.15); min-width: 160px; padding: 8px 0; z-index: 1001; }
.user-menu:hover .user-dropdown { display: block; }
.user-dropdown a { display: block; padding: 10px 16px; color: #2C3E50; font-size: 14px; transition: background 0.2s; }
.user-dropdown a:hover { background: #F0F0F0; }
.user-dropdown hr { margin: 4px 0; border-color: #E8E8E8; }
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
    <a href="${pageContext.request.contextPath}/farming/my-records">我的记录</a>
  </div>
  <div class="user-menu">
    <span class="user-name"><c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/></span>
    <div class="user-dropdown">
      <a href="${pageContext.request.contextPath}/member/account"><i class="fas fa-user"></i> 个人中心</a>
      <a href="${pageContext.request.contextPath}/shop/order"><i class="fas fa-receipt"></i> 我的订单</a>
      <a href="${pageContext.request.contextPath}/farming/records"><i class="fas fa-seedling"></i> 我的记录</a>
      <hr style="margin: 4px 0; border-color: rgba(255,255,255,0.2);">
      <a href="${pageContext.request.contextPath}/member/logout" style="color: #ff6b6b;"><i class="fas fa-sign-out-alt"></i> 退出登录</a>
    </div>
  </div>
</nav>

<div class="container">
  <h2 class="page-title"><i class="fas fa-store"></i> 有机商城</h2>

  <div class="category-tabs">
    <a href="${pageContext.request.contextPath}/shop/products" class="<c:out value="${empty category ? 'active' : ''}"/>">全部</a>
    <a href="${pageContext.request.contextPath}/shop/products?category=蔬菜" class="<c:out value="${category eq '蔬菜' ? 'active' : ''}"/>">蔬菜</a>
    <a href="${pageContext.request.contextPath}/shop/products?category=水果" class="<c:out value="${category eq '水果' ? 'active' : ''}"/>">水果</a>
    <a href="${pageContext.request.contextPath}/shop/products?category=粮食" class="<c:out value="${category eq '粮食' ? 'active' : ''}"/>">粮食</a>
    <a href="${pageContext.request.contextPath}/shop/products?category=禽蛋" class="<c:out value="${category eq '禽蛋' ? 'active' : ''}"/>">禽蛋</a>
  </div>

  <c:choose>
    <c:when test="${not empty productList}">
      <div class="card-grid">
        <c:forEach items="${productList}" var="product">
          <div class="card">
            <div class="card-image">
              <c:choose>
                <c:when test="${not empty product.imageUrl}">
                  <c:set var="imgUrl" value="${product.imageUrl}"/>
                  <c:choose>
                    <c:when test="${imgUrl.startsWith('http://') || imgUrl.startsWith('https://') || imgUrl.startsWith('/')}">
                      <img src="${sf:attr(imgUrl)}" alt="${sf:attr(product.productName)}" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                      <div class="placeholder" style="display:none;"><i class="fas fa-box-open"></i></div>
                    </c:when>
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
            <div class="card-body">
              <h3 class="card-name"><c:out value="${product.productName}"/></h3>
              <div class="card-meta">
                <span class="badge badge-green"><c:out value="${product.category}"/></span>
                <span class="card-plot"><i class="fas fa-map-marker-alt"></i> 产地: <c:out value="${product.plotName}"/></span>
              </div>
              <c:if test="${not empty product.organicCert}">
                <span class="badge badge-blue"><i class="fas fa-leaf"></i> <c:out value="${product.organicCert}"/></span>
              </c:if>
              <p class="card-desc"><c:out value="${product.description}"/></p>
              <div class="price"><fmt:formatNumber value="${product.price}" pattern="#,##0.00"/> <span class="price-unit">/<c:out value="${product.unit}"/></span></div>
              <div class="card-actions">
                <a href="${pageContext.request.contextPath}/shop/product/detail?productId=<c:out value="${product.productId}"/>" class="btn btn-sm btn-secondary">详情</a>
                <a href="${pageContext.request.contextPath}/trace?code=<c:out value="${product.traceCode}"/>" class="btn btn-sm btn-secondary" onclick="event.stopPropagation();">溯源</a>
              </div>
              <form action="${pageContext.request.contextPath}/shop/cart" method="post" class="card-cart-form">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="productId" value="<c:out value="${product.productId}"/>">
                <input type="number" name="quantity" value="1" min="1" max="<c:out value="${product.stock}"/>" class="qty-input">
                <button type="submit" class="btn btn-primary btn-sm">加入购物车</button>
              </form>
            </div>
          </div>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="empty-state">
        <i class="fas fa-store-slash"></i>
        <p>暂无产品</p>
        <a href="${pageContext.request.contextPath}/shop/products">查看全部产品</a>
      </div>
    </c:otherwise>
  </c:choose>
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
    <c:if test="${not empty successMsg}">showToast('${sf:jsString(successMsg)}', false);</c:if>
    <c:if test="${not empty errorMsg}">showToast('${sf:jsString(errorMsg)}', true);</c:if>
    <c:if test="${not empty flashMsg}">showToast('${sf:jsString(flashMsg)}', false);</c:if>
});
// flashMsg 已由 FlashConsumeFilter 复制到 requestScope 并从 session 清除
</script>

</body>
</html>
