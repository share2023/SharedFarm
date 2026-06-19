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
    <title>优惠券管理 - 运营后台 - 共享农庄</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27; --forest-deep: #1C3A19; --forest-mid: #4A7C43;
            --sage: #7BA05B; --wheat: #E8B84A; --cream: #FDFDF5;
            --cream-warm: #F7F5EC; --earth: #3D2B1F; --earth-light: #6B4F3A;
            --mist: #EAF0E4; --danger: #C0392B;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
            background: var(--cream); color: var(--earth); min-height: 100vh;
        }
        a { text-decoration: none; }
        .navbar-farm {
            background: rgba(253,253,245,0.94); border-bottom: 1px solid rgba(45,90,39,0.1);
            padding: 0 2rem; height: 72px;
        }
        .navbar-brand { color: var(--forest) !important; font-size: 1.35rem; font-weight: 700; }
        .brand-icon {
            width: 36px; height: 36px; background: var(--forest); border-radius: 50%;
            display: inline-flex; align-items: center; justify-content: center; color: white;
        }
        .user-badge {
            display: inline-flex; align-items: center; gap: 0.5rem; background: var(--mist);
            border-radius: 100px; padding: 0.35rem 1rem; font-size: 0.85rem; color: var(--forest-mid);
        }
        .main-wrapper {
            display: flex; max-width: 1280px; margin: 0 auto; padding: 2rem 1.5rem; gap: 1.5rem;
        }
        .sidebar { flex: 0 0 220px; }
        .sidebar-card { background: white; border-radius: 16px; box-shadow: 0 2px 8px rgba(45,90,39,0.06); }
        .sidebar-header {
            background: linear-gradient(135deg, var(--forest), var(--forest-mid));
            padding: 1.25rem 1.5rem; color: white; border-radius: 16px 16px 0 0;
        }
        .sidebar-header h3 { font-size: 1.05rem; margin-bottom: 0.2rem; }
        .sidebar-header p { font-size: 0.78rem; opacity: 0.78; margin: 0; }
        .sidebar-nav { padding: 0.75rem; }
        .sidebar-nav a {
            display: flex; align-items: center; gap: 0.6rem; padding: 0.65rem 1rem;
            border-radius: 10px; color: var(--earth); font-size: 0.85rem; font-weight: 500;
        }
        .sidebar-nav a:hover, .sidebar-nav a.active { background: var(--mist); color: var(--forest); }
        .sidebar-nav a.nav-section {
            font-size: 0.72rem; letter-spacing: 0.06em; color: var(--earth-light);
            padding: 0.8rem 1rem 0.3rem; pointer-events: none;
        }
        .content-area { flex: 1; min-width: 0; }
        .page-title { font-size: 1.8rem; font-weight: 700; color: var(--forest); margin-bottom: 0.25rem; }
        .page-subtitle { color: var(--earth-light); font-size: 0.9rem; margin-bottom: 1.5rem; }
        .content-card { background: white; border-radius: 16px; box-shadow: 0 2px 8px rgba(45,90,39,0.06); }
        .content-header {
            padding: 1.2rem 1.5rem; border-bottom: 1px solid rgba(45,90,39,0.08);
            display: flex; align-items: center; justify-content: space-between; gap: 1rem;
        }
        .content-header h2 { color: var(--forest); font-size: 1.1rem; margin: 0; }
        .form-grid { display: grid; grid-template-columns: repeat(6, minmax(120px, 1fr)); gap: 0.9rem; }
        .form-label { font-size: 0.78rem; color: var(--earth-light); font-weight: 600; }
        .form-control, .form-select { border-color: rgba(45,90,39,0.16); border-radius: 10px; }
        .btn-farm {
            background: var(--forest); color: white; border: none; border-radius: 100px;
            padding: 0.45rem 1.1rem; font-size: 0.84rem; font-weight: 600;
        }
        .btn-farm:hover { background: var(--forest-deep); color: white; }
        .btn-outline-farm {
            border: 1px solid var(--forest); color: var(--forest); border-radius: 100px;
            padding: 0.4rem 1rem; font-size: 0.82rem; font-weight: 600; background: white;
        }
        .btn-outline-farm:hover { background: var(--forest); color: white; }
        .btn-danger-soft {
            border: 1px solid rgba(192,57,43,0.24); color: var(--danger); background: white;
            border-radius: 100px; padding: 0.4rem 1rem; font-size: 0.82rem; font-weight: 600;
        }
        .coupon-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(330px, 1fr)); gap: 1rem; }
        .coupon-item { border: 1px solid rgba(45,90,39,0.08); border-radius: 14px; padding: 1rem; }
        .coupon-code { font-size: 1.1rem; font-weight: 800; color: var(--forest); letter-spacing: 0.04em; }
        .coupon-meta { color: var(--earth-light); font-size: 0.82rem; }
        .status-badge {
            display: inline-flex; align-items: center; gap: 0.3rem; border-radius: 100px;
            padding: 0.22rem 0.65rem; font-size: 0.75rem; font-weight: 700;
        }
        .status-badge.on { background: rgba(74,124,67,0.1); color: var(--sage); }
        .status-badge.off { background: rgba(192,57,43,0.08); color: var(--danger); }
        .alert-farm { border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem; }
        @media (max-width: 900px) {
            .main-wrapper { flex-direction: column; }
            .sidebar { flex: none; }
            .form-grid { grid-template-columns: 1fr 1fr; }
        }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-farm">
    <div class="container-fluid">
        <a class="navbar-brand d-flex align-items-center gap-2" href="${pageContext.request.contextPath}/">
            <span class="brand-icon"><i class="bi bi-tree"></i></span>
            共享农庄
        </a>
        <div class="d-flex align-items-center gap-3">
            <span class="user-badge">
                <i class="bi bi-person-fill"></i>
                <c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/>
            </span>
            <a href="${pageContext.request.contextPath}/member/logout" class="text-danger">
                <i class="bi bi-box-arrow-right me-1"></i>退出            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <aside class="sidebar">
        <div class="sidebar-card">
            <div class="sidebar-header">
                <h3>运营后台</h3>
                <p>优惠与商品运营</p>
            </div>
            <div class="sidebar-nav">
                <a class="nav-section">业务管理</a>
                <a href="${pageContext.request.contextPath}/operator/order/manage">
                    <i class="bi bi-bag"></i>订单管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/product/manage">
                    <i class="bi bi-box-seam"></i>商品管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/coupon" class="active">
                    <i class="bi bi-ticket-perforated"></i>优惠券                </a>
                <a href="${pageContext.request.contextPath}/operator/payment/records">
                    <i class="bi bi-wallet"></i>资金监管
                </a>
                <a href="${pageContext.request.contextPath}/operator/stats">
                    <i class="bi bi-bar-chart"></i>数据统计
                </a>
            </div>
        </div>
    </aside>

    <main class="content-area">
        <h1 class="page-title">优惠券管理</h1>
        <p class="page-subtitle">创建、调整和停用商城优惠券，前台会员可领取启用中的券。</p>

        <c:if test="${not empty successMsg}">
            <div class="alert alert-success alert-farm"><i class="bi bi-check-circle me-2"></i><c:out value="${successMsg}"/></div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-danger alert-farm"><i class="bi bi-exclamation-circle me-2"></i><c:out value="${errorMsg}"/></div>
        </c:if>

        <section class="content-card mb-4">
            <div class="content-header">
                <h2><i class="bi bi-plus-circle me-2"></i>新增优惠券</h2>
            </div>
            <div class="p-4">
                <form method="post" action="${pageContext.request.contextPath}/operator/coupon">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="create">
                    <div class="form-grid">
                        <div>
                            <label class="form-label">优惠码</label>
                            <input class="form-control" name="code" maxlength="32" required>
                        </div>
                        <div>
                            <label class="form-label">名称</label>
                            <input class="form-control" name="name" maxlength="80" required>
                        </div>
                        <div>
                            <label class="form-label">类型</label>
                            <select class="form-select" name="type">
                                <option value="满减">满减</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label">优惠金额</label>
                            <input class="form-control" type="number" step="0.01" min="0.01" name="discountAmount" required>
                        </div>
                        <div>
                            <label class="form-label">使用门槛</label>
                            <input class="form-control" type="number" step="0.01" min="0" name="minOrderAmount" value="0">
                        </div>
                        <div>
                            <label class="form-label">总量</label>
                            <input class="form-control" type="number" min="1" name="totalQuantity" value="100">
                        </div>
                    </div>
                    <div class="mt-3 d-flex justify-content-end">
                        <button type="submit" class="btn btn-farm">
                            <i class="bi bi-check2-circle me-1"></i>创建
                        </button>
                    </div>
                </form>
            </div>
        </section>

        <section class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-ticket-perforated me-2"></i>优惠券列表</h2>
                <span class="text-muted small"><c:out value="${couponList.size()}"/> 张</span>
            </div>
            <div class="p-4">
                <c:choose>
                    <c:when test="${not empty couponList}">
                        <div class="coupon-grid">
                            <c:forEach items="${couponList}" var="coupon">
                                <article class="coupon-item">
                                    <div class="d-flex align-items-start justify-content-between gap-3 mb-2">
                                        <div>
                                            <div class="coupon-code"><c:out value="${coupon.code}"/></div>
                                            <div class="coupon-meta"><c:out value="${coupon.name}"/></div>
                                        </div>
                                        <c:choose>
                                            <c:when test="${coupon.status eq '启用'}">
                                                <span class="status-badge on"><i class="bi bi-check-circle"></i>启用</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="status-badge off"><i class="bi bi-pause-circle"></i>禁用</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="coupon-meta mb-3">
                                        ¥<fmt:formatNumber value="${coupon.minOrderAmount}" pattern="#,##0.00"/>
                                        ¥<fmt:formatNumber value="${coupon.discountAmount}" pattern="#,##0.00"/>
                                        · 已用 <c:out value="${coupon.usedQuantity}"/>/<c:out value="${coupon.totalQuantity}"/>
                                    </div>
                                    <form method="post" action="${pageContext.request.contextPath}/operator/coupon"
                                          class="row g-2 align-items-end mb-2">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="couponId" value="<c:out value="${coupon.couponId}"/>">
                                        <div class="col-12">
                                            <label class="form-label">名称</label>
                                            <input class="form-control" name="name" value="<c:out value="${coupon.name}"/>" required>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">优惠金额</label>
                                            <input class="form-control" type="number" step="0.01" min="0.01"
                                                   name="discountAmount" value="<c:out value="${coupon.discountAmount}"/>" required>
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">使用门槛</label>
                                            <input class="form-control" type="number" step="0.01" min="0"
                                                   name="minOrderAmount" value="<c:out value="${coupon.minOrderAmount}"/>">
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">总量</label>
                                            <input class="form-control" type="number" min="${coupon.usedQuantity}"
                                                   name="totalQuantity" value="<c:out value="${coupon.totalQuantity}"/>">
                                        </div>
                                        <div class="col-6">
                                            <label class="form-label">状态</label>
                                            <select class="form-select" name="status">
                                                <option value="启用" <c:if test="${coupon.status eq '启用'}">selected</c:if>>启用</option>
                                                <option value="禁用" <c:if test="${coupon.status ne '启用'}">selected</c:if>>禁用</option>
                                            </select>
                                        </div>
                                        <div class="col-12">
                                            <button type="submit" class="btn btn-outline-farm">
                                                <i class="bi bi-save me-1"></i>保存
                                            </button>
                                        </div>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/operator/coupon"
                                          onsubmit="return confirm('确定删除优惠券 ${sf:jsString(coupon.code)} 吗？');">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="couponId" value="<c:out value="${coupon.couponId}"/>">
                                        <button type="submit" class="btn btn-danger-soft">
                                            <i class="bi bi-trash me-1"></i>删除
                                        </button>
                                    </form>
                                </article>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center text-muted py-5">
                            <i class="bi bi-ticket-perforated display-5 d-block mb-2"></i>
                            暂无优惠券                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </section>
    </main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
