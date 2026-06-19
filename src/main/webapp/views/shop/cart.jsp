<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>购物车 - 共享农庄</title>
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

/* Empty state */
.empty-state { text-align: center; padding: 80px 20px; color: #7F8C8D; }
.empty-state i { font-size: 64px; margin-bottom: 16px; display: block; }
.empty-state p { font-size: 18px; margin-bottom: 16px; }
.empty-state a { color: #2D6A4F; font-weight: 600; text-decoration: underline; }

/* Cart layout */
.cart-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.cart-main { flex: 1 1 65%; min-width: 500px; }
.cart-side { flex: 0 0 35%; min-width: 320px; }

/* Table */
.cart-table { width: 100%; border-collapse: collapse; background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
.cart-table th { background: #D8F3DC; color: #2D6A4F; padding: 14px 16px; font-size: 13px; text-align: left; font-weight: 600; }
.cart-table td { padding: 14px 16px; border-bottom: 1px solid #F0F0F0; font-size: 14px; vertical-align: middle; }
.cart-table tr:last-child td { border-bottom: none; }
.price { color: #D8A48F; font-weight: 700; }

.qty-input { width: 60px; padding: 7px 8px; border: 2px solid #E8E8E8; border-radius: 8px; text-align: center; font-size: 13px; outline: none; }
.qty-input:focus { border-color: #2D6A4F; }

/* Buttons */
.btn { padding: 8px 16px; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; border: none; transition: all 0.2s; display: inline-flex; align-items: center; gap: 6px; text-decoration: none; }
.btn-sm { padding: 6px 12px; font-size: 12px; }
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
.btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(45,106,79,0.3); }
.btn-danger { background: linear-gradient(135deg, #E74C3C, #C0392B); color: #fff; }
.btn-danger:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(231,76,60,0.3); }
.btn-accent { background: linear-gradient(135deg, #D8A48F, #C4836A); color: #fff; }
.btn-accent:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(216,164,143,0.3); }
.btn-ready { background: linear-gradient(135deg, #52B788, #2D6A4F); box-shadow: 0 0 16px rgba(45,106,79,0.4); transition: all 0.3s ease; }
.btn-ready:hover { box-shadow: 0 0 22px rgba(45,106,79,0.55); }

/* Summary card */
.summary-card { background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); padding: 24px; }
.summary-card h3 { font-size: 18px; color: #2C3E50; margin-bottom: 20px; }
.summary-total { font-size: 28px; color: #D8A48F; font-weight: 700; margin-bottom: 20px; padding-bottom: 20px; border-bottom: 1px solid #F0F0F0; }
.summary-total span { font-size: 14px; color: #7F8C8D; font-weight: 400; }
.input-field { width: 100%; padding: 12px 16px; border: 2px solid #E8E8E8; border-radius: 10px; font-size: 14px; outline: none; margin-bottom: 12px; transition: border-color 0.2s; }
.input-field:focus { border-color: #2D6A4F; }
.input-field::placeholder { color: #B0B0B0; }
.summary-card .btn { width: 100%; justify-content: center; font-size: 15px; padding: 14px; }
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
    <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
  </div>
</nav>

<div class="container">
  <h2 class="page-title"><i class="fas fa-shopping-cart"></i> 购物车</h2>

  <c:choose>
    <c:when test="${not empty cartList}">
      <div class="cart-row">

        <div class="cart-main">
          <table class="cart-table">
            <thead>
              <tr>
                <th>产品</th>
                <th>单价</th>
                <th>数量</th>
                <th>小计</th>
                <th>操作</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach items="${cartList}" var="item">
                <tr>
                  <td><strong><c:out value="${item.product.productName}"/></strong></td>
                  <td class="price"><c:out value="${item.product.price}"/></td>
                  <td>
                    <form action="${pageContext.request.contextPath}/shop/cart" method="post" style="display:inline;">
                      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                      <input type="hidden" name="action" value="update">
                      <input type="hidden" name="cartId" value="<c:out value="${item.cartId}"/>">
                      <button type="button" class="qty-btn" onclick="changeQty(this, -1)" style="width:28px;height:30px;border:2px solid #E8E8E8;background:#fff;border-radius:8px 0 0 8px;cursor:pointer;font-weight:700;">-</button>
                      <input type="number" name="quantity" value="<c:out value="${item.quantity}"/>" min="1" max="<c:out value="${item.product.stock}"/>" class="qty-input" style="border-radius:0;" onchange="var f=this.form; clearTimeout(window.__qtyTimer); window.__qtyTimer=setTimeout(function(){f.submit();},800);">
                      <button type="button" class="qty-btn" onclick="changeQty(this, 1)" style="width:28px;height:30px;border:2px solid #E8E8E8;background:#fff;border-left:none;border-radius:0 8px 8px 0;cursor:pointer;font-weight:700;">+</button>
                    </form>
                  </td>
                  <td class="price" style="font-weight:700;">
                    <fmt:formatNumber value="${item.product.price * item.quantity}" pattern="#,##0.00"/>
                  </td>
                  <td>
                    <form action="${pageContext.request.contextPath}/shop/cart" method="post" onsubmit="return confirm('确定从购物车移除该商品？');">
                      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                      <input type="hidden" name="action" value="remove">
                      <input type="hidden" name="cartId" value="<c:out value="${item.cartId}"/>">
                      <button type="submit" class="btn btn-danger btn-sm" aria-label="移除商品"><i class="fas fa-trash"></i></button>
                    </form>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <div class="cart-side">
          <div class="summary-card">
            <h3>订单摘要</h3>
            <div class="summary-total">
              <fmt:formatNumber value="${totalAmount}" pattern="#,##0.00"/>
              <span> 元</span>
            </div>

            <form action="${pageContext.request.contextPath}/shop/order" method="post" id="orderForm">
              <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
              <input type="hidden" name="action" value="place">
              <input type="text" name="receiverName" id="receiverName" class="input-field" placeholder="收件人姓名" required value="<c:out value='${sessionScope.realName}'/>">
              <input type="text" name="receiverPhone" id="receiverPhone" class="input-field" placeholder="联系电话" required value="<c:out value='${sessionScope.phone}'/>">
              <input type="text" name="shippingAddress" id="shippingAddress" class="input-field" placeholder="收货地址" required>
              <c:choose>
                <c:when test="${hasOutOfStock}">
                  <button type="button" id="submitOrderBtn" class="btn" style="background:#BDC3C7;color:#fff;cursor:not-allowed;" disabled>有商品缺货，无法结算</button>
                  <p style="color:#E74C3C;font-size:0.82rem;margin-top:8px;"><i class="fas fa-exclamation-circle"></i> 请移除缺货商品后再结算</p>
                </c:when>
                <c:otherwise>
                  <button type="submit" id="submitOrderBtn" class="btn btn-accent">提交订单</button>
                </c:otherwise>
              </c:choose>
            </form>
          </div>
        </div>

      </div>
    </c:when>
    <c:otherwise>
      <div class="empty-state">
        <i class="fas fa-shopping-cart"></i>
        <p>购物车还是空的</p>
        <a href="${pageContext.request.contextPath}/shop/products">去逛逛</a>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<script>
// #81 数量 ± 按钮
function changeQty(btn, delta) {
    var input = btn.parentNode.querySelector('input[name="quantity"]');
    if (!input) return;
    var min = parseInt(input.getAttribute('min') || '1', 10);
    var max = parseInt(input.getAttribute('max') || '999', 10);
    var v = parseInt(input.value || '1', 10) + delta;
    if (v < min) v = min;
    if (v > max) { alert('已达库存上限 ' + max); v = max; }
    input.value = v;
    input.dispatchEvent(new Event('change'));
}
(function() {
  var nameField = document.getElementById('receiverName');
  var phoneField = document.getElementById('receiverPhone');
  var addrField = document.getElementById('shippingAddress');
  var btn = document.getElementById('submitOrderBtn');

  function checkReady() {
    if (nameField && phoneField && addrField && btn) {
      if (nameField.value.trim() && phoneField.value.trim() && addrField.value.trim()) {
        btn.classList.add('btn-ready');
      } else {
        btn.classList.remove('btn-ready');
      }
    }
  }

  if (nameField) nameField.addEventListener('input', checkReady);
  if (phoneField) phoneField.addEventListener('input', checkReady);
  if (addrField) addrField.addEventListener('input', checkReady);

  window.handleSubmit = function() {
    if (btn) { btn.disabled = true; btn.textContent = '提交中...'; }
    return true;
  };
})();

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
