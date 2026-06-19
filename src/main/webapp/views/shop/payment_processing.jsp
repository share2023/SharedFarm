<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>支付中 - 共享农庄</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27;
            --forest-deep: #1C3A19;
            --forest-mid: #4A7C43;
            --sage: #7BA05B;
            --sage-light: #A8C48A;
            --wheat: #E8B84A;
            --cream: #FDFDF5;
            --earth: #3D2B1F;
            --earth-light: #6B4F3A;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream);
            color: var(--earth);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .processing-card {
            background: white;
            border-radius: 24px;
            box-shadow: 0 4px 24px rgba(45, 90, 39, 0.1);
            padding: 3rem 4rem;
            text-align: center;
            max-width: 420px;
            width: 90%;
        }

        .spinner {
            width: 72px;
            height: 72px;
            border: 4px solid rgba(45, 90, 39, 0.1);
            border-top-color: var(--forest);
            border-radius: 50%;
            animation: spin 0.9s linear infinite;
            margin: 0 auto 2rem;
        }

        @keyframes spin {
            to { transform: rotate(360deg); }
        }

        .processing-card h2 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.8rem;
            color: var(--forest);
            margin-bottom: 0.75rem;
        }

        .processing-card p {
            color: var(--earth-light);
            font-size: 0.95rem;
            margin-bottom: 1.5rem;
        }

        .order-info {
            background: rgba(45, 90, 39, 0.05);
            border-radius: 12px;
            padding: 1rem 1.5rem;
            margin-bottom: 1.5rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .order-info span {
            font-weight: 600;
            color: var(--earth);
        }

        .order-info .amount {
            font-size: 1.2rem;
            color: var(--forest);
            font-weight: 700;
        }

        .progress-bar {
            height: 4px;
            background: rgba(45, 90, 39, 0.1);
            border-radius: 2px;
            overflow: hidden;
        }

        .progress-bar-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--forest) 0%, var(--sage) 100%);
            border-radius: 2px;
            animation: progress 2.5s ease-in-out forwards;
        }

        @keyframes progress {
            from { width: 0%; }
            to   { width: 100%; }
        }

        .note {
            margin-top: 1rem;
            font-size: 0.8rem;
            color: var(--earth-light);
        }

        /* #49 取消支付按钮 */
        .btn-cancel-pay {
            display: inline-block;
            margin-top: 1.5rem;
            padding: 10px 24px;
            background: transparent;
            color: var(--earth-light);
            border: 1.5px solid rgba(61, 43, 31, 0.2);
            border-radius: 10px;
            font-size: 0.9rem;
            font-weight: 500;
            text-decoration: none;
            transition: all 0.2s ease;
        }
        .btn-cancel-pay:hover {
            background: rgba(220, 53, 69, 0.08);
            color: #dc3545;
            border-color: rgba(220, 53, 69, 0.3);
        }
        .stage-msg {
            font-weight: 500;
            color: var(--forest-mid);
        }
    </style>
</head>
<body>
<form id="completeForm" method="post" action="${pageContext.request.contextPath}/shop/payment" style="display:none;">
    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
    <input type="hidden" name="action" value="simulate" />
    <input type="hidden" name="orderId" value="<c:out value="${order.orderId}"/>" />
</form>

<div class="processing-card">
    <div class="spinner"></div>
    <h2>支付处理中</h2>
    <p class="stage-msg" id="stageMsg">正在连接支付网关...</p>

    <div class="order-info">
        <span>订单 #<c:out value="${order.orderId}"/></span>
        <span class="amount"><i class="bi bi-currency-yen"></i> <fmt:formatNumber value="${order.totalAmount}" pattern="#,##0.00" /></span>
    </div>

    <div class="progress-bar">
        <div class="progress-bar-fill"></div>
    </div>

    <p class="note">请勿关闭或刷新页面</p>

    <a href="${pageContext.request.contextPath}/shop/order" class="btn-cancel-pay" id="cancelPayBtn">
        <i class="bi bi-x-circle"></i> 取消支付
    </a>
</div>

<script>
    // #49 阶段提示文字轮换：每 1 秒切换
    (function() {
        var stages = ['正在连接支付网关...', '正在校验...', '正在完成...'];
        var idx = 0;
        var el = document.getElementById('stageMsg');
        if (el) {
            setInterval(function() {
                idx = (idx + 1) % stages.length;
                el.textContent = stages[idx];
            }, 1000);
        }
    })();

    // 2.5秒后自动触发支付完成
    setTimeout(function() {
        document.getElementById('completeForm').submit();
    }, 2500);
</script>
</body>
</html>
