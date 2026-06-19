<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="backOfficeRoles" value="admin,superadmin,operator"/>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>浏览地块 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #FEFAE0;
      color: #333;
      min-height: 100vh;
    }
    nav {
      position: sticky; top: 0; z-index: 1000;
      background: #2D6A4F; height: 64px;
      display: flex; align-items: center; justify-content: space-between;
      padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15);
    }
    nav .logo { font-size: 20px; font-weight: 700; color: #fff; }
    nav .logo i { margin-right: 6px; }
    nav .nav-links { display: flex; gap: 28px; list-style: none; }
    nav .nav-links a {
      color: rgba(255,255,255,0.85); text-decoration: none;
      font-size: 15px; font-weight: 500; transition: color 0.2s;
    }
    nav .nav-links a:hover { color: #fff; }
    nav .nav-links a.active { color: #fff; font-weight: 700; border-bottom: 2px solid #FFD60A; padding-bottom: 4px; }
    /* #59 汉堡菜单（默认隐藏，<=768px 显示） */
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
      nav { padding: 0 16px; }
      .menu-toggle { display: inline-block; }
      nav .nav-links {
        display: none;
        position: absolute;
        top: 64px;
        left: 0;
        right: 0;
        background: #2D6A4F;
        flex-direction: column;
        gap: 0;
        padding: 8px 0;
        box-shadow: 0 4px 12px rgba(0,0,0,0.2);
        z-index: 999;
      }
      nav .nav-links.open { display: flex; }
      nav .nav-links li { width: 100%; }
      nav .nav-links a {
        display: block;
        padding: 12px 24px;
        border-bottom: 1px solid rgba(255,255,255,0.08);
      }
      nav .nav-links a.active { border-bottom: 1px solid rgba(255,255,255,0.2); }
    }
    .container { max-width: 1200px; margin: 0 auto; padding: 32px 24px; }
    h2 { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    h2 i { margin-right: 10px; }
    .filter-bar {
      background: #fff; border-radius: 16px; padding: 20px 24px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); margin-bottom: 28px;
    }
    .filter-row {
      display: flex; flex-wrap: wrap; align-items: flex-end; gap: 16px;
    }
    .filter-group { display: flex; flex-direction: column; gap: 6px; }
    .filter-group label { font-size: 13px; font-weight: 600; color: #666; }
    .filter-group select, .filter-group input {
      padding: 9px 14px; border: 1px solid #ddd; border-radius: 10px;
      font-size: 14px; background: #fafafa; font-family: inherit;
      min-width: 130px; transition: border-color 0.2s;
    }
    .filter-group select:focus, .filter-group input:focus {
      outline: none; border-color: #2D6A4F;
    }
    .btn-primary {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; border: none; padding: 10px 28px;
      border-radius: 10px; font-size: 14px; font-weight: 600;
      cursor: pointer; transition: transform 0.2s, box-shadow 0.2s;
      text-decoration: none; display: inline-block; font-family: inherit;
    }
    .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    .card-grid {
      display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px;
    }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06); overflow: hidden;
      transition: transform 0.25s, box-shadow 0.25s;
      display: flex; flex-direction: column;
    }
    .card:hover { transform: translateY(-6px); box-shadow: 0 8px 30px rgba(0,0,0,0.10); }
    .card-icon {
      background: #D8F3DC; height: 110px; display: flex;
      align-items: center; justify-content: center; font-size: 40px;
      color: #2D6A4F;
    }
    .card-body { padding: 20px 22px; display: flex; flex-direction: column; gap: 10px; flex: 1; }
    .card-body h3 { font-size: 18px; color: #2D6A4F; }
    .card-body .info-row {
      font-size: 14px; color: #666; display: flex; align-items: center; gap: 8px;
    }
    .card-body .info-row i { width: 16px; color: #2D6A4F; text-align: center; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .price { color: #D8A48F; font-size: 22px; font-weight: 700; }
    .card-footer { padding: 16px 22px; border-top: 1px solid #f0f0f0; }
    .btn-select {
      display: block; text-align: center;
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; text-decoration: none; padding: 10px 0;
      border-radius: 10px; font-size: 14px; font-weight: 600;
      transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-select:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    .btn-select.disabled {
      background: #ccc; pointer-events: none; cursor: not-allowed;
    }
    .empty-state { text-align: center; padding: 80px 20px; color: #999; }
    .empty-state i { font-size: 56px; display: block; margin-bottom: 16px; color: #ccc; }
    .empty-state p { font-size: 16px; margin-bottom: 12px; }
    .empty-state a { color: #2D6A4F; font-weight: 600; text-decoration: none; }
    .toast {
      position: fixed; top: 80px; right: 30px; z-index: 9999;
      padding: 14px 24px; border-radius: 10px; font-size: 14px;
      font-weight: 500; box-shadow: 0 4px 20px rgba(0,0,0,0.15);
      display: none; animation: slideIn 0.3s ease; max-width: 380px;
    }
    .toast-success { background: #D4EDDA; color: #155724; border-left: 4px solid #28a745; }
    .toast-error { background: #F8D7DA; color: #721C24; border-left: 4px solid #dc3545; }
    @keyframes slideIn { from { transform: translateX(100px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
    .modal-mask {
      position: fixed; inset: 0; background: rgba(0,0,0,0.45);
      display: none; align-items: center; justify-content: center;
      z-index: 2000; padding: 20px;
    }
    .modal-mask.show { display: flex; }
    .modal {
      background: #fff; border-radius: 16px; width: 100%; max-width: 640px;
      max-height: 90vh; overflow-y: auto;
      box-shadow: 0 20px 60px rgba(0,0,0,0.25);
      animation: modalIn 0.2s ease;
    }
    @keyframes modalIn { from { transform: scale(0.95); opacity: 0; } to { transform: scale(1); opacity: 1; } }
    .modal-header {
      display: flex; align-items: center; justify-content: space-between;
      padding: 20px 28px; border-bottom: 1px solid #f0f0f0;
    }
    .modal-header h3 { color: #2D6A4F; font-size: 20px; }
    .modal-close {
      background: none; border: none; font-size: 22px; color: #999;
      cursor: pointer; padding: 4px 10px; border-radius: 6px;
    }
    .modal-close:hover { background: #f5f5f5; color: #333; }
    .modal-body { padding: 24px 28px; }
    .modal-footer {
      padding: 16px 28px; border-top: 1px solid #f0f0f0;
      display: flex; gap: 12px; justify-content: flex-end;
    }
    .modal .form-group { margin-bottom: 16px; }
    .modal .form-group label {
      display: block; font-size: 13px; font-weight: 600; color: #2D6A4F; margin-bottom: 6px;
    }
    .modal .form-group label .required { color: #E74C3C; margin-left: 2px; }
    .modal .form-group input, .modal .form-group select, .modal .form-group textarea {
      width: 100%; padding: 10px 14px; border: 2px solid #E8E8E8;
      border-radius: 10px; font-size: 14px; font-family: inherit; outline: none;
    }
    .modal .form-group input:focus, .modal .form-group select:focus, .modal .form-group textarea:focus {
      border-color: #2D6A4F;
    }
    .modal .form-group textarea { resize: vertical; min-height: 70px; }
    .modal .form-row { display: flex; gap: 14px; }
    .modal .form-row .form-group { flex: 1; }
    .btn-cancel {
      background: #fff; color: #666; border: 2px solid #ddd;
      padding: 10px 22px; border-radius: 10px; font-size: 14px; font-weight: 600;
      cursor: pointer; font-family: inherit;
    }
    .btn-cancel:hover { background: #f5f5f5; }
    .new-card-highlight { animation: highlightIn 1.2s ease; }
    @keyframes highlightIn { 0% { box-shadow: 0 0 0 4px #FFD60A; } 100% { box-shadow: 0 2px 12px rgba(0,0,0,0.06); } }
    @media (max-width: 900px) { .card-grid { grid-template-columns: repeat(2, 1fr); } }
    @media (max-width: 600px) { .card-grid { grid-template-columns: 1fr; } .filter-row { flex-direction: column; } }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <button type="button" class="menu-toggle" aria-label="菜单" onclick="toggleMenu(this)">☰</button>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots" class="active">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
</nav>

<div class="container">
  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:24px;">
    <h2 style="margin-bottom:0;"><i class="fas fa-map-marked-alt"></i> 地块列表</h2>
    <c:if test="${fn:contains(backOfficeRoles, sessionScope.role)}">
      <button type="button" class="btn-primary" onclick="openAddPlotModal()">
        <i class="fas fa-plus"></i> 添加地块
      </button>
    </c:if>
  </div>

  <div class="filter-bar">
    <form action="${pageContext.request.contextPath}/farming/plots" method="get">
      <div class="filter-row">
        <div class="filter-group">
          <label>土壤类型</label>
          <select name="soilType">
            <option value="">全部</option>
            <option value="沙土" <c:out value="${soilType == '沙土' ? 'selected' : ''}"/>>沙土</option>
            <option value="壤土" <c:out value="${soilType == '壤土' ? 'selected' : ''}"/>>壤土</option>
            <option value="黏土" <c:out value="${soilType == '黏土' ? 'selected' : ''}"/>>黏土</option>
            <option value="红壤" <c:out value="${soilType == '红壤' ? 'selected' : ''}"/>>红壤</option>
          </select>
        </div>
        <div class="filter-group">
          <label>最小面积 (亩)</label>
          <input type="number" name="minArea" step="0.1" placeholder="最小面积" value="<c:out value="${minArea}"/>">
        </div>
        <div class="filter-group">
          <label>最大面积 (亩)</label>
          <input type="number" name="maxArea" step="0.1" placeholder="最大面积" value="<c:out value="${maxArea}"/>">
        </div>
        <div class="filter-group">
          <label>排序方式</label>
          <select name="sortBy">
            <option value="">默认</option>
            <option value="area_asc" <c:out value="${sortBy == 'area_asc' ? 'selected' : ''}"/>>面积升序</option>
            <option value="area_desc" <c:out value="${sortBy == 'area_desc' ? 'selected' : ''}"/>>面积降序</option>
            <option value="rent_asc" <c:out value="${sortBy == 'rent_asc' ? 'selected' : ''}"/>>租金升序</option>
            <option value="rent_desc" <c:out value="${sortBy == 'rent_desc' ? 'selected' : ''}"/>>租金降序</option>
          </select>
        </div>
        <div class="filter-group" style="justify-content: flex-end;">
          <label>&nbsp;</label>
          <button type="submit" class="btn-primary"><i class="fas fa-search"></i> 搜索</button>
        </div>
      </div>
    </form>
  </div>

  <c:choose>
    <c:when test="${not empty plotList}">
      <div class="card-grid" id="cardGrid">
        <c:forEach var="plot" items="${plotList}">
          <div class="card">
            <div class="card-icon">
              <i class="fa-solid fa-mountain-sun"></i>
            </div>
            <div class="card-body">
              <h3><c:out value="${plot.plotName}"/></h3>
              <div class="info-row">
                <i class="fas fa-map-marker-alt"></i> <c:out value="${plot.location}"/>
              </div>
              <div class="info-row">
                <i class="fas fa-arrows-alt"></i> <c:out value="${plot.area}"/> 亩
              </div>
              <div class="info-row">
                <i class="fas fa-mound"></i>
                <span class="badge badge-blue"><c:out value="${plot.soilType}"/></span>
              </div>
              <div class="info-row">
                <i class="fas fa-tools"></i>
                <c:choose>
                  <c:when test="${not empty plot.facilities}"><c:out value="${plot.facilities}"/></c:when>
                  <c:otherwise>基础灌溉设施</c:otherwise>
                </c:choose>
              </div>
              <div class="info-row">
                <i class="fas fa-yen-sign"></i>
                <span class="price"><c:out value="${plot.rentPrice}"/> <small style="font-size:13px;font-weight:400;color:#999;">元/亩/季</small></span>
              </div>
              <div>
                <c:choose>
                  <c:when test="${plot.status == '空闲'}">
                    <span class="badge badge-green">空闲</span>
                  </c:when>
                  <c:when test="${plot.status == '占用'}">
                    <span class="badge badge-red">占用</span>
                  </c:when>
                  <c:otherwise>
                    <span class="badge badge-yellow"><c:out value="${plot.status}"/></span>
                  </c:otherwise>
                </c:choose>
              </div>
            </div>
            <div class="card-footer">
              <c:choose>
                <c:when test="${plot.status == '空闲'}">
                  <a href="${pageContext.request.contextPath}/farming/apply?plotId=<c:out value="${plot.plotId}"/>" class="btn-select">
                    立即选种 <i class="fas fa-arrow-right"></i>
                  </a>
                </c:when>
                <c:otherwise>
                  <span class="btn-select disabled">暂不可选</span>
                </c:otherwise>
              </c:choose>
            </div>
          </div>
        </c:forEach>
      </div>
    </c:when>
    <c:otherwise>
      <div class="empty-state" id="emptyState">
        <i class="fas fa-search"></i>
        <p>当前没有可用地块</p>
        <a href="${pageContext.request.contextPath}/farming/plots"><i class="fas fa-redo"></i> 刷新</a>
      </div>
    </c:otherwise>
  </c:choose>
</div>

<c:if test="${sessionScope.role == 'admin'}">
<div class="modal-mask" id="addPlotModal">
  <div class="modal">
    <div class="modal-header">
      <h3><i class="fas fa-plus-circle"></i> 添加地块</h3>
      <button type="button" class="modal-close" onclick="closeAddPlotModal()">&times;</button>
    </div>
    <form id="addPlotForm" onsubmit="return submitAddPlot(event)">
      <div class="modal-body">
        <div class="form-group">
          <label>地块名称 <span class="required">*</span></label>
          <input type="text" name="plotName" required>
        </div>
        <div class="form-group">
          <label>位置 <span class="required">*</span></label>
          <input type="text" name="location" required>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>面积（亩） <span class="required">*</span></label>
            <input type="number" name="area" step="0.01" min="0.01" required>
          </div>
          <div class="form-group">
            <label>租金（元/亩/季） <span class="required">*</span></label>
            <input type="number" name="rentPrice" step="0.01" min="0" required>
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>土壤类型 <span class="required">*</span></label>
            <select name="soilType" required>
              <option value="">请选择</option>
              <option value="沙土">沙土</option>
              <option value="壤土">壤土</option>
              <option value="黏土">黏土</option>
              <option value="红壤">红壤</option>
            </select>
          </div>
          <div class="form-group">
            <label>状态</label>
            <select name="status">
              <option value="空闲">空闲</option>
              <option value="占用">占用</option>
            </select>
          </div>
        </div>
        <div class="form-group">
          <label>设施</label>
          <textarea name="facilities" placeholder="如：灌溉系统、温室大棚、农机具"></textarea>
        </div>
        <div class="form-group">
          <label>农场编号 <span class="required">*</span></label>
          <input type="number" name="farmId" min="1" required>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn-cancel" onclick="closeAddPlotModal()">取消</button>
        <button type="submit" class="btn-primary" id="addPlotSubmitBtn">添加</button>
      </div>
    </form>
  </div>
</div>
</c:if>

<script>
// #59 汉堡菜单切换
function toggleMenu(btn) {
  var nav = btn ? btn.nextElementSibling : null;
  if (nav && nav.classList.contains('nav-links')) {
    nav.classList.toggle('open');
  } else {
    // 兼容 .menu-links 选择器（其他文件用）
    var ml = document.querySelector('.menu-links');
    if (ml) ml.classList.toggle('open');
  }
}

var toast = document.createElement('div');
toast.className = 'toast';
document.body.appendChild(toast);

function showToast(msg, type) {
  if (!msg) return;
  toast.textContent = msg;
  toast.className = 'toast toast-' + type;
  toast.style.display = 'block';
  setTimeout(function() { toast.style.display = 'none'; }, 3500);
}

<c:if test="${not empty successMsg}">
showToast('<c:out value="${successMsg}"/>', 'success');
</c:if>
<c:if test="${not empty errorMsg}">
showToast('<c:out value="${errorMsg}"/>', 'error');
</c:if>

function openAddPlotModal() {
  var m = document.getElementById('addPlotModal');
  if (m) m.classList.add('show');
}
function closeAddPlotModal() {
  var m = document.getElementById('addPlotModal');
  if (m) m.classList.remove('show');
  var f = document.getElementById('addPlotForm');
  if (f) f.reset();
  var btn = document.getElementById('addPlotSubmitBtn');
  if (btn) { btn.disabled = false; btn.textContent = '添加'; }
}
function escHtml(s) {
  if (s == null) return '';
  return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')
                  .replace(/"/g,'&quot;').replace(/'/g,'&#39;');
}
function statusBadge(s) {
  if (s === '空闲') return '<span class="badge badge-green">空闲</span>';
  if (s === '占用') return '<span class="badge badge-red">占用</span>';
  return '<span class="badge badge-yellow">' + escHtml(s || '') + '</span>';
}
function buildCardHtml(p) {
  var ctx = document.body.getAttribute('data-ctx') || '';
  var fac = p.facilities && p.facilities.length ? escHtml(p.facilities) : '基础灌溉设施';
  var footer = p.status === '空闲'
    ? '<a href="' + ctx + '/farming/apply?plotId=' + p.plotId + '" class="btn-select">立即选种 <i class="fas fa-arrow-right"></i></a>'
    : '<span class="btn-select disabled">暂不可选</span>';
  return ''
    + '<div class="card new-card-highlight">'
    +   '<div class="card-icon"><i class="fa-solid fa-mountain-sun"></i></div>'
    +   '<div class="card-body">'
    +     '<h3>' + escHtml(p.plotName) + '</h3>'
    +     '<div class="info-row"><i class="fas fa-map-marker-alt"></i> ' + escHtml(p.location) + '</div>'
    +     '<div class="info-row"><i class="fas fa-arrows-alt"></i> ' + p.area + ' 亩</div>'
    +     '<div class="info-row"><i class="fas fa-mound"></i> <span class="badge badge-blue">' + escHtml(p.soilType) + '</span></div>'
    +     '<div class="info-row"><i class="fas fa-tools"></i> ' + fac + '</div>'
    +     '<div class="info-row"><i class="fas fa-yen-sign"></i> '
    +       '<span class="price">' + p.rentPrice + ' <small style="font-size:13px;font-weight:400;color:#999;">元/亩/季</small></span>'
    +     '</div>'
    +     '<div>' + statusBadge(p.status) + '</div>'
    +   '</div>'
    +   '<div class="card-footer">' + footer + '</div>'
    + '</div>';
}
function submitAddPlot(e) {
  e.preventDefault();
  var form = document.getElementById('addPlotForm');
  var btn = document.getElementById('addPlotSubmitBtn');
  var els = form.elements;
  var plotName = els['plotName'].value.trim();
  var location = els['location'].value.trim();
  var area = els['area'].value.trim();
  var rentPrice = els['rentPrice'].value.trim();
  var soilType = els['soilType'].value;
  var status = els['status'].value;
  var facilities = els['facilities'].value;
  var farmId = els['farmId'].value.trim();

  if (!plotName) { showToast('请输入地块名称', 'error'); els['plotName'].focus(); return false; }
  if (!location) { showToast('请输入位置', 'error'); els['location'].focus(); return false; }
  if (!area) { showToast('请输入面积', 'error'); els['area'].focus(); return false; }
  if (!rentPrice) { showToast('请输入租金', 'error'); els['rentPrice'].focus(); return false; }
  if (!soilType) { showToast('请选择土壤类型', 'error'); els['soilType'].focus(); return false; }
  if (!farmId) { showToast('请输入农场编号', 'error'); els['farmId'].focus(); return false; }

  var params = new URLSearchParams();
  params.set('plotName', plotName);
  params.set('location', location);
  params.set('area', area);
  params.set('rentPrice', rentPrice);
  params.set('soilType', soilType);
  params.set('status', status);
  params.set('facilities', facilities);
  params.set('farmId', farmId);

  btn.disabled = true;
  btn.textContent = '添加中...';
  fetch('${pageContext.request.contextPath}/farming/plot/add', {
    method: 'POST',
    headers: {
      'X-Requested-With': 'XMLHttpRequest',
      'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'
    },
    body: params.toString()
  }).then(function(r){ return r.json().then(function(j){ return {ok:r.ok, status:r.status, json:j}; }); })
    .then(function(res){
      if (res.json && res.json.success) {
        var grid = document.getElementById('cardGrid');
        var empty = document.getElementById('emptyState');
        if (empty && empty.parentNode) empty.parentNode.removeChild(empty);
        var newCard = buildCardHtml(res.json.plot);
        if (grid) {
          grid.insertAdjacentHTML('afterbegin', newCard);
        } else {
          var container = document.querySelector('.container');
          var div = document.createElement('div');
          div.className = 'card-grid';
          div.id = 'cardGrid';
          div.innerHTML = newCard;
          container.appendChild(div);
        }
        showToast('添加成功：' + res.json.plot.plotName, 'success');
        closeAddPlotModal();
      } else {
        showToast((res.json && res.json.error) ? res.json.error : ('添加失败 (HTTP ' + res.status + ')'), 'error');
        btn.disabled = false;
        btn.textContent = '添加';
      }
    }).catch(function(err){
      showToast('网络错误：' + err.message, 'error');
      btn.disabled = false;
      btn.textContent = '添加';
    });
  return false;
}
document.addEventListener('keydown', function(e){
  if (e.key === 'Escape') closeAddPlotModal();
});
var modalMask = document.getElementById('addPlotModal');
if (modalMask) {
  modalMask.addEventListener('click', function(e){
    if (e.target === modalMask) closeAddPlotModal();
  });
}
</script>
</body>
</html>
