<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>会员列表 - 运营后台 - 共享农庄</title>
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
            --danger-light: #FDEDEC; --warning: #D35400;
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
        .member-name { font-weight: 600; color: var(--earth); }
        .member-id { font-family: monospace; color: var(--earth-light); font-size: 0.82rem; }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.25rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .status-badge.pending { background: rgba(232,184,74,0.12); color: var(--wheat); }
        .status-badge.approved { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.rejected { background: rgba(192,57,43,0.08); color: var(--danger); }
        .role-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.2rem 0.6rem; font-size: 0.72rem; font-weight: 600;
        }
        .role-badge.admin { background: rgba(45,90,39,0.1); color: var(--forest-mid); }
        .role-badge.member { background: rgba(123,160,91,0.1); color: var(--sage); }
        .btn-delete {
            background: transparent; border: 1.5px solid rgba(192,57,43,0.25);
            border-radius: 8px; color: var(--danger); padding: 0.35rem 0.75rem;
            font-size: 0.78rem; cursor: pointer; transition: all 0.2s;
        }
        .btn-delete:hover { background: var(--danger); color: white; }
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
                <a href="${pageContext.request.contextPath}/operator/member/list" class="active">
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
                <a href="${pageContext.request.contextPath}/operator/approval/task">
                    <i class="bi bi-check-square"></i>审批管理
                </a>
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
        <h1 class="page-title">会员列表</h1>
        <p class="page-subtitle">查看和管理所有注册会员信息</p>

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
                <h2><i class="bi bi-people"></i>全部会员</h2>
                <span style="color: var(--earth-light); font-size: 0.85rem;">共 <c:out value="${memberList.size()}"/> 人</span>
            </div>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>会员ID</th>
                            <th>用户名</th>
                            <th>真实姓名</th>
                            <th>手机号</th>
                            <th>角色</th>
                            <th>实名状态</th>
                            <th>注册时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty memberList}">
                                <c:forEach var="m" items="${memberList}">
                                    <tr>
                                        <td class="member-id">#<c:out value="${m.memberId}"/></td>
                                        <td><span class="member-name"><c:out value="${m.username}"/></span></td>
                                        <td><c:out value="${m.realName}"/></td>
                                        <td><c:out value="${m.phone}"/></td>
                                        <td>
                                            <span class="role-badge <c:out value="${m.role == 'admin' ? 'admin' : 'member'}"/>">
                                                <i class="bi <c:out value="${m.role == 'admin' ? 'bi-shield-lock' : 'bi-person'}"/>"></i>
                                                <c:out value="${m.role == 'admin' ? '管理员' : '会员'}"/>
                                            </span>
                                        </td>
                                        <td>
                                            <span class="status-badge <c:out value="${m.approvalStatus == '已实名' ? 'approved' : m.approvalStatus == '已拒绝' ? 'rejected' : 'pending'}"/>">
                                                <i class="bi <c:out value="${m.approvalStatus == '已实名' ? 'bi-check-circle' : m.approvalStatus == '已拒绝' ? 'bi-x-circle' : 'bi-clock'}"/>"></i>
                                                <c:out value="${m.approvalStatus}"/>
                                            </span>
                                        </td>
                                        <td style="font-size: 0.82rem; color: var(--earth-light);">
                                            <fmt:formatDate value="${m.createdAt}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <form method="post" action="${pageContext.request.contextPath}/operator/member/list" style="display:inline;" onsubmit="return confirm('确定删除该会员吗？此操作不可恢复？')">
                                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                <input type="hidden" name="memberId" value="<c:out value="${m.memberId}"/>">
                                                <input type="hidden" name="action" value="delete">
                                                <button type="submit" class="btn-delete">
                                                    <i class="bi bi-trash"></i>删除
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="8">
                                        <div class="empty-state">
                                            <i class="bi bi-people"></i>
                                            <p>暂无会员数据</p>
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
