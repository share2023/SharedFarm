package com.sharedfarm.servlet;

import com.sharedfarm.listener.SessionCounterListener;
import com.sharedfarm.util.DBUtil;
import com.sharedfarm.util.RoleUtil;
import com.zaxxer.hikari.HikariDataSource;
import com.zaxxer.hikari.HikariPoolMXBean;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;

/**
 * #41 监控端点：HikariCP / JVM / Session 三类指标
 *
 * - 路径：/admin/metrics
 * - 鉴权：仅 superadmin（最敏感，避免泄漏内部数据）
 * - 格式：JSON
 */
@WebServlet("/admin/metrics")
public class MetricsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");

        HttpSession session = req.getSession(false);
        String role = (session != null) ? (String) session.getAttribute("role") : null;
        if (!RoleUtil.isSuperAdmin(role)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            try (PrintWriter w = resp.getWriter()) {
                w.write("{\"error\":\"forbidden\",\"hint\":\"superadmin only\"}");
            }
            return;
        }

        // 1. HikariCP 指标
        int active = -1, idle = -1, total = -1, waiting = -1;
        try {
            HikariDataSource ds = getHikariDataSource();
            if (ds != null) {
                HikariPoolMXBean mx = ds.getHikariPoolMXBean();
                if (mx != null) {
                    active  = mx.getActiveConnections();
                    idle    = mx.getIdleConnections();
                    total   = mx.getTotalConnections();
                    waiting = mx.getThreadsAwaitingConnection();
                }
            }
        } catch (Throwable ignored) { /* metric 不阻塞响应 */ }

        // 2. JVM 堆内存
        Runtime rt = Runtime.getRuntime();
        long jvmTotal = rt.totalMemory();
        long jvmFree  = rt.freeMemory();
        long jvmUsed  = jvmTotal - jvmFree;
        long jvmMax   = rt.maxMemory();

        // 3. 更精细的堆指标（非堆 / 老年代，仅供监控参考）
        long heapUsed = -1, heapMax = -1;
        try {
            MemoryMXBean mem = ManagementFactory.getMemoryMXBean();
            MemoryUsage heap = mem.getHeapMemoryUsage();
            heapUsed = heap.getUsed();
            heapMax  = heap.getMax();
        } catch (Throwable ignored) {}

        // 4. Session 计数
        int activeSessions = SessionCounterListener.getActiveSessions();

        // 5. 输出 JSON（手写，避免引入 fastjson/jackson）
        StringBuilder sb = new StringBuilder(512);
        sb.append('{');
        sb.append("\"hikari\":{")
          .append("\"activeConnections\":").append(active)
          .append(",\"idleConnections\":").append(idle)
          .append(",\"totalConnections\":").append(total)
          .append(",\"threadsAwaitingConnection\":").append(waiting)
          .append("},");
        sb.append("\"jvm\":{")
          .append("\"totalMemory\":").append(jvmTotal)
          .append(",\"freeMemory\":").append(jvmFree)
          .append(",\"usedMemory\":").append(jvmUsed)
          .append(",\"maxMemory\":").append(jvmMax)
          .append(",\"heapUsed\":").append(heapUsed)
          .append(",\"heapMax\":").append(heapMax)
          .append("},");
        sb.append("\"sessions\":{")
          .append("\"active\":").append(activeSessions)
          .append("},");
        sb.append("\"timestamp\":").append(System.currentTimeMillis());
        sb.append('}');

        try (PrintWriter w = resp.getWriter()) {
            w.write(sb.toString());
        }
    }

    /**
     * 通过反射从 DBUtil 内部拿到 HikariDataSource，避免在 DBUtil 暴露 getter。
     */
    private HikariDataSource getHikariDataSource() {
        try {
            java.lang.reflect.Field f = DBUtil.class.getDeclaredField("ds");
            f.setAccessible(true);
            Object v = f.get(null);
            return (v instanceof HikariDataSource) ? (HikariDataSource) v : null;
        } catch (Throwable t) {
            return null;
        }
    }
}
