package com.sharedfarm.servlet;

import com.sharedfarm.dao.ProgressReportDao;
import com.sharedfarm.entity.ProgressReport;
import com.sharedfarm.util.ReportFileAccessPolicy;
import com.sharedfarm.util.StoredReportFile;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.SQLException;

@WebServlet("/reports/download")
public class ReportDownloadServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final ProgressReportDao reportDao = new ProgressReportDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("memberId") instanceof Integer memberId)) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String fileName = StoredReportFile.extractFileName(req.getParameter("file"));
        if (fileName == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        ProgressReport report;
        try {
            report = reportDao.getReportByStoredFileName(fileName);
        } catch (SQLException e) {
            getServletContext().log("Unable to look up stored report file", e);
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }

        if (report == null || !ReportFileAccessPolicy.canAccess(memberId, session.getAttribute("role"), report.getStaffId())) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path file = StoredReportFile.resolve(resolveStorageRoot(), fileName);
        if (!Files.isRegularFile(file)) {
            Path legacyFile = resolveLegacyFile(fileName);
            if (legacyFile == null || !Files.isRegularFile(legacyFile)) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            file = legacyFile;
        }

        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setContentType(contentTypeFor(fileName));
        if (!isImage(fileName)) {
            resp.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
        }
        Files.copy(file, resp.getOutputStream());
    }

    private Path resolveStorageRoot() {
        String configuredDirectory = System.getProperty("sharedfarm.report.storage.dir");
        if (configuredDirectory == null || configuredDirectory.isBlank()) {
            configuredDirectory = System.getenv("REPORT_STORAGE_DIR");
        }
        return StoredReportFile.resolveStorageRoot(configuredDirectory, System.getProperty("catalina.base"));
    }

    private Path resolveLegacyFile(String fileName) {
        String legacyDirectory = getServletContext().getRealPath("/images/reports");
        return legacyDirectory == null ? null : Path.of(legacyDirectory).resolve(fileName).normalize();
    }

    private boolean isImage(String fileName) {
        return fileName.endsWith(".jpg") || fileName.endsWith(".jpeg") || fileName.endsWith(".png");
    }

    private String contentTypeFor(String fileName) {
        if (fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        if (fileName.endsWith(".png")) {
            return "image/png";
        }
        if (fileName.endsWith(".pdf")) {
            return "application/pdf";
        }
        if (fileName.endsWith(".doc")) {
            return "application/msword";
        }
        return "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
    }
}
