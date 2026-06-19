<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>退款申请 - 共享农庄</title>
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
            max-width: 1100px;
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

        .page-header p {
            color: var(--earth-light);
            font-size: 0.95rem;
            margin-top: 0.5rem;
        }

        .tab-nav {
            display: flex;
            gap: 0.5rem;
            margin-bottom: 2rem;
            border-bottom: 1px solid rgba(45, 90, 39, 0.1);
            padding-bottom: 1rem;
        }

        .tab-nav a {
            padding: 0.6rem 1.5rem;
            border-radius: 100px;
            color: var(--earth-light);
            text-decoration: none;
            font-weight: 500;
            font-size: 0.9rem;
            transition: all 0.2s ease;
        }

        .tab-nav a:hover {
            background: rgba(45, 90, 39, 0.06);
            color: var(--forest);
        }

        .tab-nav a.active {
            background: var(--forest);
            color: white;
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

        .alert-farm.alert-warning {
            background: rgba(232, 184, 74, 0.1);
            border-color: rgba(232, 184, 74, 0.3);
        }

        .alert-farm i { color: var(--forest-mid); flex-shrink: 0; }
        .alert-farm.alert-success i { color: var(--sage); }
        .alert-farm.alert-warning i { color: var(--wheat); }

        .btn-farm {
            height: 44px;
            padding: 0 1.5rem;
            background: var(--forest);
            border: none;
            border-radius: 12px;
            color: white;
            font-size: 0.9rem;
            font-weight: 500;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.25s ease;
        }

        .btn-farm:hover {
            background: var(--forest-mid);
            box-shadow: 0 4px 16px rgba(45, 90, 39, 0.25);
            transform: translateY(-1px);
            color: white;
        }

        .btn-farm.btn-outline {
            background: transparent;
            border: 1.5px solid var(--forest);
            color: var(--forest);
        }

        .btn-farm.btn-outline:hover {
            background: var(--forest);
            color: white;
        }

        .btn-farm.btn-sm {
            height: 36px;
            padding: 0 1rem;
            font-size: 0.82rem;
        }

        .btn-farm.btn-warning {
            background: var(--wheat);
            color: var(--earth);
        }

        .btn-farm.btn-warning:hover {
            background: #d4a43a;
        }

        .btn-farm.btn-success {
            background: var(--sage);
        }

        .btn-farm.btn-success:hover {
            background: #6a8f4a;
        }

        .btn-farm.btn-danger {
            background: #dc3545;
        }

        .btn-farm.btn-danger:hover {
            background: #c82333;
        }

        .refund-table {
            background: white;
            border-radius: 20px;
            box-shadow: 0 2px 8px rgba(45, 90, 39, 0.06);
            overflow: hidden;
            border: 1px solid rgba(45, 90, 39, 0.06);
        }

        .table {
            margin-bottom: 0;
        }

        .table thead th {
            background: var(--mist);
            color: var(--forest);
            font-weight: 600;
            font-size: 0.85rem;
            padding: 1rem 1.5rem;
            border: none;
            letter-spacing: 0.03em;
        }

        .table tbody td {
            padding: 1rem 1.5rem;
            border-color: rgba(45, 90, 39, 0.06);
            vertical-align: middle;
            font-size: 0.9rem;
        }

        .table tbody tr:hover {
            background: rgba(45, 90, 39, 0.02);
        }

        .status-badge {
            padding: 0.3rem 0.85rem;
            border-radius: 100px;
            font-size: 0.78rem;
            font-weight: 600;
            display: inline-block;
        }

        .status-badge.pending {
            background: rgba(232, 184, 74, 0.15);
            color: #b8860b;
        }

        .status-badge.approved {
            background: rgba(74, 124, 67, 0.12);
            color: var(--forest-mid);
        }

        .status-badge.rejected {
            background: rgba(220, 53, 69, 0.1);
            color: #dc3545;
        }

        .amount {
            font-weight: 700;
            color: var(--forest);
            font-size: 1.05rem;
        }

        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: var(--earth-light);
        }

        .empty-state i {
            font-size: 3rem;
            color: var(--sage-light);
            margin-bottom: 1rem;
        }

        .modal-content {
            border: none;
            border-radius: 20px;
            overflow: hidden;
        }

        .modal-header {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-deep) 100%);
            color: white;
            border: none;
            padding: 1.5rem;
        }

        .modal-header .btn-close {
            filter: invert(1);
        }

        .modal-title {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.4rem;
            font-weight: 600;
        }

        .modal-body {
            padding: 2rem;
        }

        .form-floating .form-control,
        .form-floating select.form-control {
            border: 1.5px solid rgba(45, 90, 39, 0.15);
            border-radius: 14px;
            padding: 1.2rem 1rem 0.5rem;
            font-size: 0.95rem;
            height: 56px;
            background: var(--cream);
            box-shadow: none !important;
        }

        .form-floating .form-control:focus,
        .form-floating select.form-control:focus {
            border-color: var(--forest-mid);
            box-shadow: 0 0 0 3px rgba(74, 124, 67, 0.12) !important;
            background: white;
        }

        .form-floating label {
            padding: 1.1rem 1rem;
            color: var(--earth-light);
        }

        .form-floating .form-control:focus ~ label,
        .form-floating .form-control:not(:placeholder-shown) ~ label,
        .form-floating select.form-control:focus ~ label {
            color: var(--forest-mid);
        }

        textarea.form-control {
            height: auto !important;
            min-height: 120px;
            resize: none;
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
            .navbar-farm { padding: 0 1rem; }
            .tab-nav { flex-wrap: wrap; }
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
            <a href="${pageContext.request.contextPath}/shop/order" class="btn-farm btn-outline btn-sm">
                <i class="bi bi-arrow-left"></i> 返回订单
            </a>
        </div>
    </div>
</nav>

<main class="page-wrapper">
    <div class="page-header">
        <h1><i class="bi bi-wallet2"></i> 退款申请</h1>
        <p>查看和管理您的退款申请记录</p>
    </div>

    <c:if test="${not empty errorMsg}">
        <div class="alert alert-farm">
            <i class="bi bi-exclamation-circle"></i>
            <c:out value="${errorMsg}"/>
        </div>
    </c:if>

    <c:if test="${not empty successMsg}">
        <div class="alert alert-farm alert-success">
            <i class="bi bi-check-circle"></i>
            <c:out value="${successMsg}"/>
        </div>
    </c:if>

    <div class="tab-nav">
        <a href="${pageContext.request.contextPath}/shop/refund" class="<c:out value="${empty param.action || param.action == '' ? 'active' : ''}"/>">我的退款</a>
        <c:if test="${isAdminView == true}">
            <a href="${pageContext.request.contextPath}/shop/refund?action=pending" class="<c:out value="${param.action == 'pending' ? 'active' : ''}"/>">待处理</a>
        </c:if>
    </div>

    <div class="d-flex justify-content-end mb-4">
        <button type="button" class="btn-farm" onclick="openApplyModal()">
            <i class="bi bi-plus-lg"></i> 发起退款申请
        </button>
    </div>

    <c:choose>
        <c:when test="${not empty refundList && refundList.size() > 0}">
            <div class="refund-table">
                <table class="table">
                    <thead>
                        <tr>
                            <th>退款单号</th>
                            <th>订单号</th>
                            <th>退款金额</th>
                            <th>退款原因</th>
                            <th>状态</th>
                            <th>申请时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="r" items="${refundList}">
                            <tr>
                                <td><strong>#<c:out value="${r.refundId}"/></strong></td>
                                <td>#<c:out value="${r.orderId}"/></td>
                                <td><span class="amount"><i class="bi bi-currency-yen"></i><c:out value="${r.refundAmount}"/></span></td>
                                <td style="max-width:200px;">
                                    <span title="<c:out value="${r.reason}"/>"><c:out value="${r.reason.length() > 30 ? r.reason.substring(0, 30).concat('...') : r.reason}"/></span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${r.status == '待处理'}">
                                            <span class="status-badge pending">待处理</span>
                                        </c:when>
                                        <c:when test="${r.status == '已退款'}">
                                            <span class="status-badge approved">已退款</span>
                                        </c:when>
                                        <c:when test="${r.status == '已拒绝'}">
                                            <span class="status-badge rejected">已拒绝</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="status-badge pending"><c:out value="${r.status}"/></span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td><fmt:formatDate value="${r.applyDate}" pattern="yyyy-MM-dd HH:mm" /></td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/shop/refund?action=detail&refundId=<c:out value="${r.refundId}"/>"
                                       class="btn-farm btn-outline btn-sm">
                                        <i class="bi bi-eye"></i> 详情
                                    </a>
                                    <c:if test="${isAdminView == true && r.status == '待处理'}">
                                        <button type="button" class="btn-farm btn-success btn-sm ms-1"
                                                data-refund-id="<c:out value="${r.refundId}"/>"
                                                onclick="processRefund(this, '已退款')">
                                            <i class="bi bi-check-lg"></i> 批准
                                        </button>
                                        <button type="button" class="btn-farm btn-danger btn-sm ms-1"
                                                data-refund-id="<c:out value="${r.refundId}"/>"
                                                onclick="processRefund(this, '已拒绝')">
                                            <i class="bi bi-x-lg"></i> 拒绝
                                        </button>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <i class="bi bi-wallet2"></i>
                <h3>暂无退款记录</h3>
                <p>您还没有提交任何退款申请</p>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<!-- #81 申请退款 Modal (原生 <dialog>) -->
<dialog id="refundModal" class="refund-dialog" style="border:none;border-radius:20px;padding:0;max-width:560px;width:90%;background:transparent;box-shadow:0 24px 64px rgba(45,90,39,0.25);">
    <div style="background:white;border-radius:20px;overflow:hidden;">
        <div class="modal-header" style="background:linear-gradient(135deg,var(--forest) 0%,var(--forest-deep) 100%);color:white;border:none;padding:1.5rem;">
            <h5 class="modal-title">发起退款申请</h5>
            <button type="button" class="btn-close" style="filter:invert(1);" onclick="document.getElementById('refundModal').close();" aria-label="Close"></button>
        </div>
        <div class="modal-body" style="padding:2rem;">
            <form id="dialogApplyForm" method="post" action="${pageContext.request.contextPath}/shop/refund">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                <input type="hidden" name="action" value="apply" />
                <div class="form-floating mb-3">
                    <select class="form-control order-id-select" id="dialogOrderIdSelect" name="orderId" required>
                        <option value="">-- 请选择要退款的订单 --</option>
                        <c:choose>
                            <c:when test="${not empty refundableOrders && refundableOrders.size() > 0}">
                                <c:forEach var="o" items="${refundableOrders}">
                                    <option value="<c:out value='${o.orderId}'/>"
                                            data-amount="<c:out value='${o.totalAmount}'/>"
                                            data-remaining="<c:out value='${refundableRemaining[o.orderId]}'/>"
                                            data-status="<c:out value='${o.status}'/>"
                                            <c:if test="${param.orderId != null && param.orderId == o.orderId.toString()}">selected</c:if>>
                                        订单 #<c:out value="${o.orderId}"/>
                                        - <c:out value="${o.status}"/>
                                        - 总额 ¥<fmt:formatNumber value="${o.totalAmount}" pattern="#,##0.00"/>
                                        （可退 ¥<fmt:formatNumber value="${refundableRemaining[o.orderId]}" pattern="#,##0.00"/>）
                                    </option>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <option value="" disabled>暂无可退款订单</option>
                            </c:otherwise>
                        </c:choose>
                    </select>
                    <label for="dialogOrderIdSelect"><i class="bi bi-receipt me-1"></i>选择订单</label>
                </div>
                <div class="form-floating mb-3">
                    <input type="number" class="form-control refund-amount" id="dialogRefundAmount" name="refundAmount"
                           placeholder="不填则全额退款"
                           min="0.01" step="0.01"
                           <c:if test="${not empty prefillOrder}">max="<c:out value='${prefillOrder.totalAmount}'/>"</c:if>>
                    <label for="dialogRefundAmount">
                        <i class="bi bi-currency-yen me-1"></i>退款金额
                        <span class="refund-amount-hint">
                            <c:if test="${not empty prefillOrder}">（订单总额 <c:out value="${prefillOrder.totalAmount}"/> 元）</c:if>
                        </span>
                    </label>
                </div>
                <div class="form-floating mb-3">
                    <textarea class="form-control refund-reason" id="dialogReason" name="reason"
                              placeholder="请详细描述退款原因" style="height:120px" required></textarea>
                    <label for="dialogReason"><i class="bi bi-chat-left-text me-1"></i>退款原因</label>
                </div>
                <div class="alert-farm" style="background:rgba(232,184,74,0.08);border-color:rgba(232,184,74,0.2);">
                    <i class="bi bi-info-circle" style="color:var(--wheat);"></i>
                    请确保填写的订单号与退款原因准确无误，提交后将进入审核流程
                </div>
            </form>
        </div>
        <div class="modal-footer" style="padding:1rem 2rem 2rem;">
            <button type="button" class="btn-farm btn-outline" onclick="document.getElementById('refundModal').close();">取消</button>
            <button type="button" class="btn-farm" onclick="submitApply()">提交申请</button>
        </div>
    </div>
</dialog>

<!-- Bootstrap modal (保留兼容) -->
<div class="modal fade" id="applyModal" tabindex="-1" aria-hidden="true" style="display:none;">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">发起退款申请</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="legacyApplyForm" method="post" action="${pageContext.request.contextPath}/shop/refund">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                    <input type="hidden" name="action" value="apply" />
                    <div class="form-floating mb-3">
                        <select class="form-control order-id-select" id="legacyOrderIdSelect" name="orderId" required>
                            <option value="">-- 请选择要退款的订单 --</option>
                            <c:choose>
                                <c:when test="${not empty refundableOrders && refundableOrders.size() > 0}">
                                    <c:forEach var="o" items="${refundableOrders}">
                                        <option value="<c:out value='${o.orderId}'/>"
                                                data-amount="<c:out value='${o.totalAmount}'/>"
                                                data-remaining="<c:out value='${refundableRemaining[o.orderId]}'/>"
                                                data-status="<c:out value='${o.status}'/>"
                                                <c:if test="${param.orderId != null && param.orderId == o.orderId.toString()}">selected</c:if>>
                                            订单 #<c:out value="${o.orderId}"/>
                                            - <c:out value="${o.status}"/>
                                            - 总额 ¥<fmt:formatNumber value="${o.totalAmount}" pattern="#,##0.00"/>
                                            （可退 ¥<fmt:formatNumber value="${refundableRemaining[o.orderId]}" pattern="#,##0.00"/>）
                                        </option>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <option value="" disabled>暂无可退款订单</option>
                                </c:otherwise>
                            </c:choose>
                        </select>
                        <label for="legacyOrderIdSelect"><i class="bi bi-receipt me-1"></i>选择订单</label>
                    </div>
                    <div class="form-floating mb-3">
                        <input type="number" class="form-control refund-amount" id="legacyRefundAmount" name="refundAmount"
                               placeholder="不填则全额退款"
                               min="0.01" step="0.01"
                               <c:if test="${not empty prefillOrder}">max="<c:out value='${prefillOrder.totalAmount}'/>"</c:if>>
                        <label for="legacyRefundAmount">
                            <i class="bi bi-currency-yen me-1"></i>退款金额
                            <span class="refund-amount-hint">
                                <c:if test="${not empty prefillOrder}">（订单总额 <c:out value="${prefillOrder.totalAmount}"/> 元）</c:if>
                            </span>
                        </label>
                    </div>
                    <div class="form-floating mb-3">
                        <textarea class="form-control refund-reason" id="legacyReason" name="reason"
                                  placeholder="请详细描述退款原因" style="height:120px" required></textarea>
                        <label for="legacyReason"><i class="bi bi-chat-left-text me-1"></i>退款原因</label>
                    </div>
                    <div class="alert-farm" style="background:rgba(232,184,74,0.08);border-color:rgba(232,184,74,0.2);">
                        <i class="bi bi-info-circle" style="color:var(--wheat);"></i>
                        请确保填写的订单号与退款原因准确无误，提交后将进入审核流程
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-farm btn-outline" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn-farm" onclick="submitApply()">提交申请</button>
            </div>
        </div>
    </div>
</div>

<footer class="footer-farm">
    <div class="container">
        <p class="mb-1" style="color: var(--forest-mid); font-weight: 500;">&copy; 2026 共享农庄平台</p>
        <p>有机种植 &middot; 全程溯源 &middot; 新鲜直送</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    let applyModal;
    document.addEventListener('DOMContentLoaded', function() {
        applyModal = new bootstrap.Modal(document.getElementById('applyModal'));
        // #48 选中订单时自动更新"可退金额"提示
        const selects = document.querySelectorAll('.order-id-select');
        selects.forEach(function(sel) {
            sel.addEventListener('change', function() {
                const opt = sel.options[sel.selectedIndex];
                const remaining = opt && opt.getAttribute('data-remaining');
                const total = opt && opt.getAttribute('data-amount');
                const form = sel.closest('form');
                const hint = form ? form.querySelector('.refund-amount-hint') : null;
                const amtInput = form ? form.querySelector('.refund-amount') : null;
                if (remaining && total) {
                    if (hint) hint.innerHTML = '（订单总额 ¥' + total + '，本次最多可退 ¥' + remaining + '）';
                    if (amtInput) amtInput.setAttribute('max', remaining);
                } else {
                    if (hint) hint.innerHTML = '';
                    if (amtInput) amtInput.removeAttribute('max');
                }
            });
            // 触发一次以初始化
            sel.dispatchEvent(new Event('change'));
        });
        // 如果 URL 带 orderId 参数，自动打开申请退款弹窗并选中
        const urlParams = new URLSearchParams(window.location.search);
        const orderIdParam = urlParams.get('orderId');
        if (orderIdParam) {
            selects.forEach(function(sel) {
                if (!sel.value) {
                    sel.value = orderIdParam;
                    sel.dispatchEvent(new Event('change'));
                }
            });
            setTimeout(function() {
                const dlg = document.getElementById('refundModal');
                if (dlg && typeof dlg.showModal === 'function') {
                    // 默认填全额
                    const sel = document.getElementById('dialogOrderIdSelect');
                    const opt = sel ? sel.options[sel.selectedIndex] : null;
                    if (opt) {
                        const remaining = opt.getAttribute('data-remaining');
                        const amtInput = document.getElementById('dialogRefundAmount');
                        if (amtInput && remaining) amtInput.value = remaining;
                    }
                    dlg.showModal();
                } else if (applyModal) {
                    applyModal.show();
                }
            }, 200);
        }
    });

    function openApplyModal() {
        const dialogForm = document.getElementById('dialogApplyForm');
        if (dialogForm) dialogForm.reset();
        const legacyForm = document.getElementById('legacyApplyForm');
        if (legacyForm) legacyForm.reset();
        // 重新触发 change 以清空提示并设置默认值
        const sel = document.getElementById('dialogOrderIdSelect');
        if (sel) {
            sel.dispatchEvent(new Event('change'));
            // #81 默认填全额：change 事件后再设置一次确保覆盖
            setTimeout(function() {
                const opt = sel.options[sel.selectedIndex];
                if (opt && opt.value) {
                    const remaining = opt.getAttribute('data-remaining');
                    const amtInput = document.getElementById('dialogRefundAmount');
                    if (amtInput && remaining) {
                        amtInput.value = remaining;
                    }
                }
            }, 50);
        }
        const dlg = document.getElementById('refundModal');
        if (dlg && typeof dlg.showModal === 'function') {
            dlg.showModal();
        } else if (applyModal) {
            applyModal.show();
        }
    }

    function submitApply() {
        const dlg = document.getElementById('refundModal');
        const useDialog = dlg && dlg.open;
        const form = useDialog ? document.getElementById('dialogApplyForm') : document.getElementById('legacyApplyForm');
        const sel = form ? form.querySelector('.order-id-select') : null;
        const orderId = sel ? sel.value : '';
        const reasonEl = form ? form.querySelector('.refund-reason') : null;
        const reason = reasonEl ? reasonEl.value : '';
        const refundAmountEl = form ? form.querySelector('.refund-amount') : null;
        if (!orderId || !reason) {
            alert('请填写完整的申请信息');
            return;
        }
        if (refundAmountEl && refundAmountEl.value !== '' && parseFloat(refundAmountEl.value) <= 0) {
            alert('退款金额必须大于 0');
            refundAmountEl.focus();
            return;
        }
        if (form) form.submit();
    }

    function processRefund(btn, status) {
        var refundId = btn.dataset.refundId;
        if (!confirm('确定要将该退款申请处理为「' + status + '」吗？')) return;
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = '${pageContext.request.contextPath}/shop/refund';
        const actionInput = document.createElement('input');
        actionInput.type = 'hidden';
        actionInput.name = 'action';
        actionInput.value = 'process';
        const refundIdInput = document.createElement('input');
        refundIdInput.type = 'hidden';
        refundIdInput.name = 'refundId';
        refundIdInput.value = refundId;
        const statusInput = document.createElement('input');
        statusInput.type = 'hidden';
        statusInput.name = 'status';
        statusInput.value = status;
        form.appendChild(actionInput);
        form.appendChild(refundIdInput);
        form.appendChild(statusInput);
        document.body.appendChild(form);
        form.submit();
    }
</script>
</body>
</html>
