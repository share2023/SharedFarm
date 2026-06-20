package com.sharedfarm.util;

import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;

public final class StoredReportFile {

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of(
            ".jpg", ".jpeg", ".png", ".pdf", ".doc", ".docx");
    private static final Pattern FILE_NAME_PATTERN = Pattern.compile(
            "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"
                    + "\\.(jpg|jpeg|png|pdf|doc|docx)$");
    private static final String LEGACY_WEB_PATH_PREFIX = "images/reports/";

    private StoredReportFile() {
    }

    public static String createFileName(String extension) {
        String normalizedExtension = extension == null ? "" : extension.toLowerCase(Locale.ROOT);
        if (!ALLOWED_EXTENSIONS.contains(normalizedExtension)) {
            throw new IllegalArgumentException("Unsupported report file extension");
        }
        return UUID.randomUUID() + normalizedExtension;
    }

    public static boolean isValidFileName(String fileName) {
        return fileName != null && FILE_NAME_PATTERN.matcher(fileName).matches();
    }

    public static String extractFileName(String storedReference) {
        if (isValidFileName(storedReference)) {
            return storedReference;
        }
        if (storedReference != null && storedReference.startsWith(LEGACY_WEB_PATH_PREFIX)) {
            String fileName = storedReference.substring(LEGACY_WEB_PATH_PREFIX.length());
            return isValidFileName(fileName) ? fileName : null;
        }
        return null;
    }

    public static Path resolve(Path storageRoot, String fileName) {
        if (!isValidFileName(fileName)) {
            throw new IllegalArgumentException("Invalid stored report file name");
        }
        return storageRoot.toAbsolutePath().normalize().resolve(fileName);
    }

    public static Path resolveStorageRoot(String configuredDirectory, String catalinaBase) {
        if (configuredDirectory != null && !configuredDirectory.isBlank()) {
            return Paths.get(configuredDirectory).toAbsolutePath().normalize();
        }
        Path baseDirectory = catalinaBase == null || catalinaBase.isBlank()
                ? Paths.get(System.getProperty("java.io.tmpdir"))
                : Paths.get(catalinaBase);
        return baseDirectory.toAbsolutePath().normalize().resolve("sharedfarm-reports");
    }

    public static String toDownloadPath(String fileName) {
        if (!isValidFileName(fileName)) {
            throw new IllegalArgumentException("Invalid stored report file name");
        }
        return "/reports/download?file=" + fileName;
    }
}
