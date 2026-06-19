<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - 页面未找到</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif; background: #FEFAE0; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
        .container { text-align: center; padding: 48px; }
        .icon { font-size: 80px; color: #F39C12; margin-bottom: 24px; }
        h1 { font-size: 28px; color: #2C3E50; margin-bottom: 12px; }
        p { color: #7F8C8D; margin-bottom: 24px; }
        .btn { display: inline-block; padding: 12px 28px; background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; border-radius: 10px; text-decoration: none; font-weight: 600; transition: all 0.25s; }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(45,106,79,0.35); }
    </style>
</head>
<body>
<div class="container">
    <div class="icon"><i class="fas fa-exclamation-triangle"></i></div>
    <h1>页面未找到</h1>
    <p>您访问的页面不存在或已被移除。</p>
    <a href="${pageContext.request.contextPath}/farming/plots" class="btn"><i class="fas fa-map-marked-alt"></i> 返回地块浏览</a>
</div>
</body>
</html>
