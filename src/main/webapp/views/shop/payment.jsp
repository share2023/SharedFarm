<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单支付 - 共享农庄</title>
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
        }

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

        .navbar-farm {
            background: rgba(253, 253, 245, 0.85);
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

        .page-wrapper {
            position: relative;
            z-index: 1;
            max-width: 800px;
            margin: 0 auto;
            padding: 3rem 1.5rem;
        }

        .page-header {
            text-align: center;
            margin-bottom: 3rem;
        }

        .page-header h1 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 2.4rem;
            font-weight: 600;
            color: var(--forest);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.75rem;
        }

        .page-header h1 i {
            width: 56px;
            height: 56px;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.5rem;
        }

        .page-header p {
            color: var(--earth-light);
            font-size: 0.95rem;
            margin-top: 0.75rem;
        }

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
            margin-bottom: 1.5rem;
        }

        .alert-farm.alert-success {
            background: rgba(74, 124, 67, 0.08);
            border-color: rgba(74, 124, 67, 0.2);
        }

        .alert-farm.alert-success i { color: var(--sage); }

        .payment-card {
            background: white;
            border-radius: 24px;
            box-shadow: 0 4px 16px rgba(45, 90, 39, 0.08), 0 16px 48px rgba(45, 90, 39, 0.06);
            overflow: hidden;
            animation: cardReveal 0.5s cubic-bezier(0.22, 1, 0.36, 1) forwards;
            opacity: 0;
            transform: translateY(12px);
        }

        @keyframes cardReveal {
            to { opacity: 1; transform: translateY(0); }
        }

        .order-summary {
            padding: 2rem;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-deep) 100%);
            color: white;
        }

        .order-summary h2 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .order-info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
        }

        .order-info-item {
            background: rgba(255, 255, 255, 0.08);
            border-radius: 12px;
            padding: 1rem;
        }

        .order-info-item label {
            font-size: 0.78rem;
            color: rgba(255, 255, 255, 0.6);
            display: block;
            margin-bottom: 0.3rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .order-info-item span {
            font-size: 1.1rem;
            font-weight: 600;
            color: white;
        }

        .order-amount {
            grid-column: 1 / -1;
            text-align: center;
            padding: 1.5rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 16px;
            margin-top: 0.5rem;
        }

        .order-amount label {
            font-size: 0.85rem;
            color: rgba(255, 255, 255, 0.7);
        }

        .order-amount .amount-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--wheat);
            display: block;
            margin-top: 0.3rem;
        }

        .payment-section {
            padding: 2rem;
        }

        .payment-section h3 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--forest);
            margin-bottom: 1.25rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .payment-method {
            display: flex;
            align-items: center;
            gap: 1rem;
            padding: 1.25rem 1.5rem;
            border: 2px solid rgba(45, 90, 39, 0.12);
            border-radius: 16px;
            cursor: pointer;
            transition: all 0.25s ease;
            background: var(--cream);
        }

        .payment-method:hover {
            border-color: var(--sage);
            background: white;
        }

        .payment-method.selected {
            border-color: var(--forest);
            background: white;
            box-shadow: 0 0 0 3px rgba(45, 90, 39, 0.1);
        }

        .payment-method-icon {
            width: 52px;
            height: 52px;
            background: var(--mist);
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
            color: var(--forest);
        }

        .payment-method-info {
            flex: 1;
        }

        .payment-method-info strong {
            font-size: 1rem;
            color: var(--earth);
            display: block;
            margin-bottom: 0.2rem;
        }

        .payment-method-info small {
            color: var(--earth-light);
            font-size: 0.82rem;
        }

        .payment-method-check {
            width: 24px;
            height: 24px;
            border: 2px solid rgba(45, 90, 39, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }

        .payment-method.selected .payment-method-check {
            background: var(--forest);
            border-color: var(--forest);
            color: white;
        }

        .btn-pay {
            width: 100%;
            height: 60px;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border: none;
            border-radius: 16px;
            color: white;
            font-size: 1.1rem;
            font-weight: 600;
            letter-spacing: 0.05em;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.75rem;
            transition: all 0.3s ease;
            margin-top: 1.5rem;
        }

        .btn-pay:hover {
            box-shadow: 0 8px 32px rgba(45, 90, 39, 0.35);
            transform: translateY(-2px);
        }

        .btn-pay:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            transform: none;
        }

        .success-state {
            text-align: center;
            padding: 3rem 2rem;
        }

        .success-icon {
            width: 80px;
            height: 80px;
            background: rgba(74, 124, 67, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
        }

        .success-icon i {
            font-size: 2.5rem;
            color: var(--sage);
        }

        .success-state h2 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.8rem;
            color: var(--forest);
            margin-bottom: 0.5rem;
        }

        .success-state p {
            color: var(--earth-light);
            font-size: 0.95rem;
            margin-bottom: 2rem;
        }

        .footer-farm {
            background: var(--cream-warm);
            border-top: 1px solid rgba(45, 90, 39, 0.08);
            padding: 1.5rem 2rem;
            text-align: center;
            color: var(--earth-light);
            font-size: 0.82rem;
            margin-top: 3rem;
        }

        @media (max-width: 768px) {
            .order-info-grid {
                grid-template-columns: 1fr;
            }
            .navbar-farm { padding: 0 1rem; }
            .page-wrapper { padding: 2rem 1rem; }
        }
    </style>
</head>
<body>

<div class="bg-illustration"></div>

<nav class="navbar navbar-expand-lg navbar-farm">
    <div class="container-fluid">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/">
            <span class="brand-icon"><i class="bi bi-tree"></i></span>
            共享农庄
        </a>
        <div class="d-flex gap-2">
            <a href="${pageContext.request.contextPath}/shop/order" class="btn-outline" style="padding:0.5rem 1rem;border-radius:12px;border:1.5px solid var(--forest);color:var(--forest);text-decoration:none;font-weight:500;font-size:0.85rem;display:flex;align-items:center;gap:0.5rem;transition:all 0.2s;">
                <i class="bi bi-arrow-left"></i> 返回订单
            </a>
        </div>
    </div>
</nav>

<main class="page-wrapper">
    <div class="page-header">
        <h1><i class="bi bi-credit-card"></i> 订单支付</h1>
        <p>请确认订单信息并完成支付</p>
    </div>

    <c:if test="${not empty errorMsg}">
        <div class="alert alert-farm">
            <i class="bi bi-exclamation-circle"></i>
            <c:out value="${errorMsg}"/>
        </div>
    </c:if>

    <c:if test="${not empty successMsg}">
        <div class="payment-card">
            <div class="success-state">
                <div class="success-icon">
                    <i class="bi bi-check-lg"></i>
                </div>
                <h2>支付成功！</h2>
                <p><c:out value="${successMsg}"/></p>
                <div style="display:flex;gap:1rem;justify-content:center;">
                    <a href="${pageContext.request.contextPath}/shop/order" class="btn-outline" style="padding:0.75rem 1.5rem;border-radius:12px;border:1.5px solid var(--forest);color:var(--forest);text-decoration:none;font-weight:500;font-size:0.9rem;display:flex;align-items:center;gap:0.5rem;">
                        <i class="bi bi-list-ul"></i> 查看订单
                    </a>
                    <a href="${pageContext.request.contextPath}/" style="padding:0.75rem 1.5rem;border-radius:12px;background:var(--forest);color:white;text-decoration:none;font-weight:500;font-size:0.9rem;display:flex;align-items:center;gap:0.5rem;">
                        <i class="bi bi-house"></i> 返回首页
                    </a>
                </div>
            </div>
        </div>
    </c:if>

    <c:if test="${empty successMsg}">
        <div class="payment-card">
            <div class="order-summary">
                <h2><i class="bi bi-receipt"></i> 订单摘要</h2>
                <div class="order-info-grid">
                    <div class="order-info-item">
                        <label>订单编号</label>
                        <span>#<c:out value="${order.orderId}"/></span>
                    </div>
                    <div class="order-info-item">
                        <label>订单状态</label>
                        <span><c:out value="${order.status}"/></span>
                    </div>
                    <div class="order-info-item">
                        <label>收货人</label>
                        <span><c:out value="${order.receiverName}"/></span>
                    </div>
                    <div class="order-info-item">
                        <label>联系电话</label>
                        <span><c:out value="${order.receiverPhone}"/></span>
                    </div>
                    <div class="order-info-item" style="grid-column:1/-1;">
                        <label>收货地址</label>
                        <span><c:out value="${order.shippingAddress}"/></span>
                    </div>
                    <div class="order-amount">
                        <label>支付金额</label>
                        <span class="amount-value">
                            <i class="bi bi-currency-yen"></i>
                            <fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00" />
                        </span>
                    </div>
                </div>
            </div>

            <div class="payment-section">
                <h3><i class="bi bi-wallet2"></i> 支付方式</h3>

                <div class="payment-method selected" id="simulateMethod">
                    <div class="payment-method-icon">
                        <i class="bi bi-simulation"></i>
                    </div>
                    <div class="payment-method-info">
                        <strong>模拟支付</strong>
                        <small>演示环境模拟支付，无需真实付款</small>
                    </div>
                    <div class="payment-method-check">
                        <i class="bi bi-check"></i>
                    </div>
                </div>

                <form method="post" action="${pageContext.request.contextPath}/shop/payment" id="paymentForm">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                    <input type="hidden" name="action" value="init" />
                    <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>" />
                </form>

                <button type="button" class="btn-pay" onclick="submitPayment()">
                    <i class="bi bi-lock"></i>
                    确认支付
                    <fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00" /> 元
                </button>
            </div>
        </div>
    </c:if>
</main>

<footer class="footer-farm">
    <div class="container">
        <p class="mb-1" style="color: var(--forest-mid); font-weight: 500;">&copy; 2026 共享农庄平台</p>
        <p>有机种植 &middot; 全程溯源 &middot; 新鲜直送</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function submitPayment() {
        if (!confirm('确认支付该订单？')) return;
        document.getElementById('paymentForm').submit();
    }
</script>
</body>
</html>
