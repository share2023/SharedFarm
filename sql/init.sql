-- ============================================================
-- 共享农庄平台数据库初始化脚本（生产 Schema）
-- 执行方式：在 SQL Server Management Studio 中打开执行
-- 可重复执行（幂等）
-- 本文件仅包含 DDL（CREATE/ALTER TABLE、CREATE INDEX）。
-- 不包含任何 INSERT/UPDATE 语句。
-- 开发种子数据见 sql/dev_seed.sql（仅在开发环境运行）。
-- ============================================================

-- ============================================================
-- 一、修改 member 表结构（适配应用层）
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'id_card')
    ALTER TABLE member ADD id_card NVARCHAR(20) NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'approval_status')
    ALTER TABLE member ADD approval_status NVARCHAR(20) DEFAULT N'待实名';

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'created_at')
    ALTER TABLE member ADD created_at DATETIME DEFAULT GETDATE();

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'approved_by')
    ALTER TABLE member ADD approved_by INT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'approved_at')
    ALTER TABLE member ADD approved_at DATETIME NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'is_deleted')
    ALTER TABLE member ADD is_deleted BIT DEFAULT 0;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'deleted_at')
    ALTER TABLE member ADD deleted_at DATETIME NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'deleted_by')
    ALTER TABLE member ADD deleted_by INT NULL;

-- ============================================================
-- 二、创建缺失的业务表
-- ============================================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='worker' AND xtype='U')
CREATE TABLE worker (
    worker_id INT IDENTITY(1,1) PRIMARY KEY,
    worker_name NVARCHAR(50) NOT NULL,
    phone NVARCHAR(20),
    role NVARCHAR(20) DEFAULT N'worker',
    id_card NVARCHAR(20),
    created_at DATETIME DEFAULT GETDATE(),
    status NVARCHAR(20) DEFAULT N'在职'
);

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='delivery' AND xtype='U')
CREATE TABLE delivery (
    delivery_id INT IDENTITY(1,1) PRIMARY KEY,
    delivery_name NVARCHAR(100) NOT NULL,
    description NVARCHAR(500),
    price DECIMAL(10,2) DEFAULT 0,
    estimated_days INT DEFAULT 3,
    status NVARCHAR(20) DEFAULT N'启用',
    created_at DATETIME DEFAULT GETDATE()
);

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='refund_request' AND xtype='U')
CREATE TABLE refund_request (
    refund_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    member_id INT NOT NULL,
    refund_amount DECIMAL(10,2),
    reason NVARCHAR(500),
    status NVARCHAR(20) DEFAULT N'待处理',
    apply_date DATETIME DEFAULT GETDATE(),
    process_date DATETIME DEFAULT NULL,
    process_by INT DEFAULT NULL
);

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='approval_flow' AND xtype='U')
CREATE TABLE approval_flow (
    flow_id INT IDENTITY(1,1) PRIMARY KEY,
    flow_name NVARCHAR(100),
    business_type NVARCHAR(50),
    flow_steps NVARCHAR(500),
    created_at DATETIME DEFAULT GETDATE(),
    created_by INT,
    status NVARCHAR(20) DEFAULT N'启用'
);

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='approval_record' AND xtype='U')
CREATE TABLE approval_record (
    record_id INT IDENTITY(1,1) PRIMARY KEY,
    business_type NVARCHAR(50),
    business_id INT,
    member_id INT,
    status NVARCHAR(20) DEFAULT N'待审批',
    current_step NVARCHAR(50),
    apply_date DATETIME DEFAULT GETDATE(),
    approve_date DATETIME DEFAULT NULL,
    approver_id INT,
    approver_comment NVARCHAR(500)
);

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='payment_transaction' AND xtype='U')
CREATE TABLE payment_transaction (
    transaction_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT,
    member_id INT,
    type NVARCHAR(20),
    amount DECIMAL(10,2),
    payment_method NVARCHAR(50),
    status NVARCHAR(20) DEFAULT N'待支付',
    transaction_date DATETIME DEFAULT GETDATE(),
    remark NVARCHAR(200)
);

-- ============================================================
-- （DDL 结束。开发种子数据请使用 dev_seed.sql）
-- ============================================================