# SharedFarm3 — Database Credential Injection

> **WARNING — PLACEHOLDERS, NOT CREDENTIALS**
>
> The values shipped in `setenv.bat` / `setenv.sh` are **placeholders only** (`YOUR_DB_USER_HERE`, `YOUR_PASSWORD_HERE`, localhost URL). They are non-real and must be overridden in every deployed environment (production / staging / demo) before Tomcat starts. Never commit real DB credentials into this repository or into the deployed `setenv` file — use a secret store (Windows Credential Manager, HashiCorp Vault, AWS Secrets Manager, etc.) instead.

The database password is intentionally **NOT** stored in `web.xml` or any Java source file. `DBUtil.java` reads `DB_URL`, `DB_USER`, `DB_PASSWORD` at runtime in this priority order: JVM system property (`-D`) → environment variable → ServletContext init parameter. Keeping credentials out of the WAR means a leaked build artifact never exposes the production password, and rotating a password does not require recompilation.

## Three ways to inject the credentials

1. **Environment variables** — export `DB_URL`, `DB_USER`, `DB_PASSWORD` in the OS shell that launches Tomcat (works on both Windows and Linux; survives restarts via systemd unit / Windows service config).
2. **`setenv.bat` / `setenv.sh`** — Tomcat automatically sources `$CATALINA_HOME\bin\setenv.bat` (Windows) or `$CATALINA_HOME/bin/setenv.sh` (Linux) at startup if the file exists. This is the canonical, recommended approach.
3. **JVM `-D` system properties** — add `-DDB_URL=...`, `-DDB_USER=...`, `-DDB_PASSWORD=...` to `JAVA_OPTS` in `catalina.bat` / `catalina.sh`. This takes highest priority in `DBUtil`.

## For Tomcat

- **Windows**: copy `setenv.bat` to `%CATALINA_HOME%\bin\`, then edit the file and replace `YOUR_PASSWORD_HERE` with the real SA password.
- **Linux**: copy `setenv.sh` to `$CATALINA_HOME/bin/`, `chmod +x setenv.sh`, and replace `YOUR_PASSWORD_HERE`.

After editing, restart Tomcat. Verify by checking the startup log — if a credential is missing, `DBUtil` throws `IllegalStateException("DB_PASSWORD 未配置...")`.

## For `-D` system properties

Add the following lines to the top of `catalina.bat` (Windows) or `catalina.sh` (Linux), inside the section that defines `JAVA_OPTS`:

```
set JAVA_OPTS=%JAVA_OPTS% -DDB_URL=jdbc:sqlserver://localhost:1433;instanceName=SQLEXPRESS;databaseName=SharedFarm;encrypt=false;trustServerCertificate=true;loginTimeout=30
set JAVA_OPTS=%JAVA_OPTS% -DDB_USER=YOUR_DB_USER_HERE
set JAVA_OPTS=%JAVA_OPTS% -DDB_PASSWORD=YOUR_PASSWORD_HERE
```

(Linux equivalent uses `JAVA_OPTS="$JAVA_OPTS -D..."`.)

## Report file storage and HTTPS

- Uploaded report files are stored outside the deployed web application. Set `REPORT_STORAGE_DIR` to a writable directory outside `webapps`; if omitted, the application uses `<catalina.base>/sharedfarm-reports`.
- Do not point `REPORT_STORAGE_DIR` at the deployed application directory or any path below `webapps`.
- The versioned `web.xml` requires secure session cookies. Production and staging must use HTTPS. Local HTTP testing requires a local-only deployment override and must never change the versioned default.

## Security notes

- Never commit a real password to git. `YOUR_PASSWORD_HERE` is a placeholder; replace locally before deployment.
- On Windows, prefer Windows Credential Manager or a service-account secret over plaintext in `setenv.bat` if your threat model requires it.
- Rotate `YOUR_PASSWORD_HERE` by editing the deployed `setenv` file and restarting Tomcat — no rebuild needed.
