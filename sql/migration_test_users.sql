-- ============================================================
-- DEV-ONLY seed data. Do NOT run against production.
-- ============================================================
-- SharedFarm3 - 测试用户迁移
-- 5 种角色各 1 个 + 2 个边界账号（待审/已拒）
--
-- 密码列使用占位符 BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN。
-- 本脚本中的账号**不能直接登录**，需要本地 bootstrap 流程
-- （在数据库上手动 UPDATE password 为真实 BCrypt 哈希）才能登录。
-- 应用层 MemberDao.login() 通过 SeedPlaceholder.isPlaceholder 识别占位符并拒绝登录。
-- 详细说明见 sql/dev_seed.sql 顶部注释及末尾的 bootstrap 章节。
--
-- 身份证/手机/邮箱均使用合成占位符：
--   id_card: 1XXXXXXXXXXXXXXXXXX
--   phone:   1XX000000NN
--   email:   dev_xxx@local.test
-- ============================================================

SET QUOTED_IDENTIFIER ON;
GO

-- 1) 买家
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testbuyer')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testbuyer', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试买家',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000004', N'dev_buyer@local.test',
        N'member', N'已实名');
GO

-- 2) 工人
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testworker')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testworker', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试工人',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000005', N'dev_worker@local.test',
        N'worker', N'已实名');
GO

-- 3) 运营
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testoperator')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testoperator', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试运营',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000006', N'dev_operator@local.test',
        N'operator', N'已实名');
GO

-- 4) 管理员
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testadmin')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testadmin', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试管理员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000007', N'dev_admin2@local.test',
        N'admin', N'已实名');
GO

-- 5) 超管
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testsuper')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testsuper', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试超管',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000008', N'dev_super@local.test',
        N'superadmin', N'已实名');
GO

-- 6) 待审
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testpending')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testpending', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'待审会员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000009', N'dev_pending@local.test',
        N'member', N'待审核');
GO

-- 7) 已拒
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testrejected')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testrejected', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'已拒会员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000010', N'dev_rejected@local.test',
        N'member', N'已拒绝');
GO

-- 给 testworker 在 worker 表建一条记录（注意：worker 表是独立表，主键 worker_id，
-- 通过 worker_name 与 member.username 关联）
IF NOT EXISTS (SELECT 1 FROM worker WHERE worker_name = N'testworker')
INSERT INTO worker (worker_name, phone, role, id_card, status)
VALUES (N'testworker', N'1XX00000005', N'worker', N'1XXXXXXXXXXXXXXXXXX', N'在职');
GO

PRINT N'DEV-ONLY 测试用户迁移完成（密码为占位符，不可直接登录，需 bootstrap）';
GO
