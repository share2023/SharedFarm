<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="sf" uri="https://sharedfarm.com/tags/sharedfarm-fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>农场认养 - 共享农庄</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
            background-color: #FEFAE0;
            color: #333;
            min-height: 100vh;
        }
        /* Nav */
        .navbar {
            background: #2D6A4F;
            height: 64px;
            position: sticky;
            top: 0;
            z-index: 1000;
            display: flex;
            align-items: center;
            padding: 0 40px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
        }
        .navbar a {
            color: #fff;
            text-decoration: none;
            margin-right: 28px;
            font-size: 15px;
            font-weight: 500;
            transition: opacity 0.2s;
        }
        .navbar a:hover { opacity: 0.8; }
        .navbar a.active { border-bottom: 2px solid #D8F3DC; padding-bottom: 4px; }
        /* #59 汉堡按钮（仅 <=768px 显示） */
        .menu-toggle {
            display: none;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.2);
            color: #fff;
            font-size: 18px;
            padding: 6px 12px;
            border-radius: 8px;
            cursor: pointer;
            margin-left: auto;
        }
        .menu-toggle:hover { background: rgba(255,255,255,0.2); }
        @media (max-width: 768px) {
            .menu-toggle { display: inline-block; }
            .menu-links { display: none; flex-direction: column; gap: 0; }
            .menu-links.open { display: flex; }
            .menu-links a { padding: 12px 24px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        }
        .container { max-width: 1140px; margin: 0 auto; padding: 30px 20px 40px; }
        h2 { color: #2D6A4F; margin-bottom: 24px; font-size: 24px; }
        h2 i { margin-right: 8px; }
        /* Card grid */
        .adopt-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 22px;
        }
        .adopt-card {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            padding: 26px;
            display: flex;
            flex-direction: column;
            transition: transform 0.25s, box-shadow 0.25s;
        }
        .adopt-card:hover { transform: translateY(-3px); box-shadow: 0 6px 22px rgba(0,0,0,0.10); }
        .adopt-card h3 { font-size: 18px; color: #2D6A4F; margin-bottom: 10px; }
        .adopt-card h3 i { margin-right: 6px; }
        /* Badges */
        .badge { display: inline-block; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; }
        .badge-green { background: #D4EDDA; color: #155724; }
        .badge-warning { background: #FFF3CD; color: #856404; }
        .badge-danger { background: #F8D7DA; color: #721C24; }
        .badge-info { background: #D1ECF1; color: #0C5460; }
        /* Price */
        .price { color: #D8A48F; font-weight: 700; }
        .price-big { font-size: 26px; color: #D8A48F; font-weight: 700; margin: 10px 0 4px; }
        .price-unit { font-size: 13px; color: #999; margin-bottom: 8px; }
        .stock-text { font-size: 13px; color: #888; margin-bottom: 10px; }
        .desc-text {
            font-size: 13px; color: #999;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            margin-bottom: 16px;
            line-height: 1.5;
            flex: 1;
        }
        /* Form elements */
        .adopt-form { margin-top: auto; }
        .form-row { margin-bottom: 12px; }
        .form-label { display: block; font-size: 13px; font-weight: 600; color: #555; margin-bottom: 4px; }
        .qty-input {
            width: 100%;
            padding: 10px 12px;
            border: 2px solid #e0e0e0;
            border-radius: 10px;
            font-size: 14px;
            outline: none;
            transition: border-color 0.2s;
        }
        .qty-input:focus { border-color: #2D6A4F; }
        .total-preview { font-size: 15px; font-weight: 700; color: #D8A48F; margin-bottom: 8px; min-height: 22px; }
        /* Buttons */
        .btn {
            display: inline-block;
            padding: 12px 28px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            border: none;
            transition: transform 0.2s, box-shadow 0.2s;
            width: 100%;
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 14px rgba(0,0,0,0.12); }
        .btn-primary { background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; }
        .btn-disabled {
            background: #ccc;
            color: #999;
            cursor: not-allowed;
            pointer-events: none;
        }
        /* Toast */
        .toast {
            position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%);
            background: #2D6A4F; color: #fff; padding: 14px 32px; border-radius: 10px;
            font-size: 14px; font-weight: 600; z-index: 9999; opacity: 0; transition: opacity 0.4s;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }
        .toast.show { opacity: 1; }
        .toast.error { background: #c0392b; }
        .empty-state { text-align: center; padding: 60px 20px; color: #999; }
        .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #95D5B2; }
        .empty-state p { font-size: 16px; }
        @media (max-width: 900px) {
            .adopt-grid { grid-template-columns: repeat(2, 1fr); }
            .navbar { padding: 0 16px; flex-wrap: wrap; }
            .navbar a { font-size: 13px; margin-right: 12px; }
            .container { padding: 20px 12px; }
        }
        @media (max-width: 560px) {
            .adopt-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <!-- Nav -->
    <nav class="navbar">
        <button type="button" class="menu-toggle" aria-label="菜单" onclick="toggleMenu(this)">☰</button>
        <div class="menu-links">
            <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
            <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
            <a href="${pageContext.request.contextPath}/farming/adoption/list" class="active">农场认养</a>
            <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
            <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
        </div>
    </nav>

    <div class="container">
        <h2><i class="fas fa-hand-holding-heart"></i> 认养资源</h2>

        <c:choose>
            <c:when test="${not empty resourceList}">
                <div class="adopt-grid">
                    <c:forEach var="r" items="${resourceList}">
                        <div class="adopt-card">
                            <c:set var="resIcon" value="fa-leaf"/>
                            <c:if test="${r.resourceType == '果树'}"><c:set var="resIcon" value="fa-tree"/></c:if>
                            <c:if test="${r.resourceType == '禽蛋'}"><c:set var="resIcon" value="fa-egg"/></c:if>
                            <h3><i class="fas <c:out value="${resIcon}"/>"></i> <c:out value="${r.resourceName}"/></h3>
                            <div>
                                <span class="badge badge-green"><c:out value="${r.resourceType}"/></span>
                            </div>
                            <div class="price-big">&yen;<fmt:formatNumber value="${r.price}" pattern="#,##0.00"/></div>
                            <div class="price-unit">/ 单位</div>
                            <div class="stock-text">库存: <c:out value="${r.stock}"/> 单位</div>
                            <p class="desc-text"><c:out value="${r.description}"/></p>
                            <c:choose>
                                <c:when test="${r.stock > 0}">
                                    <form class="adopt-form"
                                          method="post"
                                          action="${pageContext.request.contextPath}/farming/adoption/apply"
                                          data-price="<c:out value='${r.price}'/>"
                                          data-resource-name="<c:out value='${r.resourceName}'/>"
                                          onsubmit="return confirmAdopt(this)">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                                        <input type="hidden" name="resourceId" value="<c:out value="${r.resourceId}"/>">
                                        <div class="form-row">
                                            <label class="form-label">数量</label>
                                            <input type="number" name="quantity" class="qty-input" min="1" max="<c:out value="${r.stock}"/>" value="1" oninput="updateTotal(this, <c:out value="${r.price}"/>)" required>
                                        </div>
                                        <div class="total-preview" id="total-<c:out value="${r.resourceId}"/>">
                                            合计: &yen;<fmt:formatNumber value="${r.price}" pattern="#,##0.00"/>
                                        </div>
                                        <button type="submit" class="btn btn-primary">
                                            <i class="fas fa-heart"></i> 立即认养
                                        </button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <button class="btn btn-disabled" disabled>已售罄</button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <i class="fas fa-hand-holding-heart"></i>
                    <p>暂无可认养资源</p>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Toast -->
    <div class="toast" id="toast"></div>
    <script>
        // #59 汉堡菜单切换
        function toggleMenu(btn) {
            var nav = btn ? btn.nextElementSibling : null;
            if (nav && (nav.classList.contains('menu-links') || nav.classList.contains('nav-links'))) {
                nav.classList.toggle('open');
            } else {
                var ml = document.querySelector('.menu-links');
                if (ml) ml.classList.toggle('open');
            }
        }
        function updateTotal(input, price) {
            var qty = parseInt(input.value) || 1;
            var max = parseInt(input.max);
            if (qty < 1) qty = 1;
            if (qty > max) qty = max;
            input.value = qty;
            var total = price * qty;
            var resourceId = input.closest('.adopt-form').querySelector('input[name="resourceId"]').value;
            var el = document.getElementById('total-' + resourceId);
            if (el) {
                el.textContent = '合计: ¥' + total.toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            }
        }

        function confirmAdopt(form) {
            // qty: read from the form's quantity input
            var qtyInput = form.querySelector('input[name="quantity"]');
            var qty = qtyInput ? parseInt(qtyInput.value, 10) : 1;
            if (!Number.isFinite(qty) || qty < 1) {
                alert('请输入有效的数量');
                return false;
            }
            // price + resource name: from data attributes
            var price = parseFloat(form.dataset.price);
            var resourceName = form.dataset.resourceName || '';
            if (!Number.isFinite(price) || price < 0) {
                alert('价格数据异常');
                return false;
            }
            var total = (price * qty).toFixed(2);
            return confirm('确定认养 ' + resourceName + ' 数量 ' + qty + '，合计 ¥' + total + ' 吗？');
        }

        function showToast(msg, isError) {
            var t = document.getElementById('toast');
            t.textContent = msg;
            t.className = 'toast' + (isError ? ' error' : '');
            t.classList.add('show');
            setTimeout(function() { t.classList.remove('show'); }, 3000);
        }
    </script>
</body>
</html>
