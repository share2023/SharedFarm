<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>我的记录 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif; background: #F5F5F5; color: #333; min-height: 100vh; }
    a { text-decoration: none; color: inherit; }

    /* Top User Card */
    .user-header {
      background: linear-gradient(135deg, #2D6A4F, #52B788);
      padding: 32px 24px 60px;
      color: white;
    }
    .user-info { display: flex; align-items: center; gap: 16px; }
    .avatar {
      width: 64px; height: 64px; background: rgba(255,255,255,0.2);
      border-radius: 50%; display: flex; align-items: center; justify-content: center;
      font-size: 28px;
    }
    .user-detail h2 { font-size: 20px; margin-bottom: 4px; }
    .user-detail p { font-size: 13px; opacity: 0.8; }

    /* Tab Switch */
    .tab-container {
      background: white; margin: -40px 16px 0; border-radius: 16px;
      box-shadow: 0 4px 20px rgba(0,0,0,0.08); overflow: hidden;
    }
    .tab-bar { display: flex; border-bottom: 1px solid #eee; }
    .tab-item {
      flex: 1; padding: 16px 8px; text-align: center; font-size: 14px; font-weight: 600;
      color: #999; transition: all 0.2s; cursor: pointer; position: relative;
    }
    .tab-item.active { color: #2D6A4F; }
    .tab-item.active::after {
      content: ''; position: absolute; bottom: 0; left: 50%; transform: translateX(-50%);
      width: 40px; height: 3px; background: #2D6A4F; border-radius: 3px;
    }
    .tab-item i { display: block; font-size: 20px; margin-bottom: 6px; color: #ccc; }
    .tab-item.active i { color: #2D6A4F; }

    /* Content */
    .tab-content { display: none; padding: 16px; }
    .tab-content.active { display: block; }

    /* Record Card */
    .record-card {
      background: white; border-radius: 12px; padding: 16px; margin-bottom: 12px;
      box-shadow: 0 2px 8px rgba(0,0,0,0.04); border: 1px solid #f0f0f0;
    }
    .record-header {
      display: flex; justify-content: space-between; align-items: flex-start;
      margin-bottom: 12px;
    }
    .record-title { font-size: 15px; font-weight: 600; color: #333; }
    .record-time { font-size: 12px; color: #999; }
    .record-body { display: flex; justify-content: space-between; align-items: center; }
    .record-info { font-size: 13px; color: #666; }
    .record-price { font-size: 18px; font-weight: 700; color: #D8A48F; }

    /* Badge */
    .badge {
      display: inline-block; padding: 3px 10px; border-radius: 12px;
      font-size: 11px; font-weight: 600;
    }
    .badge-waiting { background: #FFF3CD; color: #856404; }
    .badge-success { background: #D4EDDA; color: #155724; }
    .badge-danger { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }

    /* Status Tag */
    .status-tag {
      padding: 4px 12px; border-radius: 16px; font-size: 12px; font-weight: 500;
    }
    .status-pending { background: #FFF3CD; color: #856404; }
    .status-approved { background: #D4EDDA; color: #155724; }
    .status-rejected { background: #F8D7DA; color: #721C24; }
    .status-progress { background: #D1ECF1; color: #0C5460; }
    .status-completed { background: #E8F5E9; color: #2E7D32; }

    /* Action Buttons */
    .action-row {
      display: flex; gap: 8px; margin-top: 12px; padding-top: 12px;
      border-top: 1px solid #f0f0f0;
    }
    .btn {
      padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 600;
      cursor: pointer; border: none; transition: all 0.2s; display: inline-flex;
      align-items: center; gap: 4px;
    }
    .btn-outline { background: white; color: #2D6A4F; border: 1px solid #95D5B2; }
    .btn-outline:hover { background: #F0FFF4; }
    .btn-danger { background: white; color: #dc3545; border: 1px solid #F8D7DA; }
    .btn-danger:hover { background: #FFF5F5; }
    .btn-primary { background: linear-gradient(135deg, #2D6A4F, #52B788); color: white; }
    .btn-primary:hover { box-shadow: 0 4px 12px rgba(45,106,79,0.3); }

    /* Order specific */
    .order-id { font-size: 12px; color: #999; }
    .order-info { font-size: 13px; color: #666; display: flex; flex-direction: column; gap: 2px; }

    /* Empty State */
    .empty-state {
      text-align: center; padding: 60px 20px;
    }
    .empty-state i { font-size: 48px; color: #ccc; margin-bottom: 16px; display: block; }
    .empty-state p { font-size: 14px; color: #999; margin-bottom: 16px; }
    .empty-state .btn { display: inline-flex; }

    /* Stats Row */
    .stats-row {
      display: flex; gap: 12px; margin-bottom: 16px;
    }
    .stat-item {
      flex: 1; background: white; padding: 12px; border-radius: 10px;
      text-align: center; border: 1px solid #f0f0f0;
    }
    .stat-value { font-size: 20px; font-weight: 700; color: #2D6A4F; }
    .stat-label { font-size: 11px; color: #999; margin-top: 2px; }

    /* Toast */
    .toast {
      position: fixed; top: 80px; left: 50%; transform: translateX(-50%);
      background: #2D6A4F; color: white; padding: 12px 24px; border-radius: 10px;
      font-size: 14px; font-weight: 500; z-index: 9999; opacity: 0;
      transition: opacity 0.3s; box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    }
    .toast.show { opacity: 1; }
    .toast.error { background: #dc3545; }

    /* Quick Links */
    .quick-links {
      display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px;
      padding: 16px; background: white; margin: 0 16px 16px; border-radius: 12px;
    }
    .quick-link {
      display: flex; flex-direction: column; align-items: center; gap: 6px;
      padding: 12px 4px; border-radius: 10px; background: #F9FFF9; transition: all 0.2s;
    }
    .quick-link:hover { background: #E8F5E9; }
    .quick-link i { font-size: 22px; color: #2D6A4F; }
    .quick-link span { font-size: 11px; color: #666; }

    @media (max-width: 768px) {
      .user-header { padding: 24px 16px 50px; }
      .tab-container { margin: -36px 12px 0; }
      .quick-links { grid-template-columns: repeat(4, 1fr); gap: 8px; }
    }
  </style>
</head>
<body>

<!-- User Header -->
<div class="user-header">
  <div class="user-info">
    <div class="avatar"><i class="fas fa-user"></i></div>
    <div class="user-detail">
      <h2><c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/></h2>
      <p>
        <c:choose>
          <c:when test="${sessionScope.role == 'admin'}">管理员</c:when>
          <c:when test="${sessionScope.approvalStatus == '已实名'}">已实名认证</c:when>
          <c:otherwise>未实名认证</c:otherwise>
        </c:choose>
      </p>
    </div>
    <a href="${pageContext.request.contextPath}/member/account" style="margin-left:auto;color:white;font-size:13px;">
      <i class="fas fa-cog"></i>
    </a>
  </div>
</div>

<!-- Quick Stats -->
<div class="stats-row" style="padding: 0 16px;">
  <div class="stat-item">
    <div class="stat-value"><c:out value="${orderCount != null ? orderCount : 0}"/></div>
    <div class="stat-label">全部订单</div>
  </div>
  <div class="stat-item">
    <div class="stat-value"><c:out value="${farmingCount != null ? farmingCount : 0}"/></div>
    <div class="stat-label">耕种记录</div>
  </div>
  <div class="stat-item">
    <div class="stat-value"><c:out value="${adoptionCount != null ? adoptionCount : 0}"/></div>
    <div class="stat-label">认养记录</div>
  </div>
</div>

<!-- Quick Links -->
<div class="quick-links">
  <a href="${pageContext.request.contextPath}/shop/order" class="quick-link">
    <i class="fas fa-file-invoice"></i>
    <span>全部订单</span>
  </a>
  <a href="${pageContext.request.contextPath}/farming/records" class="quick-link">
    <i class="fas fa-seedling"></i>
    <span>耕种记录</span>
  </a>
  <a href="${pageContext.request.contextPath}/farming/adoption/records" class="quick-link">
    <i class="fas fa-heart"></i>
    <span>认养记录</span>
  </a>
  <a href="${pageContext.request.contextPath}/member/account" class="quick-link">
    <i class="fas fa-user-cog"></i>
    <span>账户设置</span>
  </a>
</div>

<!-- Tab Container -->
<div class="tab-container">
  <div class="tab-bar">
    <div class="tab-item active" data-tab="orders" onclick="switchTab(this)">
      <i class="fas fa-file-invoice"></i>
      我的订单
    </div>
    <div class="tab-item" data-tab="farming" onclick="switchTab(this)">
      <i class="fas fa-seedling"></i>
      耕种记录
    </div>
    <div class="tab-item" data-tab="adoption" onclick="switchTab(this)">
      <i class="fas fa-heart"></i>
      认养记录
    </div>
  </div>

  <!-- Orders Tab -->
  <div id="tab-orders" class="tab-content active">
    <c:choose>
      <c:when test="${not empty orderList}">
        <c:forEach items="${orderList}" var="order">
          <div class="record-card">
            <div class="record-header">
              <div>
                <div class="record-title">订单 #<c:out value="${order.orderId}"/></div>
                <div class="order-info">
                  <span><fmt:formatDate value="${order.orderDate}" pattern="yyyy-MM-dd HH:mm"/></span>
                  <span><c:out value="${order.receiverName}"/> <c:out value="${order.receiverPhone}"/></span>
                </div>
              </div>
              <div>
                <span class="status-tag <c:out value="${order.status eq '待付款' ? 'status-pending' : order.status eq '已付款' ? 'status-progress' : order.status eq '已完成' ? 'status-completed' : 'status-rejected'}"/>">
                  <c:out value="${order.status}"/>
                </span>
              </div>
            </div>
            <div class="record-body">
              <div class="order-info">
                <span>收货地址：<c:out value="${order.shippingAddress}"/></span>
              </div>
              <div class="record-price">¥<fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00"/></div>
            </div>
            <div class="action-row">
              <a href="${pageContext.request.contextPath}/shop/order?action=detail&orderId=<c:out value="${order.orderId}"/>" class="btn btn-outline btn-sm">
                <i class="fas fa-eye"></i> 详情
              </a>
              <c:if test="${order.status eq '待付款'}">
                <a href="${pageContext.request.contextPath}/shop/payment?orderId=<c:out value="${order.orderId}"/>" class="btn btn-primary btn-sm">
                  <i class="fas fa-credit-card"></i> 付款
                </a>
                <form action="${pageContext.request.contextPath}/shop/order" method="post" style="display:inline;">
                  <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                  <input type="hidden" name="action" value="cancel">
                  <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                  <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('确定取消订单？')">
                    <i class="fas fa-times"></i> 取消
                  </button>
                </form>
              </c:if>
            </div>
          </div>
        </c:forEach>
      </c:when>
      <c:otherwise>
        <div class="empty-state">
          <i class="fas fa-file-invoice"></i>
          <p>暂无订单</p>
          <a href="${pageContext.request.contextPath}/shop/products" class="btn btn-primary">
            <i class="fas fa-shopping-bag"></i> 去购物
          </a>
        </div>
      </c:otherwise>
    </c:choose>
  </div>

  <!-- Farming Tab -->
  <div id="tab-farming" class="tab-content">
    <c:choose>
      <c:when test="${not empty farmingList}">
        <c:forEach items="${farmingList}" var="record">
          <div class="record-card">
            <div class="record-header">
              <div>
                <div class="record-title"><c:out value="${record.plotName}"/></div>
                <div class="order-info">
                  <span><c:out value="${record.farmingMode}"/> · <c:out value="${record.agreementNo}"/></span>
                  <span><fmt:formatDate value="${record.applyDate}" pattern="yyyy-MM-dd"/></span>
                </div>
              </div>
              <div>
                <span class="status-tag <c:out value="${record.approvalStatus eq '待审批' ? 'status-pending' : record.approvalStatus eq '已通过' ? record.farmingStatus eq '进行中' ? 'status-progress' : 'status-completed' : 'status-rejected'}"/>">
                  <c:out value="${record.approvalStatus}"/>
                </span>
              </div>
            </div>
            <div class="record-body">
              <div class="record-info">
                <span>耕种状态：<c:out value="${record.farmingStatus}"/></span>
                <span>租期：<fmt:formatDate value="${record.startDate}" pattern="yyyy-MM-dd"/> 至 <fmt:formatDate value="${record.endDate}" pattern="yyyy-MM-dd"/></span>
              </div>
              <div class="record-price">¥<fmt:formatNumber value="${record.deposit}" pattern="#,##0.00"/></div>
            </div>
            <div class="action-row">
              <a href="${pageContext.request.contextPath}/farming/detail?recordId=<c:out value="${record.recordId}"/>" class="btn btn-outline btn-sm">
                <i class="fas fa-eye"></i> 查看详情
              </a>
              <c:if test="${record.approvalStatus == '已通过'}">
                <a href="${pageContext.request.contextPath}/farming/progress?recordId=<c:out value="${record.recordId}"/>" class="btn btn-outline btn-sm">
                  <i class="fas fa-chart-line"></i> 查看进度
                </a>
              </c:if>
              <form action="${pageContext.request.contextPath}/farming/my-records" method="post" style="display:inline;margin-left:auto;">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="recordId" value="<c:out value="${record.recordId}"/>">
                <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('确定删除该耕种记录？')">
                  <i class="fas fa-trash-alt"></i> 删除
                </button>
              </form>
            </div>
          </div>
        </c:forEach>
      </c:when>
      <c:otherwise>
        <div class="empty-state">
          <i class="fas fa-seedling"></i>
          <p>暂无耕种记录</p>
          <a href="${pageContext.request.contextPath}/farming/plots" class="btn btn-primary">
            <i class="fas fa-map"></i> 去浏览地块
          </a>
        </div>
      </c:otherwise>
    </c:choose>
  </div>

  <!-- Adoption Tab -->
  <div id="tab-adoption" class="tab-content">
    <c:choose>
      <c:when test="${not empty adoptionList}">
        <c:forEach items="${adoptionList}" var="rec">
          <div class="record-card">
            <div class="record-header">
              <div>
                <div class="record-title"><c:out value="${rec.resourceName}"/></div>
                <div class="order-info">
                  <span>#<c:out value="${rec.recordId}"/> · <fmt:formatDate value="${rec.applyDate}" pattern="yyyy-MM-dd"/></span>
                  <span>数量：<c:out value="${rec.quantity}"/></span>
                </div>
              </div>
              <div>
                <span class="status-tag <c:out value="${rec.approvalStatus == '待审批' ? 'status-pending' : rec.approvalStatus == '已通过' ? 'status-approved' : 'status-rejected'}"/>">
                  <c:out value="${rec.approvalStatus}"/>
                </span>
              </div>
            </div>
            <div class="record-body">
              <div class="record-info">
                <span>认养资源</span>
              </div>
              <div class="record-price">¥<fmt:formatNumber value="${rec.totalPrice}" pattern="#,##0.00"/></div>
            </div>
            <div class="action-row">
              <a href="${pageContext.request.contextPath}/farming/adoption/detail?id=<c:out value="${rec.recordId}"/>" class="btn btn-outline btn-sm">
                <i class="fas fa-eye"></i> 查看详情
              </a>
              <c:if test="${rec.approvalStatus == '已通过'}">
                <a href="${pageContext.request.contextPath}/farming/adoption/track?id=<c:out value="${rec.recordId}"/>" class="btn btn-outline btn-sm">
                  <i class="fas fa-satellite-dish"></i> 认养追踪
                </a>
              </c:if>
              <form action="${pageContext.request.contextPath}/farming/adoption/records" method="post" style="display:inline;margin-left:auto;">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="recordId" value="<c:out value="${rec.recordId}"/>">
                <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('确定删除该认养记录？')">
                  <i class="fas fa-trash-alt"></i> 删除
                </button>
              </form>
            </div>
          </div>
        </c:forEach>
      </c:when>
      <c:otherwise>
        <div class="empty-state">
          <i class="fas fa-heart"></i>
          <p>暂无认养记录</p>
          <a href="${pageContext.request.contextPath}/farming/adoption/list" class="btn btn-primary">
            <i class="fas fa-heartbeat"></i> 去认养
          </a>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<!-- Toast -->
<div class="toast" id="toast"></div>

<script>
function switchTab(btn) {
  var tab = btn.dataset.tab;
  document.querySelectorAll('.tab-item').forEach(el => el.classList.remove('active'));
  document.querySelectorAll('.tab-content').forEach(el => el.classList.remove('active'));
  btn.classList.add('active');
  document.getElementById('tab-' + tab).classList.add('active');
}

function showToast(msg, isError) {
  var t = document.getElementById('toast');
  t.textContent = msg;
  t.className = 'toast' + (isError ? ' error' : '') + ' show';
  setTimeout(function() { t.classList.remove('show'); }, 3000);
}

window.addEventListener('DOMContentLoaded', function() {
  <c:if test="${not empty successMsg}">showToast('<c:out value="${successMsg}"/>', false);</c:if>
  <c:if test="${not empty errorMsg}">showToast('<c:out value="${errorMsg}"/>', true);</c:if>
});
</script>

</body>
</html>
