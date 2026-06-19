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
    <title>地块管理 - 运营后台 - 共享农庄</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27; --forest-deep: #1C3A19; --forest-mid: #4A7C43;
            --sage: #7BA05B; --sage-light: #A8C48A; --wheat: #E8B84A;
            --cream: #FDFDF5; --cream-warm: #F7F5EC; --earth: #3D2B1F;
            --earth-light: #6B4F3A; --mist: #EAF0E4; --danger: #C0392B;
            --danger-light: #FDEDEC; --info: #2980B9; --info-light: #EBF5FB;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream); color: var(--earth);
            min-height: 100vh; display: flex; flex-direction: column;
        }
        body::before {
            content: ''; position: fixed; inset: 0;
            background: radial-gradient(ellipse at 80% 5%, rgba(123,160,91,0.08) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .navbar-farm {
            background: rgba(253,253,245,0.92); backdrop-filter: blur(12px);
            border-bottom: 1px solid rgba(45,90,39,0.1);
            padding: 0 2rem; height: 72px; position: relative; z-index: 10;
        }
        .navbar-farm .navbar-brand {
            font-family: 'Cormorant Garamond', serif; font-size: 1.7rem; font-weight: 600;
            color: var(--forest) !important; display: flex; align-items: center; gap: 0.5rem;
        }
        .navbar-farm .brand-icon {
            width: 36px; height: 36px; background: var(--forest);
            border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white;
        }
        .navbar-farm .nav-links a {
            color: var(--earth-light) !important; font-size: 0.88rem; font-weight: 500;
            padding: 0.4rem 1.2rem; border-radius: 100px; text-decoration: none; transition: all 0.25s;
        }
        .navbar-farm .nav-links a:hover { color: var(--forest) !important; background: rgba(45,90,39,0.06); }
        .user-badge {
            display: flex; align-items: center; gap: 0.5rem;
            background: var(--mist); border-radius: 100px; padding: 0.35rem 1rem;
            font-size: 0.85rem; color: var(--forest-mid); font-weight: 500;
        }
        .user-badge .role-tag {
            background: var(--forest); color: white; border-radius: 100px;
            padding: 0.1rem 0.5rem; font-size: 0.7rem; text-transform: uppercase;
        }
        .main-wrapper {
            flex: 1; display: flex; max-width: 1280px; width: 100%;
            margin: 0 auto; padding: 2rem 1.5rem; gap: 1.5rem; position: relative; z-index: 1;
        }
        .sidebar { flex: 0 0 220px; }
        .sidebar-card {
            background: white; border-radius: 16px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            overflow: hidden; position: sticky; top: 2rem;
        }
        .sidebar-header {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            padding: 1.25rem 1.5rem; color: white;
        }
        .sidebar-header h3 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600;
        }
        .sidebar-header p { font-size: 0.78rem; opacity: 0.7; }
        .sidebar-nav { padding: 0.75rem; }
        .sidebar-nav a {
            display: flex; align-items: center; gap: 0.6rem;
            padding: 0.65rem 1rem; border-radius: 10px;
            color: var(--earth); text-decoration: none;
            font-size: 0.85rem; font-weight: 500; transition: all 0.2s;
        }
        .sidebar-nav a:hover, .sidebar-nav a.active {
            background: var(--mist); color: var(--forest);
        }
        .sidebar-nav a i { color: var(--forest-mid); font-size: 0.95rem; }
        .sidebar-nav a.active i { color: var(--forest); }
        .sidebar-nav a.nav-section {
            font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.06em;
            color: var(--earth-light); padding: 0.8rem 1rem 0.3rem; pointer-events: none;
        }
        .sidebar-nav hr { margin: 0.4rem 0; border-color: rgba(45,90,39,0.06); }
        .content-area { flex: 1; min-width: 0; }
        .page-title {
            font-family: 'Cormorant Garamond', serif; font-size: 1.8rem; font-weight: 600;
            color: var(--forest); margin-bottom: 0.3rem;
        }
        .page-subtitle { color: var(--earth-light); font-size: 0.88rem; margin-bottom: 1.5rem; }
        .content-card {
            background: white; border-radius: 16px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            margin-bottom: 1.5rem;
        }
        .content-header {
            padding: 1.25rem 1.75rem; border-bottom: 1px solid rgba(45,90,39,0.07);
            display: flex; align-items: center; justify-content: space-between;
        }
        .content-header h2 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600; color: var(--forest);
        }
        .content-header h2 i { margin-right: 0.5rem; color: var(--forest-mid); }
        .table-wrapper { overflow-x: auto; }
        table.table {
            width: 100%; border-collapse: collapse;
            font-size: 0.88rem; margin-bottom: 0;
        }
        table.table thead { background: var(--cream-warm); }
        table.table th {
            padding: 0.85rem 1.25rem; text-align: left;
            font-size: 0.75rem; font-weight: 600; text-transform: uppercase;
            letter-spacing: 0.05em; color: var(--earth-light);
            border-bottom: 1px solid rgba(45,90,39,0.08);
        }
        table.table td {
            padding: 0.9rem 1.25rem; border-bottom: 1px solid rgba(45,90,39,0.05);
            vertical-align: middle;
        }
        table.table tbody tr { transition: background 0.15s; }
        table.table tbody tr:hover { background: rgba(45,90,39,0.02); }
        table.table tbody tr:last-child td { border-bottom: none; }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.25rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .status-badge.idle { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.occupied { background: rgba(41,128,185,0.1); color: var(--info); }
        .status-badge.maintenance { background: rgba(232,184,74,0.12); color: var(--wheat); }
        .action-btns { display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap; }
        .btn-primary-custom {
            background: var(--forest); border: none; border-radius: 8px;
            color: white; padding: 0.45rem 1rem; font-size: 0.82rem; font-weight: 600;
            cursor: pointer; transition: all 0.2s; display: inline-flex; align-items: center; gap: 0.3rem;
        }
        .btn-primary-custom:hover { background: var(--forest-mid); box-shadow: 0 4px 12px rgba(45,90,39,0.2); }
        .btn-edit {
            background: rgba(45,90,39,0.08); border: none; border-radius: 8px;
            color: var(--forest-mid); padding: 0.35rem 0.75rem; font-size: 0.78rem; font-weight: 500;
            cursor: pointer; transition: all 0.2s;
        }
        .btn-edit:hover { background: var(--forest); color: white; }
        .btn-delete {
            background: transparent; border: 1.5px solid rgba(192,57,43,0.25);
            border-radius: 8px; color: var(--danger); padding: 0.35rem 0.75rem;
            font-size: 0.78rem; cursor: pointer; transition: all 0.2s;
        }
        .btn-delete:hover { background: var(--danger); color: white; }
        .btn-toggle {
            background: transparent; border: 1.5px solid rgba(123,160,91,0.35);
            border-radius: 8px; color: var(--sage); padding: 0.35rem 0.75rem;
            font-size: 0.78rem; cursor: pointer; transition: all 0.2s;
        }
        .btn-toggle:hover { background: var(--sage); color: white; }
        .empty-state {
            text-align: center; padding: 4rem 2rem; color: var(--earth-light);
        }
        .empty-state i { font-size: 3rem; opacity: 0.3; margin-bottom: 1rem; }
        .empty-state p { font-size: 0.92rem; }
        .alert-farm {
            border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem;
            display: flex; align-items: center; gap: 0.6rem;
        }
        .alert-farm.alert-success {
            background: rgba(74,124,67,0.08); border: 1px solid rgba(74,124,67,0.2);
        }
        .alert-farm.alert-danger {
            background: var(--danger-light); border: 1px solid rgba(192,57,43,0.2);
        }
        .alert-farm i { color: var(--sage); }
        .alert-farm.alert-danger i { color: var(--danger); }
        /* Modal */
        .modal-overlay {
            display: none; position: fixed; inset: 0; background: rgba(0,0,0,0.4);
            z-index: 1000; align-items: center; justify-content: center;
        }
        .modal-overlay.show { display: flex; }
        .modal-box {
            background: white; border-radius: 16px; width: 500px; max-width: 90vw;
            box-shadow: 0 20px 60px rgba(0,0,0,0.15);
        }
        .modal-header {
            padding: 1.25rem 1.75rem; border-bottom: 1px solid rgba(45,90,39,0.07);
            display: flex; align-items: center; justify-content: space-between;
        }
        .modal-header h3 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.2rem; font-weight: 600; color: var(--forest);
        }
        .modal-header h3 i { margin-right: 0.5rem; }
        .modal-body { padding: 1.5rem 1.75rem; }
        .modal-footer { padding: 1rem 1.75rem; border-top: 1px solid rgba(45,90,39,0.07); display: flex; gap: 0.75rem; justify-content: flex-end; }
        .form-group { margin-bottom: 1rem; }
        .form-group label { display: block; font-size: 0.82rem; font-weight: 600; color: var(--earth-light); margin-bottom: 0.4rem; }
        .form-control {
            width: 100%; padding: 0.55rem 0.85rem; border: 1.5px solid rgba(45,90,39,0.12);
            border-radius: 8px; font-size: 0.88rem; transition: border-color 0.2s;
            font-family: 'DM Sans', sans-serif;
        }
        .form-control:focus { outline: none; border-color: var(--forest-mid); }
        .footer-farm {
            background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08);
            padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem;
        }
        @media (max-width: 768px) {
            .main-wrapper { flex-direction: column; }
            .sidebar { flex: none; }
            .sidebar-card { position: static; }
        }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-farm">
    <div class="container-fluid">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/">
            <span class="brand-icon"><i class="bi bi-tree"></i></span>
            共享农庄
        </a>
        <div class="nav-links d-flex gap-3">
            <div class="user-badge">
                <i class="bi bi-person-fill"></i>
                <c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/>
                <span class="role-tag">管理员</span>
            </div>
            <a href="${pageContext.request.contextPath}/member/logout">
                <i class="bi bi-box-arrow-right me-1"></i>退出
            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <aside class="sidebar">
        <div class="sidebar-card">
            <div class="sidebar-header">
                <h3>运营后台</h3>
                <p>管理面板</p>
            </div>
            <div class="sidebar-nav">
                <a class="nav-section">用户管理</a>
                <a href="${pageContext.request.contextPath}/operator/member/approve">
                    <i class="bi bi-person-check"></i>会员审核
                </a>
                <a href="${pageContext.request.contextPath}/operator/member/list">
                    <i class="bi bi-people"></i>会员列表
                </a>
                <hr>
                <a class="nav-section">业务管理</a>
                <a href="${pageContext.request.contextPath}/operator/order/manage">
                    <i class="bi bi-bag"></i>订单管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/plot/manage" class="active">
                    <i class="bi bi-geo-alt"></i>地块管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/farming/approve">
                    <i class="bi bi-check-square"></i>耕种审批
                </a>
                <a href="${pageContext.request.contextPath}/operator/adoption/approve">
                    <i class="bi bi-heart"></i>认养审批
                </a>
                <hr>
                <a class="nav-section">运营分析</a>
                <a href="${pageContext.request.contextPath}/operator/stats">
                    <i class="bi bi-bar-chart"></i>数据统计
                </a>
            </div>
        </div>
    </aside>

    <div class="content-area">
        <h1 class="page-title">地块管理</h1>
        <p class="page-subtitle">管理农庄地块信息，包括新增、编辑、删除和状态切换</p>

        <c:if test="${not empty errorMsg}">
            <div class="alert alert-farm alert-danger mb-3">
                <i class="bi bi-exclamation-circle"></i>
                <c:out value="${errorMsg}"/>
            </div>
        </c:if>
        <c:if test="${not empty flashMsg}">
            <div class="alert alert-farm alert-success mb-3">
                <i class="bi bi-check-circle"></i>
                <c:out value="${flashMsg}"/>
            </div>
        </c:if>

        <div class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-geo-alt"></i>地块列表</h2>
                <button class="btn-primary-custom" onclick="openAddModal()">
                    <i class="bi bi-plus-lg"></i>新增地块
                </button>
            </div>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>地块名</th>
                            <th>位置</th>
                            <th>面积(平米)</th>
                            <th>土壤类型</th>
                            <th>租金(元/月)</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty plotList}">
                                <c:forEach var="plot" items="${plotList}">
                                    <tr>
                                        <td style="font-family: monospace; color: var(--earth-light);">#<c:out value="${plot.plotId}"/></td>
                                        <td style="font-weight: 600;"><c:out value="${plot.plotName}"/></td>
                                        <td><c:out value="${plot.location}"/></td>
                                        <td><c:out value="${plot.area}"/></td>
                                        <td><c:out value="${plot.soilType}"/></td>
                                        <td><c:out value="${plot.rentPrice}"/></td>
                                        <td>
                                            <span class="status-badge <c:out value="${plot.status == '空闲' ? 'idle' : plot.status == '占用' ? 'occupied' : 'maintenance'}"/>">
                                                <i class="bi bi-circle-fill" style="font-size: 0.5rem;"></i>
                                                <c:out value="${plot.status}"/>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="action-btns">
                                                <button class="btn-edit"
                                                        data-plot-id="<c:out value="${plot.plotId}"/>"
                                                        data-plot-name="<c:out value="${plot.plotName}"/>"
                                                        data-location="<c:out value="${plot.location}"/>"
                                                        data-area="<c:out value="${plot.area}"/>"
                                                        data-soil-type="<c:out value="${plot.soilType}"/>"
                                                        data-facilities="<c:out value="${plot.facilities}"/>"
                                                        data-rent-price="<c:out value="${plot.rentPrice}"/>"
                                                        data-status="<c:out value="${plot.status}"/>"
                                                        onclick="openEditModal(this)">
                                                    <i class="bi bi-pencil"></i>编辑
                                                </button>
                                                <form method="post" action="${pageContext.request.contextPath}/operator/plot/manage" style="display:inline;" onsubmit="return confirm('确定切换地块 ${sf:jsString(plot.plotName)} 的可用状态吗？');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="toggleStatus">
                                                    <input type="hidden" name="plotId" value="<c:out value="${plot.plotId}"/>">
                                                    <button type="submit" class="btn-toggle">
                                                        <i class="bi bi-arrow-repeat"></i>切换
                                                    </button>
                                                </form>
                                                <form method="post" action="${pageContext.request.contextPath}/operator/plot/manage" style="display:inline;" onsubmit="return confirm('确定删除该地块吗？')">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="plotId" value="<c:out value="${plot.plotId}"/>">
                                                    <button type="submit" class="btn-delete"<c:if test="${plot.status != '空闲'}"> disabled title="只有空闲地块可删除"</c:if>>
                                                        <i class="bi bi-trash"></i>删除
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="8">
                                        <div class="empty-state">
                                            <i class="bi bi-geo-alt"></i>
                                            <p>暂无地块数据</p>
                                        </div>
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Add/Edit Modal -->
<div class="modal-overlay" id="plotModal">
    <div class="modal-box">
        <div class="modal-header">
            <h3 id="modalTitle"><i class="bi bi-geo-alt"></i>新增地块</h3>
            <button onclick="closeModal()" style="background:none;border:none;font-size:1.2rem;cursor:pointer;color:var(--earth-light);">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
        <form id="plotForm" method="post" action="${pageContext.request.contextPath}/operator/plot/manage">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="action" id="formAction" value="add">
            <input type="hidden" name="plotId" id="plotId">
            <div class="modal-body">
                <div class="form-group">
                    <label>地块名称</label>
                    <input type="text" class="form-control" name="plotName" id="plotName" required>
                </div>
                <div class="form-group">
                    <label>位置</label>
                    <input type="text" class="form-control" name="location" id="location" required>
                </div>
                <div class="form-group">
                    <label>面积（平米）</label>
                    <input type="number" class="form-control" name="area" id="area" step="0.01" required>
                </div>
                <div class="form-group">
                    <label>土壤类型</label>
                    <input type="text" class="form-control" name="soilType" id="soilType" placeholder="如：沙质、黏土、壤土">
                </div>
                <div class="form-group">
                    <label>设施</label>
                    <input type="text" class="form-control" name="facilities" id="facilities" placeholder="如：喷灌、大棚、排灌系统">
                </div>
                <div class="form-group">
                    <label>租金（元/月）</label>
                    <input type="number" class="form-control" name="rentPrice" id="rentPrice" step="0.01" required>
                </div>
                <div class="form-group" id="statusGroup" style="display:none;">
                    <label>状态</label>
                    <select class="form-control" name="status" id="status">
                        <option value="空闲">空闲</option>
                        <option value="占用">占用</option>
                        <option value="维护中">维护中</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-delete" onclick="closeModal()" style="border-color: rgba(45,90,39,0.2); color: var(--earth-light);">取消</button>
                <button type="submit" class="btn-primary-custom">保存</button>
            </div>
        </form>
    </div>
</div>

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直送</p>
</footer>

<script>
function openAddModal() {
    document.getElementById('modalTitle').innerHTML = '<i class="bi bi-geo-alt"></i>新增地块';
    document.getElementById('formAction').value = 'add';
    document.getElementById('plotId').value = '';
    document.getElementById('plotForm').reset();
    document.getElementById('statusGroup').style.display = 'none';
    document.getElementById('plotModal').classList.add('show');
}

function openEditModal(btn) {
    var d = btn.dataset;
    document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil"></i>编辑地块';
    document.getElementById('formAction').value = 'edit';
    document.getElementById('plotId').value = d.plotId;
    document.getElementById('plotName').value = d.plotName;
    document.getElementById('location').value = d.location;
    document.getElementById('area').value = d.area;
    document.getElementById('soilType').value = d.soilType;
    document.getElementById('facilities').value = d.facilities;
    document.getElementById('rentPrice').value = d.rentPrice;
    document.getElementById('status').value = d.status;
    document.getElementById('statusGroup').style.display = 'block';
    document.getElementById('plotModal').classList.add('show');
}

function closeModal() {
    document.getElementById('plotModal').classList.remove('show');
}

document.getElementById('plotModal').addEventListener('click', function(e) {
    if (e.target === this) closeModal();
});
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
