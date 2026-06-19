-- ============================================================
-- DEV-ONLY seed data. DO NOT run against production.
-- ============================================================
-- 共享农庄平台 - 开发环境种子数据脚本
-- Run only against a dev database.
--
-- 合规说明：
--   1. 密码列一律使用占位符 BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN，
--      该占位符账号**不能直接登录**。
--      需要本地专用 bootstrap 脚本（或在数据库上手动 UPDATE）将 password
--      替换为真实 BCrypt 哈希后，账号才能登录。
--      应用层 MemberDao.login() 通过 SeedPlaceholder.isPlaceholder 识别占位符
--      并拒绝登录（日志 WARNING，等价于"账号不存在"）。
--   2. 身份证号使用模板 1XXXXXXXXXXXXXXXXXX（19 位，仅 1+17 个 X）。
--   3. 手机号使用模板 1XX00000000（11 位，1XX 前缀 + 8 个 0）。
--   4. 邮箱使用 dev_xxx@local.test 域。
--   5. 文件顶部已标注 DEV-ONLY，请勿在生产环境执行。
-- ============================================================

SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================
-- 一、member 表：管理员 + 测试会员 + 5 种角色边界账号
-- ============================================================

-- 1) 管理员（admin）
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'admin')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'admin', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'管理员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000001', N'dev_admin@local.test',
        N'admin', N'已实名');
GO

-- 2) 测试会员（testmember）
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testmember')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testmember', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试用户',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000002', N'dev_testmember@local.test',
        N'member', N'待实名');
GO

-- 3) 超级管理员（superadmin）
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'superadmin')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'superadmin', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'超级管理员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000003', N'dev_superadmin@local.test',
        N'superadmin', N'已实名');
GO

-- 4) 买家
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testbuyer')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testbuyer', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试买家',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000004', N'dev_buyer@local.test',
        N'member', N'已实名');
GO

-- 5) 工人
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testworker')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testworker', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试工人',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000005', N'dev_worker@local.test',
        N'worker', N'已实名');
GO

-- 6) 运营
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testoperator')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testoperator', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试运营',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000006', N'dev_operator@local.test',
        N'operator', N'已实名');
GO

-- 7) 管理员（testadmin）
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testadmin')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testadmin', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试管理员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000007', N'dev_admin2@local.test',
        N'admin', N'已实名');
GO

-- 8) 超管（testsuper）
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testsuper')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testsuper', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'测试超管',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000008', N'dev_super@local.test',
        N'superadmin', N'已实名');
GO

-- 9) 待审
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testpending')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testpending', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'待审会员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000009', N'dev_pending@local.test',
        N'member', N'待审核');
GO

-- 10) 已拒
IF NOT EXISTS (SELECT 1 FROM member WHERE username = N'testrejected')
INSERT INTO member (username, password, real_name, id_card, phone, email, role, approval_status)
VALUES (N'testrejected', N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN', N'已拒会员',
        N'1XXXXXXXXXXXXXXXXXX', N'1XX00000010', N'dev_rejected@local.test',
        N'member', N'已拒绝');
GO

-- ============================================================
-- 二、delivery 表：3 种配送方式
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM delivery WHERE delivery_name = N'快递配送')
    INSERT INTO delivery (delivery_name, description, price, estimated_days, status)
    VALUES (N'快递配送', N'全国大部分地区 3-5 天送达', 0, 5, N'启用');
GO

IF NOT EXISTS (SELECT 1 FROM delivery WHERE delivery_name = N'同城专送')
    INSERT INTO delivery (delivery_name, description, price, estimated_days, status)
    VALUES (N'同城专送', N'当日或次日达', 10.00, 1, N'启用');
GO

IF NOT EXISTS (SELECT 1 FROM delivery WHERE delivery_name = N'冷链配送')
    INSERT INTO delivery (delivery_name, description, price, estimated_days, status)
    VALUES (N'冷链配送', N'全程冷链，新鲜保障', 30.00, 2, N'启用');
GO

-- ============================================================
-- 三、worker 表：3 个测试工人
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM worker WHERE worker_name = N'张三')
    INSERT INTO worker (worker_name, phone, role, id_card, status)
    VALUES (N'张三', N'1XX00000011', N'worker', N'1XXXXXXXXXXXXXXXXXX', N'在职');
GO

IF NOT EXISTS (SELECT 1 FROM worker WHERE worker_name = N'李四')
    INSERT INTO worker (worker_name, phone, role, id_card, status)
    VALUES (N'李四', N'1XX00000012', N'staff', N'1XXXXXXXXXXXXXXXXXX', N'在职');
GO

-- testworker 对应的 worker 表记录（与 member.username 关联）
IF NOT EXISTS (SELECT 1 FROM worker WHERE worker_name = N'testworker')
    INSERT INTO worker (worker_name, phone, role, id_card, status)
    VALUES (N'testworker', N'1XX00000005', N'worker', N'1XXXXXXXXXXXXXXXXXX', N'在职');
GO

-- ============================================================
-- 四、首次登录升级说明（占位符机制）
-- ============================================================
-- 上述插入的 password 列值为 BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN，
-- 它不是 BCrypt 哈希也不是明文密码，仅是一个标记字符串。
-- 应用层 MemberDao.login() 通过 SeedPlaceholder.isPlaceholder 识别该占位符，
-- 命中后记录 WARNING 日志并直接返回 null（等价于"账号不存在 / 密码错误"），
-- 不会进入 BCrypt 校验（避免 InvalidPasswordException 异常污染日志）。
--
-- 因此脚本导入后的种子账号**不能直接登录**，必须由部署侧通过本地专用 bootstrap
-- 流程将 password 替换为真实 BCrypt 哈希后才能登录。
-- 应用层当前不提供自服务"首次登录设置密码"入口。

-- ============================================================
-- 五、本地 bootstrap：把占位符替换为真实 BCrypt 哈希
-- ============================================================
-- 立即可用的方式（请把 <bcrypt-of-your-choice> 替换为你本机用 BCrypt 工具
-- 生成的真实哈希，例如 BCrypt.hashpw("YourPass!", BCrypt.gensalt()) 的输出）：
--
--   UPDATE member
--   SET password = '<bcrypt-of-your-choice>'
--   WHERE password = N'BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN';
--
-- 执行后再用你设定的明文密码登录即可。

PRINT N'DEV-ONLY 种子数据导入完成。密码为占位符 BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN；不可直接登录，需 bootstrap 设置真实密码。';
GO
