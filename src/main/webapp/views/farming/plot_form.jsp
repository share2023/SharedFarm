<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>添加地块 - 共享农庄</title>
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
    nav .nav-links a.active { color: #fff; font-weight: 700; border-bottom: 2px solid #FFD60A; padding-bottom: 4px; }
    .container { max-width: 700px; margin: 0 auto; padding: 32px 24px; }
    h2 { color: #2D6A4F; font-size: 26px; margin-bottom: 24px; }
    h2 i { margin-right: 10px; }
    .btn-back {
      display: inline-block; margin-bottom: 20px;
      background: #fff; color: #2D6A4F; text-decoration: none;
      padding: 9px 20px; border-radius: 10px; font-size: 14px; font-weight: 600;
      border: 2px solid #95D5B2; transition: transform 0.2s, box-shadow 0.2s;
    }
    .btn-back:hover { transform: translateY(-1px); box-shadow: 0 3px 12px rgba(0,0,0,0.1); }
    .form-card {
      background: #fff; border-radius: 16px;
      box-shadow: 0 2px 12px rgba(0,0,0,0.06);
      padding: 32px;
    }
    .form-group { margin-bottom: 20px; }
    .form-group label {
      display: block; font-size: 14px; font-weight: 600; color: #2D6A4F; margin-bottom: 6px;
    }
    .form-group label .required { color: #E74C3C; margin-left: 2px; }
    .form-group input, .form-group select, .form-group textarea {
      width: 100%; padding: 12px 16px; border: 2px solid #E8E8E8;
      border-radius: 10px; font-size: 14px; font-family: inherit;
      outline: none; transition: border-color 0.2s;
    }
    .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
      border-color: #2D6A4F;
    }
    .form-group textarea { resize: vertical; min-height: 80px; }
    .form-row { display: flex; gap: 20px; }
    .form-row .form-group { flex: 1; }
    .btn-submit {
      width: 100%; padding: 14px; border: none; border-radius: 12px;
      background: linear-gradient(135deg, #2D6A4F, #40916C);
      color: #fff; font-size: 16px; font-weight: 600;
      cursor: pointer; transition: transform 0.2s, box-shadow 0.2s;
      font-family: inherit;
    }
    .btn-submit:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(45,106,79,0.3); }
    @media (max-width: 600px) {
      .form-row { flex-direction: column; gap: 0; }
      .form-card { padding: 20px; }
    }
  </style>
</head>
<body>
<nav>
  <div class="logo"><i class="fa-solid fa-wheat-awn"></i> 共享农庄</div>
  <ul class="nav-links">
    <li><a href="${pageContext.request.contextPath}/farming/plots" class="active">浏览地块</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/crops">作物目录</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a></li>
    <li><a href="${pageContext.request.contextPath}/shop/products">有机商城</a></li>
    <li><a href="${pageContext.request.contextPath}/farming/records">我的记录</a></li>
  </ul>
</nav>

<div class="container">
  <a href="${pageContext.request.contextPath}/farming/plots" class="btn-back">
    <i class="fas fa-arrow-left"></i> 返回地块列表
  </a>
  <h2><i class="fas fa-plus-circle"></i> 添加地块</h2>

  <div class="form-card">
    <form action="${pageContext.request.contextPath}/farming/plot/add" method="post">
      <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
      <div class="form-group">
        <label>地块名称 <span class="required">*</span></label>
        <input type="text" name="plotName" placeholder="如：南山向阳坡1号" required>
      </div>
      <div class="form-group">
        <label>位置 <span class="required">*</span></label>
        <input type="text" name="location" placeholder="如：南山脚下东侧" required>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>面积（亩） <span class="required">*</span></label>
          <input type="number" name="area" step="0.01" min="0.01" placeholder="如：2.5" required>
        </div>
        <div class="form-group">
          <label>租金（元/亩/季） <span class="required">*</span></label>
          <input type="number" name="rentPrice" step="0.01" min="0" placeholder="如：500.00" required>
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
            <option value="维护中">维护中</option>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label>设施</label>
        <textarea name="facilities" placeholder="如：灌溉系统、温室大棚、农机具"></textarea>
      </div>
      <div class="form-group">
        <label>农场编号 <span class="required">*</span></label>
        <input type="number" name="farmId" min="1" placeholder="请输入农场编号" required>
      </div>
      <button type="submit" class="btn-submit">
        <i class="fas fa-plus"></i> 添加地块
      </button>
    </form>
  </div>
</div>
</body>
</html>
