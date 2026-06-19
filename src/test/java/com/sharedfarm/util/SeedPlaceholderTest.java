package com.sharedfarm.util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * SeedPlaceholder 回归测试。
 *
 * 覆盖矩阵：
 *   - PLACEHOLDER 常量值与 SQL 约定一致
 *   - isPlaceholder 对各种输入（含 null / 空串 / 真实 BCrypt / 大小写差异 / 前后空白）的判定
 *
 * 设计意图：占位符识别必须大小写敏感、严格相等；防止后续误把任意字符串识别为占位符
 * 导致登录被绕过。
 */
class SeedPlaceholderTest {

    @Test
    @DisplayName("PLACEHOLDER 常量与 dev_seed.sql / migration_test_users.sql 约定一致")
    void placeholderConstantMatchesSqlConvention() {
        assertEquals("BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN", SeedPlaceholder.PLACEHOLDER);
    }

    @Test
    @DisplayName("isPlaceholder(PLACEHOLDER) → true")
    void isPlaceholderMatchesExactString() {
        assertTrue(SeedPlaceholder.isPlaceholder(SeedPlaceholder.PLACEHOLDER));
    }

    @Test
    @DisplayName("isPlaceholder(真实 BCrypt 哈希) → false")
    void isPlaceholderRejectsRealBcryptHash() {
        // $2a$10$... 形态的典型 BCrypt 哈希（虚构，仅用于形态覆盖）
        String fakeHash = "$2a$10$abcdefghijklmnopqrstuvwxyzABCDEF0123456789.XYZ";
        assertFalse(SeedPlaceholder.isPlaceholder(fakeHash));
    }

    @Test
    @DisplayName("isPlaceholder(空串) → false")
    void isPlaceholderRejectsEmptyString() {
        assertFalse(SeedPlaceholder.isPlaceholder(""));
    }

    @Test
    @DisplayName("isPlaceholder(null) → false（按非占位处理，不抛 NPE）")
    void isPlaceholderRejectsNull() {
        assertFalse(SeedPlaceholder.isPlaceholder(null));
    }

    @Test
    @DisplayName("isPlaceholder(全小写变体) → false（大小写敏感）")
    void isPlaceholderIsCaseSensitive() {
        assertFalse(SeedPlaceholder.isPlaceholder("bcrypt_hash_replace_on_first_login"));
    }

    @Test
    @DisplayName("isPlaceholder(PLACEHOLDER + 末尾空格) → false（严格相等，无 trim）")
    void isPlaceholderDoesNotTrimWhitespace() {
        assertFalse(SeedPlaceholder.isPlaceholder(SeedPlaceholder.PLACEHOLDER + " "));
    }

    @Test
    @DisplayName("isPlaceholder(PLACEHOLDER + 前缀) → false")
    void isPlaceholderDoesNotMatchPrefix() {
        assertFalse(SeedPlaceholder.isPlaceholder("X" + SeedPlaceholder.PLACEHOLDER));
    }
}