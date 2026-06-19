<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>注册账号 - 共享农庄</title>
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
            --danger: #C0392B;
            --danger-light: #FDEDEC;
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

        /* ── 背景 ── */
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background:
                radial-gradient(ellipse at 80% 10%, rgba(123, 160, 91, 0.1) 0%, transparent 50%),
                radial-gradient(ellipse at 10% 80%, rgba(232, 184, 74, 0.07) 0%, transparent 45%);
            pointer-events: none;
            z-index: 0;
        }

        /* ── 导航 ── */
        .navbar-farm {
            background: rgba(253, 253, 245, 0.9);
            backdrop-filter: blur(12px);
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
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .navbar-farm .brand-icon {
            width: 36px; height: 36px;
            background: var(--forest);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
        }

        .navbar-farm .nav-links a {
            color: var(--earth-light) !important;
            font-size: 0.88rem;
            font-weight: 500;
            padding: 0.4rem 1.2rem;
            border-radius: 100px;
            text-decoration: none;
            transition: all 0.25s;
        }

        .navbar-farm .nav-links a:hover {
            color: var(--forest) !important;
            background: rgba(45, 90, 39, 0.06);
        }

        /* ── 主内容 ── */
        .register-wrapper {
            flex: 1;
            display: flex;
            align-items: flex-start;
            justify-content: center;
            padding: 3rem 1.5rem;
            position: relative;
            z-index: 1;
        }

        .register-container {
            max-width: 640px;
            width: 100%;
            animation: pageIn 0.5s cubic-bezier(0.22, 1, 0.36, 1) forwards;
            opacity: 0;
            transform: translateY(12px);
        }

        @keyframes pageIn {
            to { opacity: 1; transform: translateY(0); }
        }

        .page-header {
            text-align: center;
            margin-bottom: 2.5rem;
        }

        .page-header .step-indicator {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: var(--mist);
            border-radius: 100px;
            padding: 0.4rem 1rem;
            font-size: 0.8rem;
            color: var(--forest-mid);
            font-weight: 500;
            margin-bottom: 1.2rem;
        }

        .page-header h1 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 2.2rem;
            font-weight: 600;
            color: var(--forest);
            margin-bottom: 0.5rem;
        }

        .page-header p {
            color: var(--earth-light);
            font-size: 0.92rem;
        }

        /* 卡片 */
        .register-card {
            background: white;
            border-radius: 20px;
            box-shadow:
                0 2px 4px rgba(45, 90, 39, 0.04),
                0 8px 24px rgba(45, 90, 39, 0.07);
            overflow: hidden;
        }

        .card-section {
            padding: 2.5rem 3rem;
        }

        .card-section + .card-section {
            border-top: 1px solid rgba(45, 90, 39, 0.07);
        }

        .section-title {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--forest);
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.6rem;
        }

        .section-title .num {
            width: 28px; height: 28px;
            background: var(--forest);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.8rem;
            font-weight: 600;
            font-family: 'DM Sans', sans-serif;
        }

        /* 表单 */
        .row-cols-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }

        .form-floating .form-control {
            border: 1.5px solid rgba(45, 90, 39, 0.15);
            border-radius: 12px;
            padding: 1.1rem 1rem 0.5rem;
            font-size: 0.92rem;
            height: 52px;
            background: var(--cream);
            transition: all 0.2s;
            box-shadow: none !important;
        }

        .form-floating .form-control:focus {
            border-color: var(--forest-mid);
            box-shadow: 0 0 0 3px rgba(74, 124, 67, 0.1) !important;
            background: white;
        }

        .form-floating label {
            padding: 1rem 1rem;
            color: var(--earth-light);
            font-size: 0.88rem;
        }

        .form-floating .form-control:focus ~ label,
        .form-floating .form-control:not(:placeholder-shown) ~ label {
            color: var(--forest-mid);
        }

        /* 提示框 */
        .alert-farm {
            border-radius: 12px;
            background: var(--danger-light);
            border: 1px solid rgba(192, 57, 43, 0.15);
            color: var(--earth);
            padding: 0.85rem 1.2rem;
            font-size: 0.88rem;
            display: flex;
            align-items: center;
            gap: 0.6rem;
            animation: alertIn 0.3s ease;
        }

        .alert-farm i { color: var(--danger); }
        .alert-farm.alert-success {
            background: rgba(74, 124, 67, 0.08);
            border-color: rgba(74, 124, 67, 0.2);
        }
        .alert-farm.alert-success i { color: var(--sage); }

        @keyframes alertIn {
            from { opacity: 0; transform: translateY(-6px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* 提交按钮 */
        .btn-submit {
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
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .btn-submit:hover {
            box-shadow: 0 8px 24px rgba(45, 90, 39, 0.3);
            transform: translateY(-1px);
        }

        .btn-submit:active { transform: translateY(0); }

        /* 法律文本 */
        .legal-text {
            font-size: 0.78rem;
            color: var(--earth-light);
            text-align: center;
            line-height: 1.6;
            margin-top: 1.2rem;
        }

        .legal-text a {
            color: var(--forest-mid);
            text-decoration: none;
        }

        /* ── 页脚 ── */
        .footer-farm {
            background: var(--cream-warm);
            border-top: 1px solid rgba(45, 90, 39, 0.08);
            padding: 1.2rem 2rem;
            text-align: center;
            color: var(--earth-light);
            font-size: 0.8rem;
            position: relative;
            z-index: 1;
        }

        @media (max-width: 640px) {
            .row-cols-2 { grid-template-columns: 1fr; }
            .card-section { padding: 2rem 1.5rem; }
            .navbar-farm { padding: 0 1rem; }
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
            <a href="${pageContext.request.contextPath}/member/login">已有账号？登录</a>
        </div>
    </div>
</nav>

<main class="register-wrapper">
    <div class="register-container">

        <div class="page-header">
            <div class="step-indicator">
                <i class="bi bi-shield-check"></i>
                实名认证 · 安全保障
            </div>
            <h1>创建农庄账号</h1>
            <p>开启您的有机田园生活</p>
        </div>

        <div class="register-card">

            <c:if test="${not empty errorMsg}">
                <div class="card-section" style="padding-bottom: 0;">
                    <div class="alert alert-farm">
                        <i class="bi bi-exclamation-circle"></i>
                        <c:out value="${errorMsg}"/>
                    </div>
                </div>
            </c:if>

            <form method="post" action="${pageContext.request.contextPath}/member/register">
                <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>"/>

                <div class="card-section">
                    <div class="section-title">
                        <span class="num">1</span>
                        账户信息
                    </div>
                    <div class="row-cols-2 mb-3">
                        <div class="form-floating">
                            <input type="text" class="form-control" id="username" name="username"
                                   placeholder="用户名" required autocomplete="username"
                                   value="<c:out value="${param.username}"/>">
                            <label for="username"><i class="bi bi-person me-1"></i>用户名</label>
                        </div>
                        <div class="form-floating">
                            <input type="tel" class="form-control" id="phone" name="phone"
                                   placeholder="手机号" required value="<c:out value="${param.phone}"/>">
                            <label for="phone"><i class="bi bi-phone me-1"></i>手机号</label>
                        </div>
                    </div>
                    <div class="row-cols-2">
                        <div class="form-floating mb-1">
                            <input type="password" class="form-control" id="password" name="password"
                                   placeholder="密码" required autocomplete="new-password">
                            <label for="password"><i class="bi bi-lock me-1"></i>密码</label>
                        </div>
                        <div class="form-floating mb-1">
                            <input type="password" class="form-control" id="confirmPassword"
                                   name="confirmPassword" placeholder="确认密码" required autocomplete="new-password">
                            <label for="confirmPassword"><i class="bi bi-lock-fill me-1"></i>确认密码</label>
                        </div>
                    </div>
                    <div class="row-cols-2 mb-3">
                        <div>
                            <div id="passwordStrength" class="pw-strength" style="height:6px;background:#eee;border-radius:3px;overflow:hidden;margin-top:4px;">
                                <div class="pw-strength-bar" style="height:100%;width:0;background:transparent;transition:all 0.2s;"></div>
                            </div>
                            <small id="passwordStrengthText" style="font-size:0.75rem;color:var(--earth-light);">请输入密码</small>
                        </div>
                        <div>
                            <small id="passwordMatch" style="font-size:0.75rem;color:var(--earth-light);display:block;margin-top:4px;">&nbsp;</small>
                        </div>
                    </div>
                </div>

                <div class="card-section">
                    <div class="section-title">
                        <span class="num">2</span>
                        实名认证信息
                    </div>
                    <div class="row-cols-2 mb-3">
                        <div class="form-floating mb-3">
                            <input type="text" class="form-control" id="realName" name="realName"
                                   placeholder="真实姓名" required value="<c:out value="${param.realName}"/>">
                            <label for="realName"><i class="bi bi-card-text me-1"></i>真实姓名</label>
                        </div>
                        <div class="form-floating mb-3">
                            <input type="text" class="form-control" id="idCard" name="idCard"
                                   placeholder="身份证号" required value="<c:out value="${param.idCard}"/>">
                            <label for="idCard"><i class="bi bi-person-badge me-1"></i>身份证号</label>
                        </div>
                    </div>

                    <div class="alert alert-farm" style="background: rgba(232, 184, 74, 0.08); border-color: rgba(232, 184, 74, 0.3);">
                        <i class="bi bi-info-circle" style="color: var(--wheat);"></i>
                        <span style="font-size: 0.82rem;">
                            实名认证信息用于审核您的耕种申请和订单，实名状态可在账户管理中修改。
                            我们严格保护您的个人信息，不会泄露给第三方。
                        </span>
                    </div>
                </div>

                <div class="card-section" style="padding-top: 2rem;">
                    <button type="submit" class="btn-submit">
                        <i class="bi bi-tree"></i>
                        <span>创建账号</span>
                    </button>

                    <p class="legal-text mb-3 mt-3">
                        点击"创建账号"即表示您同意
                        <a href="#">《用户服务协议》</a> 和 <a href="#">《隐私政策》</a>
                    </p>

                    <p class="text-center" style="font-size: 0.85rem; color: var(--earth-light);">
                        已有账号？<a href="${pageContext.request.contextPath}/member/login" style="color: var(--forest-mid); text-decoration: none; font-weight: 500;">立即登录</a>
                    </p>
                </div>

            </form>
        </div>
    </div>
</main>

<footer class="footer-farm">
    <div class="container">
        <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
        <p>有机种植 · 全程溯源 · 新鲜直送</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // #81 密码强度检测
    function checkPasswordStrength() {
        var pw = document.getElementById('password').value;
        var bar = document.querySelector('#passwordStrength .pw-strength-bar');
        var txt = document.getElementById('passwordStrengthText');
        if (!bar || !txt) return;
        var score = 0;
        if (pw.length >= 6) score++;
        if (pw.length >= 10) score++;
        if (/[A-Z]/.test(pw) && /[a-z]/.test(pw)) score++;
        if (/[0-9]/.test(pw)) score++;
        if (/[^A-Za-z0-9]/.test(pw)) score++;
        var levels = [
            { w: '0%',   color: 'transparent', label: '请输入密码' },
            { w: '33%',  color: '#E74C3C',     label: '弱：仅长度够' },
            { w: '33%',  color: '#E67E22',     label: '弱：缺少复杂度' },
            { w: '66%',  color: '#F1C40F',     label: '中：可接受' },
            { w: '100%', color: '#27AE60',     label: '强：推荐' }
        ];
        var lv = levels[Math.min(score, 4)];
        bar.style.width = lv.w;
        bar.style.background = lv.color;
        txt.textContent = lv.label;
        txt.style.color = lv.color === 'transparent' ? 'var(--earth-light)' : lv.color;
        checkPasswordMatch();
    }
    // #81 密码一致性检测
    function checkPasswordMatch() {
        var pw = document.getElementById('password').value;
        var cpw = document.getElementById('confirmPassword').value;
        var m = document.getElementById('passwordMatch');
        if (!m) return;
        if (!cpw) { m.innerHTML = '&nbsp;'; return; }
        if (pw === cpw) {
            m.innerHTML = '<i class="bi bi-check-circle-fill" style="color:#27AE60;"></i> 两次密码一致';
            m.style.color = '#27AE60';
        } else {
            m.innerHTML = '<i class="bi bi-x-circle-fill" style="color:#E74C3C;"></i> 两次密码不一致';
            m.style.color = '#E74C3C';
        }
    }
    document.addEventListener('DOMContentLoaded', function() {
        var p = document.getElementById('password');
        var c = document.getElementById('confirmPassword');
        if (p) p.addEventListener('input', checkPasswordStrength);
        if (c) c.addEventListener('input', checkPasswordMatch);
    });
</script>
</body>
</html>
