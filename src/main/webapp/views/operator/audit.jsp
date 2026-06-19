<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>审计日志 - 运营后台 - 共享农庄</title>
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
            background: var(--forest); color: white; border-radius: 100px;
            padding: 0.1rem 0.5rem; font-size: 0.7rem; text-transform: uppercase;
        }
        .user-badge .role-tag.superadmin { background: var(--wheat); color: var(--earth); }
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
            display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 1rem;
        }
        .content-header h2 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600; color: var(--forest);
        }
        .content-header h2 i { margin-right: 0.5rem; color: var(--forest-mid); }
        .filter-form { display: flex; align-items: center; gap: 0.6rem; flex-wrap: wrap; }
        .filter-form label { font-size: 0.82rem; color: var(--earth-light); }
        .filter-form select {
            border: 1px solid rgba(45,90,39,0.15); border-radius: 8px;
            padding: 0.4rem 0.8rem; font-size: 0.85rem; color: var(--earth);
            background: white; min-width: 130px;
        }
        .btn-filter {
            background: var(--forest); color: white; border: none; border-radius: 8px;
            padding: 0.45rem 1.1rem; font-size: 0.85rem; font-weight: 500; cursor: pointer;
            transition: background 0.2s;
        }
        .btn-filter:hover { background: var(--forest-deep); }
        .table-wrapper { overflow-x: auto; }
        table.table {
            width: 100%; border-collapse: collapse;
            font-size: 0.85rem; margin-bottom: 0;
        }
        table.table thead { background: var(--cream-warm); }
        table.table th {
            padding: 0.85rem 1.25rem; text-align: left;
            font-size: 0.75rem; font-weight: 600; text-transform: uppercase;
            letter-spacing: 0.05em; color: var(--earth-light);
            border-bottom: 1px solid rgba(45,90,39,0.08);
            white-space: nowrap;
        }
        table.table td {
            padding: 0.9rem 1.25rem; border-bottom: 1px solid rgba(45,90,39,0.05);
            vertical-align: middle;
        }
        table.table tbody tr { transition: background 0.15s; }
        table.table tbody tr:hover { background: rgba(45,90,39,0.02); }
        table.table tbody tr:last-child td { border-bottom: none; }
        .time-cell { font-size: 0.82rem; color: var(--earth-light); white-space: nowrap; }
        .id-cell { font-family: monospace; color: var(--earth-light); font-size: 0.82rem; }
        .type-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.2rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .type-badge.farming   { background: rgba(74,124,67,0.12); color: var(--forest-mid); }
        .type-badge.adoption  { background: rgba(232,184,74,0.18); color: #B8860B; }
        .type-badge.member    { background: rgba(123,160,91,0.12); color: var(--sage); }
        .type-badge.default   { background: rgba(45,90,39,0.08); color: var(--earth); }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.2rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .status-badge.pending   { background: rgba(232,184,74,0.12); color: var(--wheat); }
        .status-badge.approved  { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.rejected  { background: rgba(192,57,43,0.08); color: var(--danger); }
        .status-badge.cancelled { background: rgba(107,79,58,0.1); color: var(--earth-light); }
        .status-badge.default   { background: rgba(45,90,39,0.06); color: var(--earth-light); }
        .comment-cell {
            max-width: 260px; color: var(--earth-light); font-size: 0.82rem;
            white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
        }
        .empty-state {
            text-align: center; padding: 4rem 2rem; color: var(--earth-light);
        }
        .empty-state i { font-size: 3rem; opacity: 0.3; margin-bottom: 1rem; }
        .empty-state p { font-size: 0.92rem; }
        .pagination {
            padding: 1rem 1.75rem; border-top: 1px solid rgba(45,90,39,0.07);
            display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 0.6rem;
            font-size: 0.85rem; color: var(--earth-light);
        }
        .pagination a {
            color: var(--forest); text-decoration: none; padding: 0.4rem 0.9rem;
            border-radius: 8px; background: var(--mist); transition: all 0.2s;
        }
        .pagination a:hover { background: var(--forest-mid); color: white; }
        .pagination a.disabled {
            color: #b5b5b5; background: rgba(45,90,39,0.04); pointer-events: none;
        }
        .pagination span.page-info { font-weight: 500; color: var(--earth); }
        .alert-farm {
            border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem;
            display: flex; align-items: center; gap: 0.6rem;
        }
        .alert-farm.alert-danger {
            background: #FDEDEC; border: 1px solid rgba(192,57,43,0.2);
        }
        .alert-farm i { color: var(--danger); }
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
                <span class="role-tag <c:out value='${sessionScope.role == "superadmin" ? "superadmin" : ""}'/>">
                    <c:out value='${sessionScope.role == "superadmin" ? "超级管理员" : "管理员"}'/>
                </span>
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
                <p>管理面板</p>
            </div>
            <div class="sidebar-nav">
                <c:if test="${sessionScope.role == 'superadmin'}">
                    <a class="nav-section">系统管理</a>
                    <a href="${pageContext.request.contextPath}/operator/admin/manage">
                        <i class="bi bi-shield-lock"></i>管理员账号                    </a>
                    <a href="${pageContext.request.contextPath}/operator/audit" class="active">
                        <i class="bi bi-journal-text"></i>审计日志
                    </a>
                    <hr>
                </c:if>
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
        <h1 class="page-title">审计日志</h1>
        <p class="page-subtitle">查看所有审批操作记录（仅超级管理员可见）</p>

        <c:if test="${not empty errorMsg}">
            <div class="alert alert-farm alert-danger mb-3">
                <i class="bi bi-exclamation-circle"></i>
                <c:out value="${errorMsg}"/>
            </div>
        </c:if>

        <div class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-journal-text"></i>审批记录</h2>
                <form method="get" class="filter-form" action="${pageContext.request.contextPath}/operator/audit">
                    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>">
                    <label for="type-select">业务类型</label>
                    <select id="type-select" name="type">
                        <option value="all" <c:if test="${empty currentType || currentType == 'all'}">selected</c:if>>全部</option>
                        <option value="FARMING"  <c:if test="${currentType == 'FARMING'}">selected</c:if>>耕种</option>
                        <option value="ADOPTION" <c:if test="${currentType == 'ADOPTION'}">selected</c:if>>认养</option>
                        <option value="MEMBER"   <c:if test="${currentType == 'MEMBER'}">selected</c:if>>会员</option>
                    </select>
                    <button type="submit" class="btn-filter">
                        <i class="bi bi-funnel me-1"></i>筛选                    </button>
                </form>
            </div>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>申请时间</th>
                            <th>业务类型</th>
                            <th>业务ID</th>
                            <th>申请人</th>
                            <th>状态</th>
                            <th>当前步骤</th>
                            <th>审批人</th>
                            <th>审批时间</th>
                            <th>审批备注</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty auditList}">
                                <c:forEach var="r" items="${auditList}">
                                    <tr>
                                        <td class="time-cell">
                                            <fmt:formatDate value="${r.applyDate}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <c:set var="bt" value="${r.businessType}"/>
                                            <c:choose>
                                                <c:when test="${bt == 'FARMING'}">
                                                    <span class="type-badge farming"><i class="bi bi-flower1"></i>耕种</span>
                                                </c:when>
                                                <c:when test="${bt == 'ADOPTION'}">
                                                    <span class="type-badge adoption"><i class="bi bi-heart"></i>认养</span>
                                                </c:when>
                                                <c:when test="${bt == 'MEMBER'}">
                                                    <span class="type-badge member"><i class="bi bi-person"></i>会员</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="type-badge default"><c:out value="${bt}"/></span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="id-cell">#<c:out value="${r.businessId}"/></td>
                                        <td>
                                            <div style="font-weight: 600;"><c:out value="${r.applicantRealName != null ? r.applicantRealName : r.applicantUsername}"/></div>
                                            <div style="font-size: 0.78rem; color: var(--earth-light);">
                                                <c:out value="${r.applicantUsername}"/>
                                            </div>
                                        </td>
                                        <td>
                                            <c:set var="st" value="${r.status}"/>
                                            <c:choose>
                                                <c:when test="${st == '待审批'}">
                                                    <span class="status-badge pending"><i class="bi bi-clock"></i>待审批</span>
                                                </c:when>
                                                <c:when test="${st == '已通过'}">
                                                    <span class="status-badge approved"><i class="bi bi-check-circle"></i>已通过</span>
                                                </c:when>
                                                <c:when test="${st == '已拒绝'}">
                                                    <span class="status-badge rejected"><i class="bi bi-x-circle"></i>已拒绝</span>
                                                </c:when>
                                                <c:when test="${st == '已取消'}">
                                                    <span class="status-badge cancelled"><i class="bi bi-slash-circle"></i>已取消</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-badge default"><c:out value="${st}"/></span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td><c:out value="${r.currentStep != null ? r.currentStep : '-'}"/></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${r.approverRealName != null || r.approverUsername != null}">
                                                    <div style="font-weight: 600;"><c:out value="${r.approverRealName != null ? r.approverRealName : r.approverUsername}"/></div>
                                                    <div style="font-size: 0.78rem; color: var(--earth-light);">
                                                        <c:out value="${r.approverUsername}"/>
                                                    </div>
                                                </c:when>
                                                <c:otherwise><span style="color: var(--earth-light);">-</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="time-cell">
                                            <c:choose>
                                                <c:when test="${r.approveDate != null}">
                                                    <fmt:formatDate value="${r.approveDate}" pattern="yyyy-MM-dd HH:mm"/>
                                                </c:when>
                                                <c:otherwise>-</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="comment-cell" title="<c:out value='${r.approverComment}'/>">
                                            <c:out value="${r.approverComment != null ? r.approverComment : '-'}"/>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="9">
                                        <div class="empty-state">
                                            <i class="bi bi-journal-text"></i>
                                            <p>暂无审计记录</p>
                                        </div>
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
            <div class="pagination">
                <c:set var="totalCount" value="${totalCount != null ? totalCount : 0}"/>
                <c:set var="totalPages" value="${totalCount == 0 ? 1 : ((totalCount + pageSize - 1) / pageSize)}"/>
                <span>第 <c:out value="${currentPage}"/> / <c:out value="${totalPages}"/> 页 · 共 <c:out value="${totalCount}"/> 条</span>
                <div>
                    <c:choose>
                        <c:when test="${currentPage > 1}">
                            <a href="<c:url value='/operator/audit'>
                                <c:param name='type' value='${currentType}'/>
                                <c:param name='page' value='${currentPage - 1}'/>
                            </c:url>">
                                <i class="bi bi-chevron-left"></i> 上一页                            </a>
                        </c:when>
                        <c:otherwise>
                            <a class="disabled"><i class="bi bi-chevron-left"></i> 上一页</a>
                        </c:otherwise>
                    </c:choose>
                    <c:choose>
                        <c:when test="${currentPage < totalPages}">
                            <a href="<c:url value='/operator/audit'>
                                <c:param name='type' value='${currentType}'/>
                                <c:param name='page' value='${currentPage + 1}'/>
                            </c:url>">
                                下一页 <i class="bi bi-chevron-right"></i>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a class="disabled">下一页 <i class="bi bi-chevron-right"></i></a>
                        </c:otherwise>
                    </c:choose>
                </div>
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

