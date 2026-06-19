<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>我的订单 - 共享农庄</title>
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

/* Table */
.order-table { width: 100%; border-collapse: collapse; background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
.order-table th { background: #D8F3DC; color: #2D6A4F; padding: 14px 16px; font-size: 13px; text-align: left; font-weight: 600; }
.order-table td { padding: 14px 16px; border-bottom: 1px solid #F0F0F0; font-size: 14px; vertical-align: middle; }
.order-table tr:last-child td { border-bottom: none; }
.price { color: #D8A48F; font-weight: 700; }

.badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge-yellow { background: #FFF3CD; color: #856404; }
.badge-blue { background: #D1ECF1; color: #0C5460; }
.badge-green { background: #D4EDDA; color: #155724; }
.badge-red { background: #F8D7DA; color: #721C24; }

/* Buttons */
.btn { padding: 8px 16px; border-radius: 10px; font-size: 13px; font-weight: 600; cursor: pointer; border: none; transition: all 0.2s; display: inline-flex; align-items: center; gap: 6px; text-decoration: none; }
.btn-sm { padding: 6px 12px; font-size: 12px; }
.btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
.btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(45,106,79,0.3); }
.btn-danger { background: linear-gradient(135deg, #E74C3C, #C0392B); color: #fff; }
.btn-danger:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(231,76,60,0.3); }
.btn-secondary { background: #fff; color: #2D6A4F; border: 2px solid #95D5B2; }
.btn-secondary:hover { background: #D8F3DC; }
.action-group { display: flex; gap: 8px; flex-wrap: wrap; }

/* Empty state */
.empty-state { text-align: center; padding: 80px 20px; color: #7F8C8D; }
.empty-state i { font-size: 56px; margin-bottom: 16px; display: block; }
.empty-state p { font-size: 18px; margin-bottom: 16px; }
.empty-state a { color: #2D6A4F; font-weight: 600; text-decoration: underline; }

/* Status tabs */
.status-tabs { display: flex; gap: 8px; margin-bottom: 20px; flex-wrap: wrap; }
.status-tab { padding: 8px 18px; border-radius: 100px; background: #fff; border: 2px solid #E8E8E8; color: #2C3E50; font-size: 13px; font-weight: 600; cursor: pointer; transition: all 0.2s; }
.status-tab:hover { border-color: #95D5B2; color: #2D6A4F; }
.status-tab.active { background: #2D6A4F; color: #fff; border-color: #2D6A4F; }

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
    <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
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
  <h2 class="page-title"><i class="fas fa-receipt"></i> 我的订单</h2>

  <!-- #81 状态筛选 tab -->
  <div class="status-tabs" id="statusTabs">
    <button type="button" class="status-tab active" data-status="all">全部</button>
    <button type="button" class="status-tab" data-status="待付款">待付款</button>
    <button type="button" class="status-tab" data-status="已付款">待发货</button>
    <button type="button" class="status-tab" data-status="已发货">待收货</button>
    <button type="button" class="status-tab" data-status="已完成">已完成</button>
    <button type="button" class="status-tab" data-status="已退款">已退款</button>
  </div>

  <c:choose>
    <c:when test="${not empty orderList}">
      <table class="order-table" id="orderTable">
        <thead>
          <tr>
            <th>订单编号</th>
            <th>下单日期</th>
            <th>金额</th>
            <th>状态</th>
            <th>物流单号</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach items="${orderList}" var="order">
            <tr data-status="<c:out value='${order.status}'/>">
              <td><strong>#<c:out value="${order.orderId}"/></strong></td>
              <td><fmt:formatDate value="${order.orderDate}" pattern="yyyy-MM-dd HH:mm"/></td>
              <td class="price"><fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></td>
              <td>
                <c:choose>
                  <c:when test="${order.status eq '待付款'}"><span class="badge badge-yellow">待付款</span></c:when>
                  <c:when test="${order.status eq '已付款'}"><span class="badge badge-blue">已付款</span></c:when>
                  <c:when test="${order.status eq '已发货'}"><span class="badge badge-blue">已发货</span></c:when>
                  <c:when test="${order.status eq '已完成'}"><span class="badge badge-green">已完成</span></c:when>
                  <c:when test="${order.status eq '已取消'}"><span class="badge badge-red">已取消</span></c:when>
                  <c:otherwise><span class="badge badge-blue"><c:out value="${order.status}"/></span></c:otherwise>
                </c:choose>
              </td>
              <td>
                <c:choose>
                  <c:when test="${not empty order.logisticsNo}">
                    <a href="https://www.kuaidi100.com/?nu=<c:out value='${order.logisticsNo}'/>" target="_blank" rel="noopener" style="color:#2D6A4F;text-decoration:underline;">
                      <c:out value="${order.logisticsNo}"/>
                    </a>
                  </c:when>
                  <c:otherwise>&mdash;</c:otherwise>
                </c:choose>
              </td>
              <td>
                <div class="action-group">
                  <a href="${pageContext.request.contextPath}/shop/order?action=detail&orderId=<c:out value="${order.orderId}"/>" class="btn btn-secondary btn-sm">详情</a>
                  <c:if test="${order.status eq '待付款'}">
                    <a href="${pageContext.request.contextPath}/shop/payment?orderId=<c:out value="${order.orderId}"/>" class="btn btn-primary btn-sm">付款</a>
                    <form action="${pageContext.request.contextPath}/shop/order" method="post" style="display:inline;" onsubmit="return confirm('确定取消订单 ${sf:jsString(order.orderId)} 吗？取消后将无法恢复。');">
                      <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                      <input type="hidden" name="action" value="cancel">
                      <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                      <button type="submit" class="btn btn-danger btn-sm">取消</button>
                    </form>
                  </c:if>
                  <c:if test="${order.status eq '支付中'}">
                    <span class="badge badge-yellow">支付中</span>
                  </c:if>
                  <c:if test="${order.status eq '已发货'}">
                    <form action="${pageContext.request.contextPath}/shop/order" method="post" style="display:inline;" onsubmit="return confirm('确认已收到订单 ${sf:jsString(order.orderId)} 的商品吗？确认后将无法申请退款。');">
                      <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                      <input type="hidden" name="action" value="confirmReceive">
                      <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                      <button type="submit" class="btn btn-sm" style="background:#27AE60;color:#fff;padding:6px 12px;font-size:12px;border-radius:10px;border:none;cursor:pointer;">
                        <i class="fas fa-check-circle"></i> 确认收货
                      </button>
                    </form>
                    <a href="${pageContext.request.contextPath}/shop/refund?orderId=<c:out value="${order.orderId}"/>" class="btn btn-sm" style="background:#E67E22;color:#fff;padding:6px 12px;font-size:12px;border-radius:10px;text-decoration:none;display:inline-flex;align-items:center;gap:4px;">
                      <i class="fas fa-undo"></i> 申请退款
                    </a>
                  </c:if>
                  <c:if test="${order.status eq '已付款'}">
                    <a href="${pageContext.request.contextPath}/shop/refund?orderId=<c:out value="${order.orderId}"/>" class="btn btn-sm" style="background:#E67E22;color:#fff;padding:6px 12px;font-size:12px;border-radius:10px;text-decoration:none;display:inline-flex;align-items:center;gap:4px;">
                      <i class="fas fa-undo"></i> 申请退款
                    </a>
                  </c:if>
                </div>
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </c:when>
    <c:otherwise>
      <div class="empty-state">
        <i class="fas fa-receipt"></i>
        <p>暂无订单</p>
        <a href="${pageContext.request.contextPath}/shop/products">去购物</a>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<script>
// #81 状态筛选
function filterByStatus(status) {
    var rows = document.querySelectorAll('#orderTable tbody tr');
    rows.forEach(function(r) {
        if (status === 'all' || r.getAttribute('data-status') === status) {
            r.style.display = '';
        } else {
            r.style.display = 'none';
        }
    });
}
document.addEventListener('DOMContentLoaded', function() {
    var tabs = document.querySelectorAll('.status-tab');
    tabs.forEach(function(tab) {
        tab.addEventListener('click', function() {
            tabs.forEach(function(t) { t.classList.remove('active'); });
            this.classList.add('active');
            filterByStatus(this.getAttribute('data-status'));
        });
    });
});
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
