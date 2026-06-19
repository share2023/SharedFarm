<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>我的任务 - 共享农庄</title>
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
    nav .logout { color: rgba(255,255,255,0.7); text-decoration: none; font-size: 14px; }
    nav .logout:hover { color: #fff; }
    .container { max-width: 1100px; margin: 0 auto; padding: 32px 24px; }
    .header-info {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      border-radius: 16px; padding: 24px 32px; margin-bottom: 28px;
      display: flex; justify-content: space-between; align-items: center;
      box-shadow: 0 4px 16px rgba(45,106,79,0.2);
    }
    .header-info h2 { color: #fff; font-size: 22px; }
    .header-info h2 i { margin-right: 10px; }
    .stats { display: flex; gap: 32px; }
    .stat-item { text-align: center; }
    .stat-item .num { font-size: 28px; font-weight: 700; color: #D4EDDA; }
    .stat-item .label { font-size: 13px; color: rgba(255,255,255,0.8); margin-top: 4px; }
    h3 { color: #2D6A4F; font-size: 20px; margin-bottom: 16px; }
    h3 i { margin-right: 8px; }
    .task-card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 20px 24px; margin-bottom: 16px;
      border-left: 4px solid #40916C;
      transition: transform 0.25s, box-shadow 0.25s;
    }
    .task-card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.1); }
    .task-card .task-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
    .task-card .task-name { font-size: 17px; font-weight: 600; color: #2D6A4F; }
    .task-card .task-meta { display: flex; gap: 24px; font-size: 14px; color: #666; margin: 8px 0; }
    .task-card .task-meta i { margin-right: 6px; color: #888; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .btn {
      padding: 8px 20px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: none; cursor: pointer; text-decoration: none;
      display: inline-block; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-accept { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
    .btn-complete { background: linear-gradient(135deg, #D8A48F, #B5836D); color: #fff; }
    .btn:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.15); }
    .empty-state { text-align: center; padding: 80px 20px; color: #999; }
    .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #ccc; }
    .empty-state p { font-size: 16px; }
    .toast {
      position: fixed; top: 80px; right: 30px; z-index: 9999;
      padding: 14px 24px; border-radius: 10px; font-size: 14px;
      font-weight: 500; box-shadow: 0 4px 20px rgba(0,0,0,0.15);
      display: none; animation: slideIn 0.3s ease; max-width: 380px;
    }
    .toast-success { background: #D4EDDA; color: #155724; border-left: 4px solid #28a745; }
    .toast-error { background: #F8D7DA; color: #721C24; border-left: 4px solid #dc3545; }
    @keyframes slideIn { from { transform: translateX(100px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <div class="nav-links">
    <a href="${pageContext.request.contextPath}/worker/task"><i class="fas fa-tasks"></i> 我的任务</a>
    <a href="${pageContext.request.contextPath}/worker/harvest"><i class="fas fa-basket-shopping"></i> 采收交付</a>
  </div>
  <a href="${pageContext.request.contextPath}/logout" class="logout"><i class="fas fa-sign-out-alt"></i> 退出</a>
</nav>

<div class="container">
  <div class="header-info">
    <h2><i class="fas fa-user-circle"></i> <c:out value="${sessionScope.memberName}"/> 的任务</h2>
    <div class="stats">
      <div class="stat-item">
        <div class="num"><c:out value="${not empty taskList ? taskList.size() : 0}"/></div>
        <div class="label">全部任务</div>
      </div>
      <div class="stat-item">
        <div class="num"><c:out value="${not empty inProgressCount ? inProgressCount : 0}"/></div>
        <div class="label">进行中</div>
      </div>
      <div class="stat-item">
        <div class="num"><c:out value="${not empty completedCount ? completedCount : 0}"/></div>
        <div class="label">已完成</div>
      </div>
    </div>
  </div>

  <h3><i class="fas fa-list-check"></i> 任务列表</h3>

  <c:choose>
    <c:when test="${not empty taskList}">
      <c:forEach items="${taskList}" var="task">
        <div class="task-card">
          <div class="task-header">
            <span class="task-name"><c:out value="${task.taskName}"/></span>
            <c:choose>
              <c:when test="${task.status == '未开始'}">
                <span class="badge badge-blue">未开始</span>
              </c:when>
              <c:when test="${task.status == '进行中'}">
                <span class="badge badge-yellow">进行中</span>
              </c:when>
              <c:when test="${task.status == '已完成'}">
                <span class="badge badge-green">已完成</span>
              </c:when>
              <c:otherwise>
                <span class="badge badge-blue"><c:out value="${task.status}"/></span>
              </c:otherwise>
            </c:choose>
          </div>
          <div class="task-meta">
            <span><i class="fas fa-layer-group"></i> <c:out value="${task.taskStage}"/></span>
            <span><i class="fas fa-calendar-alt"></i>
              <c:if test="${not empty task.plannedDate}">
                <fmt:formatDate value="${task.plannedDate}" pattern="yyyy-MM-dd"/>
              </c:if>
              <c:if test="${empty task.plannedDate}">-</c:if>
            </span>
            <c:if test="${not empty task.actualDate}">
              <span><i class="fas fa-check-circle"></i> 完成日期：<fmt:formatDate value="${task.actualDate}" pattern="yyyy-MM-dd"/></span>
            </c:if>
          </div>
          <div class="task-actions">
            <c:if test="${task.status == '未开始'}">
              <form method="post" action="${pageContext.request.contextPath}/worker/task" style="display:inline;">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="accept"/>
                <input type="hidden" name="taskId" value="<c:out value="${task.taskId}"/>"/>
                <button type="submit" class="btn btn-accept"><i class="fas fa-hand-pointer"></i> 接单</button>
              </form>
            </c:if>
            <c:if test="${task.status == '进行中'}">
              <form method="post" action="${pageContext.request.contextPath}/worker/task" style="display:inline;">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="complete"/>
                <input type="hidden" name="taskId" value="<c:out value="${task.taskId}"/>"/>
                <button type="submit" class="btn btn-complete"><i class="fas fa-check-double"></i> 完成</button>
              </form>
            </c:if>
          </div>
        </div>
      </c:forEach>
    </c:when>
    <c:otherwise>
      <div class="task-card">
        <div class="empty-state">
          <i class="fas fa-inbox"></i>
          <p>暂无任务分配给您</p>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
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
