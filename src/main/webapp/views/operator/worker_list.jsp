<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>员工管理 - 共享农庄</title>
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
    .toolbar {
      display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;
    }
    .toolbar .btn {
      padding: 10px 24px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: none; cursor: pointer; text-decoration: none;
      display: inline-block; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-add { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
    .btn-edit { background: linear-gradient(135deg, #D8A48F, #B5836D); color: #fff; }
    .btn-delete { background: linear-gradient(135deg, #dc3545, #c82333); color: #fff; }
    .btn:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.15); }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); overflow: hidden;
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
    .modal {
      display: none; position: fixed; top: 0; left: 0; right: 0; bottom: 0;
      background: rgba(0,0,0,0.5); z-index: 9999; align-items: center; justify-content: center;
    }
    .modal.show { display: flex; }
    .modal-content {
      background: #fff; border-radius: 16px; padding: 32px; width: 480px;
      box-shadow: 0 8px 32px rgba(0,0,0,0.2);
    }
    .modal-content h3 { color: #2D6A4F; margin-bottom: 20px; font-size: 18px; }
    .form-group { margin-bottom: 16px; }
    .form-group label { display: block; font-size: 13px; color: #666; margin-bottom: 6px; font-weight: 500; }
    .form-group input, .form-group select {
      width: 100%; padding: 10px 14px; border: 1px solid #e0e0e0;
      border-radius: 8px; font-size: 14px; font-family: inherit;
    }
    .modal-actions { display: flex; gap: 12px; justify-content: flex-end; margin-top: 20px; }
    .btn-cancel { background: #e0e0e0; color: #333; }
    .btn-save { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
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
      <li><a href="${pageContext.request.contextPath}/operator/worker" class="active"><i class="fas fa-users"></i> 员工管理</a></li>
      <li><a href="${pageContext.request.contextPath}/operator/worker/assign"><i class="fas fa-tasks"></i> 人员分配</a></li>
      <li><a href="${pageContext.request.contextPath}/member/logout"><i class="fas fa-sign-out-alt"></i> 退出登录</a></li>
    </ul>
  </div>

  <div class="main">
    <div class="topbar">
      <h1><i class="fas fa-users"></i> 员工管理</h1>
      <div class="admin-info">管理员</div>
    </div>

    <div class="content">
      <div class="toolbar">
        <h2 class="page-title"><i class="fas fa-users"></i> 员工列表</h2>
        <button class="btn btn-add" onclick="openAddModal()"><i class="fas fa-plus"></i> 新增员工</button>
      </div>

      <div class="card">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>姓名</th>
              <th>电话</th>
              <th>角色</th>
              <th>身份证</th>
              <th>状态</th>
              <th>创建时间</th>
              <th>操作</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach items="${workers}" var="w">
              <tr>
                <td><c:out value="${w.workerId}"/></td>
                <td><c:out value="${w.workerName}"/></td>
                <td><c:out value="${w.phone}"/></td>
                <td>
                  <c:choose>
                    <c:when test="${w.role == 'worker'}"><span class="badge badge-blue">员工</span></c:when>
                    <c:when test="${w.role == 'staff'}"><span class="badge badge-green">员工</span></c:when>
                    <c:when test="${w.role == 'manager'}"><span class="badge badge-green">管理员</span></c:when>
                    <c:otherwise><span class="badge badge-blue"><c:out value="${w.role}"/></span></c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${not empty w.idCard}">
                      <span class="idcard-masked" data-mask-id="ic-w-${w.workerId}">****<c:out value="${fn:substring(w.idCard, fn:length(w.idCard) - 4, fn:length(w.idCard))}"/></span>
                      <span class="idcard-full" data-full-id="ic-w-${w.workerId}" style="display:none;"><c:out value="${w.idCard}"/></span>
                      <a href="javascript:void(0);" class="idcard-toggle" data-target="ic-w-${w.workerId}" style="font-size:12px; color:#4A7C43; margin-left:4px; text-decoration:underline;">显示完整</a>
                    </c:when>
                    <c:otherwise>****</c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${w.status == '在职'}">
                      <span class="badge badge-green">在职</span>
                    </c:when>
                    <c:when test="${w.status == '离职'}">
                      <span class="badge badge-red">离职</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-blue"><c:out value="${w.status}"/></span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:if test="${not empty w.createdAt}">
                    <fmt:formatDate value="${w.createdAt}" pattern="yyyy-MM-dd"/>
                  </c:if>
                </td>
                <td>
                  <a href="${pageContext.request.contextPath}/operator/worker/assign?workerId=<c:out value='${w.workerId}'/>" class="btn btn-edit" style="padding:5px 14px;font-size:12px;">
                    <i class="fas fa-tasks"></i> 分配地块
                  </a>
                  <button class="btn btn-edit"
                          data-worker-id="<c:out value="${w.workerId}"/>"
                          data-worker-name="${sf:attr(w.workerName)}"
                          data-phone="${sf:attr(w.phone)}"
                          data-role="<c:out value="${w.role}"/>"
                          data-id-card="${sf:attr(w.idCard)}"
                          data-status="<c:out value="${w.status}"/>"
                          onclick="openEditModal(this)" style="padding:5px 14px;font-size:12px;">
                    <i class="fas fa-edit"></i> 编辑
                  </button>
                  <form method="post" action="${pageContext.request.contextPath}/operator/worker" style="display:inline;" onsubmit="return confirm('确定删除该员工？');">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                    <input type="hidden" name="action" value="delete"/>
                    <input type="hidden" name="workerId" value="<c:out value="${w.workerId}"/>"/>
                    <button type="submit" class="btn btn-delete" style="padding:5px 14px;font-size:12px;">
                      <i class="fas fa-trash"></i> 删除
                    </button>
                  </form>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<!-- Add/Edit Modal -->
<div class="modal" id="workerModal">
  <div class="modal-content">
    <h3 id="modalTitle"><i class="fas fa-plus"></i> 新增员工</h3>
    <form method="post" action="${pageContext.request.contextPath}/operator/worker" id="workerForm">
      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
      <input type="hidden" name="action" id="formAction" value="add"/>
      <input type="hidden" name="workerId" id="workerId"/>
      <div class="form-group">
        <label>姓名</label>
        <input type="text" name="workerName" id="workerName" required/>
      </div>
      <div class="form-group">
        <label>电话</label>
        <input type="text" name="phone" id="phone" required/>
      </div>
      <div class="form-group">
        <label>角色</label>
        <select name="role" id="role">
          <option value="worker">员工</option>
          <option value="staff">员工</option>
          <option value="manager">管理员</option>
        </select>
      </div>
      <div class="form-group">
        <label>身份证</label>
        <input type="text" name="idCard" id="idCard"/>
      </div>
      <div class="form-group">
        <label>状态</label>
        <select name="status" id="status">
          <option value="在职">在职</option>
          <option value="离职">离职</option>
        </select>
      </div>
      <div class="modal-actions">
        <button type="button" class="btn btn-cancel" onclick="closeModal()">取消</button>
        <button type="submit" class="btn btn-save">保存</button>
      </div>
    </form>
  </div>
</div>

<script>
function openAddModal() {
  document.getElementById('modalTitle').innerHTML = '<i class="fas fa-plus"></i> 新增员工';
  document.getElementById('formAction').value = 'add';
  document.getElementById('workerId').value = '';
  document.getElementById('workerName').value = '';
  document.getElementById('phone').value = '';
  document.getElementById('role').value = 'worker';
  document.getElementById('idCard').value = '';
  document.getElementById('status').value = '在职';
  document.getElementById('workerModal').classList.add('show');
}
function openEditModal(btn) {
  var d = btn.dataset;
  document.getElementById('modalTitle').innerHTML = '<i class="fas fa-edit"></i> 编辑员工';
  document.getElementById('formAction').value = 'edit';
  document.getElementById('workerId').value = d.workerId;
  document.getElementById('workerName').value = d.workerName;
  document.getElementById('phone').value = d.phone;
  document.getElementById('role').value = d.role;
  document.getElementById('idCard').value = d.idCard;
  document.getElementById('status').value = d.status;
  document.getElementById('workerModal').classList.add('show');
}
function closeModal() {
  document.getElementById('workerModal').classList.remove('show');
}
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
document.addEventListener('click', function(e) {
  var t = e.target;
  if (t && t.classList && t.classList.contains('idcard-toggle')) {
    var id = t.getAttribute('data-target');
    var masked = document.querySelector('.idcard-masked[data-mask-id="' + id + '"]');
    var full = document.querySelector('.idcard-full[data-full-id="' + id + '"]');
    if (!masked || !full) return;
    if (full.style.display === 'none' || full.style.display === '') {
      full.style.display = 'inline';
      masked.style.display = 'none';
      t.textContent = '隐藏';
    } else {
      full.style.display = 'none';
      masked.style.display = 'inline';
      t.textContent = '显示完整';
    }
  }
});
</script>
</body>
</html>
