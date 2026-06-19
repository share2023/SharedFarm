<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>账户管理 - 共享农庄</title>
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
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream);
            color: var(--earth);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
        body::before {
            content: ''; position: fixed; inset: 0;
            background: radial-gradient(ellipse at 70% 5%, rgba(123,160,91,0.09) 0%, transparent 50%),
                        radial-gradient(ellipse at 5% 90%, rgba(232,184,74,0.06) 0%, transparent 45%);
            pointer-events: none; z-index: 0;
        }
        .navbar-farm {
            background: rgba(253,253,245,0.9); backdrop-filter: blur(12px);
            border-bottom: 1px solid rgba(45,90,39,0.08);
            padding: 0 2rem; height: 72px; position: relative; z-index: 10;
        }
        .navbar-farm .navbar-brand {
            font-family: 'Cormorant Garamond', serif; font-size: 1.7rem; font-weight: 600;
            color: var(--forest) !important; display: flex; align-items: center; gap: 0.5rem;
        }
        .navbar-farm .brand-icon {
            width: 36px; height: 36px; background: var(--forest);
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            color: white;
        }
        .navbar-farm .nav-links a {
            color: var(--earth-light) !important; font-size: 0.88rem; font-weight: 500;
            padding: 0.4rem 1.2rem; border-radius: 100px; text-decoration: none; transition: all 0.25s;
        }
        .navbar-farm .nav-links a:hover { color: var(--forest) !important; background: rgba(45,90,39,0.06); }
        .navbar-farm .user-badge {
            display: flex; align-items: center; gap: 0.5rem;
            background: var(--mist); border-radius: 100px; padding: 0.35rem 1rem;
            font-size: 0.85rem; color: var(--forest-mid); font-weight: 500;
        }
        .main-wrapper {
            flex: 1; display: flex; max-width: 1100px; width: 100%;
            margin: 0 auto; padding: 2.5rem 1.5rem; gap: 2rem; position: relative; z-index: 1;
        }
        /* 侧边栏 */
        .sidebar {
            flex: 0 0 240px;
        }
        .sidebar-card {
            background: white; border-radius: 16px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            overflow: hidden; position: sticky; top: 2rem;
        }
        .sidebar-header {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            padding: 1.5rem;
            text-align: center; color: white;
        }
        .sidebar-header .avatar {
            width: 60px; height: 60px; background: rgba(255,255,255,0.15);
            border-radius: 50%; display: flex; align-items: center; justify-content: center;
            margin: 0 auto 0.75rem; font-size: 1.5rem;
        }
        .sidebar-header h3 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.2rem; font-weight: 600;
            margin-bottom: 0.2rem;
        }
        .sidebar-header .role-tag {
            display: inline-block; background: rgba(255,255,255,0.15);
            border-radius: 100px; padding: 0.2rem 0.7rem; font-size: 0.72rem;
            text-transform: uppercase; letter-spacing: 0.05em;
        }
        .sidebar-nav { padding: 0.75rem; }
        .sidebar-nav a {
            display: flex; align-items: center; gap: 0.7rem;
            padding: 0.75rem 1rem; border-radius: 10px;
            color: var(--earth); text-decoration: none;
            font-size: 0.88rem; font-weight: 500; transition: all 0.2s;
        }
        .sidebar-nav a:hover, .sidebar-nav a.active {
            background: var(--mist); color: var(--forest);
        }
        .sidebar-nav a i { color: var(--forest-mid); font-size: 1rem; }
        .sidebar-nav a.active i { color: var(--forest); }
        .sidebar-nav a.danger { color: var(--danger); }
        .sidebar-nav a.danger i { color: var(--danger); }
        /* 内容区 */
        .content-area { flex: 1; min-width: 0; }
        .page-title {
            font-family: 'Cormorant Garamond', serif; font-size: 1.8rem; font-weight: 600;
            color: var(--forest); margin-bottom: 0.3rem;
        }
        .page-subtitle { color: var(--earth-light); font-size: 0.88rem; margin-bottom: 1.8rem; }
        .content-card {
            background: white; border-radius: 16px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            overflow: hidden;
        }
        .content-header {
            padding: 1.5rem 2rem;
            border-bottom: 1px solid rgba(45,90,39,0.07);
            display: flex; align-items: center; justify-content: space-between;
        }
        .content-header h2 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.15rem; font-weight: 600;
            color: var(--forest);
        }
        .content-header h2 i { margin-right: 0.5rem; color: var(--forest-mid); }
        .content-body { padding: 2rem; }
        /* 表单 */
        .form-label {
            font-size: 0.82rem; font-weight: 600; color: var(--earth);
            margin-bottom: 0.4rem; text-transform: uppercase; letter-spacing: 0.04em;
        }
        .form-floating .form-control {
            border: 1.5px solid rgba(45,90,39,0.15); border-radius: 12px;
            padding: 1.1rem 1rem 0.5rem; font-size: 0.92rem; height: 52px;
            background: var(--cream); transition: all 0.2s; box-shadow: none !important;
        }
        .form-floating .form-control:focus {
            border-color: var(--forest-mid);
            box-shadow: 0 0 0 3px rgba(74,124,67,0.1) !important;
            background: white;
        }
        .form-floating label { padding: 1rem 1rem; color: var(--earth-light); font-size: 0.88rem; }
        .form-floating .form-control:focus ~ label, .form-floating .form-control:not(:placeholder-shown) ~ label {
            color: var(--forest-mid);
        }
        .form-control:disabled, .form-control[readonly] {
            background: var(--mist) !important; border-color: transparent;
            color: var(--earth-light); cursor: not-allowed;
        }
        /* 按钮 */
        .btn-save {
            background: var(--forest); border: none; border-radius: 12px;
            color: white; padding: 0.75rem 2rem; font-size: 0.92rem; font-weight: 600;
            cursor: pointer; transition: all 0.25s; display: inline-flex;
            align-items: center; gap: 0.5rem;
        }
        .btn-save:hover { box-shadow: 0 6px 20px rgba(45,90,39,0.25); transform: translateY(-1px); }
        .btn-outline-danger {
            border: 1.5px solid rgba(192,57,43,0.3); border-radius: 12px;
            color: var(--danger); background: transparent; padding: 0.75rem 2rem;
            font-size: 0.92rem; font-weight: 500; cursor: pointer; transition: all 0.2s;
        }
        .btn-outline-danger:hover { background: var(--danger); color: white; }
        /* 提示框 */
        .alert-farm {
            border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem;
            display: flex; align-items: center; gap: 0.6rem;
            animation: alertIn 0.3s ease;
        }
        .alert-farm.alert-success {
            background: rgba(74,124,67,0.08); border: 1px solid rgba(74,124,67,0.2);
        }
        .alert-farm i { color: var(--sage); }
        @keyframes alertIn {
            from { opacity: 0; transform: translateY(-6px); }
            to { opacity: 1; transform: translateY(0); }
        }
        /* 分隔 */
        .section-divider {
            height: 1px; background: rgba(45,90,39,0.07); margin: 2rem 0;
        }
        /* info行 */
        .info-row {
            display: flex; align-items: center; padding: 0.7rem 0;
            border-bottom: 1px solid rgba(45,90,39,0.05);
        }
        .info-row:last-child { border-bottom: none; }
        .info-label { flex: 0 0 120px; font-size: 0.82rem; color: var(--earth-light); font-weight: 500; }
        .info-value { font-size: 0.9rem; color: var(--earth); font-weight: 500; }
        .info-value.status-waiting { color: var(--wheat); }
        .info-value.status-approved { color: var(--sage); }
        /* 页脚 */
        .footer-farm {
            background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08);
            padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem;
            position: relative; z-index: 1;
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
        <div class="nav-links d-flex gap-2">
            <a href="${pageContext.request.contextPath}/member/account">
                <i class="bi bi-person-circle me-1"></i>账户
            </a>
            <a href="${pageContext.request.contextPath}/member/logout">
                <i class="bi bi-box-arrow-right me-1"></i>退出
            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <!-- 侧边栏 -->
    <aside class="sidebar">
        <div class="sidebar-card">
            <div class="sidebar-header">
                <div class="avatar"><i class="bi bi-person"></i></div>
                <h3><c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/></h3>
                <span class="role-tag">
                    <c:out value="${sessionScope.role == 'admin' ? '管理员' : '会员'}"/>
                </span>
            </div>
            <div class="sidebar-nav">
                <a href="${pageContext.request.contextPath}/member/account" class="active">
                    <i class="bi bi-person-gear"></i>个人信息
                </a>
                <a href="${pageContext.request.contextPath}/shop/order">
                    <i class="bi bi-bag"></i>我的订单
                </a>
                <a href="${pageContext.request.contextPath}/farming/records">
                    <i class="bi bi-geo-alt"></i>耕种记录
                </a>
                <a href="${pageContext.request.contextPath}/farming/adoption/records">
                    <i class="bi bi-heart"></i>认养记录
                </a>
                <a href="${pageContext.request.contextPath}/member/logout" style="color: var(--forest-mid);">
                    <i class="bi bi-box-arrow-right" style="color: var(--forest-mid);"></i>退出登录
                </a>
                <div style="margin: 1.25rem 1rem 0.5rem; padding-top: 0.85rem; border-top: 1px solid rgba(192,57,43,0.18);"></div>
                <a href="javascript:void(0)" class="danger" onclick="showDeleteConfirm()">
                    <i class="bi bi-trash3"></i>注销账号
                </a>
            </div>
        </div>
    </aside>

    <!-- 内容区 -->
    <div class="content-area">

        <h1 class="page-title">账户管理</h1>
        <p class="page-subtitle">管理您的个人信息和登录密码</p>

        <c:if test="${not empty errorMsg}">
            <div class="alert alert-farm alert-danger mb-3" style="background: rgba(192,57,43,0.06); border-color: rgba(192,57,43,0.2);">
                <i class="bi bi-exclamation-circle" style="color: var(--danger);"></i>
                <c:out value="${errorMsg}"/>
            </div>
        </c:if>
        <c:if test="${not empty successMsg}">
            <div class="alert alert-farm alert-success mb-3">
                <i class="bi bi-check-circle"></i>
                <c:out value="${successMsg}"/>
            </div>
        </c:if>

        <!-- 个人信息卡片 -->
        <div class="content-card mb-4">
            <div class="content-header">
                <h2><i class="bi bi-person-badge"></i>基本信息</h2>
            </div>
            <div class="content-body">
                <form method="post" action="${pageContext.request.contextPath}/member/account">
                    <input type="hidden" name="action" value="updateProfile">
                    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">用户名</label>
                            <div class="form-floating">
                                <input type="text" class="form-control" value="<c:out value="${member.username}"/>" disabled readonly>
                                <label><i class="bi bi-person me-1"></i>用户名</label>
                            </div>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">手机号</label>
                            <div class="form-floating">
                                <input type="tel" class="form-control" id="phone" name="phone"
                                       value="<c:out value="${member.phone}"/>" placeholder="手机号" required>
                                <label for="phone"><i class="bi bi-phone me-1"></i>手机号</label>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">真实姓名</label>
                            <div class="form-floating">
                                <input type="text" class="form-control" id="realName" name="realName"
                                       value="<c:out value="${member.realName}"/>" placeholder="真实姓名" required>
                                <label for="realName"><i class="bi bi-card-text me-1"></i>真实姓名</label>
                            </div>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">身份证号</label>
                            <div class="form-floating">
                                <input type="text" class="form-control" id="idCard" name="idCard"
                                       value="<c:out value="${member.idCard}"/>" placeholder="身份证号">
                                <label for="idCard"><i class="bi bi-person-badge me-1"></i>身份证号</label>
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">实名认证状态</label>
                        <div class="info-row" style="border: none; padding-left: 0;">
                            <span class="info-value <c:out value="${member.approvalStatus == '已实名' ? 'status-approved' : 'status-waiting'}"/>">
                                <i class="bi <c:out value="${member.approvalStatus == '已实名' ? 'bi-check-circle-fill' : 'bi-clock'}"/> me-1"></i>
                                <c:out value="${member.approvalStatus}"/>
                            </span>
                        </div>
                    </div>

                    <%-- 实名审核提交/重提入口（U3） --%>
                    <c:set var="approvalStatus" value="${member.approvalStatus}"/>
                    <c:choose>
                        <c:when test="${approvalStatus == '已实名'}">
                            <div class="alert-farm" style="background: rgba(74,124,67,0.08); border: 1px solid rgba(74,124,67,0.2); border-radius:12px; padding:0.9rem 1.2rem; margin-bottom:1rem;">
                                <i class="bi bi-patch-check-fill" style="color: var(--sage);"></i>
                                <div>
                                    <div style="font-weight:600; color:var(--forest);">您已完成实名认证</div>
                                    <div style="font-size:0.82rem; color:var(--earth-light); margin-top:0.2rem;">
                                        真实姓名：<c:out value="${member.realName}"/>　|
                                        身份证号：<c:out value="${member.idCard}"/>
                                    </div>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:if test="${approvalStatus == '已拒绝'}">
                                <div class="alert-farm" style="background: rgba(192,57,43,0.06); border: 1px solid rgba(192,57,43,0.2); border-radius:12px; padding:0.9rem 1.2rem; margin-bottom:1rem;">
                                    <i class="bi bi-exclamation-triangle-fill" style="color: var(--danger);"></i>
                                    <div>
                                        <div style="font-weight:600; color:var(--danger);">实名认证未通过</div>
                                        <c:if test="${not empty sessionScope.approvalRejectReason}">
                                            <div style="font-size:0.82rem; color:var(--earth-light); margin-top:0.2rem;">
                                                拒绝原因：<c:out value="${sessionScope.approvalRejectReason}"/>
                                            </div>
                                        </c:if>
                                        <div style="font-size:0.82rem; color:var(--earth-light); margin-top:0.3rem;">请在上方"真实姓名/身份证号"中核对信息后点击保存，重新提交审核。</div>
                                    </div>
                                </div>
                            </c:if>
                            <c:if test="${approvalStatus == '待实名'}">
                                <div class="alert-farm" style="background: rgba(232,184,74,0.08); border: 1px solid rgba(232,184,74,0.25); border-radius:12px; padding:0.9rem 1.2rem; margin-bottom:1rem;">
                                    <i class="bi bi-info-circle-fill" style="color: var(--wheat);"></i>
                                    <div style="font-size:0.85rem; color:var(--earth);">您尚未提交实名信息，请在上方填写"真实姓名"和"身份证号"后点击保存，提交审核。</div>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                    <div class="mt-3">
                        <button type="submit" class="btn-save">
                            <i class="bi bi-check-lg"></i>
                            保存修改
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- 修改密码卡片 -->
        <div class="content-card">
            <div class="content-header">
                <h2><i class="bi bi-lock"></i>修改密码</h2>
            </div>
            <div class="content-body">
                <form method="post" action="${pageContext.request.contextPath}/member/account">
                    <input type="hidden" name="action" value="updatePassword">
                    <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">当前密码</label>
                            <div class="form-floating">
                                <input type="password" class="form-control" id="oldPassword"
                                       name="oldPassword" placeholder="当前密码" required>
                                <label for="oldPassword"><i class="bi bi-lock me-1"></i>当前密码</label>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">新密码</label>
                            <div class="form-floating">
                                <input type="password" class="form-control" id="newPassword"
                                       name="newPassword" placeholder="新密码（至少6位）" required>
                                <label for="newPassword"><i class="bi bi-lock-fill me-1"></i>新密码（至少6位）</label>
                            </div>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">确认新密码</label>
                            <div class="form-floating">
                                <input type="password" class="form-control" id="confirmPassword"
                                       name="confirmPassword" placeholder="确认新密码" required>
                                <label for="confirmPassword"><i class="bi bi-lock-fill me-1"></i>确认新密码</label>
                            </div>
                        </div>
                    </div>
                    <div class="mt-3">
                        <button type="submit" class="btn-save">
                            <i class="bi bi-key"></i>
                            修改密码
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直送</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
// 注销账号二次确认：先 confirm 弹窗（第一次确认），再打开 Bootstrap Modal 输入密码（U7）
(function(){
  window.showDeleteConfirm = function() {
    if (!confirm('注销账号将永久删除您的所有数据，此操作不可恢复。确定要继续吗？')) return;
    var modalEl = document.getElementById('deleteAccountModal');
    if (!modalEl) return;
    var p = document.getElementById('deletePwd');
    if (p) { p.value = ''; }
    var modal = bootstrap.Modal.getOrCreateInstance(modalEl);
    modal.show();
    setTimeout(function(){ if (p) p.focus(); }, 350);
  };
})();
</script>

<!-- 注销账号二次确认 Modal（U7：先 confirm 弹窗，再 Modal 输入密码；与"退出登录"分离） -->
<div class="modal fade" id="deleteAccountModal" tabindex="-1" aria-labelledby="deleteAccountModalLabel" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content" style="border-radius:16px; border:1.5px solid rgba(192,57,43,0.25);">
      <div class="modal-header" style="background: rgba(192,57,43,0.06); border-bottom: 1px solid rgba(192,57,43,0.15);">
        <h5 class="modal-title" id="deleteAccountModalLabel" style="font-family:'Cormorant Garamond',serif; color:var(--danger); font-size:1.2rem;">
          <i class="bi bi-exclamation-triangle-fill me-1"></i>确认注销账号
        </h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <form method="post" action="${pageContext.request.contextPath}/member/account"
            id="deleteAccountForm"
            onsubmit="var p=document.getElementById('deletePwd'); if(!p||!p.value.trim()){alert('请输入密码以确认注销');return false;} return true;">
        <input type="hidden" name="action" value="deleteAccount"/>
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
        <div class="modal-body" style="padding:1.5rem 1.8rem;">
          <div class="alert-farm" style="background: rgba(192,57,43,0.06); border: 1px solid rgba(192,57,43,0.2); border-radius:10px; padding:0.75rem 1rem; font-size:0.85rem; color:var(--earth); margin-bottom:1rem;">
            <i class="bi bi-info-circle" style="color:var(--danger);"></i>
            此操作将<strong style="color:var(--danger);">永久删除</strong>您的账号与所有数据，且无法恢复。
          </div>
          <label class="form-label" style="font-size:0.82rem; font-weight:600; color:var(--earth);">请输入当前登录密码以确认</label>
          <input type="password" id="deletePwd" name="password" required
                 style="width:100%; padding:0.7rem 0.95rem; border:1.5px solid rgba(192,57,43,0.3); border-radius:10px; font-size:0.95rem; margin-top:0.4rem;"
                 placeholder="登录密码" autocomplete="off"/>
        </div>
        <div class="modal-footer" style="border-top: 1px solid rgba(192,57,43,0.12); padding:1rem 1.5rem;">
          <button type="button" class="btn-save" style="background: var(--sage);" data-bs-dismiss="modal">
            <i class="bi bi-x-lg"></i> 取消
          </button>
          <button type="submit" class="btn-save" style="background: var(--danger);">
            <i class="bi bi-trash3"></i> 确认永久注销
          </button>
        </div>
      </form>
    </div>
  </div>
</div>
</body>
</html>
