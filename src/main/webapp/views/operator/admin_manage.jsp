<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员账号管理 - 共享农庄</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27; --forest-deep: #1C3A19; --forest-mid: #4A7C43;
            --sage: #7BA05B; --sage-light: #A8C48A; --wheat: #E8B84A;
            --cream: #FDFDF5; --cream-warm: #F7F5EC; --earth: #3D2B1F;
            --earth-light: #6B4F3A; --mist: #EAF0E4; --danger: #C0392B;
            --danger-light: #FDEDEC; --gold: #B8860B;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream); color: var(--earth);
            min-height: 100vh; display: flex; flex-direction: column;
        }
        body::before {
            content: ''; position: fixed; inset: 0;
            background: radial-gradient(ellipse at 85% 8%, rgba(123,160,91,0.08) 0%, transparent 50%);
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
            background: var(--gold); color: white; border-radius: 100px;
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
        .content-body { padding: 1.5rem 1.75rem; }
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
        .admin-name { font-weight: 600; color: var(--earth); }
        .admin-id { font-family: monospace; color: var(--earth-light); font-size: 0.82rem; }
        .role-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.2rem 0.6rem; font-size: 0.72rem; font-weight: 600;
        }
        .role-badge.admin { background: rgba(45,90,39,0.1); color: var(--forest-mid); }
        .role-badge.superadmin {
            background: linear-gradient(135deg, rgba(184,134,11,0.15), rgba(232,184,74,0.18));
            color: var(--gold);
        }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.25rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .status-badge.active { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.disabled { background: var(--danger-light); color: var(--danger); }
        .btn-action {
            background: transparent; border: 1.5px solid;
            border-radius: 8px; padding: 0.3rem 0.7rem; font-size: 0.76rem;
            cursor: pointer; transition: all 0.2s;
            display: inline-flex; align-items: center; gap: 0.3rem;
        }
        .btn-action.btn-disable { border-color: rgba(192,57,43,0.3); color: var(--danger); }
        .btn-action.btn-disable:hover { background: var(--danger); color: white; }
        .btn-action.btn-enable { border-color: rgba(74,124,67,0.3); color: var(--sage); }
        .btn-action.btn-enable:hover { background: var(--sage); color: white; }
        .btn-primary-farm {
            background: var(--forest); border: none; color: white;
            padding: 0.55rem 1.2rem; border-radius: 10px;
            font-size: 0.88rem; font-weight: 500; cursor: pointer;
            display: inline-flex; align-items: center; gap: 0.4rem; transition: all 0.2s;
        }
        .btn-primary-farm:hover { background: var(--forest-deep); }
        .btn-primary-farm[aria-expanded="true"] { background: var(--forest-deep); }
        .form-farm .form-label {
            font-size: 0.82rem; color: var(--earth-light); font-weight: 500;
            margin-bottom: 0.3rem;
        }
        .form-farm .form-control, .form-farm .form-select {
            border: 1.5px solid rgba(45,90,39,0.15);
            border-radius: 10px; padding: 0.55rem 0.85rem;
            font-size: 0.9rem; transition: all 0.2s;
        }
        .form-farm .form-control:focus, .form-farm .form-select:focus {
            border-color: var(--forest-mid); box-shadow: 0 0 0 3px rgba(45,90,39,0.08);
        }
        .form-farm .form-text { font-size: 0.76rem; color: var(--earth-light); }
        .alert-farm {
            border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem;
            display: flex; align-items: center; gap: 0.6rem;
        }
        .alert-farm.alert-success {
            background: rgba(74,124,67,0.08); border: 1px solid rgba(74,124,67,0.2);
            color: var(--forest);
        }
        .alert-farm.alert-danger {
            background: var(--danger-light); border: 1px solid rgba(192,57,43,0.2);
            color: var(--danger);
        }
        .alert-farm i { color: var(--sage); }
        .alert-farm.alert-danger i { color: var(--danger); }
        .empty-state {
            text-align: center; padding: 4rem 2rem; color: var(--earth-light);
        }
        .empty-state i { font-size: 3rem; opacity: 0.3; margin-bottom: 1rem; }
        .empty-state p { font-size: 0.92rem; }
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
                <span class="role-tag">超级管理员</span>
            </div>
            <a href="${pageContext.request.contextPath}/member/logout">
                <i class="bi bi-box-arrow-right me-1"></i>退出            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <aside class="sidebar">
        <div class="sidebar-card">
            <div class="sidebar-header">
                <h3>运营后台</h3>
                <p>超级管理员</p>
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
                <a href="${pageContext.request.contextPath}/operator/plot/manage">
                    <i class="bi bi-geo-alt"></i>地块管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/farming/approve">
                    <i class="bi bi-check-square"></i>耕种审批
                </a>
                <a href="${pageContext.request.contextPath}/operator/adoption/approve">
                    <i class="bi bi-heart"></i>认养审批
                </a>
                <hr>
                <a class="nav-section">人员管理</a>
                <a href="${pageContext.request.contextPath}/operator/worker">
                    <i class="bi bi-person-badge"></i>员工管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/admin/manage" class="active">
                    <i class="bi bi-shield-lock"></i>管理员账号                </a>
                <hr>
                <a class="nav-section">运营分析</a>
                <a href="${pageContext.request.contextPath}/operator/stats">
                    <i class="bi bi-bar-chart"></i>数据统计
                </a>
                <a href="${pageContext.request.contextPath}/operator/payment/records">
                    <i class="bi bi-wallet"></i>资金监管
                </a>
            </div>
        </div>
    </aside>

    <div class="content-area">
        <h1 class="page-title">管理员账号管理</h1>
        <p class="page-subtitle">管理后台管理员与超级管理员账号（仅超级管理员可访问）</p>

        <c:if test="${not empty successMsg}">
            <div class="alert alert-farm alert-success mb-3">
                <i class="bi bi-check-circle"></i>
                <c:out value="${successMsg}"/>
            </div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-farm alert-danger mb-3">
                <i class="bi bi-exclamation-circle"></i>
                <c:out value="${errorMsg}"/>
            </div>
        </c:if>

        <div class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-shield-lock"></i>账号列表</h2>
                <button class="btn-primary-farm" type="button" data-bs-toggle="collapse" data-bs-target="#addAdminForm" aria-expanded="false" aria-controls="addAdminForm">
                    <i class="bi bi-plus-circle"></i>新增管理员                </button>
            </div>

            <div class="collapse" id="addAdminForm">
                <div class="content-body" style="background: var(--cream-warm);">
                    <form class="form-farm row g-3" method="post" action="${pageContext.request.contextPath}/operator/admin/manage">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                        <div class="col-md-4">
                            <label class="form-label">用户名<span style="color: var(--danger);">*</span></label>
                            <input type="text" class="form-control" name="username" required maxlength="50" placeholder="登录用户名">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">密码 <span style="color: var(--danger);">*</span></label>
                            <input type="password" class="form-control" name="password" required minlength="6" placeholder="至少 6 位">
                            <div class="form-text">将使用 BCrypt 加密存储</div>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">角色 <span style="color: var(--danger);">*</span></label>
                            <select class="form-select" name="role" required>
                                <option value="admin">普通管理员</option>
                                <option value="superadmin">超级管理员</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">真实姓名 <span style="color: var(--danger);">*</span></label>
                            <input type="text" class="form-control" name="realName" required maxlength="50">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">手机号<span style="color: var(--danger);">*</span></label>
                            <input type="tel" class="form-control" name="phone" required pattern="^1[3-9]\d{9}$" maxlength="11" placeholder="11 位手机号">
                        </div>
                        <div class="col-md-4 d-flex align-items-end">
                            <button type="submit" class="btn-primary-farm w-100 justify-content-center">
                                <i class="bi bi-check2"></i>确认创建
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>用户名</th>
                            <th>真实姓名</th>
                            <th>手机号</th>
                            <th>角色</th>
                            <th>状态</th>
                            <th>创建时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty adminList}">
                                <c:forEach var="admin" items="${adminList}">
                                    <tr>
                                        <td class="admin-id">#<c:out value="${admin.memberId}"/></td>
                                        <td><span class="admin-name"><c:out value="${admin.username}"/></span></td>
                                        <td><c:out value="${admin.realName}"/></td>
                                        <td><c:out value="${admin.phone}"/></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${admin.role == 'superadmin'}">
                                                    <span class="role-badge superadmin">
                                                        <i class="bi bi-shield-fill-check"></i>超级管理员                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="role-badge admin">
                                                        <i class="bi bi-shield-lock"></i>管理员                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${admin.isIsDisabled()}">
                                                    <span class="status-badge disabled">
                                                        <i class="bi bi-slash-circle"></i>已禁用                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-badge active">
                                                        <i class="bi bi-check-circle"></i>在用
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="font-size: 0.82rem; color: var(--earth-light);">
                                            <fmt:formatDate value="${admin.createdAt}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <c:if test="${admin.memberId != sessionScope.memberId}">
                                                <form method="post" action="${pageContext.request.contextPath}/operator/admin/manage" style="display:inline;">
                                                    <input type="hidden" name="action" value="toggle">
                                                    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                                                    <input type="hidden" name="memberId" value="<c:out value='${admin.memberId}'/>">
                                                    <c:choose>
                                                        <c:when test="${admin.isIsDisabled()}">
                                                            <button type="submit" class="btn-action btn-enable">
                                                                <i class="bi bi-check2-circle"></i>启用
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button type="submit" class="btn-action btn-disable" onclick="return confirm('确定禁用该管理员账号吗？');">
                                                                <i class="bi bi-slash-circle"></i>禁用
                                                            </button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                            </c:if>
                                            <c:if test="${admin.memberId == sessionScope.memberId}">
                                                <span style="font-size: 0.78rem; color: var(--earth-light);">当前账号</span>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="8">
                                        <div class="empty-state">
                                            <i class="bi bi-shield"></i>
                                            <p>暂无管理员账号</p>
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

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直达</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

