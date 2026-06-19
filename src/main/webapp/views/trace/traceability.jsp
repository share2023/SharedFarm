<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>产品溯源 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #FEFAE0;
      color: #333;
      min-height: 100vh;
    }
    /* Front-end Nav */
    .front-nav {
      position: sticky;
      top: 0;
      z-index: 1000;
      background: #2D6A4F;
      height: 64px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 40px;
      box-shadow: 0 2px 8px rgba(0,0,0,0.15);
    }
    .front-nav .logo {
      font-size: 20px;
      font-weight: 700;
      color: #fff;
    }
    .front-nav .logo i {
      margin-right: 6px;
    }
    .front-nav .nav-links {
      display: flex;
      gap: 28px;
      list-style: none;
    }
    .front-nav .nav-links a {
      color: rgba(255,255,255,0.85);
      text-decoration: none;
      font-size: 15px;
      font-weight: 500;
      transition: color 0.2s;
    }
    .front-nav .nav-links a:hover { color: #fff; }
    .front-nav .nav-links a.active {
      color: #fff;
      font-weight: 700;
      border-bottom: 2px solid #FFD60A;
      padding-bottom: 4px;
    }
    /* Container */
    .container {
      max-width: 1000px;
      margin: 0 auto;
      padding: 32px 24px;
    }
    h2 {
      color: #2D6A4F;
      font-size: 26px;
      margin-bottom: 24px;
    }
    h2 i { margin-right: 10px; }
    h3 {
      color: #2D6A4F;
      font-size: 20px;
      margin-bottom: 16px;
    }
    h3 i { margin-right: 8px; }
    /* Card */
    .card {
      background: #fff;
      border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px;
      margin-bottom: 24px;
    }
    /* Search */
    .search-section {
      text-align: center;
      padding: 40px 20px;
    }
    .search-section p {
      font-size: 16px;
      color: #666;
      margin-bottom: 24px;
    }
    .search-form {
      display: flex;
      justify-content: center;
      gap: 10px;
    }
    .search-form input[type="text"] {
      padding: 12px 18px;
      border: 2px solid #95D5B2;
      border-radius: 10px;
      font-size: 15px;
      width: 360px;
      max-width: 100%;
      font-family: inherit;
      transition: border-color 0.2s;
    }
    .search-form input[type="text"]:focus {
      outline: none;
      border-color: #2D6A4F;
    }
    /* Search bar on top when product exists */
    .search-top {
      display: flex;
      justify-content: center;
      gap: 10px;
      margin-bottom: 24px;
    }
    .search-top input[type="text"] {
      padding: 10px 16px;
      border: 2px solid #95D5B2;
      border-radius: 10px;
      font-size: 14px;
      width: 300px;
      font-family: inherit;
      transition: border-color 0.2s;
    }
    .search-top input[type="text"]:focus {
      outline: none;
      border-color: #2D6A4F;
    }
    /* Trace header card */
    .trace-header {
      background: #D8F3DC;
      border-radius: 16px;
      padding: 24px;
      margin-bottom: 28px;
    }
    .trace-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 16px;
    }
    .trace-item {
      display: flex;
      flex-direction: column;
      gap: 4px;
    }
    .trace-item .trace-label {
      font-size: 12px;
      color: #666;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
    .trace-item .trace-value {
      font-size: 15px;
      font-weight: 600;
      color: #333;
    }
    .trace-item .trace-value.code {
      font-family: "Courier New", Courier, monospace;
      font-size: 14px;
      color: #2D6A4F;
      letter-spacing: 1px;
    }
    .trace-item h2 {
      margin: 0;
      font-size: 24px;
      color: #2D6A4F;
    }
    /* Badges */
    .badge {
      display: inline-block;
      padding: 4px 14px;
      border-radius: 20px;
      font-size: 13px;
      font-weight: 600;
      white-space: nowrap;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    /* Price */
    .price {
      color: #D8A48F;
      font-size: 22px;
      font-weight: 700;
    }
    /* Buttons */
    .btn {
      display: inline-block;
      padding: 9px 20px;
      border-radius: 10px;
      font-size: 14px;
      font-weight: 600;
      text-decoration: none;
      cursor: pointer;
      border: none;
      transition: transform 0.2s, box-shadow 0.2s;
      font-family: inherit;
      line-height: 1.4;
    }
    .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0,0,0,0.15); }
    .btn-primary {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff;
    }
    .btn-secondary {
      background: #fff;
      color: #2D6A4F;
      border: 2px solid #95D5B2;
    }
    /* Error message */
    .error-msg {
      background: #F8D7DA;
      color: #721C24;
      padding: 12px 20px;
      border-radius: 10px;
      margin-top: 16px;
      font-size: 14px;
      text-align: center;
    }
    /* Timeline */
    .timeline {
      position: relative;
      border-left: 3px solid #95D5B2;
      padding-left: 32px;
      margin-left: 8px;
    }
    .timeline-node {
      position: relative;
      margin-bottom: 24px;
      padding-bottom: 4px;
    }
    .timeline-node:last-child {
      margin-bottom: 0;
    }
    .timeline-node::before {
      content: '';
      position: absolute;
      left: -40px;
      top: 4px;
      width: 14px;
      height: 14px;
      border-radius: 50%;
      background: #2D6A4F;
    }
    .timeline-node .tl-stage {
      margin-bottom: 6px;
    }
    .timeline-node .tl-date {
      font-size: 13px;
      color: #888;
      margin-bottom: 6px;
    }
    .timeline-node .tl-content {
      font-size: 14px;
      color: #444;
      line-height: 1.6;
    }
    .timeline-node .tl-image {
      max-width: 300px;
      border-radius: 8px;
      margin-top: 8px;
    }
    /* Bottom link */
    .bottom-link {
      text-align: center;
      margin-top: 24px;
    }
    /* Responsive */
    @media (max-width: 768px) {
      .front-nav { padding: 0 16px; }
      .front-nav .nav-links { gap: 12px; }
      .front-nav .nav-links a { font-size: 13px; }
      .container { padding: 20px 12px; }
      .trace-grid { grid-template-columns: 1fr; }
      .search-form input[type="text"] { width: 100%; }
      .search-top { flex-direction: column; align-items: center; }
      .search-top input[type="text"] { width: 100%; }
    }
  </style>
</head>
<body>

<!-- Front-end Nav -->
<nav class="front-nav">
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

  <c:choose>
    <%-- No product found or error --%>
    <c:when test="${empty product || not empty errorMsg}">
      <h2><i class="fas fa-search-location"></i> 产品溯源</h2>
      <div class="card search-section">
        <p><i class="fas fa-qrcode" style="font-size:48px;display:block;margin-bottom:16px;color:#95D5B2;"></i></p>
        <p>输入产品溯源码，查看完整的农事生产与溯源信息</p>
        <form action="${pageContext.request.contextPath}/trace" method="get" class="search-form">
          <input type="text" name="code" placeholder="请输入产品溯源码" value="<c:out value="${param.code}"/>">
          <button type="submit" class="btn btn-primary">
            <i class="fas fa-search"></i> 查询
          </button>
        </form>
        <c:if test="${not empty errorMsg}">
          <div class="error-msg">
            <i class="fas fa-exclamation-circle"></i> <c:out value="${errorMsg}"/>
          </div>
        </c:if>
      </div>
    </c:when>

    <%-- Product found --%>
    <c:otherwise>
      <h2><i class="fas fa-search-location"></i> 产品溯源</h2>

      <!-- Search bar -->
      <div class="search-top">
        <form action="${pageContext.request.contextPath}/trace" method="get" style="display:flex;gap:10px;">
          <input type="text" name="code" placeholder="请输入产品溯源码" value="<c:out value="${param.code}"/>">
          <button type="submit" class="btn btn-primary">
            <i class="fas fa-search"></i> 查询
          </button>
        </form>
      </div>

      <!-- Trace Header Card -->
      <div class="trace-header">
        <div class="trace-grid">
          <div class="trace-item">
            <span class="trace-label">溯源码</span>
            <span class="trace-value code"><c:out value="${product.traceCode}"/></span>
          </div>
          <div class="trace-item">
            <span class="trace-label">产品名称</span>
            <span class="trace-value"><h2 style="display:inline;font-size:24px;"><c:out value="${product.productName}"/></h2></span>
          </div>
          <div class="trace-item">
            <span class="trace-label">分类</span>
            <span class="trace-value">
              <span class="badge badge-green"><c:out value="${product.category}"/></span>
            </span>
          </div>
          <div class="trace-item">
            <span class="trace-label">有机认证</span>
            <span class="trace-value">
              <c:choose>
                <c:when test="${not empty product.organicCert}">
                  <span class="badge badge-blue"><i class="fas fa-leaf"></i> <c:out value="${product.organicCert}"/></span>
                </c:when>
                <c:otherwise>—</c:otherwise>
              </c:choose>
            </span>
          </div>
          <div class="trace-item">
            <span class="trace-label"><i class="fas fa-map-marker-alt"></i> 产地</span>
            <span class="trace-value"><c:out value="${product.plotName}"/></span>
          </div>
          <div class="trace-item">
            <span class="trace-label">地块土质</span>
            <span class="trace-value">
              <c:choose>
                <c:when test="${not empty plot}"><c:out value="${plot.soilType}"/></c:when>
                <c:otherwise>—</c:otherwise>
              </c:choose>
            </span>
          </div>
        </div>
      </div>

      <!-- Timeline Section -->
      <div class="card">
        <h3><i class="fas fa-timeline"></i> 农事进度时间轴</h3>

        <c:choose>
          <c:when test="${not empty reports}">
            <div class="timeline">
              <c:forEach var="report" items="${reports}">
                <div class="timeline-node">
                  <div class="tl-stage">
                    <span class="badge badge-green"><c:out value="${report.farmStage}"/></span>
                  </div>
                  <div class="tl-date">
                    <i class="fas fa-calendar-alt"></i>
                    <fmt:formatDate value="${report.reportDate}" pattern="yyyy-MM-dd"/>
                  </div>
                  <div class="tl-content"><c:out value="${report.content}"/></div>
                  <c:if test="${not empty report.imageUrl}">
                    <img src="${pageContext.request.contextPath}/<c:out value="${report.imageUrl}"/>" alt="农事图片" class="tl-image">
                  </c:if>
                </div>
              </c:forEach>
            </div>
          </c:when>
          <c:otherwise>
            <div style="text-align:center;padding:36px;color:#999;font-size:14px;">
              <i class="fas fa-inbox" style="display:block;font-size:40px;margin-bottom:12px;color:#ccc;"></i>
              暂无农事进度记录
            </div>
          </c:otherwise>
        </c:choose>
      </div>

      <!-- Bottom link -->
      <div class="bottom-link">
        <a href="${pageContext.request.contextPath}/shop/products" class="btn btn-secondary">
          <i class="fas fa-arrow-left"></i> 返回商城
        </a>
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
    <c:if test="${not empty successMsg}">showToast('<c:out value="${successMsg}"/>', false);</c:if>
    <c:if test="${not empty errorMsg}">showToast('<c:out value="${errorMsg}"/>', true);</c:if>
});
</script>
</body>
</html>
