package com.sharedfarm.util;

import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 种子账号密码占位符识别。
 *
 * dev_seed.sql / migration_test_users.sql 在 password 列填入
 * {@link #PLACEHOLDER}，应用层在登录校验时若发现该占位符应直接拒绝
 * （不进入 BCrypt 校验以免抛 InvalidPasswordException 异常污染日志），
 * 并由部署侧通过本地专用脚本完成首次密码设置。
 *
 * 集中在本类维护，禁止散落到 Servlets / DAOs。
 */
public final class SeedPlaceholder {
    private static final Logger LOG = Logger.getLogger(SeedPlaceholder.class.getName());

    /** dev_seed.sql / migration_test_users.sql 使用的占位字符串。 */
    public static final String PLACEHOLDER = "BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN";

    private SeedPlaceholder() {}

    /**
     * 判断数据库中存储的 password 字段是否是种子占位符。
     * 是 → true；否 → false；null → false（按"非占位"处理）。
     */
    public static boolean isPlaceholder(String storedHash) {
        boolean match = PLACEHOLDER.equals(storedHash);
        if (match) {
            LOG.log(Level.FINE, "检测到种子占位符账号；待本地 bootstrap 流程设置真实密码");
        }
        return match;
    }
}