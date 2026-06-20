package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.dao.ProgressReportDao;
import com.sharedfarm.entity.Member;
import com.sharedfarm.entity.ProgressReport;
import com.sharedfarm.util.StoredReportFile;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/farming/report/upload")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class ReportUploadServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private ProgressReportDao reportDao = new ProgressReportDao();
    private static final List<String> ALLOWED_EXTENSIONS = Arrays.asList(".jpg", ".jpeg", ".png", ".pdf", ".doc", ".docx");
    private static final Map<String, List<String>> EXT_TO_CONTENT_TYPES;
    static {
        Map<String, List<String>> m = new HashMap<>();
        m.put(".jpg",  Arrays.asList("image/jpeg"));
        m.put(".jpeg", Arrays.asList("image/jpeg"));
        m.put(".png",  Arrays.asList("image/png"));
        m.put(".pdf",  Arrays.asList("application/pdf"));
        m.put(".doc",  Arrays.asList("application/msword",
                                     "application/vnd.ms-word",
                                     "application/CDFV2"));
        m.put(".docx", Arrays.asList(
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                "application/zip",
                "application/octet-stream"));
        EXT_TO_CONTENT_TYPES = Collections.unmodifiableMap(m);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");
        req.getRequestDispatcher("/views/farming/report_upload.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        try {
            String taskIdStr = req.getParameter("taskId");
            if (taskIdStr == null || taskIdStr.trim().isEmpty()) throw new IllegalArgumentException("任务ID不能为空");
            int taskId = Integer.parseInt(taskIdStr);
            String farmStage = req.getParameter("farmStage");
            String content = req.getParameter("content");

            // IDOR 防护：忽略客户端 staffId，从 session 取当前登录用户作为报告人
            HttpSession session = req.getSession();
            Object sessionMemberIdObj = session.getAttribute("memberId");
            if (sessionMemberIdObj == null) {
                resp.sendRedirect(req.getContextPath() + "/member/login");
                return;
            }
            int sessionMemberId = (Integer) sessionMemberIdObj;
            // 验证会员存在（防止幽灵 session）
            MemberDao memberDao = new MemberDao();
            Member loginMember = memberDao.getMemberById(sessionMemberId);
            if (loginMember == null) {
                resp.sendRedirect(req.getContextPath() + "/member/login");
                return;
            }
            // staffId 直接取 session memberId（数据库 progress_report.staff_id 列在现有设计中即承载报告人主键）
            int staffId = sessionMemberId;

            Part filePart = req.getPart("imageFile");
            String imageUrl = null;
            if (filePart != null && filePart.getSize() > 0) {
                String originalName = filePart.getSubmittedFileName();
                if (originalName == null || originalName.trim().isEmpty()) {
                    throw new IllegalArgumentException("文件名不能为空");
                }
                // 禁止路径穿越和绝对路径
                if (originalName.contains("..") || originalName.startsWith("/")
                    || originalName.startsWith("\\") || originalName.contains(":")) {
                    throw new IllegalArgumentException("文件名非法");
                }
                int dotIndex = originalName.lastIndexOf(".");
                if (dotIndex < 0 || dotIndex == originalName.length() - 1) {
                    throw new IllegalArgumentException("文件必须包含有效扩展名");
                }
                String ext = originalName.substring(dotIndex).toLowerCase();
                if (!ALLOWED_EXTENSIONS.contains(ext)) {
                    throw new IllegalArgumentException("只允许上传图片或文档文件");
                }
                // Magic-byte / content-type 校验：先写到临时文件，用 Files.probeContentType 探测真实类型
                Path tmpFile = Files.createTempFile("upload_", ext);
                try (InputStream in = filePart.getInputStream()) {
                    Files.copy(in, tmpFile, StandardCopyOption.REPLACE_EXISTING);
                }
                String probedType = null;
                try {
                    probedType = Files.probeContentType(tmpFile);
                } catch (IOException ioe) {
                    // 探测失败时降级为不可信
                    probedType = null;
                }
                // 合并客户端声明的 content-type 与探测结果，任一命中即视为匹配
                String clientType = filePart.getContentType();
                List<String> expectedTypes = EXT_TO_CONTENT_TYPES.get(ext);
                boolean matched = false;
                if (expectedTypes != null) {
                    if (probedType != null && expectedTypes.contains(probedType.toLowerCase())) {
                        matched = true;
                    } else if (clientType != null
                            && expectedTypes.contains(clientType.toLowerCase())) {
                        matched = true;
                    }
                }
                Files.deleteIfExists(tmpFile);
                if (!matched) {
                    throw new IllegalArgumentException("文件类型不匹配");
                }
                // UUID 完全重命名，丢弃原始文件名
                Path storageRoot = resolveStorageRoot();
                Files.createDirectories(storageRoot);
                String fileName = StoredReportFile.createFileName(ext);
                try (InputStream in = filePart.getInputStream()) {
                    Files.copy(in, StoredReportFile.resolve(storageRoot, fileName));
                }
                imageUrl = fileName;
            }

            ProgressReport r = new ProgressReport();
            r.setTaskId(taskId);
            r.setStaffId(staffId);
            r.setFarmStage(farmStage);
            r.setContent(content);
            r.setImageUrl(imageUrl);
            reportDao.addReport(r);

            req.setAttribute("successMsg", "进度报告上传成功");
            req.getRequestDispatcher("/views/farming/report_upload.jsp").forward(req, resp);
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "上传报告失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/common/error.jsp").forward(req, resp);
        }
    }

    private Path resolveStorageRoot() {
        String configuredDirectory = System.getProperty("sharedfarm.report.storage.dir");
        if (configuredDirectory == null || configuredDirectory.isBlank()) {
            configuredDirectory = System.getenv("REPORT_STORAGE_DIR");
        }
        return StoredReportFile.resolveStorageRoot(configuredDirectory, System.getProperty("catalina.base"));
    }
}
