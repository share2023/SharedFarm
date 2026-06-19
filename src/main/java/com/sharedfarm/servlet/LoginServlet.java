package com.sharedfarm.servlet;

import com.sharedfarm.dao.MemberDao;
import com.sharedfarm.entity.Member;
import com.sharedfarm.util.RoleUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

@WebServlet("/member/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private MemberDao memberDao = new MemberDao();
    private static final Map<String, Integer> failedAttempts = new ConcurrentHashMap<>();
    private static final Map<String, Instant> lockoutTime = new ConcurrentHashMap<>();
    private static final int MAX_ATTEMPTS = 5;
    private static final long LOCKOUT_MS = 15 * 60 * 1000;
    private static final long TTL_MINUTES = 30;

    private static final ScheduledExecutorService CLEANUP =
        Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "login-lockout-cleanup");
            t.setDaemon(true);
            return t;
        });

    static {
        CLEANUP.scheduleAtFixedRate(LoginServlet::purgeExpired, 5, 5, TimeUnit.MINUTES);
    }

    private static void purgeExpired() {
        Instant cutoff = Instant.now().minus(TTL_MINUTES, ChronoUnit.MINUTES);
        lockoutTime.entrySet().removeIf(e -> e.getValue().isBefore(cutoff));
        // 同步清理失败计数（与 lockoutTime 并集）
        failedAttempts.keySet().retainAll(lockoutTime.keySet().isEmpty()
            ? java.util.Collections.emptySet() : new java.util.HashSet<>(lockoutTime.keySet()));
    }

    private static void clearUser(String user) {
        failedAttempts.remove(user);
        lockoutTime.remove(user);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");
        req.getRequestDispatcher("/views/member/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("text/html;charset=UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            req.setAttribute("errorMsg", "用户名和密码不能为空");
            req.getRequestDispatcher("/views/member/login.jsp").forward(req, resp);
            return;
        }

        try {
            long now = System.currentTimeMillis();
            // #60 归一化锁定键：trim + 小写，map 查找与 DAO 查找必须使用同一个键
            String userKey = username.trim().toLowerCase();
            // 检查是否被锁定
            Instant lockout = lockoutTime.get(userKey);
            if (lockout != null) {
                if (Instant.now().minus(TTL_MINUTES, ChronoUnit.MINUTES).isAfter(lockout)) {
                    clearUser(userKey);
                } else if ((now - lockout.toEpochMilli()) < LOCKOUT_MS) {
                    // #60 计算剩余锁定秒数，交给 JSP 做倒计时
                    long remainMs = (lockout.toEpochMilli() + LOCKOUT_MS) - now;
                    int remainSec = (int) Math.max(1L, remainMs / 1000);
                    req.setAttribute("errorMsg", "登录失败次数过多，请15分钟后再试");
                    req.setAttribute("lockoutSeconds", remainSec);
                    req.getRequestDispatcher("/views/member/login.jsp").forward(req, resp);
                    return;
                }
            }

            // 锁定键为小写，DAO 的 username 列通常区分大小写，这里改用归一化键确保一致
            Member member = memberDao.login(userKey, password);
            if (member == null) {
                // 记录失败次数
                int attempts = failedAttempts.merge(userKey, 1, Integer::sum);
                if (attempts >= MAX_ATTEMPTS) {
                    lockoutTime.put(userKey, Instant.ofEpochMilli(now));
                }
                req.setAttribute("errorMsg", "用户名或密码错误");
                req.getRequestDispatcher("/views/member/login.jsp").forward(req, resp);
                return;
            }

            // 登录成功，清除失败记录
            clearUser(userKey);

            // 防止 session fixation：登录成功后失效旧 session 并重新分配 ID
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) oldSession.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("memberId", member.getMemberId());
            session.setAttribute("username", member.getUsername());
            session.setAttribute("realName", member.getRealName());
            session.setAttribute("role", member.getRole());
            session.setAttribute("approvalStatus", member.getApprovalStatus());
            session.setAttribute("phone", member.getPhone());

            if (RoleUtil.isAdminOrAbove(member.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
            } else if ("caretaker".equalsIgnoreCase(member.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/worker/task");
            } else {
                resp.sendRedirect(req.getContextPath() + "/shop/products");
            }
        } catch (Exception e) {
            java.util.logging.Logger.getLogger(getClass().getName()).log(java.util.logging.Level.SEVERE, "登录失败", e);
            req.setAttribute("errorMsg", "操作失败，请稍后重试");
            req.getRequestDispatcher("/views/member/login.jsp").forward(req, resp);
        }
    }
}