package com.sharedfarm.util;

public final class ReportFileAccessPolicy {

    private ReportFileAccessPolicy() {
    }

    public static boolean canAccess(int memberId, Object role, int reportStaffId) {
        return memberId == reportStaffId || RoleUtil.isBackOffice(role);
    }
}
