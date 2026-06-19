<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单管理 - 运营后台 - 共享农庄</title>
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
        .sidebar-nav a.active i, .sidebar-nav a:hover i { color: var(--forest); }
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
        .badge-count {
            background: rgba(45,90,39,0.08); color: var(--forest-mid);
            border-radius: 100px; padding: 0.3rem 0.8rem; font-size: 0.78rem; font-weight: 600;
        }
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
        .order-id { font-size: 0.78rem; color: var(--earth-light); font-weight: 500; }
        .amount { font-weight: 600; color: var(--forest); font-size: 0.95rem; }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem;
            border-radius: 100px; padding: 0.25rem 0.7rem; font-size: 0.75rem; font-weight: 600;
        }
        .status-badge.pending { background: rgba(232,184,74,0.12); color: var(--wheat); }
        .status-badge.paid { background: rgba(45,90,39,0.08); color: var(--forest); }
        .status-badge.shipped { background: rgba(123,160,91,0.1); color: var(--sage); }
        .status-badge.completed { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.cancelled { background: rgba(192,57,43,0.08); color: var(--danger); }
        .action-btns { display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap; }
        .btn-update {
            background: var(--forest); border: none; border-radius: 8px;
            color: white; padding: 0.4rem 0.8rem; font-size: 0.78rem; font-weight: 600;
            cursor: pointer; transition: all 0.2s; display: inline-flex; align-items: center; gap: 0.3rem;
        }
        .btn-update:hover { background: var(--forest-mid); box-shadow: 0 4px 12px rgba(45,90,39,0.2); }
        .btn-delete {
            background: transparent; border: 1.5px solid rgba(192,57,43,0.3);
            border-radius: 8px; color: var(--danger); padding: 0.4rem 0.7rem;
            font-size: 0.78rem; cursor: pointer; transition: all 0.2s;
        }
        .btn-delete:hover { background: var(--danger); color: white; }
        select.status-select {
            border: 1px solid rgba(45,90,39,0.2); border-radius: 8px;
            padding: 0.35rem 0.6rem; font-size: 0.78rem; color: var(--earth);
            background: white; cursor: pointer;
        }
        select.status-select:focus { outline: none; border-color: var(--forest); }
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
                <a href="${pageContext.request.contextPath}/operator/member/list">
                    <i class="bi bi-people"></i>会员列表
                </a>
                <hr>
                <a class="nav-section">业务管理</a>
                <a href="${pageContext.request.contextPath}/operator/order/manage" class="active">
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
        <h1 class="page-title">订单管理</h1>
        <p class="page-subtitle">管理平台所有订单，支持状态更新和删除操作</p>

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
                <h2><i class="bi bi-bag"></i>订单列表</h2>
                <span class="badge-count"><c:out value="${orderList.size()}"/> 笔订单</span>
            </div>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th>订单号</th>
                            <th>会员ID</th>
                            <th>下单时间</th>
                            <th>收货人</th>
                            <th>联系电话</th>
                            <th>收货地址</th>
                            <th>金额</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty orderList}">
                                <c:forEach var="order" items="${orderList}">
                                    <tr>
                                        <td class="order-id">#<c:out value="${order.orderId}"/></td>
                                        <td style="font-size: 0.82rem; color: var(--earth-light);"><c:out value="${order.memberId}"/></td>
                                        <td style="font-size: 0.82rem; color: var(--earth-light);">
                                            <fmt:formatDate value="${order.orderDate}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td style="font-weight: 500;"><c:out value="${order.receiverName}"/></td>
                                        <td style="font-size: 0.85rem;"><c:out value="${order.receiverPhone}"/></td>
                                        <td style="font-size: 0.82rem; max-width: 180px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title="<c:out value="${order.shippingAddress}"/>">
                                            <c:out value="${order.shippingAddress}"/>
                                        </td>
                                        <td><span class="amount">¥<c:out value="${order.totalAmount}"/></span></td>
                                        <td>
                                            <span class="status-badge
                                                ${order.status == '待付款' ? 'pending' :
                                                  order.status == '已付款' ? 'paid' :
                                                  order.status == '已发货' ? 'shipped' :
                                                  order.status == '已完成' ? 'completed' :
                                                  order.status == '已取消' ? 'cancelled' : 'pending'}">
                                                <i class="bi ${order.status == '待付款' ? 'bi-clock' :
                                                          order.status == '已付款' ? 'bi-wallet' :
                                                          order.status == '已发货' ? 'bi-truck' :
                                                          order.status == '已完成' ? 'bi-check-circle' :
                                                          order.status == '已取消' ? 'bi-x-circle' : 'bi-circle'}"></i>
                                                <c:out value="${order.status}"/>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="action-btns">
                                                <c:set var="curStatus" value="${order.status}"/>
                                                <c:choose>
                                                    <c:when test="${curStatus == '已取消' || curStatus == '已退款' || curStatus == '退款中'}">
                                                        <form method="post" action="${pageContext.request.contextPath}/operator/order/manage" style="display:inline;">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <select name="status" class="status-select" disabled title="终态订单不可再修改">
                                                                <option value="">锁定</option>
                                                            </select>
                                                        </form>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <form method="post" action="${pageContext.request.contextPath}/operator/order/manage" style="display:inline;"
                                                              onsubmit="var s=this.querySelector('select[name=status]').value; if(!s) return false; return confirm('确定将订单 ${sf:jsString(order.orderId)} 的状态从 ' + this.getAttribute('data-cur') + ' 改为 ' + s + ' 吗？');"
                                                              data-cur="<c:out value="${curStatus}"/>">
                                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <select name="status" class="status-select" onchange="this.form.submit();">
                                                                <option value="">改状态</option>
                                                                <c:if test="${curStatus == '待付款'}">
                                                                    <option value="待付款">待付款</option>
                                                                    <option value="已取消">已取消</option>
                                                                </c:if>
                                                                <c:if test="${curStatus == '已付款'}">
                                                                    <option value="已付款">已付款</option>
                                                                    <option value="已发货">已发货</option>
                                                                    <option value="退款中">退款中</option>
                                                                    <option value="已取消">已取消</option>
                                                                </c:if>
                                                                <c:if test="${curStatus == '已发货'}">
                                                                    <option value="已发货">已发货</option>
                                                                    <option value="已完成">已完成</option>
                                                                    <option value="退款中">退款中</option>
                                                                </c:if>
                                                                <c:if test="${curStatus == '已完成'}">
                                                                    <option value="已完成">已完成</option>
                                                                    <option value="退款中">退款中</option>
                                                                </c:if>
                                                            </select>
                                                        </form>
                                                    </c:otherwise>
                                                </c:choose>
                                                <form method="post" action="${pageContext.request.contextPath}/operator/order/manage" style="display:inline;" onsubmit="return confirm('确认删除订单 ${sf:jsString(order.orderId)} 吗？');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>">
                                                    <input type="hidden" name="action" value="delete">
                                                    <button type="submit" class="btn-delete">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="9">
                                        <div class="empty-state">
                                            <i class="bi bi-bag"></i>
                                            <p>暂无订单记录</p>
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

