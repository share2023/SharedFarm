package com.sharedfarm.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import jakarta.servlet.ServletContext;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * 数据库连接工具类 — SQL Server + HikariCP 连接池。
 * 数据库账号和密码必须由环境变量、JVM -D 参数或部署环境注入，禁止在代码或 web.xml 中落明文凭证。
 */
public class DBUtil {

    private static HikariDataSource ds;

    private static String getConfig(ServletContext ctx, String key, String defaultVal) {
        String systemVal = System.getProperty(key);
        if (systemVal != null && !systemVal.trim().isEmpty()) return systemVal.trim();
        String envVal = System.getenv(key);
        if (envVal != null && !envVal.trim().isEmpty()) return envVal.trim();
        if (ctx != null) {
            String initVal = ctx.getInitParameter(key);
            if (initVal != null && !initVal.trim().isEmpty()) return initVal.trim();
        }
        return defaultVal;
    }

    private static String requireConfig(ServletContext ctx, String key) {
        String value = getConfig(ctx, key, null);
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalStateException(key + " 未配置，请通过环境变量、JVM -D 参数或部署环境注入");
        }
        return value;
    }

    public static synchronized void init(ServletContext ctx) {
        if (ds != null && !ds.isClosed()) return; // 防止重复初始化

        HikariConfig cfg = new HikariConfig();

        // DEV-ONLY fallback: 下方字符串仅用于本地开发。生产/预生产环境必须通过
        // 环境变量 DB_URL、JVM -DDB_URL=... 或 web.xml context-param 注入真实的 URL，
        // 切勿依赖此默认值。DB_USER / DB_PASSWORD 不提供默认值，缺失即抛 IllegalStateException。
        String dbUrl  = getConfig(ctx, "DB_URL",
            "jdbc:sqlserver://localhost:1433;databaseName=SharedFarm;encrypt=true;trustServerCertificate=true");
        String dbUser = requireConfig(ctx, "DB_USER");
        String dbPwd  = requireConfig(ctx, "DB_PASSWORD");

        cfg.setJdbcUrl(dbUrl);
        cfg.setUsername(dbUser);
        cfg.setPassword(dbPwd);
        cfg.setDriverClassName("com.microsoft.sqlserver.jdbc.SQLServerDriver");

        // 连接池大小
        // 依据：Tomcat 默认 maxThreads=200，按 1/4 保守预留 DB 连接给后台任务。
        // 留出余量给 admin 报表/批处理/Hikari 自身心跳，避免突发并发等待。
        cfg.setMaximumPoolSize(50);  // 200 * 0.25
        cfg.setMinimumIdle(10);      // 保持 10 个热连接，减少冷启动延迟
        cfg.setIdleTimeout(300_000);       // 5 min
        cfg.setConnectionTimeout(30_000); // 30s
        cfg.setMaxLifetime(1_800_000);    // 30 min

        // SQL Server 专用
        cfg.addDataSourceProperty("cachePrepStmts", "true");
        cfg.addDataSourceProperty("prepStmtCacheSize", "250");
        cfg.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");

        ds = new HikariDataSource(cfg);
    }

    public static Connection getConnection() throws SQLException {
        if (ds == null) {
            throw new SQLException("DBUtil 未初始化，请确保 DBUtilListener 已启动");
        }
        return ds.getConnection();
    }

    public static void close() {
        if (ds != null && !ds.isClosed()) {
            ds.close();
        }
    }
}
