<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>人员分配 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #F5F5F5; color: #333;
    }
    .layout { display: flex; min-height: 100vh; }
    .sidebar {
      width: 240px; background: #2D6A4F; padding: 0;
      position: fixed; height: 100vh; overflow-y: auto;
    }
    .sidebar .logo {
      padding: 24px 20px; font-size: 18px; font-weight: 700;
      color: #fff; border-bottom: 1px solid rgba(255,255,255,0.1);
    }
    .sidebar .logo i { margin-right: 10px; }
    .sidebar ul { list-style: none; padding: 12px 0; }
    .sidebar ul li a {
      display: flex; align-items: center; padding: 13px 20px;
      color: rgba(255,255,255,0.75); text-decoration: none;
      font-size: 14px; transition: all 0.2s;
    }
    .sidebar ul li a i { width: 22px; margin-right: 10px; text-align: center; }
    .sidebar ul li a:hover, .sidebar ul li a.active { background: rgba(255,255,255,0.1); color: #fff; }
    .main { flex: 1; margin-left: 240px; }
    .topbar {
      background: #fff; height: 64px; padding: 0 32px;
      display: flex; align-items: center; justify-content: space-between;
      box-shadow: 0 2px 8px rgba(0,0,0,0.06);
    }
    .topbar h1 { font-size: 20px; color: #2D6A4F; font-weight: 600; }
    .topbar .admin-info { font-size: 14px; color: #666; }
    .content { padding: 32px; }
    .page-title { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    .page-title i { margin-right: 10px; }
    .btn {
      padding: 10px 24px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: none; cursor: pointer; text-decoration: none;
      display: inline-block; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-assign { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
    .btn-edit { background: linear-gradient(135deg, #D8A48F, #B5836D); color: #fff; }
    .btn-cancel { background: #e0e0e0; color: #333; }
    .btn:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.15); }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); overflow: hidden; margin-bottom: 24px;
    }
    table { width: 100%; border-collapse: collapse; }
    table thead th {
      background: #FAFAFA; padding: 14px 16px; text-align: left;
      font-size: 13px; font-weight: 600; color: #666;
      border-bottom: 2px solid #e8e8e8;
    }
    table tbody td {
      padding: 14px 16px; font-size: 14px; border-bottom: 1px solid #f0f0f0;
    }
    table tbody tr:hover { background: #fafffe; }
    .badge {
      display: inline-block; padding: 4px 14px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .badge-gray { background: #E2E3E5; color: #6C757D; }
    .assign-form {
      background: #fff; border-radius: 16px; padding: 28px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); margin-bottom: 24px;
      border-left: 4px solid #2D6A4F;
    }
    .assign-form h3 { color: #2D6A4F; margin-bottom: 16px; font-size: 18px; }
    .assign-form .form-group { margin-bottom: 16px; }
    .assign-form label { display: block; font-size: 13px; color: #666; margin-bottom: 6px; font-weight: 500; }
    .assign-form select {
      width: 100%; max-width: 400px; padding: 10px 14px;
      border: 1px solid #e0e0e0; border-radius: 8px; font-size: 14px;
    }
    .form-actions { display: flex; gap: 12px; margin-top: 8px; }
    .empty-state { text-align: center; padding: 60px 20px; color: #999; }
    .empty-state i { font-size: 48px; display: block; margin-bottom: 12px; color: #ccc; }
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
<div class="layout">
  <div class="sidebar">
    <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
    <ul>
      <li><a href="${pageContext.request.contextPath}/operator/dashboard"><i class="fas fa-chart-pie"></i> 运营概览</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/plot/manage"><i class="fas fa-map-marked-alt"></i> 地块管理</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/farming/approve"><i class="fas fa-check-circle"></i> 耕种审批</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/adoption/approve"><i class="fas fa-heart"></i> 认养审批</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/worker"><i class="fas fa-users"></i> 员工管理</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/worker/assign" class="active"><i class="fas fa-tasks"></i> 人员分配</a></li>
      <li><a href="${pageContext.request.contextPath}/member/logout"><i class="fas fa-sign-out-alt"></i> 退出登录</a></li>
    </ul>
  </div>

  <div class="main">
    <div class="topbar">
      <h1><i class="fas fa-tasks"></i> 人员分配</h1>
      <div class="admin-info">管理员</div>
    </div>

    <div class="content">
      <h2 class="page-title"><i class="fas fa-tasks"></i> 在职员工地块分配</h2>

      <c:if test="${not empty targetWorker}">
        <div class="assign-form">
          <h3><i class="fas fa-map-pin"></i> 为 <c:out value="${targetWorker.workerName}"/> 分配地块</h3>
          <form method="post" action="${pageContext.request.contextPath}/operator/worker/assign">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
            <input type="hidden" name="action" value="assign"/>
            <input type="hidden" name="workerId" value="<c:out value='${targetWorker.workerId}'/>"/>
            <div class="form-group">
              <label>选择空闲地块</label>
              <select name="plotId">
                <option value="">-- 不分配 / 取消分配 --</option>
                <c:forEach items="${availablePlots}" var="p">
                  <option value="<c:out value='${p[0]}'/>" <c:if test="${targetWorker.assignedPlotId == p[0]}">selected</c:if>>
                    <c:out value="${p[1]}"/>
                  </option>
                </c:forEach>
              </select>
            </div>
            <div class="form-actions">
              <button type="submit" class="btn btn-assign"><i class="fas fa-check"></i> 确认分配</button>
              <a href="${pageContext.request.contextPath}/operator/worker/assign" class="btn btn-cancel">取消</a>
            </div>
          </form>
        </div>
      </c:if>

      <div class="card">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>姓名</th>
              <th>电话</th>
              <th>当前分配地块</th>
              <th>操作</th>
            </tr>
          </thead>
          <tbody>
            <c:choose>
              <c:when test="${empty workers}">
                <tr><td colspan="5"><div class="empty-state"><i class="fas fa-users"></i>暂无在职员工</div></td></tr>
              </c:when>
              <c:otherwise>
                <c:forEach items="${workers}" var="w">
                  <tr>
                    <td><c:out value="${w.workerId}"/></td>
                    <td><c:out value="${w.workerName}"/></td>
                    <td><c:out value="${w.phone}"/></td>
                    <td>
                      <c:choose>
                        <c:when test="${empty w.assignedPlotId}">
                          <span class="badge badge-gray">未分配</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge badge-blue">
                            <c:out value="${plotNameMap[w.assignedPlotId]}"/>
                          </span>
                        </c:otherwise>
                      </c:choose>
                    </td>
                    <td>
                      <a href="${pageContext.request.contextPath}/operator/worker/assign?workerId=<c:out value='${w.workerId}'/>" class="btn btn-edit" style="padding:5px 14px;font-size:12px;">
                        <i class="fas fa-tasks"></i>
                        <c:choose>
                          <c:when test="${empty w.assignedPlotId}">分配</c:when>
                          <c:otherwise>修改分配</c:otherwise>
                        </c:choose>
                      </a>
                    </td>
                  </tr>
                </c:forEach>
              </c:otherwise>
            </c:choose>
          </tbody>
        </table>
      </div>
    </div>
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
  <c:if test="${not empty sessionScope.successMsg}">
  showToast('<c:out value="${sessionScope.successMsg}"/>', 'success');
  </c:if>
  <c:if test="${not empty sessionScope.errorMsg}">
  showToast('<c:out value="${sessionScope.errorMsg}"/>', 'error');
  </c:if>
})();
</script>
</body>
</html>
