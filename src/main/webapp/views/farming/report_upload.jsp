<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>上传进度报告 - 共享农庄</title>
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
        .container { max-width: 700px; margin: 0 auto; padding: 30px 20px 40px; }
        h2 { color: #2D6A4F; margin-bottom: 24px; font-size: 24px; }
        h2 i { margin-right: 8px; }
        /* Card / Form */
        .card {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            padding: 32px;
        }
        .form-group { margin-bottom: 20px; }
        .form-group label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: #2D6A4F;
            margin-bottom: 6px;
        }
        .form-group label i { margin-right: 6px; width: 16px; text-align: center; }
        .form-control {
            width: 100%;
            padding: 12px 14px;
            border: 2px solid #e0e0e0;
            border-radius: 10px;
            font-size: 14px;
            font-family: inherit;
            outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
            background: #FAFAFA;
        }
        .form-control:focus {
            border-color: #2D6A4F;
            box-shadow: 0 0 0 3px rgba(45,106,79,0.10);
            background: #fff;
        }
        textarea.form-control { resize: vertical; min-height: 120px; }
        select.form-control { cursor: pointer; }
        input[type="file"].form-control { padding: 10px; background: #fff; cursor: pointer; }
        /* Alert messages */
        .alert { padding: 14px 18px; border-radius: 10px; margin-bottom: 20px; font-size: 14px; font-weight: 600; }
        .alert-success { background: #D4EDDA; color: #155724; border: 1px solid #C3E6CB; }
        .alert-error { background: #F8D7DA; color: #721C24; border: 1px solid #F5C6CB; }
        .alert i { margin-right: 6px; }
        /* Button */
        .btn {
            display: inline-block;
            padding: 14px 36px;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            border: none;
            transition: transform 0.2s, box-shadow 0.2s;
            background: linear-gradient(135deg, #2D6A4F, #40916C);
            color: #fff;
            width: 100%;
        }
        .btn:hover { transform: translateY(-1px); box-shadow: 0 4px 14px rgba(0,0,0,0.12); }
        /* Toast */
        .toast {
            position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%);
            background: #2D6A4F; color: #fff; padding: 14px 32px; border-radius: 10px;
            font-size: 14px; font-weight: 600; z-index: 9999; opacity: 0; transition: opacity 0.4s;
            box-shadow: 0 4px 20px rgba(0,0,0,0.2);
        }
        .toast.show { opacity: 1; }
        .toast.error { background: #c0392b; }
        @media (max-width: 768px) {
            .card { padding: 20px; }
            .navbar { padding: 0 16px; flex-wrap: wrap; }
            .navbar a { font-size: 13px; margin-right: 12px; }
            .container { padding: 20px 12px; }
        }
    </style>
</head>
<body>
    <!-- Nav -->
    <nav class="navbar">
        <a href="${pageContext.request.contextPath}/farming/plots">浏览地块</a>
        <a href="${pageContext.request.contextPath}/farming/crops">作物目录</a>
        <a href="${pageContext.request.contextPath}/farming/adoption/list">农场认养</a>
        <a href="${pageContext.request.contextPath}/shop/products">有机商城</a>
        <a href="${pageContext.request.contextPath}/farming/records">我的记录</a>
    </nav>

    <div class="container">
        <h2><i class="fas fa-cloud-upload-alt"></i> 上传进度报告</h2>

        <!-- Success / Error messages -->
        <c:if test="${not empty successMsg}">
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> <c:out value="${successMsg}"/>
            </div>
        </c:if>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-error">
                <i class="fas fa-exclamation-circle"></i> <c:out value="${errorMsg}"/>
            </div>
        </c:if>

        <div class="card">
            <form method="post" action="${pageContext.request.contextPath}/farming/report/upload" enctype="multipart/form-data">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}"/>
                <!-- Task ID -->
                <div class="form-group">
                    <label for="taskId"><i class="fas fa-tasks"></i> 任务编号</label>
                    <input type="number" id="taskId" name="taskId" class="form-control" placeholder="请输入任务编号" required>
                </div>

                <!-- Staff ID -->
                <div class="form-group">
                    <label for="staffId"><i class="fas fa-user"></i> 工作人员编号</label>
                    <input type="number" id="staffId" name="staffId" class="form-control" placeholder="请输入工作人员编号" required>
                </div>

                <!-- Farm Stage -->
                <div class="form-group">
                    <label for="farmStage"><i class="fas fa-seedling"></i> 农事阶段</label>
                    <select id="farmStage" name="farmStage" class="form-control" required>
                        <option value="">请选择农事阶段</option>
                        <option value="播种">播种</option>
                        <option value="育苗">育苗</option>
                        <option value="施肥">施肥</option>
                        <option value="除草">除草</option>
                        <option value="采收">采收</option>
                        <option value="加工">加工</option>
                    </select>
                </div>

                <!-- Content -->
                <div class="form-group">
                    <label for="content"><i class="fas fa-pen"></i> 报告内容</label>
                    <textarea id="content" name="content" class="form-control" rows="5" placeholder="请输入进度报告详细内容..." required></textarea>
                </div>

                <!-- Image Upload -->
                <div class="form-group">
                    <label for="imageFile"><i class="fas fa-image"></i> 图片附件</label>
                    <input type="file" id="imageFile" name="imageFile" class="form-control" accept="image/*">
                </div>

                <!-- Submit -->
                <button type="submit" class="btn">
                    <i class="fas fa-cloud-upload-alt"></i> 提交报告
                </button>
            </form>
        </div>
    </div>

    <!-- Toast -->
    <div class="toast" id="toast"></div>
    <script>
        function showToast(msg, isError) {
            var t = document.getElementById('toast');
            t.textContent = msg;
            t.className = 'toast' + (isError ? ' error' : '');
            t.classList.add('show');
            setTimeout(function() { t.classList.remove('show'); }, 3000);
        }

        <c:if test="${not empty successMsg}">
            showToast('<c:out value="${successMsg}"/>');
        </c:if>
        <c:if test="${not empty errorMsg}">
            showToast('<c:out value="${errorMsg}"/>', true);
        </c:if>
    </script>
</body>
</html>
