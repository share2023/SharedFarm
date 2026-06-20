<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>采收交付 - 共享农庄</title>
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
      background: linear-gradient(135deg, #D8A48F, #B5836D);
      border-radius: 16px; padding: 24px 32px; margin-bottom: 28px;
      display: flex; align-items: center; gap: 16px;
      box-shadow: 0 4px 16px rgba(184,131,109,0.2);
    }
    .header-info i { font-size: 36px; color: #fff; }
    .header-info h2 { color: #fff; font-size: 22px; }
    h3 { color: #2D6A4F; font-size: 20px; margin-bottom: 16px; }
    h3 i { margin-right: 8px; }
    .task-card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 20px 24px; margin-bottom: 16px;
      border-left: 4px solid #D8A48F;
      transition: transform 0.25s, box-shadow 0.25s;
    }
    .task-card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.1); }
    .task-card .task-name { font-size: 17px; font-weight: 600; color: #2D6A4F; margin-bottom: 8px; }
    .task-card .task-meta { display: flex; gap: 24px; font-size: 14px; color: #666; margin-bottom: 14px; }
    .task-card .task-meta i { margin-right: 6px; color: #888; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-green { background: #D4EDDA; color: #155724; }
    .btn {
      padding: 8px 20px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: none; cursor: pointer; text-decoration: none;
      display: inline-block; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-confirm { background: linear-gradient(135deg, #D8A48F, #B5836D); color: #fff; }
    .btn:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.15); }
    .report-form {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px; margin-bottom: 16px;
    }
    .report-form h4 { color: #2D6A4F; margin-bottom: 16px; font-size: 16px; }
    .report-form textarea {
      width: 100%; padding: 12px; border: 1px solid #e0e0e0;
      border-radius: 10px; font-size: 14px; resize: vertical;
      min-height: 80px; font-family: inherit; margin-bottom: 12px;
    }
    .report-form input[type="file"] { margin-bottom: 12px; }
    .history-table {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); overflow: hidden;
    }
    .history-table table { width: 100%; border-collapse: collapse; }
    .history-table thead th {
      background: #FAFAFA; padding: 12px 16px; text-align: left;
      font-size: 13px; font-weight: 600; color: #666;
      border-bottom: 2px solid #e8e8e8;
    }
    .history-table tbody td {
      padding: 12px 16px; font-size: 14px; border-bottom: 1px solid #f0f0f0;
    }
    .history-table tbody tr:hover { background: #fafffe; }
    .empty-state { text-align: center; padding: 60px 20px; color: #999; }
    .empty-state i { font-size: 48px; display: block; margin-bottom: 12px; color: #ccc; }
    .empty-state p { font-size: 15px; }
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
    <i class="fas fa-basket-shopping"></i>
    <h2>采收交付</h2>
  </div>

  <h3><i class="fas fa-list"></i> 采收任务列表</h3>

  <c:choose>
    <c:when test="${not empty harvestTasks}">
      <c:forEach items="${harvestTasks}" var="task">
        <div class="task-card">
          <div class="task-name"><c:out value="${task.taskName}"/></div>
          <div class="task-meta">
            <span><i class="fas fa-layer-group"></i> <c:out value="${task.taskStage}"/></span>
            <span><i class="fas fa-calendar-alt"></i>
              <c:if test="${not empty task.plannedDate}">
                <fmt:formatDate value="${task.plannedDate}" pattern="yyyy-MM-dd"/>
              </c:if>
              <c:if test="${empty task.plannedDate}">-</c:if>
            </span>
            <span class="badge badge-yellow">进行中</span>
          </div>
          <div style="margin-bottom:12px;">
            <form method="post" action="${pageContext.request.contextPath}/worker/harvest" style="display:inline-block;margin-right:8px;">
              <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
              <input type="hidden" name="action" value="confirm"/>
              <input type="hidden" name="taskId" value="<c:out value="${task.taskId}"/>"/>
              <button type="submit" class="btn btn-confirm"><i class="fas fa-check"></i> 确认采收</button>
            </form>
          </div>
          <div class="report-form">
            <h4><i class="fas fa-file-alt"></i> 上报采收量</h4>
            <form method="post" action="${pageContext.request.contextPath}/worker/harvest" enctype="multipart/form-data">
              <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
              <input type="hidden" name="action" value="report"/>
              <input type="hidden" name="taskId" value="<c:out value="${task.taskId}"/>"/>
              <textarea name="description" placeholder="请输入采收量描述，如：番茄 20kg、黄瓜 15kg..."></textarea><br/>
              <input type="file" name="photo" accept="image/*"/><br/>
              <button type="submit" class="btn btn-confirm"><i class="fas fa-paper-plane"></i> 提交报告</button>
            </form>
          </div>
        </div>
      </c:forEach>
    </c:when>
    <c:otherwise>
      <div class="task-card">
        <div class="empty-state">
          <i class="fas fa-basket-shopping"></i>
          <p>暂无采收任务</p>
        </div>
      </div>
    </c:otherwise>
  </c:choose>

  <h3 style="margin-top:32px;"><i class="fas fa-history"></i> 采收历史记录</h3>
  <c:choose>
    <c:when test="${not empty harvestHistory}">
      <div class="history-table">
        <table>
          <thead>
            <tr>
              <th>任务ID</th>
              <th>报告内容</th>
              <th>上报日期</th>
              <th>照片</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach items="${harvestHistory}" var="report">
              <tr>
                <td><c:out value="${report.taskId}"/></td>
                <td><c:out value="${report.content}"/></td>
                <td>
                  <c:if test="${not empty report.reportDate}">
                    <fmt:formatDate value="${report.reportDate}" pattern="yyyy-MM-dd HH:mm"/>
                  </c:if>
                </td>
                <td>
                  <c:if test="${not empty report.imageUrl}">
                    <c:url value="/reports/download" var="reportDownloadUrl">
                      <c:param name="file" value="${report.imageUrl}"/>
                    </c:url>
                    <img src="${reportDownloadUrl}" alt="采收报告照片" style="width:50px;height:50px;object-fit:cover;border-radius:6px;" onerror="this.style.display='none'"/>
                  </c:if>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </c:when>
    <c:otherwise>
      <div class="task-card">
        <div class="empty-state">
          <i class="fas fa-clock"></i>
          <p>暂无历史记录</p>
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
