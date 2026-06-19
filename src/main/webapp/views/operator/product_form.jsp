<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${empty product ? '新增商品' : '编辑商品'}"/> - 共享农庄运营后台</title>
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
            --earth-light: #6B4F3A; --mist: #EAF0E4; --danger: #C0392B;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'DM Sans', 'Noto Serif SC', sans-serif; background: var(--cream); color: var(--earth); min-height: 100vh; display: flex; flex-direction: column; }
        body::before { content: ''; position: fixed; inset: 0; background: radial-gradient(ellipse at 80% 5%, rgba(123,160,91,0.08) 0%, transparent 50%); pointer-events: none; z-index: 0; }
        .navbar-farm { background: rgba(253,253,245,0.92); backdrop-filter: blur(12px); border-bottom: 1px solid rgba(45,90,39,0.1); padding: 0 2rem; height: 72px; position: relative; z-index: 10; }
        .navbar-farm .navbar-brand { font-family: 'Cormorant Garamond', serif; font-size: 1.7rem; font-weight: 600; color: var(--forest) !important; display: flex; align-items: center; gap: 0.5rem; }
        .brand-icon { width: 36px; height: 36px; background: var(--forest); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; }
        .navbar-farm .nav-links a { color: var(--earth-light) !important; font-size: 0.88rem; font-weight: 500; padding: 0.4rem 1.2rem; border-radius: 100px; text-decoration: none; transition: all 0.25s; }
        .navbar-farm .nav-links a:hover { color: var(--forest) !important; background: rgba(45,90,39,0.06); }
        .user-badge { display: flex; align-items: center; gap: 0.5rem; background: var(--mist); border-radius: 100px; padding: 0.35rem 1rem; font-size: 0.85rem; color: var(--forest-mid); font-weight: 500; }
        .role-tag { background: var(--forest); color: white; border-radius: 100px; padding: 0.1rem 0.5rem; font-size: 0.7rem; text-transform: uppercase; }
        .main-wrapper { flex: 1; max-width: 980px; width: 100%; margin: 0 auto; padding: 2rem 1.5rem; position: relative; z-index: 1; }
        .page-title { font-family: 'Cormorant Garamond', serif; font-size: 1.8rem; font-weight: 600; color: var(--forest); margin-bottom: 0.3rem; }
        .page-subtitle { color: var(--earth-light); font-size: 0.88rem; margin-bottom: 1.5rem; }
        .form-card { background: white; border-radius: 16px; box-shadow: 0 2px 8px rgba(45,90,39,0.06); padding: 2rem; }
        .form-label-farm { font-size: 0.85rem; font-weight: 500; color: var(--earth); margin-bottom: 0.4rem; display: block; }
        .form-label-farm .req { color: var(--danger); margin-left: 0.2rem; }
        .form-control-farm { width: 100%; border: 1.5px solid rgba(45,90,39,0.15); border-radius: 10px; padding: 0.55rem 1rem; font-size: 0.9rem; transition: border-color 0.2s; background: white; }
        .form-control-farm:focus { border-color: var(--forest-mid); box-shadow: none; outline: none; }
        textarea.form-control-farm { min-height: 90px; resize: vertical; }
        .row-fields { display: grid; grid-template-columns: repeat(2, 1fr); gap: 1rem 1.25rem; }
        @media (max-width: 640px) { .row-fields { grid-template-columns: 1fr; } }
        .btn-farm { background: var(--forest); color: white; border: none; border-radius: 100px; padding: 0.55rem 1.6rem; font-size: 0.88rem; font-weight: 500; transition: all 0.25s; }
        .btn-farm:hover { background: var(--forest-deep); color: white; }
        .btn-outline-farm { background: transparent; color: var(--forest); border: 1.5px solid var(--forest); border-radius: 100px; padding: 0.55rem 1.6rem; font-size: 0.88rem; font-weight: 500; }
        .btn-outline-farm:hover { background: var(--forest); color: white; }
        .form-actions { display: flex; gap: 0.75rem; margin-top: 1.5rem; justify-content: flex-end; }
        .alert-farm { border-radius: 12px; padding: 0.85rem 1.2rem; font-size: 0.88rem; display: flex; align-items: center; gap: 0.6rem; margin-bottom: 1.25rem; }
        .alert-farm.alert-danger { background: #FDEDEC; border: 1px solid rgba(192,57,43,0.2); }
        .footer-farm { background: var(--cream-warm); border-top: 1px solid rgba(45,90,39,0.08); padding: 1.2rem 2rem; text-align: center; color: var(--earth-light); font-size: 0.8rem; }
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
                <i class="bi bi-box-arrow-right me-1"></i>退出            </a>
        </div>
    </div>
</nav>

<div class="main-wrapper">
    <h1 class="page-title"><c:out value="${empty product ? '新增商品' : '编辑商品'}"/></h1>
    <p class="page-subtitle">
        <a href="${pageContext.request.contextPath}/operator/product/manage" style="color: var(--forest-mid); text-decoration: none;">
            <i class="bi bi-chevron-left"></i> 返回商品列表
        </a>
    </p>

    <c:if test="${not empty errorMsg}">
        <div class="alert alert-farm alert-danger">
            <i class="bi bi-exclamation-circle"></i><c:out value="${errorMsg}"/>
        </div>
    </c:if>

    <div class="form-card">
        <form method="post" action="${pageContext.request.contextPath}/operator/product/manage" onsubmit="var n=this.querySelector('[name=productName]').value.trim(); var p=this.querySelector('[name=price]').value; if(!n){alert('请填写商品名称'); return false;} if(p && isNaN(parseFloat(p))){alert('价格必须是数字'); return false;} return confirm('确定保存该商品信息？');">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="action" value="${empty product ? 'add' : 'update'}">
            <c:if test="${not empty product}">
                <input type="hidden" name="productId" value="<c:out value="${product.productId}"/>">
            </c:if>

            <div class="row-fields">
                <div>
                    <label class="form-label-farm">商品名称<span class="req">*</span></label>
                    <input type="text" name="productName" class="form-control-farm" required maxlength="100"
                           value="<c:out value='${empty product ? "" : product.productName}'/>">
                </div>
                <div>
                    <label class="form-label-farm">分类</label>
                    <input type="text" name="category" class="form-control-farm" maxlength="50" placeholder="如：蔬菜 / 水果 / 谷物"
                           value="<c:out value='${empty product ? "" : product.category}'/>">
                </div>
                <div>
                    <label class="form-label-farm">价格 (元)<span class="req">*</span></label>
                    <input type="number" name="price" class="form-control-farm" step="0.01" min="0" required
                           value="<c:out value='${empty product ? "" : product.price}'/>">
                </div>
                <div>
                    <label class="form-label-farm">单位</label>
                    <input type="text" name="unit" class="form-control-farm" maxlength="20" placeholder="如：斤 / 箱 / kg"
                           value="<c:out value='${empty product ? "" : product.unit}'/>">
                </div>
                <div>
                    <label class="form-label-farm">库存</label>
                    <input type="number" name="stock" class="form-control-farm" min="0" step="1"
                           value="<c:out value='${empty product ? 0 : product.stock}'/>">
                </div>
                <div>
                    <label class="form-label-farm">产地</label>
                    <input type="text" name="origin" class="form-control-farm" maxlength="100"
                           value="<c:out value='${empty product ? "" : product.origin}'/>">
                </div>
                <div>
                    <label class="form-label-farm">有机认证</label>
                    <input type="text" name="organicCert" class="form-control-farm" maxlength="50" placeholder="如：有机认证 / 认证编号"
                           value="<c:out value='${empty product ? "" : product.organicCert}'/>">
                </div>
                <div>
                    <label class="form-label-farm">图片 URL</label>
                    <input type="text" name="imageUrl" class="form-control-farm" maxlength="500" placeholder="https://..."
                           value="<c:out value='${empty product ? "" : product.imageUrl}'/>">
                </div>
                <div>
                    <label class="form-label-farm">上架状态</label>
                    <select name="status" class="form-control-farm">
                        <option value="上架中" ${empty product || product.status == '上架中' ? 'selected' : ''}>上架中</option>
                        <option value="已下架" ${not empty product && product.status == '已下架' ? 'selected' : ''}>已下架</option>
                    </select>
                </div>
            </div>

            <div style="margin-top: 1.25rem;">
                <label class="form-label-farm">商品描述</label>
                <textarea name="description" class="form-control-farm" maxlength="500" placeholder="简要介绍商品特点、产地故事、储存方式等"><c:out value='${empty product ? "" : product.description}'/></textarea>
            </div>

            <div class="form-actions">
                <a href="${pageContext.request.contextPath}/operator/product/manage" class="btn btn-outline-farm">取消</a>
                <button type="submit" class="btn btn-farm">
                    <i class="bi bi-check2 me-1"></i>保存
                </button>
            </div>
        </form>
    </div>
</div>

<footer class="footer-farm">
    <p style="color: var(--forest-mid); font-weight: 500; margin-bottom: 0.2rem;">© 2026 共享农庄平台</p>
    <p>有机种植 · 全程溯源 · 新鲜直达</p>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
