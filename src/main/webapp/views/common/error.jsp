<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>操作出错</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif; background: #FEFAE0; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
        .container { text-align: center; padding: 48px; }
        .icon { font-size: 80px; color: #E74C3C; margin-bottom: 24px; }
        h1 { font-size: 28px; color: #2C3E50; margin-bottom: 12px; }
        .msg { color: #E74C3C; background: #F8D7DA; padding: 12px 20px; border-radius: 8px; margin-bottom: 24px; display: inline-block; max-width: 500px; }
        .btn { display: inline-block; padding: 12px 28px; background: linear-gradient(135deg, #2D6A4F, #40916C); color: #fff; border-radius: 10px; text-decoration: none; font-weight: 600; transition: all 0.25s; }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(45,106,79,0.35); }
    </style>
</head>
<body>
<div class="container">
    <div class="icon"><i class="fas fa-times-circle"></i></div>
    <h1>操作出错</h1>
    <div class="msg"><c:out value="${empty errorMsg ? '系统出现未知错误，请稍后再试。' : errorMsg}"/></div>
    <br>
    <a href="javascript:history.back()" class="btn"><i class="fas fa-arrow-left"></i> 返回上一页</a>
</div>
</body>
</html>
