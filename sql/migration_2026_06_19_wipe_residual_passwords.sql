-- ============================================================
-- DEV-ONLY data patch. Do NOT run against production.
-- ============================================================
-- SharedFarm3 - wipe residual real passwords on member table
-- SQL Server 2012+, SharedFarm database. Data-only UPDATE, no schema change.
--
-- Context (2026-06-19 follow-up):
--   FT-2 changed sql/dev_seed.sql and sql/migration_test_users.sql to use
--   the placeholder BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN for newly inserted rows,
--   but did NOT wipe pre-existing dev rows. 13 stale accounts still carry
--   plaintext (123456) or real BCrypt hashes, so DB state diverged from
--   dev_seed.sql contract ("seed accounts cannot log in directly").
--
-- This script brings DB state back in line: every member row's password is
-- either the placeholder or a real BCrypt hash the developer set deliberately
-- via bootstrap (see dev_seed.sql section 5).
--
-- Run only against a dev DB. Never write plaintext or real passwords back.
-- ============================================================

SET QUOTED_IDENTIFIER ON;
GO

-- (1) plaintext residuals (5)
UPDATE member SET password = N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN'
WHERE username IN (N'staff_li', N'staff_zhao', N'vip_lin', N'vip_liu', N'vip_zhou');
GO

-- (2) BCrypt-hashed residuals (9 = 5 dev_seed legacy + 4 e2e_user_* RegisterServlet auto)
UPDATE member SET password = N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN'
WHERE username IN (N'staff_zhang', N't', N'vip_chen', N'vip_sun', N'vip_wu',
                   N'e2e_user_1781597757', N'e2e_user_1781598092',
                   N'e2e_user_1781600398', N'e2e_user_1781600490');
GO

-- (3) defensive sweep: any row whose password is neither BCrypt-shaped ($2*) nor
-- the placeholder is wiped. Future re-runs of this script stay idempotent.
UPDATE member SET password = N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN'
WHERE password NOT LIKE N'$2%'
  AND password <> N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN';
GO

PRINT N'DEV-ONLY wipe complete: residual passwords overwritten to placeholder.';
GO