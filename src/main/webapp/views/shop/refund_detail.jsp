<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>退款详情 - 共享农庄</title>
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
            padding: 2.5rem 1.5rem;
        }

        .page-header {
            margin-bottom: 2.5rem;
        }

        .page-header h1 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 2.2rem;
            font-weight: 600;
            color: var(--forest);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .page-header h1 i {
            width: 48px;
            height: 48px;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.3rem;
        }

        .btn-back {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.5rem 1.25rem;
            border-radius: 10px;
            border: 1.5px solid var(--forest);
            color: var(--forest);
            text-decoration: none;
            font-weight: 500;
            font-size: 0.88rem;
            transition: all 0.2s ease;
            margin-top: 1rem;
        }

        .btn-back:hover {
            background: var(--forest);
            color: white;
        }

        .detail-card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 2px 8px rgba(45, 90, 39, 0.06), 0 8px 24px rgba(45, 90, 39, 0.04);
            overflow: hidden;
            border: 1px solid rgba(45, 90, 39, 0.06);
        }

        .detail-header {
            padding: 1.5rem 2rem;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-deep) 100%);
            color: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .detail-header h2 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.5rem;
            font-weight: 600;
            margin: 0;
        }

        .status-badge {
            padding: 0.35rem 1rem;
            border-radius: 100px;
            font-size: 0.82rem;
            font-weight: 600;
        }

        .status-badge.pending {
            background: rgba(232, 184, 74, 0.2);
            color: var(--wheat-light);
        }

        .status-badge.approved {
            background: rgba(123, 160, 91, 0.2);
            color: var(--sage-light);
        }

        .status-badge.rejected {
            background: rgba(220, 53, 69, 0.2);
            color: #f5a8b0;
        }

        .detail-body {
            padding: 2rem;
        }

        .info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .info-item {
            background: var(--cream);
            border-radius: 14px;
            padding: 1.25rem;
        }

        .info-item label {
            display: block;
            font-size: 0.78rem;
            color: var(--earth-light);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 0.4rem;
        }

        .info-item span {
            font-size: 1.05rem;
            font-weight: 600;
            color: var(--earth);
        }

        .info-item.full {
            grid-column: 1 / -1;
        }

        .amount-display {
            background: var(--mist);
            border-radius: 16px;
            padding: 2rem;
            text-align: center;
            margin-bottom: 2rem;
        }

        .amount-display label {
            font-size: 0.85rem;
            color: var(--earth-light);
        }

        .amount-display .amount {
            font-size: 2.2rem;
            font-weight: 700;
            color: var(--forest);
            display: block;
            margin-top: 0.3rem;
        }

        .reason-block {
            background: var(--cream);
            border-radius: 14px;
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .reason-block h4 {
            font-size: 0.85rem;
            color: var(--earth-light);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 0.75rem;
        }

        .reason-block p {
            font-size: 1rem;
            color: var(--earth);
            line-height: 1.6;
            margin: 0;
        }

        .timeline {
            border-top: 1px solid rgba(45, 90, 39, 0.08);
            padding-top: 1.5rem;
        }

        .timeline h4 {
            font-size: 0.85rem;
            color: var(--earth-light);
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 1rem;
        }

        .timeline-item {
            display: flex;
            gap: 1rem;
            margin-bottom: 1rem;
            position: relative;
        }

        .timeline-item::before {
            content: '';
            position: absolute;
            left: 12px;
            top: 24px;
            width: 1px;
            height: calc(100% + 0.5rem);
            background: rgba(45, 90, 39, 0.1);
        }

        .timeline-item:last-child::before {
            display: none;
        }

        .timeline-dot {
            width: 24px;
            height: 24px;
            border-radius: 50%;
            background: var(--mist);
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        .timeline-dot.active {
            background: var(--forest);
            color: white;
        }

        .timeline-dot i {
            font-size: 0.7rem;
            color: var(--forest);
        }

        .timeline-dot.active i {
            color: white;
        }

        .timeline-content {
            flex: 1;
        }

        .timeline-content strong {
            font-size: 0.9rem;
            color: var(--earth);
            display: block;
            margin-bottom: 0.2rem;
        }

        .timeline-content small {
            font-size: 0.8rem;
            color: var(--earth-light);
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
            .info-grid { grid-template-columns: 1fr; }
            .navbar-farm { padding: 0 1rem; }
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
    </div>
</nav>

<main class="page-wrapper">
    <div class="page-header">
        <h1><i class="bi bi-wallet2"></i> 退款详情</h1>
        <a href="${pageContext.request.contextPath}/shop/refund" class="btn-back">
            <i class="bi bi-arrow-left"></i> 返回退款列表
        </a>
    </div>

    <c:if test="${not empty errorMsg}">
        <div style="border:1px solid rgba(45,90,39,0.15);border-radius:12px;background:rgba(45,90,39,0.04);padding:0.85rem 1.2rem;margin-bottom:1.5rem;color:var(--earth);font-size:0.88rem;display:flex;align-items:center;gap:0.6rem;">
            <i class="bi bi-exclamation-circle" style="color:var(--forest-mid);"></i>
            <c:out value="${errorMsg}"/>
        </div>
    </c:if>

    <c:if test="${not empty refund}">
        <div class="detail-card">
            <div class="detail-header">
                <h2>退款单 #<c:out value="${refund.refundId}"/></h2>
                <c:choose>
                    <c:when test="${refund.status == '待处理'}">
                        <span class="status-badge pending">待处理</span>
                    </c:when>
                    <c:when test="${refund.status == '已退款'}">
                        <span class="status-badge approved">已退款</span>
                    </c:when>
                    <c:when test="${refund.status == '已拒绝'}">
                        <span class="status-badge rejected">已拒绝</span>
                    </c:when>
                    <c:otherwise>
                        <span class="status-badge pending"><c:out value="${refund.status}"/></span>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="detail-body">
                <div class="amount-display">
                    <label>退款金额</label>
                    <span class="amount">
                        <i class="bi bi-currency-yen"></i>
                        <fmt:formatNumber value="${refund.refundAmount}" pattern="#,##0.00" />
                    </span>
                </div>

                <div class="info-grid">
                    <div class="info-item">
                        <label>订单编号</label>
                        <span>#<c:out value="${refund.orderId}"/></span>
                    </div>
                    <div class="info-item">
                        <label>申请人</label>
                        <span><c:out value="${refund.memberName != null ? refund.memberName : '会员' .concat(refund.memberId)}"/></span>
                    </div>
                    <div class="info-item full">
                        <label>申请时间</label>
                        <span><fmt:formatDate value="${refund.applyDate}" pattern="yyyy-MM-dd HH:mm:ss" /></span>
                    </div>
                    <c:if test="${refund.processDate != null}">
                        <div class="info-item full">
                            <label>处理时间</label>
                            <span><fmt:formatDate value="${refund.processDate}" pattern="yyyy-MM-dd HH:mm:ss" /></span>
                        </div>
                    </c:if>
                </div>

                <div class="reason-block">
                    <h4>退款原因</h4>
                    <p><c:out value="${refund.reason}"/></p>
                </div>

                <div class="timeline">
                    <h4>处理进度</h4>
                    <div class="timeline-item">
                        <div class="timeline-dot active">
                            <i class="bi bi-check"></i>
                        </div>
                        <div class="timeline-content">
                            <strong>退款申请已提交</strong>
                            <small><fmt:formatDate value="${refund.applyDate}" pattern="yyyy-MM-dd HH:mm" /></small>
                        </div>
                    </div>
                    <div class="timeline-item">
                        <div class="timeline-dot <c:out value="${refund.status != '待处理' ? 'active' : ''}"/>">
                            <i class="bi bi-check"></i>
                        </div>
                        <div class="timeline-content">
                            <strong>
                                <c:choose>
                                    <c:when test="${refund.status == '已退款'}">退款已批准，款项将退回原账户</c:when>
                                    <c:when test="${refund.status == '已拒绝'}">退款申请已被拒绝</c:when>
                                    <c:otherwise>等待平台审核</c:otherwise>
                                </c:choose>
                            </strong>
                            <c:if test="${refund.processDate != null}">
                                <small><fmt:formatDate value="${refund.processDate}" pattern="yyyy-MM-dd HH:mm" /></small>
                            </c:if>
                        </div>
                    </div>
                </div>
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
</body>
</html>
