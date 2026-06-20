package com.sharedfarm.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ReportFileAccessPolicyTest {

    @Test
    void letsTheReportAuthorDownloadTheirOwnFile() {
        assertTrue(ReportFileAccessPolicy.canAccess(18, "worker", 18));
    }

    @Test
    void letsBackOfficeRolesDownloadAnyReportFile() {
        assertTrue(ReportFileAccessPolicy.canAccess(18, "operator", 99));
        assertTrue(ReportFileAccessPolicy.canAccess(18, "admin", 99));
        assertTrue(ReportFileAccessPolicy.canAccess(18, "superadmin", 99));
    }

    @Test
    void deniesOtherMembersAndWorkers() {
        assertFalse(ReportFileAccessPolicy.canAccess(18, "member", 99));
        assertFalse(ReportFileAccessPolicy.canAccess(18, "worker", 99));
        assertFalse(ReportFileAccessPolicy.canAccess(18, "caretaker", 99));
    }
}
