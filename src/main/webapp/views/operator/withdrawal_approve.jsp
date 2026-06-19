<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>提现审批 - 共享农庄运营后台</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600;700&family=DM+Sans:wght@300;400;500;600&family=Noto+Serif+SC:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        :root {
            --forest: #2D5A27; --forest-deep: #1C3A19; --forest-mid: #4A7C43;
            --sage: #7BA05B; --sage-light: #A8C48A; --wheat: #E8B84A;
            --cream: #FDFDF5; --cream-warm: #F7F5EC; --earth: #3D2B1F;
            --earth-light: #6B4F3A; --mist: #EAF0E4;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'DM Sans', 'Noto Serif SC', sans-serif;
            background: var(--cream); color: var(--earth);
            min-height: 100vh; display: flex; flex-direction: column;
        }
        body::before {
            content: ''; position: fixed; inset: 0;
            background: radial-gradient(ellipse at 85% 8%, rgba(123,160,91,0.09) 0%, transparent 50%);
            pointer-events: none; z-index: 0;
        }
        .navbar-farm {
            background: rgba(253,253,245,0.92); backdrop-filter: blur(12px);
            border-bottom: 1px solid rgba(45,90,39,0.1);
            padding: 0 2rem; height: 72px; position: relative; z-index: 10;
        }
        .navbar-farm .navbar-brand {
            font-family: 'Cormorant Garamond', serif; font-size: 1.7rem; font-weight: 600;
            color: var(--forest) !important; display: flex; align-items: center; gap: 0.5rem;
        }
        .navbar-farm .brand-icon {
            width: 36px; height: 36px; background: var(--forest);
            border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white;
        }
        .navbar-farm .nav-links a {
            color: var(--earth-light) !important; font-size: 0.88rem; font-weight: 500;
            padding: 0.4rem 1.2rem; border-radius: 100px; text-decoration: none; transition: all 0.25s;
        }
        .navbar-farm .nav-links a:hover { color: var(--forest) !important; background: rgba(45,90,39,0.06); }
        .user-badge {
            display: flex; align-items: center; gap: 0.5rem;
            background: var(--mist); border-radius: 100px; padding: 0.35rem 1rem;
            font-size: 0.85rem; color: var(--forest-mid); font-weight: 500;
        }
        .user-badge .role-tag {
            background: var(--forest); color: white; border-radius: 100px;
            padding: 0.1rem 0.5rem; font-size: 0.7rem; text-transform: uppercase;
        }
        .main-wrapper {
            flex: 1; display: flex; max-width: 1280px; width: 100%;
            margin: 0 auto; padding: 2rem 1.5rem; gap: 1.5rem; position: relative; z-index: 1;
        }
        .sidebar { flex: 0 0 220px; }
        .sidebar-card {
            background: white; border-radius: 16px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            overflow: hidden; position: sticky; top: 2rem;
        }
        .sidebar-header {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            padding: 1.25rem 1.5rem; color: white;
        }
        .sidebar-header h3 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.1rem; font-weight: 600;
        }
        .sidebar-header p { font-size: 0.78rem; opacity: 0.7; }
        .sidebar-nav { padding: 0.75rem; }
        .sidebar-nav a {
            display: flex; align-items: center; gap: 0.6rem;
            padding: 0.65rem 1rem; border-radius: 10px;
            color: var(--earth); text-decoration: none;
            font-size: 0.85rem; font-weight: 500; transition: all 0.2s;
        }
        .sidebar-nav a:hover, .sidebar-nav a.active {
            background: var(--mist); color: var(--forest);
        }
        .sidebar-nav a i { color: var(--forest-mid); font-size: 0.95rem; }
        .sidebar-nav a.active i { color: var(--forest); }
        .sidebar-nav a.nav-section {
            font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.06em;
            color: var(--earth-light); padding: 0.8rem 1rem 0.3rem; pointer-events: none;
        }
        .sidebar-nav hr { margin: 0.4rem 0; border-color: rgba(45,90,39,0.06); }
        .content-area { flex: 1; min-width: 0; }
        .page-header {
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%);
            border-radius: 16px; padding: 1.75rem 2rem; color: white; margin-bottom: 1.5rem;
        }
        .page-header h1 {
            font-family: 'Cormorant Garamond', serif; font-size: 1.5rem; font-weight: 600;
        }
        .page-header p { font-size: 0.85rem; opacity: 0.8; margin-bottom: 0; }
        .card-farm {
            background: white; border-radius: 14px;
            box-shadow: 0 2px 8px rgba(45,90,39,0.06);
            overflow: hidden; margin-bottom: 1.5rem;
        }
        .card-farm .card-header-farm {
            background: linear-gradient(135deg, var(--forest-mid) 0%, var(--sage) 100%);
            padding: 1rem 1.5rem; color: white;
            font-size: 0.95rem; font-weight: 600;
        }
        .card-farm .card-body-farm { padding: 1.5rem; }
        .table-farm { margin-bottom: 0; }
        .table-farm thead th {
            background: var(--mist); color: var(--forest-mid);
            font-size: 0.82rem; font-weight: 600;
            border: none; padding: 0.75rem 1rem;
            text-transform: uppercase; letter-spacing: 0.04em;
        }
        .table-farm tbody td {
            border-color: rgba(45,90,39,0.06); vertical-align: middle;
            padding: 0.85rem 1rem; font-size: 0.88rem;
        }
        .table-farm tbody tr:hover { background: rgba(123,160,91,0.04); }
        .badge-status {
            display: inline-block; border-radius: 100px; padding: 0.2rem 0.7rem;
            font-size: 0.75rem; font-weight: 600;
        }
        .badge-status.pending { background: rgba(232,184,74,0.15); color: #9A6B0A; }
        .badge-status.approved { background: rgba(45,90,39,0.1); color: var(--forest); }
        .badge-status.rejected { background: rgba(192,57,43,0.1); color: #C0392B; }
        .btn-farm {
            background: var(--forest); color: white; border: none;
            border-radius: 100px; padding: 0.45rem 1.2rem;
            font-size: 0.82rem; font-weight: 500; transition: all 0.25s;
        }
        .btn-farm:hover { background: var(--forest-deep); color: white; }
        .btn-farm-outline {
            background: transparent; color: var(--forest); border: 1.5px solid var(--forest);
            border-radius: 100px; padding: 0.45rem 1.2rem;
            font-size: 0.82rem; font-weight: 500; transition: all 0.25s;
        }
        .btn-farm-outline:hover { background: var(--forest); color: white; }
        .btn-sm-farm { padding: 0.3rem 0.8rem; font-size: 0.78rem; }
        .form-control-farm {
            border: 1.5px solid rgba(45,90,39,0.15); border-radius: 10px;
            padding: 0.55rem 1rem; font-size: 0.88rem;
            transition: border-color 0.2s;
        }
        .form-control-farm:focus { border-color: var(--forest-mid); box-shadow: none; outline: none; }
        .form-label-farm { font-size: 0.82rem; font-weight: 500; color: var(--earth); margin-bottom: 0.35rem; }
        .flash-msg {
            background: rgba(45,90,39,0.08); border-left: 4px solid var(--forest);
            border-radius: 8px; padding: 0.85rem 1.25rem; margin-bottom: 1.25rem;
            font-size: 0.88rem; color: var(--forest-deep);
        }
        .footer-farm {
            background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08);
            padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem;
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
        <div class="nav-links d-flex gap-3">
            <div class="user-badge">
                <i class="bi bi-person-fill"></i>
                <c:out value="${sessionScope.realName != null ? sessionScope.realName : sessionScope.username}"/>
                <span class="role-tag">管理员</span>
            </div>
            <a href="${pageContext.request.contextPath}/member/logout">
                <i class="bi bi-box-arrow-right me-1"></i>退出
            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <aside class="sidebar">
        <div class="sidebar-card">
            <div class="sidebar-header">
                <h3>运营后台</h3>
                <p>管理面板</p>
            </div>
            <div class="sidebar-nav">
                <a class="nav-section">用户管理</a>
                <a href="${pageContext.request.contextPath}/operator/member/approve">
                    <i class="bi bi-person-check"></i>会员审核
                </a>
                <a href="${pageContext.request.contextPath}/operator/member/list">
                    <i class="bi bi-people"></i>会员列表
                </a>
                <hr>
                <a class="nav-section">业务管理</a>
                <a href="${pageContext.request.contextPath}/operator/order/manage">
                    <i class="bi bi-bag"></i>订单管理
                </a>
                <a href="${pageContext.request.contextPath}/farming/plots">
                    <i class="bi bi-geo-alt"></i>地块管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/approval/task">
                    <i class="bi bi-check-square"></i>审批管理
                </a>
                <hr>
                <a class="nav-section">运营分析</a>
                <a href="${pageContext.request.contextPath}/operator/stats">
                    <i class="bi bi-bar-chart"></i>数据统计
                </a>
                <a href="${pageContext.request.contextPath}/operator/payment/records">
                    <i class="bi bi-wallet"></i>资金监管
                </a>
            </div>
        </div>
    </aside>

    <div class="content-area">
        <c:if test="${not empty flashMsg}">
            <div class="flash-msg"><i class="bi bi-check-circle me-1"></i><c:out value="${flashMsg}"/></div>
        </c:if>

        <div class="page-header">
            <h1><i class="bi bi-cash-stack me-2"></i>提现审批</h1>
            <p>处理会员提交的提现申请</p>
        </div>

        <div class="card-farm">
            <div class="card-header-farm">
                <i class="bi bi-list-ul me-1"></i>提现申请列表
            </div>
            <div class="card-body-farm" style="padding: 1rem 1.5rem;">
                <div class="alert alert-info" style="border-radius:10px; font-size:0.88rem;">
                    <i class="bi bi-info-circle me-1"></i>
                    数据加载自 refund_request 表（status='待处理' 的记录）
                </div>
                <div class="table-responsive">
                    <table class="table table-farm">
                        <thead>
                            <tr>
                                <th>申请ID</th>
                                <th>会员</th>
                                <th>金额</th>
                                <th>银行账户</th>
                                <th>申请时间</th>
                                <th>状态</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="w" items="${withdrawalList}">
                                <tr>
                                    <td><c:out value="${w.refundId}"/></td>
                                    <td>
                                        <c:out value="${w.memberName}"/>
                                        <c:if test="${not empty w.memberId}">
                                            <div style="font-size:0.72rem; color: var(--earth-light);">ID: <c:out value="${w.memberId}"/></div>
                                        </c:if>
                                    </td>
                                    <td>¥<c:out value="${w.refundAmount}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty w.bankAccount}">
                                                <span class="bank-masked" data-mask-id="ba-${w.refundId}">****<c:out value="${fn:substring(w.bankAccount, fn:length(w.bankAccount) - 4, fn:length(w.bankAccount))}"/></span>
                                                <span class="bank-full" data-full-id="ba-${w.refundId}" style="display:none;"><c:out value="${w.bankAccount}"/></span>
                                                <a href="javascript:void(0);" class="bank-toggle" data-target="ba-${w.refundId}" style="font-size:0.72rem; color: var(--forest-mid); margin-left:0.3rem; text-decoration:underline;">显示完整</a>
                                                <div style="font-size:0.72rem; color: var(--earth-light);">
                                                    <c:out value="${w.bankName}"/>
                                                    <c:if test="${not empty w.accountName}"> · <c:out value="${w.accountName}"/></c:if>
                                                </div>
                                            </c:when>
                                            <c:otherwise>****</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><fmt:formatDate value="${w.applyDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                                    <td>
                                        <span class="badge-status pending"><c:out value="${w.status}"/></span>
                                    </td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/operator/withdrawal/approve" style="display:inline;"
                                              onsubmit="var amt='${sf:jsString(w.refundAmount)}'; var uname='${sf:jsString(w.memberName)}'; return confirm('确定批准提现 ¥' + amt + ' 给用户 ' + uname + ' 吗？');">
                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="action" value="approve"/>
                                            <input type="hidden" name="withdrawalId" value="<c:out value="${w.refundId}"/>"/>
                                            <input type="hidden" name="approveAmount" value="<c:out value="${w.refundAmount}"/>"/>
                                            <button type="submit" class="btn btn-farm btn-sm-farm me-1">批准</button>
                                        </form>
                                        <details style="display:inline-block; margin-left: 0.25rem;">
                                            <summary class="btn btn-farm-outline btn-sm-farm" style="list-style:none; cursor:pointer; display:inline-block;">拒绝</summary>
                                            <div style="position:absolute; z-index:50; background:white; padding:0.75rem; border-radius:10px; box-shadow:0 4px 16px rgba(45,90,39,0.15); margin-top:0.4rem; min-width:260px;">
                                                <form method="post" action="${pageContext.request.contextPath}/operator/withdrawal/approve"
                                                      onsubmit="var r=this.querySelector('textarea[name=rejectReason]').value; if(r.length<5){alert('请填写至少 5 字拒绝理由'); return false;} return confirm('确定拒绝该提现申请？');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="reject"/>
                                                    <input type="hidden" name="withdrawalId" value="<c:out value="${w.refundId}"/>"/>
                                                    <textarea name="rejectReason" placeholder="请填写拒绝理由（必填，至少 5 字）" required minlength="5" rows="2" style="width:100%; border:1.5px solid rgba(45,90,39,0.15); border-radius:8px; padding:0.4rem 0.6rem; font-size:0.82rem; margin-bottom:0.5rem;"></textarea>
                                                    <button type="submit" class="btn btn-farm-outline btn-sm-farm" style="width:100%;">确认拒绝</button>
                                                </form>
                                            </div>
                                        </details>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty withdrawalList}">
                                <tr><td colspan="7" class="text-center text-muted" style="padding: 2rem;">暂无提现申请</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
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
(function() {
    document.addEventListener('click', function(e) {
        var t = e.target;
        if (t && t.classList && t.classList.contains('bank-toggle')) {
            var id = t.getAttribute('data-target');
            var masked = document.querySelector('.bank-masked[data-mask-id="' + id + '"]');
            var full = document.querySelector('.bank-full[data-full-id="' + id + '"]');
            if (!masked || !full) return;
            if (full.style.display === 'none' || full.style.display === '') {
                full.style.display = 'inline';
                masked.style.display = 'none';
                t.textContent = '隐藏';
            } else {
                full.style.display = 'none';
                masked.style.display = 'inline';
                t.textContent = '显示完整';
            }
        }
    });
})();
</script>
</body>
</html>
