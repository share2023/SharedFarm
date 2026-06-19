<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>申请提交成功 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #FEFAE0; color: #333; min-height: 100vh;
    }
    nav {
      position: sticky; top: 0; z-index: 1000;
      background: #2D6A4F; height: 64px;
      display: flex; align-items: center; justify-content: space-between;
      padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15);
    }
    nav .logo { font-size: 20px; font-weight: 700; color: #fff; }
    nav .nav-links { display: flex; gap: 28px; list-style: none; }
    nav .nav-links a {
      color: rgba(255,255,255,0.85); text-decoration: none;
      font-size: 15px; font-weight: 500; transition: color 0.2s;
    }
    nav .nav-links a:hover { color: #fff; }
    .container { max-width: 900px; margin: 0 auto; padding: 32px 24px; }
    .success-header {
      text-align: center; padding: 40px 20px 24px;
    }
    .success-header .icon {
      font-size: 64px; color: #2D6A4F; margin-bottom: 16px;
    }
    .success-header h2 { color: #2D6A4F; font-size: 26px; }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px 28px; margin-bottom: 24px;
      transition: transform 0.25s, box-shadow 0.25s;
    }
    .card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    .card h3 { font-size: 18px; color: #2D6A4F; margin-bottom: 16px; }
    .card h3 i { margin-right: 8px; }
    .info-grid {
      display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px;
    }
    .info-item { padding: 10px 0; }
    .info-item .label { font-size: 13px; color: #999; margin-bottom: 4px; }
    .info-item .value { font-size: 15px; font-weight: 600; color: #333; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .price { color: #D8A48F; font-size: 22px; font-weight: 700; }
    table {
      width: 100%; border-collapse: collapse;
    }
    table thead th {
      background: #FAFAFA; padding: 12px 16px; text-align: left;
      font-size: 13px; font-weight: 600; color: #666;
      border-bottom: 2px solid #e8e8e8;
    }
    table tbody td {
      padding: 14px 16px; font-size: 14px; border-bottom: 1px solid #f0f0f0;
    }
    table tbody tr:hover { background: #fafffe; }
    .btn-row {
      display: flex; gap: 16px; justify-content: center; margin-top: 32px;
      flex-wrap: wrap;
    }
    .btn-primary {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; border: none; padding: 14px 36px;
      border-radius: 10px; font-size: 15px; font-weight: 600;
      cursor: pointer; transition: transform 0.2s, box-shadow 0.2s;
      text-decoration: none; display: inline-block; font-family: inherit;
      text-align: center;
    }
    .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    .btn-secondary {
      background: #fff; color: #2D6A4F; border: 2px solid #2D6A4F;
      padding: 12px 36px; border-radius: 10px; font-size: 15px; font-weight: 600;
      cursor: pointer; transition: transform 0.2s, background 0.2s;
      text-decoration: none; display: inline-block; font-family: inherit;
      text-align: center;
    }
    .btn-secondary:hover { transform: translateY(-2px); background: #f0faf3; }
    .toast {
      position: fixed; top: 80px; right: 30px; z-index: 9999;
      padding: 14px 24px; border-radius: 10px; font-size: 14px;
      font-weight: 500; box-shadow: 0 4px 20px rgba(0,0,0,0.15);
      display: none; animation: slideIn 0.3s ease; max-width: 380px;
    }
    .toast-success { background: #D4EDDA; color: #155724; border-left: 4px solid #28a745; }
    .toast-error { background: #F8D7DA; color: #721C24; border-left: 4px solid #dc3545; }
    @keyframes slideIn { from { transform: translateX(100px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
    @media (max-width: 600px) { .info-grid { grid-template-columns: 1fr; } }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
</nav>

<div class="container">
  <div class="success-header">
    <div class="icon">&#127881;</div>
    <h2>耕种申请已提交</h2>
  </div>

  <c:if test="${not empty record}">
    <div class="card">
      <h3><i class="fas fa-info-circle"></i> 申请信息</h3>
      <div class="info-grid">
        <div class="info-item">
          <div class="label">协议编号</div>
          <div class="value"><c:out value="${record.agreementNo}"/></div>
        </div>
        <div class="info-item">
          <div class="label">耕种模式</div>
          <div class="value">
            <c:choose>
              <c:when test="${record.farmingMode == '自种'}">
                <span class="badge badge-green">自种</span>
              </c:when>
              <c:otherwise>
                <span class="badge badge-blue"><c:out value="${record.farmingMode}"/></span>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
        <div class="info-item">
          <div class="label">地块名称</div>
          <div class="value"><c:out value="${plot.plotName}"/></div>
        </div>
        <div class="info-item">
          <div class="label">地块面积</div>
          <div class="value"><c:out value="${plot.area}"/> 亩</div>
        </div>
        <div class="info-item">
          <div class="label">起止日期</div>
          <div class="value">
            <fmt:formatDate value="${record.startDate}" pattern="yyyy-MM-dd"/> ~
            <fmt:formatDate value="${record.endDate}" pattern="yyyy-MM-dd"/>
          </div>
        </div>
        <div class="info-item">
          <div class="label">订金</div>
          <div class="value"><span class="price"><c:out value="${record.deposit}"/></span> 元</div>
        </div>
        <div class="info-item">
          <div class="label">审批状态</div>
          <div class="value">
            <c:choose>
              <c:when test="${record.approvalStatus == '待审批'}">
                <span class="badge badge-yellow">待审批</span>
              </c:when>
              <c:when test="${record.approvalStatus == '已通过'}">
                <span class="badge badge-green">已通过</span>
              </c:when>
              <c:when test="${record.approvalStatus == '已拒绝'}">
                <span class="badge badge-red">已拒绝</span>
              </c:when>
              <c:otherwise>
                <span class="badge badge-blue"><c:out value="${record.approvalStatus}"/></span>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </div>
    </div>
  </c:if>

  <c:if test="${not empty details}">
    <div class="card">
      <h3><i class="fas fa-seedling"></i> 作物种植明细</h3>
      <table>
        <thead>
          <tr>
            <th>作物名称</th>
            <th>种植面积 (亩)</th>
            <th>播种日期</th>
            <th>预计采收日期</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach items="${details}" var="detail">
            <tr>
              <td>
                <c:choose>
                  <c:when test="${not empty detail.crop}"><c:out value="${detail.crop.cropName}"/></c:when>
                  <c:otherwise>-</c:otherwise>
                </c:choose>
              </td>
              <td><c:out value="${detail.plantArea}"/></td>
              <td>
                <c:if test="${not empty detail.sowDate}">
                  <fmt:formatDate value="${detail.sowDate}" pattern="yyyy-MM-dd"/>
                </c:if>
                <c:if test="${empty detail.sowDate}">-</c:if>
              </td>
              <td>
                <c:if test="${not empty detail.expectedHarvestDate}">
                  <fmt:formatDate value="${detail.expectedHarvestDate}" pattern="yyyy-MM-dd"/>
                </c:if>
                <c:if test="${empty detail.expectedHarvestDate}">-</c:if>
              </td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </c:if>

  <div class="btn-row">
    <a href="${pageContext.request.contextPath}/farming/records" class="btn-primary">
      <i class="fas fa-list-check"></i> 查看我的记录
    </a>
    <a href="${pageContext.request.contextPath}/farming/plots" class="btn-secondary">
      <i class="fas fa-map-marked-alt"></i> 继续浏览地块
    </a>
  </div>
</div>

<script>
(function() {
  var toast = document.createElement('div');
  toast.className = 'toast';
  document.body.appendChild(toast);

  function showToast(msg, type) {
    if (!msg) return;
    toast.textContent = msg;
    toast.className = 'toast toast-' + type;
    toast.style.display = 'block';
    setTimeout(function() { toast.style.display = 'none'; }, 3500);
  }

  <c:if test="${not empty successMsg}">
  showToast('<c:out value="${successMsg}"/>', 'success');
  </c:if>
  <c:if test="${not empty errorMsg}">
  showToast('<c:out value="${errorMsg}"/>', 'error');
  </c:if>
})();
</script>
</body>
</html>
