package com.sharedfarm.util;

/**
 * 角色判定工具
 * operator   = 运营人员（普通后台操作）
 * admin      = 普通管理员（普通后台操作）
 * superadmin = 超级管理员（admin 超集：管 admin 账号 + 看审计日志）
 */
public class RoleUtil {
    private RoleUtil() {}

    public static boolean isAdmin(Object role) {
        return "admin".equalsIgnoreCase(String.valueOf(role));
    }

    public static boolean isOperator(Object role) {
        return "operator".equalsIgnoreCase(String.valueOf(role));
    }

    public static boolean isSuperAdmin(Object role) {
        return "superadmin".equalsIgnoreCase(String.valueOf(role));
    }

    /** 普通后台功能：operator、admin、superadmin 都可以。 */
    public static boolean isAdminOrAbove(Object role) {
        return isBackOffice(role);
    }

    /** 后台角色：operator / admin / superadmin 任一即为后台人员。 */
    public static boolean isBackOffice(Object role) {
        return isOperator(role) || isAdmin(role) || isSuperAdmin(role);
    }
}
