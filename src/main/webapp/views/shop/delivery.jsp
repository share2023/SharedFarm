<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>配送方式管理 - 共享农庄</title>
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
            max-width: 1200px;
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

        .alert-farm i { color: var(--forest-mid); flex-shrink: 0; }
        .alert-farm.alert-success i { color: var(--sage); }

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

        .btn-farm.btn-danger {
            background: #dc3545;
        }

        .btn-farm.btn-danger:hover {
            background: #c82333;
        }

        .card-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .delivery-card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 2px 8px rgba(45, 90, 39, 0.06), 0 8px 24px rgba(45, 90, 39, 0.04);
            overflow: hidden;
            transition: all 0.3s ease;
            border: 1px solid rgba(45, 90, 39, 0.06);
        }

        .delivery-card:hover {
            box-shadow: 0 4px 16px rgba(45, 90, 39, 0.12);
            transform: translateY(-2px);
        }

        .delivery-card-header {
            padding: 1.25rem 1.5rem;
            background: linear-gradient(135deg, var(--forest) 0%, var(--forest-deep) 100%);
            color: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .delivery-card-header h3 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 1.3rem;
            font-weight: 600;
            margin: 0;
        }

        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 100px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .status-badge.active {
            background: rgba(123, 160, 91, 0.2);
            color: #A8C48A;
        }

        .status-badge.inactive {
            background: rgba(255, 255, 255, 0.15);
            color: rgba(255, 255, 255, 0.6);
        }

        .delivery-card-body {
            padding: 1.5rem;
        }

        .delivery-info {
            margin-bottom: 1rem;
        }

        .delivery-info-item {
            display: flex;
            align-items: flex-start;
            gap: 0.75rem;
            margin-bottom: 0.75rem;
            font-size: 0.88rem;
            color: var(--earth);
        }

        .delivery-info-item i {
            color: var(--sage);
            margin-top: 0.1rem;
            flex-shrink: 0;
        }

        .delivery-info-item span {
            color: var(--earth-light);
        }

        .delivery-price {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--forest);
        }

        .delivery-price small {
            font-size: 0.8rem;
            font-weight: 400;
            color: var(--earth-light);
        }

        .delivery-card-actions {
            padding: 1rem 1.5rem;
            border-top: 1px solid rgba(45, 90, 39, 0.06);
            display: flex;
            gap: 0.75rem;
            justify-content: flex-end;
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

        .form-floating .form-control {
            border: 1.5px solid rgba(45, 90, 39, 0.15);
            border-radius: 14px;
            padding: 1.2rem 1rem 0.5rem;
            font-size: 0.95rem;
            height: 56px;
            background: var(--cream);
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
        }

        .form-floating .form-control:focus ~ label,
        .form-floating .form-control:not(:placeholder-shown) ~ label {
            color: var(--forest-mid);
        }

        textarea.form-control {
            height: auto !important;
            min-height: 100px;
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
            .card-grid {
                grid-template-columns: 1fr;
            }
            .navbar-farm {
                padding: 0 1rem;
            }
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
        <h1><i class="bi bi-truck"></i> 配送方式管理</h1>
        <p>管理平台支持的配送方式，设置价格与时效</p>
    </div>

    <c:if test="${not empty errorMsg}">
        <div class="alert alert-farm">
            <i class="bi bi-exclamation-circle"></i>
            <c:out value="${errorMsg}"/>
        </div>
    </c:if>

    <div class="d-flex justify-content-end mb-4">
        <button type="button" class="btn-farm" onclick="openAddModal()">
            <i class="bi bi-plus-lg"></i> 新增配送方式
        </button>
    </div>

    <c:choose>
        <c:when test="${not empty deliveryList && deliveryList.size() > 0}">
            <div class="card-grid">
                <c:forEach var="d" items="${deliveryList}">
                    <div class="delivery-card">
                        <div class="delivery-card-header">
                            <h3><c:out value="${d.deliveryName}"/></h3>
                            <span class="status-badge <c:out value="${d.status == '启用' ? 'active' : 'inactive'}"/>">
                                <c:out value="${d.status}"/>
                            </span>
                        </div>
                        <div class="delivery-card-body">
                            <div class="delivery-info">
                                <div class="delivery-info-item">
                                    <i class="bi bi-info-circle"></i>
                                    <div>
                                        <strong>描述：</strong>
                                        <span><c:out value="${d.description != null ? d.description : '暂无描述'}"/></span>
                                    </div>
                                </div>
                                <div class="delivery-info-item">
                                    <i class="bi bi-clock"></i>
                                    <div>
                                        <strong>预计时效：</strong>
                                        <span><c:out value="${d.estimatedDays}"/> 天</span>
                                    </div>
                                </div>
                            </div>
                            <div class="delivery-price">
                                <i class="bi bi-currency-yen"></i> <c:out value="${d.price}"/>
                                <small>/ 次</small>
                            </div>
                        </div>
                        <div class="delivery-card-actions">
                            <button type="button" class="btn-farm btn-outline btn-sm"
                                    data-delivery-id="<c:out value="${d.deliveryId}"/>"
                                    data-delivery-name="${sf:attr(d.deliveryName)}"
                                    data-description="${sf:attr(d.description)}"
                                    data-price="<c:out value="${d.price}"/>"
                                    data-estimated-days="<c:out value="${d.estimatedDays}"/>"
                                    data-status="<c:out value="${d.status}"/>"
                                    onclick="openEditModal(this)">
                                <i class="bi bi-pencil"></i> 编辑
                            </button>
                            <button type="button" class="btn-farm btn-sm <c:out value="${d.status == '启用' ? 'btn-danger' : ''}"/>"
                                    data-delivery-id="<c:out value="${d.deliveryId}"/>"
                                    data-new-status="<c:out value="${d.status == '启用' ? '停用' : '启用'}"/>"
                                    onclick="toggleStatus(this)">
                                <i class="bi bi-toggle-<c:out value="${d.status == '启用' ? 'off' : 'on'}"/>"></i>
                                <c:out value="${d.status == '启用' ? '停用' : '启用'}"/>
                            </button>
                            <button type="button" class="btn-farm btn-danger btn-sm"
                                    data-delivery-id="<c:out value="${d.deliveryId}"/>"
                                    onclick="deleteDelivery(this)">
                                <i class="bi bi-trash"></i> 删除
                            </button>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <i class="bi bi-truck"></i>
                <h3>暂无配送方式</h3>
                <p>点击上方按钮添加第一种配送方式</p>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<!-- 新增/编辑 Modal -->
<div class="modal fade" id="deliveryModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalTitle">新增配送方式</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="deliveryForm">
                    <input type="hidden" id="deliveryId" name="deliveryId" value="">
                    <div class="form-floating mb-3">
                        <input type="text" class="form-control" id="deliveryName" name="deliveryName"
                               placeholder="配送方式名称" required>
                        <label for="deliveryName"><i class="bi bi-truck me-1"></i>配送方式名称</label>
                    </div>
                    <div class="form-floating mb-3">
                        <textarea class="form-control" id="description" name="description"
                                  placeholder="配送方式描述" style="height:100px"></textarea>
                        <label for="description"><i class="bi bi-card-text me-1"></i>描述</label>
                    </div>
                    <div class="row">
                        <div class="col-6">
                            <div class="form-floating mb-3">
                                <input type="number" class="form-control" id="price" name="price"
                                       placeholder="价格" step="0.01" min="0" required>
                                <label for="price"><i class="bi bi-currency-yen me-1"></i>价格（元）</label>
                            </div>
                        </div>
                        <div class="col-6">
                            <div class="form-floating mb-3">
                                <input type="number" class="form-control" id="estimatedDays" name="estimatedDays"
                                       placeholder="预计天数" min="1" required>
                                <label for="estimatedDays"><i class="bi bi-clock me-1"></i>预计天数</label>
                            </div>
                        </div>
                    </div>
                    <div class="form-floating mb-3" id="statusContainer" style="display:none;">
                        <select class="form-control" id="status" name="status">
                            <option value="启用">启用</option>
                            <option value="停用">停用</option>
                        </select>
                        <label for="status"><i class="bi bi-toggle-on me-1"></i>状态</label>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-farm btn-outline" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn-farm" id="submitBtn" onclick="submitForm()">保存</button>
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
    let modal;
    document.addEventListener('DOMContentLoaded', function() {
        modal = new bootstrap.Modal(document.getElementById('deliveryModal'));
    });

    function openAddModal() {
        document.getElementById('modalTitle').textContent = '新增配送方式';
        document.getElementById('deliveryForm').reset();
        document.getElementById('deliveryId').value = '';
        document.getElementById('statusContainer').style.display = 'none';
        modal.show();
    }

    function openEditModal(btn) {
        var d = btn.dataset;
        document.getElementById('modalTitle').textContent = '编辑配送方式';
        document.getElementById('deliveryId').value = d.deliveryId;
        document.getElementById('deliveryName').value = d.deliveryName;
        document.getElementById('description').value = d.description || '';
        document.getElementById('price').value = d.price;
        document.getElementById('estimatedDays').value = d.estimatedDays;
        document.getElementById('status').value = d.status;
        document.getElementById('statusContainer').style.display = 'block';
        modal.show();
    }

    function submitForm() {
        const id = document.getElementById('deliveryId').value;
        const action = id ? 'update' : 'add';
        const formData = new FormData();
        formData.append('action', action);
        if (id) formData.append('deliveryId', id);
        formData.append('deliveryName', document.getElementById('deliveryName').value);
        formData.append('description', document.getElementById('description').value);
        formData.append('price', document.getElementById('price').value);
        formData.append('estimatedDays', document.getElementById('estimatedDays').value);
        if (id) formData.append('status', document.getElementById('status').value);

        fetch('${pageContext.request.contextPath}/shop/delivery', {
            method: 'POST',
            body: formData
        })
        .then(r => r.json())
        .then(data => {
            if (data.success) {
                alert(data.message);
                modal.hide();
                location.reload();
            } else {
                alert(data.message);
            }
        })
        .catch(err => {
            alert('操作失败：' + err);
        });
    }

    function toggleStatus(btn) {
        var d = btn.dataset;
        if (!confirm('确定要将该配送方式设为' + d.newStatus + '吗？')) return;
        const formData = new FormData();
        formData.append('action', 'toggleStatus');
        formData.append('deliveryId', d.deliveryId);
        formData.append('status', d.newStatus);

        fetch('${pageContext.request.contextPath}/shop/delivery', {
            method: 'POST',
            body: formData
        })
        .then(r => r.json())
        .then(data => {
            if (data.success) {
                location.reload();
            } else {
                alert(data.message);
            }
        })
        .catch(err => {
            alert('操作失败：' + err);
        });
    }

    function deleteDelivery(btn) {
        var d = btn.dataset;
        if (!confirm('确定要删除该配送方式吗？')) return;
        const formData = new FormData();
        formData.append('action', 'delete');
        formData.append('deliveryId', d.deliveryId);

        fetch('${pageContext.request.contextPath}/shop/delivery', {
            method: 'POST',
            body: formData
        })
        .then(r => r.json())
        .then(data => {
            if (data.success) {
                location.reload();
            } else {
                alert(data.message);
            }
        })
        .catch(err => {
            alert('操作失败：' + err);
        });
    }
</script>
</body>
</html>
