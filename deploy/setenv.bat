@echo off
REM ============================================================
REM  SharedFarm3 — Tomcat setenv (Windows)
REM  WARNING: The values below are NON-REAL placeholders.
REM  They MUST be overridden in every deployed environment
REM  (production / staging / demo) via the OS environment,
REM  Windows Credential Manager, or your secret store.
REM  Do NOT commit real DB credentials into this file.
REM ============================================================
set DB_URL=jdbc:sqlserver://localhost:1433;instanceName=SQLEXPRESS;databaseName=SharedFarm;encrypt=false;trustServerCertificate=true;loginTimeout=30
set DB_USER=YOUR_DB_USER_HERE
set DB_PASSWORD=YOUR_PASSWORD_HERE
set CATALINA_HOME=<YOUR_TOMCAT_HOME>
