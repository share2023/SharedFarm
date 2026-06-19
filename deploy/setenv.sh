#!/bin/sh
# ============================================================
#  SharedFarm3 — Tomcat setenv (sh/bash)
#  WARNING: The values below are NON-REAL placeholders.
#  They MUST be overridden in every deployed environment
#  (production / staging / demo) via the OS environment,
#  a secret manager, or your CI/CD vault.
#  Do NOT commit real DB credentials into this file.
# ============================================================
export DB_URL='jdbc:sqlserver://localhost:1433;instanceName=SQLEXPRESS;databaseName=SharedFarm;encrypt=false;trustServerCertificate=true;loginTimeout=30'
export DB_USER='YOUR_DB_USER_HERE'
export DB_PASSWORD='YOUR_PASSWORD_HERE'
export CATALINA_HOME=/opt/tomcat/apache-tomcat-10.1.54
