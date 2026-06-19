<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>耕种详情 - 共享农庄</title>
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
        .container { max-width: 1100px; margin: 0 auto; padding: 30px 20px 40px; }
        h2 { color: #2D6A4F; margin-bottom: 24px; font-size: 24px; }
        h2 i { margin-right: 8px; }
        h3 { color: #2D6A4F; margin-bottom: 14px; font-size: 18px; }
        h3 i { margin-right: 6px; }
        /* Card */
        .card {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            padding: 24px;
            margin-bottom: 24px;
        }
        /* Info grid */
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            margin-bottom: 24px;
        }
        .info-cell {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            padding: 18px 20px;
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .info-cell .icon {
            width: 44px;
            height: 44px;
            border-radius: 12px;
            background: #D8F3DC;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            color: #2D6A4F;
            flex-shrink: 0;
        }
        .info-cell .info-content { display: flex; flex-direction: column; }
        .info-cell .info-label { font-size: 12px; color: #888; margin-bottom: 3px; }
        .info-cell .info-value { font-size: 15px; font-weight: 600; color: #333; }
        /* Badges */
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; }
        .badge-success { background: #D4EDDA; color: #155724; }
        .badge-warning { background: #FFF3CD; color: #856404; }
        .badge-danger { background: #F8D7DA; color: #721C24; }
        .badge-info { background: #D1ECF1; color: #0C5460; }
        /* Price */
        .price { color: #D8A48F; font-weight: 700; }
        /* Plot card */
        .plot-row { display: flex; flex-wrap: wrap; gap: 20px; }
        .plot-item { display: flex; align-items: center; gap: 8px; font-size: 14px; color: #555; }
        .plot-item i { color: #2D6A4F; width: 18px; text-align: center; }
        /* Table */
        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            margin-bottom: 24px;
        }
        thead { background: #D8F3DC; }
        th { padding: 14px 16px; text-align: left; font-size: 13px; font-weight: 700; color: #2D6A4F; text-transform: uppercase; }
        td { padding: 13px 16px; border-bottom: 1px solid #f0f0f0; font-size: 14px; }
        tr:last-child td { border-bottom: none; }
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
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 14px rgba(0,0,0,0.12); }
        .btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
        .btn-secondary {
            background: #fff;
            color: #2D6A4F;
            border: 2px solid #2D6A4F;
        }
        .btn-group { display: flex; gap: 14px; margin-top: 8px; flex-wrap: wrap; }
        /* Toast */
        .toast {
            position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%);
            background: #2D6A4F; color: #fff; padding: 14px 32px; border-radius: 10px;
            font-size: 14px; font-weight: 600; z-index: 9999; opacity: 0; transition: opacity 0.4s;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }
        .toast.show { opacity: 1; }
        .toast.error { background: #c0392b; }
        @media (max-width: 768px) {
            .info-grid { grid-template-columns: 1fr; }
            .navbar { padding: 0 16px; flex-wrap: wrap; }
            .navbar a { font-size: 13px; margin-right: 12px; }
            .container { padding: 20px 12px; }
        }
    </style>
</head>
<body>
    <!-- Nav -->
    <nav class="navbar">
        <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
        <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
        <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
        <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
        <a href="${pageContext.request.contextPath}/farming/records" class="active">我的记录</a>
    </nav>

    <div class="container">
        <h2><i class="fas fa-seedling"></i> 耕种详情</h2>

        <!-- Info Grid -->
        <div class="info-grid">
            <div class="info-cell">
                <div class="icon"><i class="fas fa-file-contract"></i></div>
                <div class="info-content">
                    <span class="info-label">协议编号</span>
                    <span class="info-value"><c:out value="${record.agreementNo}"/></span>
                </div>
            </div>
            <div class="info-cell">
                <div class="icon"><i class="fas fa-calendar-alt"></i></div>
                <div class="info-content">
                    <span class="info-label">申请日期</span>
                    <span class="info-value"><fmt:formatDate value="${record.applyDate}" pattern="yyyy-MM-dd"/></span>
                </div>
            </div>
            <div class="info-cell">
                <div class="icon"><i class="fas fa-tractor"></i></div>
                <div class="info-content">
                    <span class="info-label">耕种模式</span>
                    <span class="info-value"><c:out value="${record.farmingMode}"/></span>
                </div>
            </div>
            <div class="info-cell">
                <div class="icon"><i class="fas fa-flag-checkered"></i></div>
                <div class="info-content">
                    <span class="info-label">起止日期</span>
                    <span class="info-value">
                        <fmt:formatDate value="${record.startDate}" pattern="yyyy-MM-dd"/>
                        &nbsp;&ndash;&nbsp;
                        <fmt:formatDate value="${record.endDate}" pattern="yyyy-MM-dd"/>
                    </span>
                </div>
            </div>
            <div class="info-cell">
                <div class="icon"><i class="fas fa-clipboard-check"></i></div>
                <div class="info-content">
                    <span class="info-label">审批状态</span>
                    <span class="info-value">
                        <c:choose>
                            <c:when test="${record.approvalStatus == 'approved'}">
                                <span class="badge badge-success">已通过</span>
                            </c:when>
                            <c:when test="${record.approvalStatus == 'pending'}">
                                <span class="badge badge-warning">待审批</span>
                            </c:when>
                            <c:when test="${record.approvalStatus == 'rejected'}">
                                <span class="badge badge-danger">已拒绝</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-info"><c:out value="${record.approvalStatus}"/></span>
                            </c:otherwise>
                        </c:choose>
                    </span>
                </div>
            </div>
            <div class="info-cell">
                <div class="icon"><i class="fas fa-yen-sign"></i></div>
                <div class="info-content">
                    <span class="info-label">订金</span>
                    <span class="info-value price">&yen;<fmt:formatNumber value="${record.deposit}" pattern="#,##0.00"/></span>
                </div>
            </div>
        </div>

        <!-- Plot Info Card -->
        <div class="card">
            <h3><i class="fas fa-map-marker-alt"></i> 地块信息</h3>
            <div class="plot-row">
                <div class="plot-item">
                    <i class="fas fa-tag"></i><strong>名称:</strong>&nbsp;<c:out value="${plot.plotName}"/>
                </div>
                <div class="plot-item">
                    <i class="fas fa-expand-arrows-alt"></i><strong>面积:</strong>&nbsp;<c:out value="${plot.area}"/> 亩
                </div>
                <div class="plot-item">
                    <i class="fas fa-mountain"></i><strong>土壤:</strong>&nbsp;<c:out value="${plot.soilType}"/>
                </div>
                <div class="plot-item">
                    <i class="fas fa-map-pin"></i><strong>位置:</strong>&nbsp;<c:out value="${plot.location}"/>
                </div>
                <div class="plot-item">
                    <i class="fas fa-tools"></i><strong>设施:</strong>&nbsp;<c:out value="${plot.facilities}"/>
                </div>
            </div>
        </div>

        <!-- Crop Detail Table -->
        <h3><i class="fas fa-list-alt"></i> 作物详情</h3>
        <c:choose>
            <c:when test="${not empty details}">
                <table>
                    <thead>
                        <tr>
                            <th>作物</th>
                            <th>品种</th>
                            <th>生长周期(天)</th>
                            <th>种植面积(亩)</th>
                            <th>播种日期</th>
                            <th>预计采收</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="d" items="${details}">
                            <tr>
                                <td><strong><c:out value="${d.crop.cropName}"/></strong></td>
                                <td><c:out value="${d.crop.variety}"/></td>
                                <td><c:out value="${d.crop.growthCycle}"/></td>
                                <td><c:out value="${d.plantArea}"/></td>
                                <td><fmt:formatDate value="${d.sowDate}" pattern="yyyy-MM-dd"/></td>
                                <td><fmt:formatDate value="${d.expectedHarvestDate}" pattern="yyyy-MM-dd"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </c:when>
            <c:otherwise>
                <div class="card" style="text-align:center;color:#999;padding:40px;">
                    <i class="fas fa-inbox" style="font-size:48px;display:block;margin-bottom:12px;"></i>
                    暂无作物种植详情
                </div>
            </c:otherwise>
        </c:choose>

        <!-- Action Buttons -->
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/farming/records" class="btn btn-secondary">
                <i class="fas fa-arrow-left"></i> 返回记录列表
            </a>
            <a href="${pageContext.request.contextPath}/farming/plots" class="btn btn-primary">
                <i class="fas fa-map"></i> 返回地块列表
            </a>
        </div>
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
