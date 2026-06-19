<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>作物目录 - 共享农庄</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
            background-color: #FEFAE0;
            color: #333;
            min-height: 100vh;
        }
        /* Nav */
        .navbar {
            background: #2D6A4F;
            height: 64px;
            position: sticky;
            top: 0;
            z-index: 1000;
            display: flex;
            align-items: center;
            padding: 0 40px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
        }
        .navbar a {
            color: #fff;
            text-decoration: none;
            margin-right: 28px;
            font-size: 15px;
            font-weight: 500;
            transition: opacity 0.2s;
        }
        .navbar a:hover { opacity: 0.8; }
        .navbar a.active { border-bottom: 2px solid #D8F3DC; padding-bottom: 4px; }
        .container { max-width: 1200px; margin: 0 auto; padding: 30px 20px 40px; }
        h2 { color: #2D6A4F; margin-bottom: 24px; font-size: 24px; }
        h2 i { margin-right: 8px; }
        /* Season filter tabs */
        .season-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 28px;
            flex-wrap: wrap;
        }
        .season-tab {
            display: inline-block;
            padding: 10px 28px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.25s;
            background: #fff;
            color: #2D6A4F;
            border: 2px solid #2D6A4F;
        }
        .season-tab:hover { background: #D8F3DC; }
        .season-tab.active {
            background: #2D6A4F;
            color: #fff;
            border-color: #2D6A4F;
        }
        /* Card grid */
        .crop-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(260px, 1fr));
            gap: 20px;
        }
        .crop-card {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            padding: 28px 22px;
            text-align: center;
            transition: transform 0.25s, box-shadow 0.25s;
        }
        .crop-card:hover { transform: translateY(-3px); box-shadow: 0 6px 22px rgba(0,0,0,0.10); }
        .crop-icon {
            width: 72px;
            height: 72px;
            border-radius: 50%;
            background: #D8F3DC;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 16px;
            font-size: 40px;
            color: #2D6A4F;
        }
        .crop-card h3 { font-size: 18px; color: #2D6A4F; margin-bottom: 6px; }
        .crop-card .variety { font-size: 13px; color: #888; margin-bottom: 10px; }
        .crop-card .growth-cycle { font-size: 14px; color: #555; margin-bottom: 12px; }
        .crop-card .badge-row { display: flex; gap: 8px; justify-content: center; flex-wrap: wrap; }
        /* Badges */
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
        .badge-green { background: #D4EDDA; color: #155724; }
        .badge-blue { background: #D1ECF1; color: #0C5460; }
        /* Buttons */
        .btn {
            display: inline-block;
            padding: 12px 28px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            border: none;
            transition: transform 0.2s, box-shadow 0.2s;
            background: linear-gradient(135deg, #2D6A4F, #40916C);
            color: #fff;
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 14px rgba(0,0,0,0.12); }
        .empty-state { text-align: center; padding: 60px 20px; color: #999; }
        .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #95D5B2; }
        .empty-state p { font-size: 16px; }
        /* Toast */
        .toast {
            position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%);
            background: #2D6A4F; color: #fff; padding: 14px 32px; border-radius: 10px;
            font-size: 14px; font-weight: 600; z-index: 9999; opacity: 0; transition: opacity 0.4s;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }
        .toast.show { opacity: 1; }
        .toast.error { background: #c0392b; }
        @media (max-width: 900px) {
            .crop-grid { grid-template-columns: repeat(2, 1fr); }
            .navbar { padding: 0 16px; flex-wrap: wrap; }
            .navbar a { font-size: 13px; margin-right: 12px; }
            .container { padding: 20px 12px; }
        }
        @media (max-width: 560px) {
            .crop-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <!-- Nav -->
    <nav class="navbar">
        <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
        <a href="${pageContext.request.contextPath}/farming/crops" class="active">作物目录</a>
        <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
        <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
        <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
    </nav>

    <div class="container">
        <h2><i class="fas fa-seedling"></i> 作物目录</h2>

        <!-- Season Filter Tabs -->
        <div class="season-tabs">
            <a href="${pageContext.request.contextPath}/farming/crops" class="season-tab <c:out value="${empty season ? 'active' : ''}"/>">全部</a>
            <a href="${pageContext.request.contextPath}/farming/crops?season=春" class="season-tab <c:out value="${season == '春' ? 'active' : ''}"/>">春</a>
            <a href="${pageContext.request.contextPath}/farming/crops?season=夏" class="season-tab <c:out value="${season == '夏' ? 'active' : ''}"/>">夏</a>
            <a href="${pageContext.request.contextPath}/farming/crops?season=秋" class="season-tab <c:out value="${season == '秋' ? 'active' : ''}"/>">秋</a>
            <a href="${pageContext.request.contextPath}/farming/crops?season=冬" class="season-tab <c:out value="${season == '冬' ? 'active' : ''}"/>">冬</a>
        </div>

        <!-- Crop Card Grid -->
        <c:choose>
            <c:when test="${not empty cropList}">
                <div class="crop-grid">
                    <c:forEach var="crop" items="${cropList}">
                        <div class="crop-card">
                            <div class="crop-icon">
                                <i class="fas fa-seedling"></i>
                            </div>
                            <h3><c:out value="${crop.cropName}"/></h3>
                            <p class="variety"><c:out value="${crop.variety}"/></p>
                            <p class="growth-cycle">生长周期: <c:out value="${crop.growthCycle}"/> 天</p>
                            <div class="badge-row">
                                <span class="badge badge-green"><c:out value="${crop.plantSeason}"/></span>
                                <span class="badge badge-blue"><c:out value="${crop.organicStandard}"/></span>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <i class="fas fa-seedling"></i>
                    <p>暂无作物信息</p>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Toast -->
    <div class="toast" id="toast"></div>
    <script>
        function showToast(msg, isError) {
            var t = document.getElementById('toast');
            t.textContent = msg;
            t.className = 'toast' + (isError ? ' error' : '');
            t.classList.add('show');
            setTimeout(function() { t.classList.remove('show'); }, 3000);
        }
    </script>
</body>
</html>
