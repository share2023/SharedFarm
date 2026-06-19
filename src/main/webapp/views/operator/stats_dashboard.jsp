<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>数据统计 - 共享农庄</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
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
        .main-wrapper {
            flex: 1; max-width: 1280px; width: 100%;
            margin: 0 auto; padding: 2rem 1.5rem; position: relative; z-index: 1;
        }
        .welcome-banner {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border-radius: 20px; padding: 2.5rem; color: white;
            margin-bottom: 2rem; position: relative; overflow: hidden;
        }
        .welcome-banner h1 {
            font-family: 'Cormorant Garamond', serif; font-size: 2rem; font-weight: 600;
            margin-bottom: 0.5rem;
        }
        .welcome-banner p { font-size: 0.92rem; opacity: 0.8; }
        .stats-grid {
            display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.25rem; margin-bottom: 2rem;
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
        .stat-card .stat-icon.blue { background: rgba(74,124,67,0.12); color: var(--forest-mid); }
        .stat-card .stat-icon.red { background: rgba(192,57,43,0.10); color: #C0392B; }
        .stat-card .stat-value {
            font-family: 'Cormorant Garamond', serif; font-size: 2.2rem; font-weight: 600;
            color: var(--earth); line-height: 1;
        }
        .stat-card .stat-label { font-size: 0.85rem; color: var(--earth-light); margin-top: 0.3rem; }
        .stat-card .stat-foot { font-size: 0.75rem; color: #999; margin-top: 0.5rem; }
        .footer-farm {
            background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08);
            padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem;
        }
        .back-link {
            display: inline-block; margin-top: 0.4rem;
            color: var(--forest-mid); text-decoration: none; font-size: 0.9rem;
            padding: 0.4rem 1rem; border-radius: 100px; background: rgba(45,90,39,0.06);
        }
        .back-link:hover { background: rgba(45,90,39,0.12); color: var(--forest); }
        /* #57: 数据图表 */
        .charts-row { display: grid; grid-template-columns: 2fr 1fr; gap: 1.25rem; margin-top: 1.5rem; }
        .chart-card {
            background: white; border-radius: 14px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            padding: 1.5rem;
        }
        .chart-card h3 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600;
            color: var(--forest); margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;
        }
        .chart-card h3 i { color: var(--forest-mid); }
        .chart-wrap { position: relative; height: 280px; }
        @media (max-width: 1024px) { .stats-grid { grid-template-columns: repeat(2, 1fr); } .charts-row { grid-template-columns: 1fr; } }
        @media (max-width: 768px) { .stats-grid { grid-template-columns: 1fr; } .charts-row { grid-template-columns: 1fr; } }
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
    <div class="welcome-banner">
        <h1>平台运营数据</h1>
        <p>实时统计：会员、订单、地块、营收与待审批事项</p>
    </div>

    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon green"><i class="bi bi-people"></i></div>
            <div class="stat-value"><c:out value="${totalMembers != null ? totalMembers : 0}"/></div>
            <div class="stat-label">注册会员数</div>
            <div class="stat-foot">已实名认证</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon red"><i class="bi bi-person-check"></i></div>
            <div class="stat-value"><c:out value="${pendingApprovals != null ? pendingApprovals : 0}"/></div>
            <div class="stat-label">待审批事项</div>
            <div class="stat-foot">需处理申请</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon yellow"><i class="bi bi-bag"></i></div>
            <div class="stat-value"><c:out value="${totalOrders != null ? totalOrders : 0}"/></div>
            <div class="stat-label">订单总数</div>
            <div class="stat-foot">累计订单数</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon blue"><i class="bi bi-currency-dollar"></i></div>
            <div class="stat-value"><c:out value="${monthlyGMV != null ? monthlyGMV : '0.00'}"/></div>
            <div class="stat-label">本月营收 (元)</div>
            <div class="stat-foot">已付款订单合计</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon sage"><i class="bi bi-geo-alt"></i></div>
            <div class="stat-value"><c:out value="${activePlots != null ? activePlots : 0}"/> / <c:out value="${totalPlots != null ? totalPlots : 0}"/></div>
            <div class="stat-label">使用中地块 / 地块总数</div>
            <div class="stat-foot">空闲地块未计算</div>
        </div>
        <div class="stat-card">
            <div class="stat-icon earth"><i class="bi bi-bar-chart"></i></div>
            <a href="${pageContext.request.contextPath}/operator/dashboard" class="back-link">
                <i class="bi bi-chevron-left"></i> 返回运营后台
            </a>
            <div class="stat-label" style="margin-top:0.6rem;">快捷导航</div>
        </div>
    </div>

    <!-- #57: 数据图表 -->
    <div class="charts-row">
        <div class="chart-card">
            <h3><i class="bi bi-graph-up-arrow"></i>近 7 天订单数趋势</h3>
            <div class="chart-wrap">
                <canvas id="orderTrendChart"></canvas>
            </div>
        </div>
        <div class="chart-card">
            <h3><i class="bi bi-pie-chart"></i>订单状态分布</h3>
            <div class="chart-wrap">
                <canvas id="statusPieChart"></canvas>
            </div>
        </div>
    </div>
</div>

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直达</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
(function () {
    if (typeof Chart === 'undefined') return; // CDN 失败静默

    // #57: 近 7 天订单数折线图
    var trendLabels = [
        <c:forEach var="d" items="${orderTrendLabels}" varStatus="vs">'${d}'<c:if test="${!vs.last}">,</c:if></c:forEach>
    ];
    var trendData = [
        <c:forEach var="n" items="${orderTrendCounts}" varStatus="vs">${n}<c:if test="${!vs.last}">,</c:if></c:forEach>
    ];

    var trendCanvas = document.getElementById('orderTrendChart');
    if (trendCanvas) {
        new Chart(trendCanvas.getContext('2d'), {
            type: 'line',
            data: {
                labels: trendLabels,
                datasets: [{
                    label: '订单数',
                    data: trendData,
                    borderColor: '#2D5A27',
                    backgroundColor: 'rgba(45,90,39,0.12)',
                    borderWidth: 2.5,
                    tension: 0.35,
                    fill: true,
                    pointBackgroundColor: '#2D5A27',
                    pointBorderColor: '#fff',
                    pointBorderWidth: 1.5,
                    pointRadius: 4,
                    pointHoverRadius: 6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: { backgroundColor: 'rgba(45,90,39,0.95)', padding: 10, cornerRadius: 8 }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#6B4F3A', font: { size: 11 } } },
                    y: { beginAtZero: true, ticks: { color: '#6B4F3A', stepSize: 1, font: { size: 11 } }, grid: { color: 'rgba(45,90,39,0.08)' } }
                }
            }
        });
    }

    // #57: 订单状态分布饼图
    var pieLabels = [
        <c:forEach var="s" items="${statusPieLabels}" varStatus="vs">'${s}'<c:if test="${!vs.last}">,</c:if></c:forEach>
    ];
    var pieData = [
        <c:forEach var="n" items="${statusPieCounts}" varStatus="vs">${n}<c:if test="${!vs.last}">,</c:if></c:forEach>
    ];
    var pieColors = ['#E8B84A', '#2D5A27', '#7BA05B', '#4A7C43', '#A8C48A', '#C0392B', '#3D2B1F'];

    var pieCanvas = document.getElementById('statusPieChart');
    if (pieCanvas) {
        new Chart(pieCanvas.getContext('2d'), {
            type: 'doughnut',
            data: {
                labels: pieLabels,
                datasets: [{
                    data: pieData,
                    backgroundColor: pieColors.slice(0, pieLabels.length),
                    borderColor: '#fff',
                    borderWidth: 2
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '60%',
                plugins: {
                    legend: { position: 'right', labels: { color: '#3D2B1F', font: { size: 12 }, boxWidth: 14, padding: 8 } },
                    tooltip: { backgroundColor: 'rgba(45,90,39,0.95)', padding: 10, cornerRadius: 8 }
                }
            }
        });
    }
})();
</script>
</body>
</html>
