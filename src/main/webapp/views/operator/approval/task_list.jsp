<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的审批任务 - 共享农庄运营后台</title>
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
        .badge-type {
            display: inline-block; border-radius: 100px; padding: 0.2rem 0.7rem;
            font-size: 0.75rem; font-weight: 600;
        }
        .badge-type.farming { background: rgba(45,90,39,0.1); color: var(--forest); }
        .badge-type.adoption { background: rgba(232,184,74,0.15); color: #9A6B0A; }
        .badge-type.member { background: rgba(123,160,91,0.12); color: var(--sage); }
        .badge-type.refund { background: rgba(61,43,31,0.08); color: var(--earth-light); }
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
        .btn-approve {
            background: var(--forest); color: white; border: none;
            border-radius: 100px; padding: 0.35rem 0.9rem;
            font-size: 0.78rem; font-weight: 500;
        }
        .btn-approve:hover { background: var(--forest-deep); color: white; }
        .btn-reject {
            background: transparent; color: #C0392B; border: 1.5px solid #C0392B;
            border-radius: 100px; padding: 0.35rem 0.9rem;
            font-size: 0.78rem; font-weight: 500;
        }
        .btn-reject:hover { background: #C0392B; color: white; }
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
                <a href="${pageContext.request.contextPath}/operator/plot/manage">
                    <i class="bi bi-geo-alt"></i>地块管理
                </a>
                <a href="${pageContext.request.contextPath}/operator/approval/task" class="active">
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
            <h1><i class="bi bi-check2-square me-2"></i>我的审批任务</h1>
            <p>处理耕种申请、认养申请、会员实名等待审批业务</p>
        </div>

        <div class="card-farm">
            <div class="card-header-farm">
                <i class="bi bi-list-ul me-1"></i>待审批列表
            </div>
            <div class="card-body-farm" style="padding: 1rem 1.5rem;">
                <div class="table-responsive">
                    <table class="table table-farm">
                        <thead>
                            <tr>
                                <th>申请人</th>
                                <th>业务类型</th>
                                <th>业务描述</th>
                                <th>申请时间</th>
                                <th>当前步骤</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="r" items="${pendingList}">
                                <tr>
                                    <td><c:out value="${r.memberName}"/></td>
                                    <td>
                                        <span class="badge-type <c:out value="${r.businessType}"/>">
                                            <c:choose>
                                                <c:when test="${r.businessType == 'farming'}">耕种申请</c:when>
                                                <c:when test="${r.businessType == 'adoption'}">认养申请</c:when>
                                                <c:when test="${r.businessType == 'member'}">会员实名</c:when>
                                                <c:when test="${r.businessType == 'refund'}">退款申请</c:when>
                                                <c:otherwise><c:out value="${r.businessType}"/></c:otherwise>
                                            </c:choose>
                                        </span>
                                    </td>
                                    <td><c:out value="${r.businessDesc}"/></td>
                                    <td><fmt:formatDate value="${r.applyDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                                    <td><c:out value="${r.currentStep}"/></td>
                                    <td>
                                        <button class="btn btn-approve btn-sm-farm me-1"
                                                data-record-id="<c:out value="${r.recordId}"/>"
                                                data-business-desc="${sf:attr(r.businessDesc)}"
                                                onclick="openApproveModal(this)">
                                            <i class="bi bi-check-lg"></i>通过
                                        </button>
                                        <button class="btn btn-reject btn-sm-farm"
                                                data-record-id="<c:out value="${r.recordId}"/>"
                                                data-business-desc="${sf:attr(r.businessDesc)}"
                                                onclick="openRejectModal(this)">
                                            <i class="bi bi-x-lg"></i>拒绝
                                        </button>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty pendingList}">
                                <tr><td colspan="6" class="text-center text-muted" style="padding: 2rem;">暂无待审批任务</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Approve Modal -->
<div class="modal fade" id="approveModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius: 14px; border: none;">
            <form method="post" action="${pageContext.request.contextPath}/operator/approval/task">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="approve"/>
                <input type="hidden" name="recordId" id="approve-recordId"/>
                <div class="modal-header" style="background: linear-gradient(135deg, var(--forest) 0%, var(--forest-mid) 100%); color: white; border-radius: 14px 14px 0 0;">
                    <h5 class="modal-title" style="font-family: 'Cormorant Garamond', serif;">审批通过</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="mb-3">确定通过该申请吗？</p>
                    <p class="text-muted small mb-3" id="approve-desc"></p>
                    <div class="mb-3">
                        <label class="form-label-farm">审批意见（可选）</label>
                        <textarea name="approverComment" class="form-control form-control-farm" rows="2" placeholder="可填写审批备注"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-farm-outline" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-farm">确认通过</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Reject Modal -->
<div class="modal fade" id="rejectModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius: 14px; border: none;">
            <form method="post" action="${pageContext.request.contextPath}/operator/approval/task">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <input type="hidden" name="action" value="reject"/>
                <input type="hidden" name="recordId" id="reject-recordId"/>
                <div class="modal-header" style="background: linear-gradient(135deg, #C0392B 0%, #E74C3C 100%); color: white; border-radius: 14px 14px 0 0;">
                    <h5 class="modal-title" style="font-family: 'Cormorant Garamond', serif;">审批拒绝</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="mb-3">请填写拒绝原因：</p>
                    <p class="text-muted small mb-3" id="reject-desc"></p>
                    <div class="mb-3">
                        <label class="form-label-farm">拒绝原因 <span style="color:#C0392B">*</span></label>
                        <textarea name="approverComment" class="form-control form-control-farm" rows="3" required placeholder="请输入拒绝原因"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-farm-outline" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn" style="background:#C0392B; color:white; border-radius:100px; padding:0.45rem 1.2rem; font-size:0.82rem; font-weight:500; border:none;">确认拒绝</button>
                </div>
            </form>
        </div>
    </div>
</div>

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直达</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
function openApproveModal(btn) {
    var d = btn.dataset;
    document.getElementById('approve-recordId').value = d.recordId;
    document.getElementById('approve-desc').textContent = d.businessDesc;
    new bootstrap.Modal(document.getElementById('approveModal')).show();
}
function openRejectModal(btn) {
    var d = btn.dataset;
    document.getElementById('reject-recordId').value = d.recordId;
    document.getElementById('reject-desc').textContent = d.businessDesc;
    new bootstrap.Modal(document.getElementById('rejectModal')).show();
}
</script>
</body>
</html>

