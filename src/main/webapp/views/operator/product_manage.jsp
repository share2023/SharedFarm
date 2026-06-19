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
    <title>商品管理 - 运营后台 - 共享农庄</title>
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
        body { font-family: 'DM Sans', 'Noto Serif SC', sans-serif; background: var(--cream); color: var(--earth); min-height: 100vh; display: flex; flex-direction: column; }
        body::before { content: ''; position: fixed; inset: 0; background: radial-gradient(ellipse at 80% 5%, rgba(123,160,91,0.08) 0%, transparent 50%); pointer-events: none; z-index: 0; }
        .navbar-farm { background: rgba(253,253,245,0.92); backdrop-filter: blur(12px); border-bottom: 1px solid rgba(45,90,39,0.1); padding: 0 2rem; height: 72px; position: relative; z-index: 10; }
        .navbar-farm .navbar-brand { font-family: 'Cormorant Garamond', serif; font-size: 1.7rem; font-weight: 600; color: var(--forest) !important; display: flex; align-items: center; gap: 0.5rem; }
        .brand-icon { width: 36px; height: 36px; background: var(--forest); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; }
        .navbar-farm .nav-links a { color: var(--earth-light) !important; font-size: 0.88rem; font-weight: 500; padding: 0.4rem 1.2rem; border-radius: 100px; text-decoration: none; transition: all 0.25s; }
        .navbar-farm .nav-links a:hover { color: var(--forest) !important; background: rgba(45,90,39,0.06); }
        .user-badge { display: flex; align-items: center; gap: 0.5rem; background: var(--mist); border-radius: 100px; padding: 0.35rem 1rem; font-size: 0.85rem; color: var(--forest-mid); font-weight: 500; }
        .role-tag { background: var(--forest); color: white; border-radius: 100px; padding: 0.1rem 0.5rem; font-size: 0.7rem; text-transform: uppercase; }
        .main-wrapper { flex: 1; display: flex; max-width: 1280px; width: 100%; margin: 0 auto; padding: 2rem 1.5rem; gap: 1.5rem; position: relative; z-index: 1; }
        .sidebar { flex: 0 0 220px; }
        .sidebar-card { background: white; border-radius: 16px; box-shadow: 0 2px 8px rgba(45,90,39,0.06); overflow: hidden; position: sticky; top: 2rem; }
        .sidebar-header { background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%); padding: 1.25rem 1.5rem; color: white; }
        .sidebar-header h3 { font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600; }
        .sidebar-header p { font-size: 0.78rem; opacity: 0.7; }
        .sidebar-nav { padding: 0.75rem; }
        .sidebar-nav a { display: flex; align-items: center; gap: 0.6rem; padding: 0.65rem 1rem; border-radius: 10px; color: var(--earth); text-decoration: none; font-size: 0.85rem; font-weight: 500; transition: all 0.2s; }
        .sidebar-nav a:hover, .sidebar-nav a.active { background: var(--mist); color: var(--forest); }
        .sidebar-nav a i { color: var(--forest-mid); font-size: 0.95rem; }
        .sidebar-nav a.active i, .sidebar-nav a:hover i { color: var(--forest); }
        .sidebar-nav a.nav-section { font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.06em; color: var(--earth-light); padding: 0.8rem 1rem 0.3rem; pointer-events: none; }
        .sidebar-nav hr { margin: 0.4rem 0; border-color: rgba(45,90,39,0.06); }
        .content-area { flex: 1; min-width: 0; }
        .page-title { font-family: 'Cormorant Garamond', serif; font-size: 1.8rem; font-weight: 600; color: var(--forest); margin-bottom: 0.3rem; }
        .page-subtitle { color: var(--earth-light); font-size: 0.88rem; margin-bottom: 1.5rem; }
        .content-card { background: white; border-radius: 16px; box-shadow: 0 2px 8px rgba(45,90,39,0.06); }
        .content-header { padding: 1.25rem 1.75rem; border-bottom: 1px solid rgba(45,90,39,0.07); display: flex; align-items: center; justify-content: space-between; }
        .content-header h2 { font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600; color: var(--forest); }
        .content-header h2 i { margin-right: 0.5rem; color: var(--forest-mid); }
        .btn-farm { background: var(--forest); color: white; border: none; border-radius: 100px; padding: 0.45rem 1.2rem; font-size: 0.82rem; font-weight: 500; transition: all 0.25s; }
        .btn-farm:hover { background: var(--forest-deep); color: white; }
        .btn-outline-farm { background: transparent; color: var(--forest); border: 1.5px solid var(--forest); border-radius: 100px; padding: 0.45rem 1.2rem; font-size: 0.82rem; font-weight: 500; }
        .btn-outline-farm:hover { background: var(--forest); color: white; }
        .badge-count { background: rgba(45,90,39,0.08); color: var(--forest-mid); border-radius: 100px; padding: 0.3rem 0.8rem; font-size: 0.78rem; font-weight: 600; }
        .table-wrapper { overflow-x: auto; }
        table.table { width: 100%; border-collapse: collapse; font-size: 0.88rem; margin-bottom: 0; }
        table.table thead { background: var(--cream-warm); }
        table.table th { padding: 0.85rem 1.25rem; text-align: left; font-size: 0.75rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; color: var(--earth-light); border-bottom: 1px solid rgba(45,90,39,0.08); }
        table.table td { padding: 0.9rem 1.25rem; border-bottom: 1px solid rgba(45,90,39,0.05); vertical-align: middle; }
        table.table tbody tr { transition: background 0.15s; }
        table.table tbody tr:hover { background: rgba(45,90,39,0.02); }
        table.table tbody tr:last-child td { border-bottom: none; }
        .product-thumb { width: 48px; height: 48px; border-radius: 10px; background: var(--mist); display: inline-flex; align-items: center; justify-content: center; color: var(--forest-mid); overflow: hidden; }
        .product-thumb img { width: 100%; height: 100%; object-fit: cover; }
        .product-name { font-weight: 600; color: var(--earth); }
        .product-meta { font-size: 0.75rem; color: var(--earth-light); }
        .price { font-weight: 600; color: var(--forest); }
        .status-badge { display: inline-flex; align-items: center; gap: 0.3rem; border-radius: 100px; padding: 0.25rem 0.7rem; font-size: 0.75rem; font-weight: 600; }
        .status-badge.on { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.off { background: rgba(192,57,43,0.08); color: var(--danger); }
        .action-btns { display: flex; gap: 0.4rem; flex-wrap: wrap; }
        .btn-icon { background: transparent; border: 1.5px solid rgba(45,90,39,0.15); border-radius: 8px; padding: 0.35rem 0.65rem; font-size: 0.78rem; cursor: pointer; transition: all 0.2s; color: var(--earth); display: inline-flex; align-items: center; gap: 0.3rem; }
        .btn-icon:hover { background: var(--forest); color: white; border-color: var(--forest); }
        .btn-icon.danger { color: var(--danger); border-color: rgba(192,57,43,0.25); }
        .btn-icon.danger:hover { background: var(--danger); color: white; border-color: var(--danger); }
        .empty-state { text-align: center; padding: 4rem 2rem; color: var(--earth-light); }
        .empty-state i { font-size: 3rem; opacity: 0.3; margin-bottom: 1rem; }
        .alert-farm { border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem; display: flex; align-items: center; gap: 0.6rem; }
        .alert-farm.alert-success { background: rgba(74,124,67,0.08); border: 1px solid rgba(74,124,67,0.2); }
        .alert-farm.alert-danger { background: #FDEDEC; border: 1px solid rgba(192,57,43,0.2); }
        .footer-farm { background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08); padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem; }
        @media (max-width: 768px) { .main-wrapper { flex-direction: column; } .sidebar { flex: none; } .sidebar-card { position: static; } }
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
                <a class="nav-section">业务管理</a>
                <a href="${pageContext.request.contextPath}/operator/order/manage">
                    <i class="bi bi-bag"></i>订单管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/product/manage" class="active">
                    <i class="bi bi-box-seam"></i>商品管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/coupon">
                    <i class="bi bi-ticket-perforated"></i>优惠券
                </a>
                <a href="${pageContext.request.contextPath}/farming/plots">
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
        <div class="d-flex align-items-center justify-content-between mb-3">
            <div>
                <h1 class="page-title">商品管理</h1>
                <p class="page-subtitle">维护平台所有商品，可上下架 / 编辑 / 删除</p>
            </div>
            <a href="${pageContext.request.contextPath}/operator/product/manage?action=new" class="btn btn-farm">
                <i class="bi bi-plus-circle me-1"></i>新增商品
            </a>
        </div>

        <c:if test="${not empty errorMsg}">
            <div class="alert alert-farm alert-danger mb-3">
                <i class="bi bi-exclamation-circle"></i><c:out value="${errorMsg}"/>
            </div>
        </c:if>
        <c:if test="${not empty flashMsg}">
            <div class="alert alert-farm alert-success mb-3">
                <i class="bi bi-check-circle"></i><c:out value="${flashMsg}"/>
            </div>
        </c:if>

        <div class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-box-seam"></i>商品列表</h2>
                <span class="badge-count"><c:out value="${productList.size()}"/> 个商品</span>
            </div>
            <div class="table-wrapper">
                <table class="table">
                    <thead>
                        <tr>
                            <th style="width: 70px;"></th>
                            <th>商品</th>
                            <th>分类</th>
                            <th>价格</th>
                            <th>库存</th>
                            <th>产地</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty productList}">
                                <c:forEach var="p" items="${productList}">
                                    <tr>
                                        <td>
                                            <span class="product-thumb">
                                                <c:choose>
                                                    <c:when test="${not empty p.imageUrl}">
                                                        <img src="${sf:attr(p.imageUrl)}" alt="${sf:attr(p.productName)} 商品图">
                                                    </c:when>
                                                    <c:otherwise><i class="bi bi-box"></i></c:otherwise>
                                                </c:choose>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="product-name"><c:out value="${p.productName}"/></div>
                                            <div class="product-meta">#<c:out value="${p.productId}"/> · <c:out value="${empty p.unit ? '' : p.unit}"/></div>
                                        </td>
                                        <td><c:out value="${p.category}"/></td>
                                        <td><span class="price">¥<fmt:formatNumber value="${p.price}" pattern="#,##0.00"/></span></td>
                                        <td><c:out value="${p.stock}"/></td>
                                        <td style="font-size: 0.85rem; color: var(--earth-light);"><c:out value="${empty p.origin ? '—' : p.origin}"/></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${p.status == '上架中'}">
                                                    <span class="status-badge on"><i class="bi bi-check-circle"></i>上架中</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-badge off"><i class="bi bi-pause-circle"></i>已下架</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="action-btns">
                                                <form method="post" action="${pageContext.request.contextPath}/operator/product/manage" style="display:inline;"
                                                      onsubmit="return confirm('确定切换商品 ${sf:jsString(p.productName)} 的上架状态？');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="toggleStatus">
                                                    <input type="hidden" name="productId" value="<c:out value="${p.productId}"/>">
                                                    <button type="submit" class="btn-icon">
                                                        <c:choose>
                                                            <c:when test="${p.status == '上架中'}">
                                                                <i class="bi bi-pause-fill"></i>下架
                                                            </c:when>
                                                            <c:otherwise>
                                                                <i class="bi bi-play-fill"></i>上架
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </button>
                                                </form>
                                                <a href="${pageContext.request.contextPath}/operator/product/manage?action=edit&productId=<c:out value="${p.productId}"/>" class="btn-icon">
                                                    <i class="bi bi-pencil"></i>编辑
                                                </a>
                                                <form method="post" action="${pageContext.request.contextPath}/operator/product/manage" style="display:inline;"
                                                      onsubmit="return confirm('确定删除商品 ${sf:jsString(p.productName)}？此操作不可恢复。');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="productId" value="<c:out value="${p.productId}"/>">
                                                    <button type="submit" class="btn-icon danger">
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
                                            <i class="bi bi-box"></i>
                                            <p>暂无商品</p>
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
    <p>有机种植 · 全程溯源 · 新鲜直送</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
