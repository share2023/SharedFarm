package com.sharedfarm.util;

import org.junit.jupiter.api.Test;

import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class StoredReportFileTest {

    @Test
    void acceptsGeneratedUuidFileNameWithAllowedExtension() {
        assertTrue(StoredReportFile.isValidFileName("123e4567-e89b-12d3-a456-426614174000.jpg"));
        assertTrue(StoredReportFile.isValidFileName("123e4567-e89b-12d3-a456-426614174000.pdf"));
    }

    @Test
    void rejectsTraversalAndUnsupportedFileNames() {
        assertFalse(StoredReportFile.isValidFileName("../private.pdf"));
        assertFalse(StoredReportFile.isValidFileName("images/reports/123e4567-e89b-12d3-a456-426614174000.jpg"));
        assertFalse(StoredReportFile.isValidFileName("123e4567-e89b-12d3-a456-426614174000.exe"));
    }

    @Test
    void resolvesOnlyBelowConfiguredPrivateStorageRoot() {
        Path root = Path.of("build", "private-reports");
        Path file = StoredReportFile.resolve(root, "123e4567-e89b-12d3-a456-426614174000.png");

        assertEquals(root.toAbsolutePath().normalize().resolve("123e4567-e89b-12d3-a456-426614174000.png"), file);
    }

    @Test
    void createsControlledDownloadPathInsteadOfStaticImagePath() {
        assertEquals(
                "/reports/download?file=123e4567-e89b-12d3-a456-426614174000.jpeg",
                StoredReportFile.toDownloadPath("123e4567-e89b-12d3-a456-426614174000.jpeg"));
    }
}
