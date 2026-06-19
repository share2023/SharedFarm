<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>我的耕种记录 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #FEFAE0; color: #333; min-height: 100vh;
    }
    nav {
      position: sticky; top: 0; z-index: 1000;
      background: #2D6A4F; height: 64px;
      display: flex; align-items: center; justify-content: space-between;
      padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15);
    }
    nav .logo { font-size: 20px; font-weight: 700; color: #fff; }
    nav .nav-links { display: flex; gap: 28px; list-style: none; }
    nav .nav-links a {
      color: rgba(255,255,255,0.85); text-decoration: none;
      font-size: 15px; font-weight: 500; transition: color 0.2s;
    }
    nav .nav-links a:hover { color: #fff; }
    /* #59 汉堡菜单 */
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
      nav { padding: 0 16px; flex-wrap: wrap; height: auto; min-height: 64px; }
      .menu-toggle { display: inline-block; }
      nav .nav-links {
        display: none;
        order: 99;
        width: 100%;
        flex-direction: column;
        gap: 0;
        padding: 8px 0;
        background: #2D6A4F;
      }
      nav .nav-links.open { display: flex; }
      nav .nav-links li { width: 100%; }
      nav .nav-links a { display: block; padding: 12px 16px; }
    }
            /* User menu */
    .user-menu { margin-left: auto; position: relative; }
    .user-name { color: rgba(255,255,255,0.9); font-size: 14px; font-weight: 500; cursor: pointer; padding: 8px 16px; border-radius: 20px; transition: background 0.2s; }
    .user-name:hover { background: rgba(255,255,255,0.1); }
    .user-dropdown { display: none; position: absolute; top: 100%; right: 0; background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.15); min-width: 160px; padding: 8px 0; z-index: 1001; }
    .user-menu:hover .user-dropdown { display: block; }
    .user-dropdown a { display: block; padding: 10px 16px; color: #2C3E50; font-size: 14px; transition: background 0.2s; }
    .user-dropdown a:hover { background: #F0F0F0; }
    .user-dropdown hr { margin: 4px 0; border-color: #E8E8E8; }
    .container { max-width: 1200px; margin: 0 auto; padding: 32px 24px; }
    h2 { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    h2 i { margin-right: 10px; }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px 28px;
      transition: transform 0.25s, box-shadow 0.25s;
      overflow-x: auto;
    }
    .card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    table {
      width: 100%; border-collapse: collapse; min-width: 900px;
    }
    table thead th {
      background: #FAFAFA; padding: 12px 16px; text-align: left;
      font-size: 13px; font-weight: 600; color: #666;
      border-bottom: 2px solid #e8e8e8; white-space: nowrap;
    }
    table tbody td {
      padding: 14px 16px; font-size: 14px; border-bottom: 1px solid #f0f0f0;
      white-space: nowrap;
    }
    table tbody tr:hover { background: #fafffe; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .price { color: #D8A48F; font-size: 16px; font-weight: 700; }
    .btn-detail {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; text-decoration: none; padding: 7px 18px;
      border-radius: 10px; font-size: 13px; font-weight: 600;
      transition: transform 0.2s, box-shadow 0.2s;
      display: inline-block;
    }
    .btn-detail:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(45,106,79,0.3); }
    .empty-state { text-align: center; padding: 80px 20px; color: #999; }
    .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #ccc; }
    .empty-state p { font-size: 16px; margin-bottom: 12px; }
    .empty-state a {
      display: inline-block; margin-top: 8px;
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; text-decoration: none; padding: 12px 28px;
      border-radius: 10px; font-size: 14px; font-weight: 600;
      transition: transform 0.2s, box-shadow 0.2s;
    }
    .empty-state a:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    .toast {
      position: fixed; top: 80px; right: 30px; z-index: 9999;
      padding: 14px 24px; border-radius: 10px; font-size: 14px;
      font-weight: 500; box-shadow: 0 4px 20px rgba(0,0,0,0.15);
      display: none; animation: slideIn 0.3s ease; max-width: 380px;
    }
    .toast-success { background: #D4EDDA; color: #155724; border-left: 4px solid #28a745; }
    .toast-error { background: #F8D7DA; color: #721C24; border-left: 4px solid #dc3545; }
    @keyframes slideIn { from { transform: translateX(100px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
  <button type="button" class="menu-toggle" aria-label="菜单" onclick="toggleMenu(this)">☰</button>
  <div class="user-menu">
    <span class="user-name"><c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/></span>
    <div class="user-dropdown">
      <a href="${pageContext.request.contextPath}/member/account"><i class="fas fa-user"></i> 个人中心</a>
      <a href="${pageContext.request.contextPath}/farming/records"><i class="fas fa-history"></i> 我的记录</a>
      <hr style="margin: 4px 0; border-color: rgba(255,255,255,0.2);">
      <a href="${pageContext.request.contextPath}/member/logout" style="color: #ff6b6b;"><i class="fas fa-sign-out-alt"></i> 退出登录</a>
    </div>
  </div>
</nav>

<div class="container">
  <h2><i class="fas fa-list-check"></i> 我的耕种记录</h2>

  <c:choose>
    <c:when test="${not empty recordList}">
      <div class="card">
        <table>
          <thead>
            <tr>
              <th>协议编号</th>
              <th>地块</th>
              <th>耕种模式</th>
              <th>申请日期</th>
              <th>审批状态</th>
              <th>耕种状态</th>
              <th>订金</th>
              <th>开始日期</th>
              <th>结束日期</th>
              <th>操作</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach items="${recordList}" var="record">
              <tr>
                <td><strong><c:out value="${record.agreementNo}"/></strong></td>
                <td><c:out value="${record.plotName}"/></td>
                <td>
                  <c:choose>
                    <c:when test="${record.farmingMode == '自种'}">
                      <span class="badge badge-green">自种</span>
                    </c:when>
                    <c:when test="${record.farmingMode == '托管代种'}">
                      <span class="badge badge-blue">托管代种</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-blue"><c:out value="${record.farmingMode}"/></span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:if test="${not empty record.applyDate}">
                    <fmt:formatDate value="${record.applyDate}" pattern="yyyy-MM-dd"/>
                  </c:if>
                  <c:if test="${empty record.applyDate}">-</c:if>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${record.approvalStatus == '待审批'}">
                      <span class="badge badge-yellow">待审批</span>
                    </c:when>
                    <c:when test="${record.approvalStatus == '已通过'}">
                      <span class="badge badge-green">已通过</span>
                    </c:when>
                    <c:when test="${record.approvalStatus == '已拒绝'}">
                      <span class="badge badge-red">已拒绝</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-blue"><c:out value="${record.approvalStatus}"/></span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${record.farmingStatus == '进行中'}">
                      <span class="badge badge-yellow">进行中</span>
                    </c:when>
                    <c:when test="${record.farmingStatus == '已完成'}">
                      <span class="badge badge-green">已完成</span>
                    </c:when>
                    <c:when test="${record.farmingStatus == '已取消'}">
                      <span class="badge badge-red">已取消</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-blue"><c:out value="${record.farmingStatus}"/></span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td><span class="price"><c:out value="${record.deposit}"/></span> 元</td>
                <td>
                  <c:if test="${not empty record.startDate}">
                    <fmt:formatDate value="${record.startDate}" pattern="yyyy-MM-dd"/>
                  </c:if>
                  <c:if test="${empty record.startDate}">-</c:if>
                </td>
                <td>
                  <c:if test="${not empty record.endDate}">
                    <fmt:formatDate value="${record.endDate}" pattern="yyyy-MM-dd"/>
                  </c:if>
                  <c:if test="${empty record.endDate}">-</c:if>
                </td>
                <td>
                  <a href="${pageContext.request.contextPath}/farming/detail?recordId=<c:out value="${record.recordId}"/>" class="btn-detail">
                    <i class="fas fa-eye"></i> 查看详情
                  </a>
                  <c:if test="${record.approvalStatus == '已通过'}">
                    <a href="${pageContext.request.contextPath}/farming/progress?recordId=<c:out value="${record.recordId}"/>" class="btn-detail" style="margin-left:6px;">
                      <i class="fas fa-chart-line"></i> 查看进度
                    </a>
                  </c:if>
                  <form action="${pageContext.request.contextPath}/farming/records" method="post" style="display:inline;margin-left:6px;" onsubmit="return confirm('确定删除该耕种记录？')">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="recordId" value="<c:out value="${record.recordId}"/>">
                    <button type="submit" style="background:none;border:none;cursor:pointer;color:#c0392b;padding:7px 18px;border-radius:10px;font-size:13px;font-weight:600;text-decoration:none;display:inline-block;transition:transform 0.2s,box-shadow 0.2s;background:#F8D7DA;">
                      <i class="fas fa-trash-alt"></i> 删除
                    </button>
                  </form>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </c:when>
    <c:otherwise>
      <div class="card">
        <div class="empty-state">
          <i class="fas fa-inbox"></i>
          <p>暂无耕种记录</p>
          <a href="${pageContext.request.contextPath}/farming/plots">
            <i class="fas fa-seedling"></i> 去浏览地块
          </a>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<script>
// #59 汉堡菜单切换
function toggleMenu(btn) {
  var nav = btn ? btn.previousElementSibling : null;
  if (nav && (nav.classList.contains('menu-links') || nav.classList.contains('nav-links'))) {
    nav.classList.toggle('open');
  } else {
    var ml = document.querySelector('.menu-links') || document.querySelector('nav .nav-links');
    if (ml) ml.classList.toggle('open');
  }
}

(function() {
  var toast = document.createElement('div');
  toast.className = 'toast';
  document.body.appendChild(toast);

  function showToast(msg, type) {
    if (!msg) return;
    toast.textContent = msg;
    toast.className = 'toast toast-' + type;
    toast.style.display = 'block';
    setTimeout(function() { toast.style.display = 'none'; }, 3500);
  }

  <c:if test="${not empty successMsg}">
  showToast('<c:out value="${successMsg}"/>', 'success');
  </c:if>
  <c:if test="${not empty errorMsg}">
  showToast('<c:out value="${errorMsg}"/>', 'error');
  </c:if>
})();
</script>
</body>
</html>
