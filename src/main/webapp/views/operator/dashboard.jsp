<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>运营后台 - 共享农庄</title>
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
            --earth-light: #6B4F3A; --mist: #EAF0E4;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream); color: var(--earth);
            min-height: 100vh; display: flex; flex-direction: column;
        }
        body::before {
            content: ''; position: fixed; inset: 0;
            background: radial-gradient(ellipse at 85% 8%, rgba(123,160,91,0.09) 0%, transparent 50%);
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
        /* 侧边栏*/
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
        /* 内容区*/
        .content-area { flex: 1; min-width: 0; }
        .welcome-banner {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border-radius: 20px; padding: 2.5rem; color: white;
            margin-bottom: 2rem; position: relative; overflow: hidden;
        }
        .welcome-banner::before {
            content: ''; position: absolute; inset: 0;
            background: url("data:image/svg+xml,%3Csvg width='40' height='40' viewBox='0 0 40 40' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='%23ffffff' fill-opacity='0.04'%3E%3Cpath d='M20 20l20-20v40z'/%3E%3C/g%3E%3C/svg%3E");
        }
        .welcome-banner h1 {
            font-family: 'Cormorant Garamond', serif; font-size: 2rem; font-weight: 600;
            margin-bottom: 0.5rem; position: relative;
        }
        .welcome-banner p { font-size: 0.92rem; opacity: 0.8; position: relative; }
        .stats-grid {
            display: grid; grid-template-columns: repeat(4, 1fr); gap: 1.25rem; margin-bottom: 2rem;
        }
        .stat-card {
            background: white; border-radius: 14px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            padding: 1.5rem; transition: all 0.25s;
        }
        .stat-card:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(45,90,39,0.1); }
        .stat-card .stat-icon {
            width: 44px; height: 44px; border-radius: 12px; display: flex;
            align-items: center; justify-content: center; margin-bottom: 1rem;
            font-size: 1.2rem;
        }
        .stat-card .stat-icon.green { background: rgba(45,90,39,0.08); color: var(--forest); }
        .stat-card .stat-icon.yellow { background: rgba(232,184,74,0.12); color: var(--wheat); }
        .stat-card .stat-icon.sage { background: rgba(123,160,91,0.12); color: var(--sage); }
        .stat-card .stat-icon.earth { background: rgba(61,43,31,0.06); color: var(--earth-light); }
        .stat-card .stat-value {
            font-family: 'Cormorant Garamond', serif; font-size: 2rem; font-weight: 600;
            color: var(--earth); line-height: 1;
        }
        .stat-card .stat-label { font-size: 0.82rem; color: var(--earth-light); margin-top: 0.3rem; }
        /* 快捷入口 */
        .quick-links { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1rem; }
        .quick-link-card {
            background: white; border-radius: 14px; box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            padding: 1.5rem; text-decoration: none; color: var(--earth);
            display: flex; align-items: center; gap: 1rem; transition: all 0.25s;
            border: 1.5px solid transparent;
        }
        .quick-link-card:hover {
            border-color: var(--forest-mid); transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(45,90,39,0.1);
        }
        .quick-link-card .ql-icon {
            width: 48px; height: 48px; border-radius: 12px;
            display: flex; align-items: center; justify-content: center;
            font-size: 1.3rem; flex-shrink: 0;
        }
        .quick-link-card .ql-icon.blue { background: rgba(74,124,67,0.1); color: var(--forest-mid); }
        .quick-link-card .ql-icon.yellow { background: rgba(232,184,74,0.1); color: var(--wheat); }
        .quick-link-card .ql-icon.sage { background: rgba(123,160,91,0.1); color: var(--sage); }
        .quick-link-card .ql-text h4 {
            font-size: 0.92rem; font-weight: 600; margin-bottom: 0.2rem;
        }
        .quick-link-card .ql-text p { font-size: 0.78rem; color: var(--earth-light); }
        /* 页脚 */
        .footer-farm {
            background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08);
            padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem;
        }
        @media (max-width: 1024px) { .stats-grid { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 768px) {
            .main-wrapper { flex-direction: column; }
            .sidebar { flex: none; }
            .sidebar-card { position: static; }
            .stats-grid, .quick-links { grid-template-columns: 1fr; }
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
                <i class="bi bi-box-arrow-right me-1"></i>退出
            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <!-- 侧边栏-->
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
                        <i class="bi bi-shield-lock"></i>管理员账号
                    </a>
                    <a href="${pageContext.request.contextPath}/operator/audit">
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
                <a href="${pageContext.request.contextPath}/operator/product/manage">
                    <i class="bi bi-box-seam"></i>商品管理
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

    <!-- 内容区-->
    <div class="content-area">
        <div class="welcome-banner">
            <h1>下午好，管理员</h1>
            <p>今天是您的第 1 次登录，欢迎使用共享农庄运营后台</p>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon green"><i class="bi bi-people"></i></div>
                <div class="stat-value">
                    <c:choose>
                        <c:when test="${totalMembers != null}"><c:out value="${totalMembers}"/></c:when>
                        <c:otherwise>--</c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">注册会员数</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon yellow"><i class="bi bi-bag"></i></div>
                <div class="stat-value">
                    <c:choose>
                        <c:when test="${totalOrders != null}"><c:out value="${totalOrders}"/></c:when>
                        <c:otherwise>--</c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">订单总数</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon sage"><i class="bi bi-geo-alt"></i></div>
                <div class="stat-value">
                    <c:choose>
                        <c:when test="${totalPlots != null}"><c:out value="${totalPlots}"/></c:when>
                        <c:otherwise>--</c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">地块数量</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon earth"><i class="bi bi-currency-dollar"></i></div>
                <div class="stat-value">
                    <c:choose>
                        <c:when test="${monthlyRevenue != null}"><c:out value="${monthlyRevenue}"/></c:when>
                        <c:otherwise>--</c:otherwise>
                    </c:choose>
                </div>
                <div class="stat-label">本月营收</div>
            </div>
        </div>

        <h2 style="font-family: 'Cormorant Garamond', serif; font-size: 1.2rem; color: var(--forest); margin-bottom: 1rem;">
            <i class="bi bi-lightning me-1"></i>快捷入口
        </h2>
        <div class="quick-links">
            <a href="${pageContext.request.contextPath}/operator/member/approve" class="quick-link-card">
                <div class="ql-icon blue"><i class="bi bi-person-check"></i></div>
                <div class="ql-text">
                    <h4>会员审核</h4>
                    <p>审核实名认证申请</p>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/operator/farming/approve" class="quick-link-card">
                <div class="ql-icon yellow"><i class="bi bi-check-square"></i></div>
                <div class="ql-text">
                    <h4>审批管理</h4>
                    <p>处理耕种认养审批</p>
                </div>
            </a>
            <a href="${pageContext.request.contextPath}/operator/stats" class="quick-link-card">
                <div class="ql-icon sage"><i class="bi bi-bar-chart"></i></div>
                <div class="ql-text">
                    <h4>数据统计</h4>
                    <p>查看平台运营数据</p>
                </div>
            </a>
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
