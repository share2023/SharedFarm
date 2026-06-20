<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>认养进度 - 共享农庄</title>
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
    /* #59 汉堡菜单 */
    .menu-toggle {
      display: none;
      background: rgba(255,255,255,0.1);
      border: 1px solid rgba(255,255,255,0.2);
      color: #fff;
      font-size: 18px;
      padding: 6px 12px;
      border-radius: 8px;
      cursor: pointer;
      margin-left: auto;
    }
    .menu-toggle:hover { background: rgba(255,255,255,0.2); }
    @media (max-width: 768px) {
      nav { padding: 0 16px; flex-wrap: wrap; height: auto; min-height: 64px; }
      .menu-toggle { display: inline-block; }
      nav .nav-links {
        display: none;
        order: 99;
        width: 100%;
        flex-direction: column;
        gap: 0;
        padding: 8px 0;
        background: #2D6A4F;
      }
      nav .nav-links.open { display: flex; }
      nav .nav-links li { width: 100%; }
      nav .nav-links a { display: block; padding: 12px 16px; }
    }
    .container { max-width: 960px; margin: 0 auto; padding: 32px 24px; }
    h2 { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    h2 i { margin-right: 10px; }
    h3 { color: #2D6A4F; font-size: 18px; margin: 24px 0 14px; padding-bottom: 10px; border-bottom: 2px solid #D8F3DC; }

    .summary-card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px 28px; margin-bottom: 24px;
    }
    .summary-card .row {
      display: flex; flex-wrap: wrap; gap: 20px 40px;
    }
    .summary-card .item { display: flex; flex-direction: column; gap: 4px; }
    .summary-card .label { font-size: 13px; color: #888; }
    .summary-card .value { font-size: 16px; font-weight: 600; color: #2C3E50; }

    .progress-section {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px 28px; margin-bottom: 24px;
    }
    .progress-header {
      display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;
    }
    .progress-header span { font-size: 15px; font-weight: 600; color: #2C3E50; }
    .progress-header .pct { font-size: 24px; font-weight: 700; color: #2D6A4F; }
    .progress-bar-outer {
      height: 14px; background: #E8F5E9; border-radius: 8px; overflow: hidden;
    }
    .progress-bar-inner {
      height: 100%; border-radius: 8px;
      background: linear-gradient(90deg, #52B788, #2D6A4F);
      transition: width 0.4s ease;
    }

    .task-card {
      background: #fff; border-radius: 12px;
      box-shadow: 0 1px 6px rgba(0,0,0,0.05);
      margin-bottom: 12px; overflow: hidden;
    }
    .task-header {
      display: flex; align-items: center; justify-content: space-between;
      padding: 16px 20px; cursor: pointer; transition: background 0.15s;
    }
    .task-header:hover { background: #F8FFF8; }
    .task-info { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; }
    .task-info .name { font-size: 16px; font-weight: 600; color: #2C3E50; }
    .task-info .stage { font-size: 13px; }
    .task-info .dates { font-size: 13px; color: #888; }
    .task-arrow { color: #2D6A4F; transition: transform 0.25s; }
    .task-arrow.open { transform: rotate(180deg); }

    .report-list { display: none; padding: 0 20px 20px; background: #FAFAFA; border-top: 1px solid #eee; }
    .report-list.open { display: block; }
    .report-item {
      padding: 14px 0; border-bottom: 1px solid #eee;
      display: flex; gap: 16px; align-items: flex-start;
    }
    .report-item:last-child { border-bottom: none; }
    .report-item img {
      width: 120px; height: 90px; object-fit: cover; border-radius: 8px;
      flex-shrink: 0; background: #eee;
    }
    .report-body { flex: 1; }
    .report-body .meta { font-size: 13px; color: #888; margin-bottom: 6px; }
    .report-body .content-text { font-size: 14px; color: #333; line-height: 1.6; }

    .badge {
      display: inline-block; padding: 4px 14px; border-radius: 20px;
      font-size: 13px; font-weight: 600; white-space: nowrap;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .btn-back {
      display: inline-block; margin-bottom: 20px;
      background: #fff; color: #2D6A4F; text-decoration: none;
      padding: 9px 20px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: 2px solid #95D5B2; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-back:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.1); }
    .empty-state { text-align: center; padding: 40px 20px; color: #999; font-size: 14px; }
    .empty-state i { font-size: 40px; display: block; margin-bottom: 12px; color: #ccc; }

    @media (max-width: 768px) {
      nav { padding: 0 16px; }
      .container { padding: 16px; }
      .summary-card .row { gap: 12px; }
      .report-item { flex-direction: column; }
      .report-item img { width: 100%; height: auto; }
    }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <button type="button" class="menu-toggle" aria-label="菜单" onclick="toggleMenu(this)">☰</button>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
</nav>

<div class="container">
  <a href="${pageContext.request.contextPath}/farming/adoption/records" class="btn-back">
    <i class="fas fa-arrow-left"></i> 返回认养记录
  </a>
  <h2><i class="fas fa-chart-line"></i> 认养进度</h2>

  <div class="summary-card">
    <div class="row">
      <div class="item">
        <span class="label">认养资源</span>
        <span class="value"><c:out value="${record.resourceName}"/></span>
      </div>
      <div class="item">
        <span class="label">认养数量</span>
        <span class="value"><c:out value="${record.quantity}"/></span>
      </div>
      <div class="item">
        <span class="label">总金额</span>
        <span class="value">&yen;<fmt:formatNumber value="${record.totalPrice}" pattern="#,##0.00"/></span>
      </div>
      <div class="item">
        <span class="label">申请日期</span>
        <span class="value">
          <c:if test="${not empty record.applyDate}">
            <fmt:formatDate value="${record.applyDate}" pattern="yyyy-MM-dd"/>
          </c:if>
        </span>
      </div>
      <div class="item">
        <span class="label">审批状态</span>
        <span class="value">
          <c:choose>
            <c:when test="${record.approvalStatus == '已通过'}"><span class="badge badge-green">已通过</span></c:when>
            <c:when test="${record.approvalStatus == '待审批'}"><span class="badge badge-yellow">待审批</span></c:when>
            <c:when test="${record.approvalStatus == '已拒绝'}"><span class="badge badge-red">已拒绝</span></c:when>
            <c:otherwise><span class="badge badge-blue"><c:out value="${record.approvalStatus}"/></span></c:otherwise>
          </c:choose>
        </span>
      </div>
    </div>
  </div>

  <div class="progress-section">
    <div class="progress-header">
      <span><i class="fas fa-tasks"></i> 任务进度</span>
      <span class="pct">
        <c:choose>
          <c:when test="${totalTasks > 0}">
            <fmt:formatNumber value="${completedTasks / totalTasks * 100}" maxFractionDigits="0"/>%
          </c:when>
          <c:otherwise>0%</c:otherwise>
        </c:choose>
      </span>
    </div>
    <div class="progress-bar-outer">
      <div class="progress-bar-inner" style="width: <c:out value="${totalTasks > 0 ? completedTasks / totalTasks * 100 : 0}"/>%;"></div>
    </div>
    <div style="margin-top:8px;font-size:13px;color:#888;"><c:out value="${completedTasks}"/> / <c:out value="${totalTasks}"/> 个任务已完成</div>
  </div>

  <h3><i class="fas fa-list-check"></i> 任务详情</h3>

  <c:choose>
    <c:when test="${not empty taskReportMap}">
      <c:forEach items="${taskReportMap}" var="entry">
        <c:set var="task" value="${entry.key}"/>
        <c:set var="reports" value="${entry.value}"/>
        <div class="task-card">
          <div class="task-header" onclick="toggleTask(this)">
            <div class="task-info">
              <span class="name"><c:out value="${task.taskName}"/></span>
              <span class="stage">
                <c:if test="${not empty task.taskStage}">
                  <span class="badge badge-blue"><c:out value="${task.taskStage}"/></span>
                </c:if>
              </span>
              <c:choose>
                <c:when test="${task.status == '已完成'}"><span class="badge badge-green">已完成</span></c:when>
                <c:when test="${task.status == '执行中'}"><span class="badge badge-blue">执行中</span></c:when>
                <c:when test="${task.status == '待执行'}"><span class="badge badge-yellow">待执行</span></c:when>
                <c:otherwise><span class="badge"><c:out value="${task.status}"/></span></c:otherwise>
              </c:choose>
              <span class="dates">
                <c:if test="${not empty task.plannedDate}">
                  计划：<fmt:formatDate value="${task.plannedDate}" pattern="yyyy-MM-dd"/>
                </c:if>
                <c:if test="${not empty task.actualDate}">
                  &nbsp;实际：<fmt:formatDate value="${task.actualDate}" pattern="yyyy-MM-dd"/>
                </c:if>
              </span>
            </div>
            <i class="fas fa-chevron-down task-arrow"></i>
          </div>
          <div class="report-list">
            <c:choose>
              <c:when test="${not empty reports}">
                <c:forEach items="${reports}" var="report">
                  <div class="report-item">
                    <c:if test="${not empty report.imageUrl}">
                      <c:url value="/reports/download" var="reportDownloadUrl">
                        <c:param name="file" value="${report.imageUrl}"/>
                      </c:url>
                      <img src="${reportDownloadUrl}" alt="现场图片" onerror="this.style.display='none'">
                    </c:if>
                    <div class="report-body">
                      <div class="meta">
                        <i class="far fa-calendar-alt"></i>
                        <fmt:formatDate value="${report.reportDate}" pattern="yyyy-MM-dd HH:mm"/>
                        <c:if test="${not empty report.farmStage}">
                          &nbsp;|&nbsp; <span class="badge badge-blue"><c:out value="${report.farmStage}"/></span>
                        </c:if>
                        &nbsp;|&nbsp; 管护人员 <c:out value="${not empty report.staffName ? report.staffName : '#'.concat(report.staffId)}"/>
                      </div>
                      <div class="content-text">
                        <c:choose>
                          <c:when test="${not empty report.content}"><c:out value="${report.content}"/></c:when>
                          <c:otherwise>（无文字说明）</c:otherwise>
                        </c:choose>
                      </div>
                    </div>
                  </div>
                </c:forEach>
              </c:when>
              <c:otherwise>
                <div class="empty-state">
                  <i class="far fa-clipboard"></i>
                  <p>暂无进度报告</p>
                </div>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </c:forEach>
    </c:when>
    <c:otherwise>
      <div class="summary-card">
        <div class="empty-state">
          <i class="fas fa-inbox"></i>
          <p>暂无任务数据</p>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<script>
// #59 汉堡菜单切换
function toggleMenu(btn) {
  var nav = btn ? btn.nextElementSibling : null;
  if (nav && (nav.classList.contains('menu-links') || nav.classList.contains('nav-links'))) {
    nav.classList.toggle('open');
  } else {
    var ml = document.querySelector('.menu-links') || document.querySelector('nav .nav-links');
    if (ml) ml.classList.toggle('open');
  }
}

function toggleTask(header) {
  var reportList = header.nextElementSibling;
  var arrow = header.querySelector('.task-arrow');
  reportList.classList.toggle('open');
  arrow.classList.toggle('open');
}
</script>
</body>
</html>
