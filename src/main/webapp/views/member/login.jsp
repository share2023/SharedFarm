<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 - 共享农庄</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27;
            --forest-deep: #1C3A19;
            --forest-mid: #4A7C43;
            --sage: #7BA05B;
            --sage-light: #A8C48A;
            --wheat: #E8B84A;
            --wheat-light: #F5DFA0;
            --cream: #FDFDF5;
            --cream-warm: #F7F5EC;
            --earth: #3D2B1F;
            --earth-light: #6B4F3A;
            --mist: #EAF0E4;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream);
            color: var(--earth);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            overflow-x: hidden;
        }

        /* ── 装饰背景 ── */
        .bg-illustration {
            position: fixed;
            inset: 0;
            pointer-events: none;
            z-index: 0;
            overflow: hidden;
        }

        .bg-illustration::before {
            content: '';
            position: absolute;
            top: -30%;
            right: -20%;
            width: 70%;
            height: 130%;
            background: radial-gradient(ellipse at center,
                rgba(123, 160, 91, 0.12) 0%,
                rgba(45, 90, 39, 0.06) 40%,
                transparent 70%);
        }

        .bg-illustration::after {
            content: '';
            position: absolute;
            bottom: -20%;
            left: -15%;
            width: 55%;
            height: 90%;
            background: radial-gradient(ellipse at center,
                rgba(232, 184, 74, 0.08) 0%,
                transparent 60%);
        }

        .leaf-ornament {
            position: absolute;
            opacity: 0.07;
            font-size: 120px;
            color: var(--forest);
        }

        .leaf-ornament.top-right { top: 5%; right: 3%; transform: rotate(15deg); }
        .leaf-ornament.bottom-left { bottom: 8%; left: 4%; transform: rotate(-20deg); }

        /* ── 导航 ── */
        .navbar-farm {
            background: rgba(253, 253, 245, 0.85);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border-bottom: 1px solid rgba(45, 90, 39, 0.08);
            padding: 0 2rem;
            height: 72px;
            position: relative;
            z-index: 10;
        }

        .navbar-farm .navbar-brand {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.7rem;
            font-weight: 600;
            color: var(--forest) !important;
            letter-spacing: 0.02em;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .navbar-farm .brand-icon {
            width: 36px;
            height: 36px;
            background: var(--forest);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1rem;
        }

        .navbar-farm .nav-links a {
            color: var(--earth-light) !important;
            font-size: 0.88rem;
            font-weight: 500;
            letter-spacing: 0.03em;
            padding: 0.4rem 1.2rem;
            border-radius: 100px;
            transition: all 0.25s ease;
            text-decoration: none;
        }

        .navbar-farm .nav-links a:hover {
            color: var(--forest) !important;
            background: rgba(45, 90, 39, 0.06);
        }

        /* ── 主内容区 ── */
        .login-wrapper {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 3rem 1.5rem;
            position: relative;
            z-index: 1;
        }

        .login-card {
            background: white;
            border-radius: 24px;
            box-shadow:
                0 2px 4px rgba(45, 90, 39, 0.04),
                0 8px 24px rgba(45, 90, 39, 0.08),
                0 32px 64px rgba(45, 90, 39, 0.06);
            overflow: hidden;
            display: flex;
            max-width: 960px;
            width: 100%;
            min-height: 540px;
            animation: cardReveal 0.6s cubic-bezier(0.22, 1, 0.36, 1) forwards;
            opacity: 0;
            transform: translateY(16px);
        }

        @keyframes cardReveal {
            to { opacity: 1; transform: translateY(0); }
        }

        /* 左侧装饰区 */
        .login-visual {
            flex: 0 0 42%;
            background: linear-gradient(145deg, var(--forest) 0%, var(--forest-deep) 100%);
            padding: 3rem 2.5rem;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
        }

        .login-visual::before {
            content: '';
            position: absolute;
            inset: 0;
            background: url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%23ffffff' fill-opacity='0.03'%3E%3Cpath d='M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E");
        }

        .login-visual .visual-content {
            position: relative;
            z-index: 1;
        }

        .login-visual h2 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 2.4rem;
            font-weight: 600;
            color: white;
            line-height: 1.2;
            margin-bottom: 1rem;
        }

        .login-visual p {
            color: rgba(255, 255, 255, 0.65);
            font-size: 0.95rem;
            line-height: 1.7;
        }

        .visual-features {
            list-style: none;
            padding: 0;
            margin: 0;
            position: relative;
            z-index: 1;
        }

        .visual-features li {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.88rem;
            margin-bottom: 1rem;
        }

        .visual-features li i {
            width: 28px;
            height: 28px;
            background: rgba(255, 255, 255, 0.12);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--wheat);
            font-size: 0.8rem;
            flex-shrink: 0;
        }

        .visual-bottom {
            position: relative;
            z-index: 1;
        }

        .visual-badge {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.15);
            border-radius: 100px;
            padding: 0.5rem 1rem;
            color: rgba(255, 255, 255, 0.7);
            font-size: 0.78rem;
        }

        /* 右侧表单区 */
        .login-form-area {
            flex: 1;
            padding: 3.5rem 3rem;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .login-form-area .form-header {
            margin-bottom: 2.5rem;
        }

        .login-form-area .form-header h1 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 2rem;
            font-weight: 600;
            color: var(--forest);
            margin-bottom: 0.4rem;
        }

        .login-form-area .form-header p {
            color: var(--earth-light);
            font-size: 0.9rem;
        }

        /* 表单控件 */
        .form-floating .form-control {
            border: 1.5px solid rgba(45, 90, 39, 0.15);
            border-radius: 14px;
            padding: 1.2rem 1rem 0.5rem;
            font-size: 0.95rem;
            height: 56px;
            background: var(--cream);
            transition: all 0.2s ease;
            box-shadow: none !important;
        }

        .form-floating .form-control:focus {
            border-color: var(--forest-mid);
            box-shadow: 0 0 0 3px rgba(74, 124, 67, 0.12) !important;
            background: white;
        }

        .form-floating label {
            padding: 1.1rem 1rem;
            color: var(--earth-light);
            font-size: 0.9rem;
        }

        .form-floating .form-control:focus ~ label,
        .form-floating .form-control:not(:placeholder-shown) ~ label {
            color: var(--forest-mid);
            font-weight: 500;
        }

        .input-group-text {
            background: transparent;
            border: 1.5px solid rgba(45, 90, 39, 0.15);
            border-right: none;
            border-radius: 14px 0 0 14px;
            color: var(--earth-light);
            padding: 0 1rem;
        }

        .input-group .form-control {
            border-left: none;
            border-radius: 0 14px 14px 0;
        }

        .input-group:focus-within .input-group-text {
            border-color: var(--forest-mid);
        }

        /* 登录按钮 */
        .btn-login {
            width: 100%;
            height: 56px;
            background: var(--forest);
            border: none;
            border-radius: 14px;
            color: white;
            font-size: 1rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            cursor: pointer;
            position: relative;
            overflow: hidden;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            margin-top: 0.5rem;
        }

        .btn-login::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, var(--forest-mid) 0%, var(--forest) 100%);
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .btn-login:hover::before { opacity: 1; }
        .btn-login:hover {
            box-shadow: 0 8px 24px rgba(45, 90, 39, 0.3);
            transform: translateY(-1px);
        }

        .btn-login span { position: relative; z-index: 1; }
        .btn-login i { position: relative; z-index: 1; }

        /* 分隔线 */
        .divider {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin: 1.5rem 0;
            color: var(--earth-light);
            font-size: 0.82rem;
        }

        .divider::before, .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: rgba(45, 90, 39, 0.12);
        }

        /* 链接 */
        .form-link {
            color: var(--forest-mid);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.2s;
        }

        .form-link:hover { color: var(--forest); }

        /* 提示框 */
        .alert-farm {
            border: 1px solid rgba(45, 90, 39, 0.15);
            border-radius: 12px;
            background: rgba(45, 90, 39, 0.04);
            color: var(--earth);
            padding: 0.85rem 1.2rem;
            font-size: 0.88rem;
            display: flex;
            align-items: center;
            gap: 0.6rem;
            animation: alertIn 0.3s ease;
        }

        .alert-farm.alert-success {
            background: rgba(74, 124, 67, 0.08);
            border-color: rgba(74, 124, 67, 0.2);
        }

        .alert-farm i { color: var(--forest-mid); flex-shrink: 0; }
        .alert-farm.alert-success i { color: var(--sage); }

        @keyframes alertIn {
            from { opacity: 0; transform: translateY(-6px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* ── 页脚 ── */
        .footer-farm {
            background: var(--cream-warm);
            border-top: 1px solid rgba(45, 90, 39, 0.08);
            padding: 1.5rem 2rem;
            text-align: center;
            color: var(--earth-light);
            font-size: 0.82rem;
            position: relative;
            z-index: 1;
        }

        .footer-farm a {
            color: var(--forest-mid);
            text-decoration: none;
        }

        /* ── 响应式 ── */
        @media (max-width: 768px) {
            .login-card { flex-direction: column; max-width: 480px; }
            .login-visual {
                flex: none;
                padding: 2rem;
                min-height: auto;
            }
            .visual-features, .visual-bottom { display: none; }
            .login-form-area { padding: 2.5rem 2rem; }
            .navbar-farm { padding: 0 1rem; }

            /* 登录身份切换 */
            .login-tabs {
                display: flex;
                gap: 0.5rem;
                margin-bottom: 1.5rem;
            }
            .tab-btn {
                flex: 1;
                padding: 0.75rem 1rem;
                border: 1.5px solid rgba(45,90,39,0.15);
                border-radius: 12px;
                background: var(--cream);
                color: var(--earth-light);
                font-size: 0.88rem;
                font-weight: 500;
                cursor: pointer;
                transition: all 0.2s;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
            }
            .tab-btn:hover {
                border-color: var(--forest-mid);
                color: var(--forest);
                background: white;
            }
            .tab-btn.active {
                border-color: var(--forest);
                background: white;
                color: var(--forest);
                font-weight: 600;
                box-shadow: 0 2px 8px rgba(45,90,39,0.1);
            }
            .tab-btn[data-tab="admin"].active {
                border-color: #8B0000;
                color: #8B0000;
                box-shadow: 0 2px 8px rgba(139,0,0,0.15);
            }
        }
    </style>
</head>
<body>

<div class="bg-illustration">
    <span class="leaf-ornament top-right">🌿</span>
    <span class="leaf-ornament bottom-left">🌾</span>
</div>

<!-- 导航 -->
<nav class="navbar navbar-expand-lg navbar-farm">
    <div class="container-fluid">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/">
            <span class="brand-icon"><i class="bi bi-tree"></i></span>
            共享农庄
        </a>
        <div class="nav-links d-flex gap-2">
            <a href="${pageContext.request.contextPath}/member/register">注册账号</a>
            <a href="${pageContext.request.contextPath}/">返回首页</a>
        </div>
    </div>
</nav>

<!-- 主内容 -->
<main class="login-wrapper">
    <div class="login-card">

        <!-- 左侧装饰 -->
        <div class="login-visual">
            <div class="visual-content">
                <h2>欢迎回到<br>共享农庄</h2>
                <p>认养一块地，耕耘一方田。<br>从田间到餐桌，全程可溯源。</p>
            </div>
            <ul class="visual-features">
                <li><i class="bi bi-shield-check"></i> 实名认证保障</li>
                <li><i class="bi bi-geo-alt"></i> 实时地块监控</li>
                <li><i class="bi bi-box-seam"></i> 新鲜直送到家</li>
                <li><i class="bi bi-arrow-repeat"></i> 全程溯源追踪</li>
            </ul>
            <div class="visual-bottom">
                <span class="visual-badge">
                    <i class="bi bi-lock"></i>
                    银行级数据安全保障
                </span>
            </div>
        </div>

        <!-- 右侧表单 -->
        <div class="login-form-area">
            <div class="form-header">
                <h1>账号登录</h1>
                <p>还没有账号？<a href="${pageContext.request.contextPath}/member/register" class="form-link">立即注册</a></p>
            </div>

            <c:if test="${not empty errorMsg}">
                <div class="alert alert-farm mb-3">
                    <i class="bi bi-exclamation-circle"></i>
                    <c:out value="${errorMsg}"/>
                </div>
            </c:if>

            <c:if test="${not empty successMsg}">
                <div class="alert alert-farm alert-success mb-3">
                    <i class="bi bi-check-circle"></i>
                    <c:out value="${successMsg}"/>
                </div>
            </c:if>

            <c:if test="${param.deleted == '1'}">
                <div class="alert alert-farm alert-success mb-3">
                    <i class="bi bi-check-circle"></i>
                    账号已注销，有缘再会
                </div>
            </c:if>

            <!-- 登录身份选择 -->
            <div class="login-tabs">
                <button type="button" class="tab-btn active" data-tab="member">
                    <i class="bi bi-person-heart"></i> 会员登录
                </button>
                <button type="button" class="tab-btn" data-tab="admin">
                    <i class="bi bi-shield-lock"></i> 管理员登录
                </button>
            </div>

            <!-- 会员登录表单 -->
            <form method="post" action="${pageContext.request.contextPath}/member/login" id="memberLoginForm">
                <input type="hidden" name="loginType" value="member" />
                <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="username" name="username"
                           placeholder="用户名" required autocomplete="username">
                    <label for="username"><i class="bi bi-person me-1"></i>用户名</label>
                </div>
                <div class="form-floating mb-4 position-relative">
                    <input type="password" class="form-control" id="password" name="password"
                           placeholder="密码" required autocomplete="current-password">
                    <label for="password"><i class="bi bi-lock me-1"></i>密码</label>
                </div>
                <button type="submit" class="btn-login" id="loginBtn">
                    <i class="bi bi-box-arrow-in-right"></i>
                    <span>会员登录</span>
                </button>
                <div id="countdown" class="text-end mt-2" style="font-size:0.85rem;color:var(--danger);display:none;"></div>
                <div class="text-end mt-2">
                    <a href="javascript:void(0)" onclick="alert('请联系客服重置密码');" class="form-link" style="font-size: 0.85rem;">忘记密码？</a>
                </div>
            </form>

            <!-- 管理员登录表单 -->
            <form method="post" action="${pageContext.request.contextPath}/member/login" id="adminLoginForm" style="display:none;">
                <input type="hidden" name="loginType" value="admin" />
                <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>
                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="adminUsername" name="username"
                           placeholder="管理员账号" required autocomplete="username">
                    <label for="adminUsername"><i class="bi bi-shield me-1"></i>管理员账号</label>
                </div>
                <div class="form-floating mb-4 position-relative">
                    <input type="password" class="form-control" id="adminPassword" name="password"
                           placeholder="密码" required autocomplete="current-password">
                    <label for="adminPassword"><i class="bi bi-lock-fill me-1"></i>密码</label>
                </div>
                <button type="submit" class="btn-login" id="loginBtn" style="background: linear-gradient(135deg, #8B0000 0%, #DC143C 100%);">
                    <i class="bi bi-shield-lock"></i>
                    <span>管理员登录</span>
                </button>
            </form>

            <div class="divider mt-4 mb-3">登录即表示同意</div>

            <p class="text-center" style="font-size:0.8rem; color: var(--earth-light);">
                <a href="#" class="form-link">《用户服务协议》</a> 与 <a href="#" class="form-link">《隐私政策》</a>
            </p>
        </div>
    </div>
</main>

<!-- 页脚 -->
<footer class="footer-farm">
    <div class="container">
        <p class="mb-1" style="color: var(--forest-mid); font-weight: 500;">© 2026 共享农庄平台</p>
        <p>有机种植 · 全程溯源 · 新鲜直送</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // 登录身份切换
    document.querySelectorAll('.tab-btn').forEach(function(btn) {
        btn.addEventListener('click', function() {
            var tab = this.getAttribute('data-tab');
            document.querySelectorAll('.tab-btn').forEach(function(b) { b.classList.remove('active'); });
            this.classList.add('active');
            if (tab === 'member') {
                document.getElementById('memberLoginForm').style.display = 'block';
                document.getElementById('adminLoginForm').style.display = 'none';
            } else {
                document.getElementById('memberLoginForm').style.display = 'none';
                document.getElementById('adminLoginForm').style.display = 'block';
            }
        });
    });

    // 卡片入场动画延迟
    document.addEventListener('DOMContentLoaded', function() {
        var features = document.querySelectorAll('.visual-features li');
        features.forEach(function(el, i) {
            el.style.opacity = '0';
            el.style.transform = 'translateX(-12px)';
            el.style.transition = 'all 0.4s ease ' + (0.3 + i * 0.1) + 's';
            setTimeout(function() {
                el.style.opacity = '1';
                el.style.transform = 'translateX(0)';
            }, 50);
        });

        // #81 客户端登录失败倒计时（localStorage）
        try {
            var lockUntil = parseInt(localStorage.getItem('loginLockUntil') || '0', 10);
            if (lockUntil && lockUntil > Date.now()) {
                startCountdown(lockUntil);
            }
        } catch (e) {}
    });

    // #81 客户端倒计时函数
    function startCountdown(lockUntil) {
        var btns = document.querySelectorAll('.btn-login');
        var cd = document.getElementById('countdown');
        if (!cd) return;
        btns.forEach(function(b) { b.disabled = true; b.style.opacity = '0.5'; b.style.cursor = 'not-allowed'; });
        cd.style.display = 'block';
        function tick() {
            var remain = Math.max(0, Math.floor((lockUntil - Date.now()) / 1000));
            if (remain <= 0) {
                cd.style.display = 'none';
                btns.forEach(function(b) { b.disabled = false; b.style.opacity = ''; b.style.cursor = ''; });
                try { localStorage.removeItem('loginLockUntil'); } catch (e) {}
                return;
            }
            cd.textContent = '登录失败次数过多，请 ' + remain + ' 秒后重试';
            setTimeout(tick, 1000);
        }
        tick();
    }

    // #81 失败时由后端 errorMsg 触发 5 秒锁
    <c:if test="${not empty errorMsg && empty lockoutSeconds}">
    (function() {
        var key = 'loginFailCount';
        var count = parseInt(localStorage.getItem(key) || '0', 10) + 1;
        try { localStorage.setItem(key, count); } catch (e) {}
        if (count >= 3) {
            var until = Date.now() + 5000;
            try { localStorage.setItem('loginLockUntil', String(until)); } catch (e) {}
            startCountdown(until);
            try { localStorage.setItem(key, '0'); } catch (e) {}
        }
    })();
    </c:if>

    // #60 登录锁定倒计时
    <c:if test="${not empty lockoutSeconds}">
    (function() {
        var remain = <c:out value="${lockoutSeconds}"/>;
        var alertBox = document.querySelector('.alert.alert-farm');
        if (!alertBox) return;
        var baseMsg = alertBox.innerHTML;
        // 找到两个登录按钮并禁用
        var btns = document.querySelectorAll('.btn-login');
        btns.forEach(function(b) { b.disabled = true; b.style.opacity = '0.5'; b.style.cursor = 'not-allowed'; });
        // 找到用户名密码输入框并禁用
        var inputs = document.querySelectorAll('#memberLoginForm input, #adminLoginForm input');
        inputs.forEach(function(inp) { if (inp.type !== 'hidden') inp.disabled = true; });
        var timer = setInterval(function() {
            remain--;
            if (remain <= 0) {
                clearInterval(timer);
                alertBox.innerHTML = '<i class="bi bi-check-circle"></i> 锁定已解除，请重新登录';
                btns.forEach(function(b) { b.disabled = false; b.style.opacity = ''; b.style.cursor = ''; });
                inputs.forEach(function(inp) { if (inp.type !== 'hidden') inp.disabled = false; });
                return;
            }
            var m = Math.floor(remain / 60);
            var s = remain % 60;
            var tip = (m > 0 ? m + ' 分 ' : '') + s + ' 秒';
            alertBox.innerHTML = '<i class="bi bi-exclamation-circle"></i> 登录失败次数过多，请 ' + tip + ' 后重试';
        }, 1000);
    })();
    </c:if>
</script>
</body>
</html>
