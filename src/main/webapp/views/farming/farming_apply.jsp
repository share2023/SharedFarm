<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>耕种申请 - 共享农庄</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
      background: #FEFAE0; color: #333; min-height: 100vh;
    }
    nav {
      position: sticky; top: 0; z-index: 1000;
      background: #2D6A4F; height: 64px;
      display: flex; align-items: center; justify-content: space-between;
      padding: 0 40px; box-shadow: 0 2px 8px rgba(0,0,0,0.15);
    }
    nav .logo { font-size: 20px; font-weight: 700; color: #fff; }
    nav .nav-links { display: flex; gap: 28px; list-style: none; }
    nav .nav-links a {
      color: rgba(255,255,255,0.85); text-decoration: none;
      font-size: 15px; font-weight: 500; transition: color 0.2s;
    }
    nav .nav-links a:hover { color: #fff; }
    .container { max-width: 1000px; margin: 0 auto; padding: 32px 24px; }
    h2 { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    h2 i { margin-right: 10px; }
    .card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 24px 28px; margin-bottom: 24px;
      transition: transform 0.25s, box-shadow 0.25s;
    }
    .card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    .card h3 { font-size: 18px; color: #2D6A4F; margin-bottom: 16px; }
    .card h3 i { margin-right: 8px; }
    .plot-summary {
      background: #D8F3DC; border-radius: 16px; padding: 20px 28px;
      display: flex; flex-wrap: wrap; gap: 32px; align-items: center;
      margin-bottom: 24px;
    }
    .plot-summary .item { display: flex; align-items: center; gap: 10px; font-size: 15px; }
    .plot-summary .item i { color: #2D6A4F; font-size: 18px; }
    .plot-summary .item strong { color: #2D6A4F; }
    .price { color: #D8A48F; font-size: 22px; font-weight: 700; }
    .badge {
      display: inline-block; padding: 4px 16px; border-radius: 20px;
      font-size: 13px; font-weight: 600;
    }
    .badge-green { background: #D4EDDA; color: #155724; }
    .badge-yellow { background: #FFF3CD; color: #856404; }
    .badge-red { background: #F8D7DA; color: #721C24; }
    .badge-blue { background: #D1ECF1; color: #0C5460; }
    .form-group { margin-bottom: 20px; }
    .form-group label { display: block; font-weight: 600; color: #444; margin-bottom: 8px; font-size: 14px; }
    .form-group label .required { color: #dc3545; margin-left: 2px; }
    .radio-group { display: flex; gap: 32px; }
    .radio-group label { display: flex; align-items: center; gap: 8px; font-weight: 500; cursor: pointer; font-size: 15px; }
    .radio-group input[type="radio"] { width: 18px; height: 18px; accent-color: #2D6A4F; }
    .note-box {
      background: #FFF3CD; border-left: 4px solid #ffc107;
      padding: 14px 18px; border-radius: 10px; font-size: 13px;
      color: #856404; margin-top: 12px; display: none; line-height: 1.6;
    }
    .note-box.show { display: block; }
    .crop-row {
      display: flex; align-items: center; flex-wrap: wrap; gap: 14px;
      padding: 14px 18px; border: 1px solid #e8e8e8; border-radius: 12px;
      margin-bottom: 10px; transition: border-color 0.2s, background 0.2s;
    }
    .crop-row:hover { border-color: #2D6A4F; background: #fafffe; }
    .crop-row input[type="checkbox"] { width: 18px; height: 18px; accent-color: #2D6A4F; flex-shrink: 0; }
    .crop-info { flex: 1; min-width: 200px; }
    .crop-info .crop-name { font-weight: 600; font-size: 15px; }
    .crop-info .crop-variety { font-size: 13px; color: #888; margin-left: 8px; }
    .crop-area-input {
      display: none; align-items: center; gap: 8px;
    }
    .crop-area-input.show { display: flex; }
    .crop-area-input input {
      width: 100px; padding: 8px 12px; border: 1px solid #ddd;
      border-radius: 10px; font-size: 14px; font-family: inherit;
    }
    .crop-area-input input:focus { outline: none; border-color: #2D6A4F; }
    .crop-area-input span { font-size: 13px; color: #666; white-space: nowrap; }
    .date-row { display: flex; gap: 24px; flex-wrap: wrap; }
    .date-row .form-group { flex: 1; min-width: 200px; }
    .form-group input[type="date"], .form-group input[type="text"] {
      width: 100%; padding: 10px 14px; border: 1px solid #ddd;
      border-radius: 10px; font-size: 14px; font-family: inherit;
      background: #fafafa; transition: border-color 0.2s;
    }
    .form-group input:focus { outline: none; border-color: #2D6A4F; }
    .validation-note { font-size: 12px; color: #999; margin-top: 6px; }
    .fee-preview {
      background: #FAFAFA; border-radius: 16px; padding: 20px 24px;
      margin-top: 20px;
    }
    .fee-preview h4 { font-size: 16px; color: #2D6A4F; margin-bottom: 14px; }
    .fee-preview h4 i { margin-right: 8px; }
    .fee-row {
      display: flex; justify-content: space-between; align-items: center;
      padding: 8px 0; font-size: 14px; border-bottom: 1px dashed #e8e8e8;
    }
    .fee-row.total { border-bottom: none; font-weight: 700; font-size: 16px; padding-top: 12px; }
    .btn-primary {
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; border: none; padding: 14px 48px;
      border-radius: 10px; font-size: 16px; font-weight: 600;
      cursor: pointer; transition: transform 0.2s, box-shadow 0.2s;
      text-decoration: none; display: inline-block; font-family: inherit;
      width: 100%; text-align: center; margin-top: 20px;
    }
    .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    .error-msg { color: #dc3545; font-size: 13px; margin-top: 4px; display: none; }
    .toast {
      position: fixed; top: 80px; right: 30px; z-index: 9999;
      padding: 14px 24px; border-radius: 10px; font-size: 14px;
      font-weight: 500; box-shadow: 0 4px 20px rgba(0,0,0,0.15);
      display: none; animation: slideIn 0.3s ease; max-width: 380px;
    }
    .toast-success { background: #D4EDDA; color: #155724; border-left: 4px solid #28a745; }
    .toast-error { background: #F8D7DA; color: #721C24; border-left: 4px solid #dc3545; }
    @keyframes slideIn { from { transform: translateX(100px); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
    @media (max-width: 600px) { .date-row { flex-direction: column; } .crop-row { flex-direction: column; align-items: flex-start; } }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
</nav>

<div class="container">
  <h2><i class="fas fa-seedling"></i> 耕种申请</h2>

  <c:if test="${not empty plot}">
    <div class="plot-summary">
      <div class="item">
        <i class="fas fa-map-pin"></i>
        <span>地块：<strong><c:out value="${plot.plotName}"/></strong></span>
      </div>
      <div class="item">
        <i class="fas fa-arrows-alt"></i>
        <span>面积：<strong><c:out value="${plot.area}"/> 亩</strong></span>
      </div>
      <div class="item">
        <i class="fas fa-yen-sign"></i>
        <span>租金：<span class="price"><c:out value="${plot.rentPrice}"/></span> 元/亩/季</span>
      </div>
    </div>
  </c:if>

  <form id="applyForm" action="${pageContext.request.contextPath}/farming/apply" method="post" onsubmit="return validateForm()">
    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
    <c:if test="${not empty plot}">
      <input type="hidden" name="plotId" value="<c:out value="${plot.plotId}"/>">
      <input type="hidden" name="rentPrice" id="rentPrice" value="<c:out value="${plot.rentPrice}"/>">
      <input type="hidden" name="plotArea" id="plotArea" value="<c:out value="${plot.area}"/>">
    </c:if>

    <div class="card">
      <h3><i class="fas fa-cogs"></i> 耕种模式</h3>
      <div class="form-group">
        <div class="radio-group">
          <label>
            <input type="radio" name="farmingMode" value="自种" checked onclick="toggleServiceNote()"> 自种
          </label>
          <label>
            <input type="radio" name="farmingMode" value="托管代种" onclick="toggleServiceNote()"> 托管代种
          </label>
        </div>
      </div>
      <div class="note-box" id="serviceNote">
        <strong><i class="fas fa-info-circle"></i> 托管代种费用说明：</strong><br>
        选择托管代种模式后，农场将提供全程种植管理服务。服务费为租金的 <strong>20%</strong>，
        包含播种、施肥、灌溉、除草、病虫害防治等专业农事操作。您可以随时通过系统查看作物生长状态。
        最终费用 = 租金 + 租金 x 20%（服务费）。
      </div>
    </div>

    <div class="card">
      <h3><i class="fas fa-carrot"></i> 选择作物</h3>
      <c:choose>
        <c:when test="${not empty cropList}">
          <c:forEach items="${cropList}" var="crop" varStatus="st">
            <div class="crop-row">
              <input type="checkbox" name="cropIds" value="<c:out value="${crop.cropId}"/>"
                     id="crop_<c:out value="${crop.cropId}"/>" onclick="toggleAreaInput(this)">
              <div class="crop-info">
                <span class="crop-name"><c:out value="${crop.cropName}"/></span>
                <span class="crop-variety"><c:out value="${crop.variety}"/></span>
              </div>
              <span class="badge badge-green"><c:out value="${crop.plantSeason}"/></span>
              <span class="badge badge-blue"><c:out value="${crop.organicStandard}"/></span>
              <div class="crop-area-input" id="areaDiv_<c:out value="${crop.cropId}"/>">
                <input type="number" name="areas" step="0.1" min="0.1" disabled
                       id="areaVal_<c:out value="${crop.cropId}"/>" placeholder="面积"
                       onchange="updateFeePreview()" oninput="updateFeePreview()">
                <span>亩</span>
              </div>
            </div>
          </c:forEach>
        </c:when>
        <c:otherwise>
          <p style="color:#999; text-align:center; padding:30px;">暂无可选作物，请先浏览作物目录。</p>
        </c:otherwise>
      </c:choose>
    </div>

    <div class="card">
      <h3><i class="fas fa-calendar-alt"></i> 耕种时间</h3>
      <div class="date-row">
        <div class="form-group">
          <label>开始日期 <span class="required">*</span></label>
          <input type="date" name="startDate" id="startDate" required onchange="validateDates()">
        </div>
        <div class="form-group">
          <label>结束日期 <span class="required">*</span></label>
          <input type="date" name="endDate" id="endDate" required onchange="validateDates()">
        </div>
      </div>
      <p class="validation-note"><i class="fas fa-exclamation-circle"></i> 结束日期必须晚于开始日期</p>
      <p class="error-msg" id="dateError">结束日期必须晚于开始日期，请重新选择。</p>
    </div>

    <div class="card">
      <h3><i class="fas fa-calculator"></i> 费用预览</h3>
      <div class="fee-preview">
        <h4><i class="fas fa-receipt"></i> 费用明细</h4>
        <div class="fee-row">
          <span>租金单价</span>
          <span><span class="price" style="font-size:16px;"><c:out value="${plot.rentPrice}"/></span> 元/亩/季</span>
        </div>
        <div class="fee-row">
          <span>已选总面积</span>
          <span><strong id="totalAreaDisplay">0.0</strong> 亩</span>
        </div>
        <div class="fee-row total">
          <span>预估订金</span>
          <span><span class="price" id="depositDisplay">0.00</span> 元</span>
        </div>
      </div>
      <input type="hidden" name="deposit" id="depositInput" value="0">
    </div>

    <button type="submit" class="btn-primary">
      <i class="fas fa-paper-plane"></i> 确认提交耕种申请
    </button>
  </form>
</div>

<script>
(function() {
  var rentPrice = parseFloat(document.getElementById('rentPrice').value) || 0;
  var plotArea = parseFloat(document.getElementById('plotArea').value) || 0;

  window.toggleServiceNote = function() {
    var radios = document.getElementsByName('farmingMode');
    var note = document.getElementById('serviceNote');
    var checked = false;
    for (var i = 0; i < radios.length; i++) {
      if (radios[i].checked && radios[i].value === '托管代种') {
        checked = true; break;
      }
    }
    note.className = 'note-box' + (checked ? ' show' : '');
  };

  window.toggleAreaInput = function(checkbox) {
    var cropId = checkbox.value;
    var areaDiv = document.getElementById('areaDiv_' + cropId);
    var areaInput = document.getElementById('areaVal_' + cropId);
    if (checkbox.checked) {
      areaDiv.classList.add('show');
      areaInput.setAttribute('required', 'required');
      areaInput.disabled = false;
    } else {
      areaDiv.classList.remove('show');
      areaInput.removeAttribute('required');
      areaInput.value = '';
      areaInput.disabled = true;
    }
    window.updateFeePreview();
  };

  window.validateDates = function() {
    var start = document.getElementById('startDate').value;
    var end = document.getElementById('endDate').value;
    var errEl = document.getElementById('dateError');
    if (start && end && end <= start) {
      errEl.style.display = 'block';
      return false;
    } else {
      errEl.style.display = 'none';
      return true;
    }
  };

  window.updateFeePreview = function() {
    var checkboxes = document.getElementsByName('cropIds');
    var totalArea = 0;
    for (var i = 0; i < checkboxes.length; i++) {
      if (checkboxes[i].checked) {
        var val = parseFloat(document.getElementById('areaVal_' + checkboxes[i].value).value) || 0;
        totalArea += val;
      }
    }
    totalArea = Math.round(totalArea * 100) / 100;
    var deposit = Math.round(rentPrice * totalArea * 100) / 100;

    document.getElementById('totalAreaDisplay').textContent = totalArea.toFixed(1);
    document.getElementById('depositDisplay').textContent = deposit.toFixed(2);
    document.getElementById('depositInput').value = deposit.toFixed(2);
  };

  window.toggleAreaInput = window.toggleAreaInput;
  window.toggleServiceNote = window.toggleServiceNote;
  window.updateFeePreview = window.updateFeePreview;

  window.validateForm = function() {
    var start = document.getElementById('startDate').value;
    var end = document.getElementById('endDate').value;
    if (end && start && end <= start) {
      alert('结束日期必须晚于开始日期，请重新选择。');
      return false;
    }

    var totalArea = parseFloat(document.getElementById('totalAreaDisplay').textContent) || 0;
    if (totalArea > plotArea) {
      alert('已选作物总面积（' + totalArea.toFixed(1) + ' 亩）不能超过地块面积（' + plotArea + ' 亩）。');
      return false;
    }

    var checkboxes = document.getElementsByName('cropIds');
    var hasChecked = false;
    for (var i = 0; i < checkboxes.length; i++) {
      if (checkboxes[i].checked) {
        var areaVal = parseFloat(document.getElementById('areaVal_' + checkboxes[i].value).value) || 0;
        if (areaVal <= 0) {
          alert('请为已选作物填写种植面积（大于0）。');
          return false;
        }
        hasChecked = true;
      }
    }
    if (!hasChecked) {
      alert('请至少选择一种作物。');
      return false;
    }

    return confirm('确认提交耕种申请？');
  };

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
})();
</script>
</body>
</html>
