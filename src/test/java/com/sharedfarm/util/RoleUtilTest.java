package com.sharedfarm.util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * RoleUtil 回归测试。
 *
 * 覆盖矩阵：
 *   - isAdmin / isOperator / isSuperAdmin / isAdminOrAbove
 *   - 大小写、空串、null、未知角色、跨类型输入（Integer / CharSequence）
 *
 * 角色语义：
 *   operator   = 运营人员（普通后台操作）
 *   admin      = 普通管理员（普通后台操作）
 *   superadmin = 超级管理员（admin 超集：管 admin 账号 + 看审计日志）
 *
 * 注意：这是 RBAC 的最小自动化回归。任何新增角色或权限收窄都应当先改测试再改实现。
 */
class RoleUtilTest {

    // ---------------- isAdmin ----------------

    @Test
    @DisplayName("isAdmin: 合法小写 admin -> true")
    void isAdmin_lowercase_true() {
        assertTrue(RoleUtil.isAdmin("admin"));
    }

    @Test
    @DisplayName("isAdmin: 大小写不敏感 ADMIN -> true")
    void isAdmin_uppercase_true() {
        assertTrue(RoleUtil.isAdmin("ADMIN"));
    }

    @Test
    @DisplayName("isAdmin: 大小写不敏感 Admin -> true")
    void isAdmin_mixedCase_true() {
        assertTrue(RoleUtil.isAdmin("Admin"));
    }

    @Test
    @DisplayName("isAdmin: 越权角色 superadmin -> false")
    void isAdmin_superadmin_false() {
        assertFalse(RoleUtil.isAdmin("superadmin"));
    }

    @Test
    @DisplayName("isAdmin: 运营角色 operator -> false")
    void isAdmin_operator_false() {
        assertFalse(RoleUtil.isAdmin("operator"));
    }

    @Test
    @DisplayName("isAdmin: null -> false（不可 NPE）")
    void isAdmin_null_false() {
        assertFalse(RoleUtil.isAdmin(null));
    }

    @Test
    @DisplayName("isAdmin: 空串 -> false")
    void isAdmin_empty_false() {
        assertFalse(RoleUtil.isAdmin(""));
    }

    @Test
    @DisplayName("isAdmin: 非 String 入参（如 Integer）-> false，不抛异常")
    void isAdmin_nonString_false() {
        assertFalse(RoleUtil.isAdmin(123));
    }

    // ---------------- isOperator ----------------

    @Test
    @DisplayName("isOperator: operator -> true")
    void isOperator_true() {
        assertTrue(RoleUtil.isOperator("operator"));
    }

    @Test
    @DisplayName("isOperator: admin -> false")
    void isOperator_admin_false() {
        assertFalse(RoleUtil.isOperator("admin"));
    }

    @Test
    @DisplayName("isOperator: null -> false")
    void isOperator_null_false() {
        assertFalse(RoleUtil.isOperator(null));
    }

    // ---------------- isSuperAdmin ----------------

    @Test
    @DisplayName("isSuperAdmin: superadmin -> true")
    void isSuperAdmin_true() {
        assertTrue(RoleUtil.isSuperAdmin("superadmin"));
    }

    @Test
    @DisplayName("isSuperAdmin: 大小写不敏感 SUPERADMIN -> true")
    void isSuperAdmin_uppercase_true() {
        assertTrue(RoleUtil.isSuperAdmin("SUPERADMIN"));
    }

    @Test
    @DisplayName("isSuperAdmin: admin -> false（不能跨级）")
    void isSuperAdmin_admin_false() {
        assertFalse(RoleUtil.isSuperAdmin("admin"));
    }

    // ---------------- isAdminOrAbove（普通后台权限闸门） ----------------

    @Test
    @DisplayName("isAdminOrAbove: operator -> true")
    void isAdminOrAbove_operator_true() {
        assertTrue(RoleUtil.isAdminOrAbove("operator"));
    }

    @Test
    @DisplayName("isAdminOrAbove: admin -> true")
    void isAdminOrAbove_admin_true() {
        assertTrue(RoleUtil.isAdminOrAbove("admin"));
    }

    @Test
    @DisplayName("isAdminOrAbove: superadmin -> true")
    void isAdminOrAbove_superadmin_true() {
        assertTrue(RoleUtil.isAdminOrAbove("superadmin"));
    }

    @Test
    @DisplayName("isAdminOrAbove: 普通用户 member -> false（前台无权）")
    void isAdminOrAbove_member_false() {
        assertFalse(RoleUtil.isAdminOrAbove("member"));
    }

    @Test
    @DisplayName("isAdminOrAbove: null -> false")
    void isAdminOrAbove_null_false() {
        assertFalse(RoleUtil.isAdminOrAbove(null));
    }

    @Test
    @DisplayName("isAdminOrAbove: 空串 -> false")
    void isAdminOrAbove_empty_false() {
        assertFalse(RoleUtil.isAdminOrAbove(""));
    }
}