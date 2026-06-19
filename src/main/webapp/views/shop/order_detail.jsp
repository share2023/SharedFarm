<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>订单详情 - 共享农庄</title>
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
.container { max-width: 1000px; margin: 0 auto; padding: 32px 24px; }
.page-title { font-size: 26px; font-weight: 700; margin-bottom: 28px; color: #2D6A4F; }

/* Info card */
.info-card { background: #F8FFF8; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); padding: 28px; margin-bottom: 28px; }
.info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px 40px; }
.info-cell { display: flex; align-items: flex-start; gap: 12px; font-size: 14px; }
.info-cell i { color: #2D6A4F; font-size: 16px; margin-top: 2px; width: 20px; text-align: center; flex-shrink: 0; }
.info-label { color: #7F8C8D; margin-bottom: 2px; font-size: 12px; font-weight: 500; }
.info-value { color: #2C3E50; font-weight: 600; }

/* Timeline */
.timeline-block { background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); padding: 28px; margin-bottom: 28px; }
.timeline-block h3 { font-size: 17px; color: #2C3E50; margin-bottom: 24px; }
.timeline { display: flex; align-items: flex-start; justify-content: space-between; position: relative; padding: 0 20px; }
.timeline::before { content: ''; position: absolute; top: 24px; left: 50px; right: 50px; height: 4px; background: #E8E8E8; z-index: 0; border-radius: 2px; }
.timeline.cancelled::before { display: none; }
.timeline-node { position: relative; z-index: 1; display: flex; flex-direction: column; align-items: center; gap: 10px; flex: 1; }
.timeline-dot { width: 48px; height: 48px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 18px; color: #fff; position: relative; }
.timeline-dot.passed { background: #27AE60; }
.timeline-dot.current { background: #F39C12; box-shadow: 0 0 0 6px rgba(243,156,18,0.2); }
.timeline-dot.future { background: #BDC3C7; }
.timeline-label { font-size: 13px; font-weight: 600; color: #7F8C8D; text-align: center; }
.timeline-label.active { color: #27AE60; }
.timeline-label.current-label { color: #F39C12; }

/* Cancelled special */
.timeline-cancelled { display: flex; justify-content: center; align-items: center; padding: 20px 0; }
.timeline-cancelled .timeline-dot { background: #E74C3C; width: 64px; height: 64px; font-size: 24px; box-shadow: 0 0 0 8px rgba(231,76,60,0.15); }

/* Table */
.item-table { width: 100%; border-collapse: collapse; background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
.item-table th { background: #D8F3DC; color: #2D6A4F; padding: 14px 16px; font-size: 13px; text-align: left; font-weight: 600; }
.item-table td { padding: 14px 16px; border-bottom: 1px solid #F0F0F0; font-size: 14px; vertical-align: middle; }
.item-table tr:last-child td { border-bottom: none; }
.item-table .total-row td { font-weight: 700; padding: 16px; }
.price { color: #D8A48F; font-weight: 700; }
.price-total { color: #D8A48F; font-size: 22px; font-weight: 700; }

/* Button */
.btn { padding: 12px 28px; border-radius: 10px; font-size: 14px; font-weight: 600; cursor: pointer; border: none; transition: all 0.2s; display: inline-flex; align-items: center; gap: 8px; text-decoration: none; }
.btn-secondary { background: #fff; color: #2D6A4F; border: 2px solid #95D5B2; }
.btn-secondary:hover { background: #D8F3DC; }
.back-row { margin-top: 28px; }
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
  <h2 class="page-title">订单详情 #<c:out value="${order.orderId}"/></h2>

  <!-- Block A: Order info -->
  <div class="info-card">
    <div class="info-grid">
      <div class="info-cell">
        <i class="fas fa-hashtag"></i>
        <div>
          <div class="info-label">订单编号</div>
          <div class="info-value"><c:out value="${order.orderId}"/></div>
        </div>
      </div>
      <div class="info-cell">
        <i class="fas fa-clock"></i>
        <div>
          <div class="info-label">下单时间</div>
          <div class="info-value"><fmt:formatDate value="${order.orderDate}" pattern="yyyy-MM-dd HH:mm:ss"/></div>
        </div>
      </div>
      <div class="info-cell">
        <i class="fas fa-truck"></i>
        <div>
          <div class="info-label">物流单号</div>
          <div class="info-value">
            <c:choose>
              <c:when test="${not empty order.logisticsNo}">
                <a href="https://www.kuaidi100.com/?nu=<c:out value='${order.logisticsNo}'/>" target="_blank" rel="noopener" style="color:#2D6A4F;text-decoration:underline;">
                  <c:out value="${order.logisticsNo}"/>
                </a>
              </c:when>
              <c:otherwise>暂无</c:otherwise>
            </c:choose>
          </div>
        </div>
      </div>
      <div class="info-cell">
        <i class="fas fa-user"></i>
        <div>
          <div class="info-label">收件人</div>
          <div class="info-value"><c:out value="${order.receiverName}"/></div>
        </div>
      </div>
      <div class="info-cell">
        <i class="fas fa-phone"></i>
        <div>
          <div class="info-label">联系电话</div>
          <div class="info-value"><c:out value="${order.receiverPhone}"/></div>
        </div>
      </div>
      <div class="info-cell">
        <i class="fas fa-map-marker-alt"></i>
        <div>
          <div class="info-label">收货地址</div>
          <div class="info-value"><c:out value="${order.shippingAddress}"/></div>
        </div>
      </div>
    </div>
  </div>

  <!-- Block B: Status timeline -->
  <div class="timeline-block">
    <h3><i class="fas fa-tasks"></i> 订单状态</h3>

    <c:choose>
      <c:when test="${order.status eq '已取消'}">
        <div class="timeline-cancelled">
          <div class="timeline-node">
            <div class="timeline-dot" style="background:#E74C3C;width:64px;height:64px;font-size:24px;box-shadow:0 0 0 8px rgba(231,76,60,0.15);">
              <i class="fas fa-times"></i>
            </div>
            <span class="timeline-label" style="color:#E74C3C;font-size:15px;">已取消</span>
          </div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="timeline">
          <c:set var="statusOrder" value="待付款,支付中,已付款,已发货,已完成"/>
          <c:set var="statusIcons" value="fa-credit-card,fa-hourglass-half,fa-check-circle,fa-truck,fa-box-check"/>
          <c:set var="currentIdx">
            <c:choose>
              <c:when test="${order.status eq '待付款'}">0</c:when>
              <c:when test="${order.status eq '支付中'}">1</c:when>
              <c:when test="${order.status eq '已付款'}">2</c:when>
              <c:when test="${order.status eq '已发货'}">3</c:when>
              <c:when test="${order.status eq '已完成'}">4</c:when>
              <c:otherwise>0</c:otherwise>
            </c:choose>
          </c:set>

          <div class="timeline-node">
            <c:choose>
              <c:when test="${currentIdx >= 0}">
                <div class="timeline-dot passed"><i class="fas fa-credit-card"></i></div>
                <span class="timeline-label active">待付款</span>
              </c:when>
              <c:otherwise>
                <div class="timeline-dot future"><i class="fas fa-credit-card"></i></div>
                <span class="timeline-label">待付款</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="timeline-node">
            <c:choose>
              <c:when test="${currentIdx >= 2}">
                <div class="timeline-dot passed"><i class="fas fa-hourglass-half"></i></div>
                <span class="timeline-label active">支付中</span>
              </c:when>
              <c:when test="${currentIdx == 1}">
                <div class="timeline-dot current"><i class="fas fa-hourglass-half"></i></div>
                <span class="timeline-label current-label">支付中</span>
              </c:when>
              <c:otherwise>
                <div class="timeline-dot future"><i class="fas fa-hourglass-half"></i></div>
                <span class="timeline-label">支付中</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="timeline-node">
            <c:choose>
              <c:when test="${currentIdx >= 3}">
                <div class="timeline-dot passed"><i class="fas fa-check-circle"></i></div>
                <span class="timeline-label active">已付款</span>
              </c:when>
              <c:when test="${currentIdx == 2}">
                <div class="timeline-dot current"><i class="fas fa-check-circle"></i></div>
                <span class="timeline-label current-label">已付款</span>
              </c:when>
              <c:otherwise>
                <div class="timeline-dot future"><i class="fas fa-check-circle"></i></div>
                <span class="timeline-label">已付款</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="timeline-node">
            <c:choose>
              <c:when test="${currentIdx >= 4}">
                <div class="timeline-dot passed"><i class="fas fa-truck"></i></div>
                <span class="timeline-label active">已发货</span>
              </c:when>
              <c:when test="${currentIdx == 3}">
                <div class="timeline-dot current"><i class="fas fa-truck"></i></div>
                <span class="timeline-label current-label">已发货</span>
              </c:when>
              <c:otherwise>
                <div class="timeline-dot future"><i class="fas fa-truck"></i></div>
                <span class="timeline-label">已发货</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="timeline-node">
            <c:choose>
              <c:when test="${currentIdx >= 5}">
                <div class="timeline-dot passed"><i class="fas fa-box-check"></i></div>
                <span class="timeline-label active">已完成</span>
              </c:when>
              <c:when test="${currentIdx == 4}">
                <div class="timeline-dot current"><i class="fas fa-box-check"></i></div>
                <span class="timeline-label current-label">已完成</span>
              </c:when>
              <c:otherwise>
                <div class="timeline-dot future"><i class="fas fa-box-check"></i></div>
                <span class="timeline-label">已完成</span>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </c:otherwise>
    </c:choose>
  </div>

  <!-- Block C: Item table -->
  <table class="item-table">
    <thead>
      <tr>
        <th>产品名称</th>
        <th>单价</th>
        <th>数量</th>
        <th>小计</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach items="${order.items}" var="item">
        <tr>
          <td><strong><c:out value="${item.productName}"/></strong></td>
          <td class="price"><fmt:formatNumber value="${item.unitPrice}" pattern="#,##0.00"/></td>
          <td><c:out value="${item.quantity}"/></td>
          <td class="price"><fmt:formatNumber value="${item.unitPrice * item.quantity}" pattern="#,##0.00"/></td>
        </tr>
      </c:forEach>
      <tr class="total-row">
        <td colspan="3" style="text-align:right;font-size:16px;">总计</td>
        <td class="price-total"><fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></td>
      </tr>
    </tbody>
  </table>

  <!-- Action buttons -->
  <div class="back-row" style="display:flex; gap:12px; flex-wrap:wrap;">
    <a href="${pageContext.request.contextPath}/shop/order" class="btn btn-secondary">返回订单列表</a>
    <c:if test="${order.status eq '待付款'}">
      <form action="${pageContext.request.contextPath}/shop/order" method="post" style="display:inline;" onsubmit="return confirm('确定取消订单 ${sf:jsString(order.orderId)} 吗？取消后将无法恢复。');">
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
        <input type="hidden" name="action" value="cancel">
        <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
        <button type="submit" class="btn" style="background:#E74C3C;color:#fff;">
          <i class="fas fa-times-circle"></i> 取消订单
        </button>
      </form>
      <a href="${pageContext.request.contextPath}/shop/payment?orderId=<c:out value="${order.orderId}"/>" class="btn btn-primary">去付款</a>
    </c:if>
    <c:if test="${order.status eq '已发货'}">
      <form action="${pageContext.request.contextPath}/shop/order" method="post" style="display:inline;" onsubmit="return confirm('确认已收到订单 ${sf:jsString(order.orderId)} 的商品吗？确认后将无法申请退款。');">
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
        <input type="hidden" name="action" value="confirmReceive">
        <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
        <button type="submit" class="btn" style="background:#27AE60;color:#fff;">
          <i class="fas fa-check-circle"></i> 确认收货
        </button>
      </form>
      <a href="${pageContext.request.contextPath}/shop/refund?orderId=<c:out value="${order.orderId}"/>" class="btn" style="background:#E67E22;color:#fff;">
        <i class="fas fa-undo"></i> 申请退款
      </a>
    </c:if>
    <c:if test="${order.status eq '已付款'}">
      <a href="${pageContext.request.contextPath}/shop/refund?orderId=<c:out value="${order.orderId}"/>" class="btn" style="background:#E67E22;color:#fff;">
        <i class="fas fa-undo"></i> 申请退款
      </a>
    </c:if>
  </div>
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
