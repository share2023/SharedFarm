<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>认养记录 - 共享农庄</title>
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
        /* Table */
        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
        }
        thead { background: #D8F3DC; }
        th { padding: 14px 16px; text-align: left; font-size: 13px; font-weight: 700; color: #2D6A4F; text-transform: uppercase; }
        td { padding: 13px 16px; border-bottom: 1px solid #f0f0f0; font-size: 14px; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: #F9FFF9; }
        /* Badges */
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
        .badge-success { background: #D4EDDA; color: #155724; }
        .badge-warning { background: #FFF3CD; color: #856404; }
        .badge-danger { background: #F8D7DA; color: #721C24; }
        .badge-info { background: #D1ECF1; color: #0C5460; }
        /* Price */
        .price { color: #D8A48F; font-weight: 700; }
        /* Link */
        .action-link { color: #2D6A4F; font-weight: 600; text-decoration: none; font-size: 14px; }
        .action-link:hover { text-decoration: underline; }
        .action-link i { margin-right: 3px; }
        /* Empty */
        .empty-state { text-align: center; padding: 60px 20px; }
        .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #95D5B2; }
        .empty-state p { font-size: 16px; color: #999; }
        /* Button */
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
        /* Toast */
        .toast {
            position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%);
            background: #2D6A4F; color: #fff; padding: 14px 32px; border-radius: 10px;
            font-size: 14px; font-weight: 600; z-index: 9999; opacity: 0; transition: opacity 0.4s;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }
        .toast.show { opacity: 1; }
        .toast.error { background: #c0392b; }
        /* User menu */
        .user-menu { margin-left: auto; position: relative; }
        .user-name { color: rgba(255,255,255,0.9); font-size: 14px; font-weight: 500; cursor: pointer; padding: 8px 16px; border-radius: 20px; transition: background 0.2s; }
        .user-name:hover { background: rgba(255,255,255,0.1); }
        .user-dropdown { display: none; position: absolute; top: 100%; right: 0; background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.15); min-width: 160px; padding: 8px 0; z-index: 1001; }
        .user-menu:hover .user-dropdown { display: block; }
        .user-dropdown a { display: block; padding: 10px 16px; color: #2C3E50; font-size: 14px; transition: background 0.2s; }
        .user-dropdown a:hover { background: #F0F0F0; }
        .user-dropdown hr { margin: 4px 0; border-color: #E8E8E8; }
        /* #59 汉堡按钮 */
        .menu-toggle {
            display: none;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            color: #fff;
            font-size: 18px;
            padding: 6px 12px;
            border-radius: 8px;
            cursor: pointer;
            margin-left: auto;
        }
        .menu-toggle:hover { background: rgba(255,255,255,0.2); }
        @media (max-width: 768px) {
            .navbar { padding: 0 16px; flex-wrap: wrap; }
            .navbar > a, .navbar > .user-menu { font-size: 13px; margin-right: 12px; }
            .menu-toggle { display: inline-block; order: 99; }
            .menu-links { display: none; flex-direction: column; gap: 0; width: 100%; margin-top: 8px; }
            .menu-links.open { display: flex; }
            .menu-links a { padding: 12px 24px; border-bottom: 1px solid rgba(255,255,255,0.1); }
            .container { padding: 20px 12px; }
            table { font-size: 12px; }
            th, td { padding: 10px 8px; }
        }
    </style>
</head>
<body>
    <!-- Nav -->
    <nav class="navbar">
        <div class="menu-links">
            <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
            <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
            <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
            <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
            <a href="${pageContext.request.contextPath}/farming/my-records" class="active">我的记录</a>
        </div>
        <button type="button" class="menu-toggle" aria-label="菜单" onclick="toggleMenu(this)">☰</button>
        <div class="user-menu">
            <span class="user-name"><c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/></span>
            <div class="user-dropdown">
              <a href="${pageContext.request.contextPath}/member/account"><i class="fas fa-user"></i> 个人中心</a>
              <a href="${pageContext.request.contextPath}/shop/order"><i class="fas fa-receipt"></i> 我的订单</a>
              <a href="${pageContext.request.contextPath}/farming/records"><i class="fas fa-seedling"></i> 我的记录</a>
              <hr style="margin: 4px 0; border-color: rgba(255,255,255,0.2);">
              <a href="${pageContext.request.contextPath}/member/logout" style="color: #ff6b6b;"><i class="fas fa-sign-out-alt"></i> 退出登录</a>
            </div>
        </div>
    </nav>

    <div class="container">
        <h2><i class="fas fa-list-ul"></i> 我的认养记录</h2>

        <c:choose>
            <c:when test="${not empty recordList}">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>资源名称</th>
                            <th>数量</th>
                            <th>总价</th>
                            <th>申请日期</th>
                            <th>审批状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="rec" items="${recordList}">
                            <tr>
                                <td><strong>#<c:out value="${rec.recordId}"/></strong></td>
                                <td><c:out value="${rec.resourceName}"/></td>
                                <td><c:out value="${rec.quantity}"/></td>
                                <td class="price">&yen;<fmt:formatNumber value="${rec.totalPrice}" pattern="#,##0.00"/></td>
                                <td><fmt:formatDate value="${rec.applyDate}" pattern="yyyy-MM-dd"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${rec.approvalStatus == '已通过'}">
                                            <span class="badge badge-success">已通过</span>
                                        </c:when>
                                        <c:when test="${rec.approvalStatus == '待审批'}">
                                            <span class="badge badge-warning">待审批</span>
                                        </c:when>
                                        <c:when test="${rec.approvalStatus == '已拒绝'}">
                                            <span class="badge badge-danger">已拒绝</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-info"><c:out value="${rec.approvalStatus}"/></span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/farming/adoption/detail?id=<c:out value="${rec.recordId}"/>" class="action-link">
                                        <i class="fas fa-chart-line"></i> 查看进度
                                    </a>
                                    <form action="${pageContext.request.contextPath}/farming/adoption/records" method="post" style="display:inline;margin-left:10px;" onsubmit="return confirm('确定删除该认养记录？')">
                                      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                                      <input type="hidden" name="action" value="delete">
                                      <input type="hidden" name="recordId" value="<c:out value="${rec.recordId}"/>">
                                      <button type="submit" class="action-link" style="border:none;background:none;cursor:pointer;color:#c0392b;">
                                        <i class="fas fa-trash-alt"></i> 删除
                                      </button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <i class="fas fa-inbox"></i>
                    <p>暂无认养记录</p>
                    <p style="font-size: 14px; color: #aaa; margin-top: 4px;">申请认养后，审批状态（待审批 / 已通过 / 已拒绝）会显示在这里</p>
                    <a href="${pageContext.request.contextPath}/farming/adoption/list" class="btn" style="margin-top: 20px;">
                        <i class="fas fa-seedling"></i> 去申请认养
                    </a>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Toast -->
    <div class="toast" id="toast"></div>
    <script>
        // #59 汉堡菜单切换
        function toggleMenu(btn) {
            var nav = btn ? btn.previousElementSibling : null;
            if (nav && (nav.classList.contains('menu-links') || nav.classList.contains('nav-links'))) {
                nav.classList.toggle('open');
            } else {
                var ml = document.querySelector('.menu-links');
                if (ml) ml.classList.toggle('open');
            }
        }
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
