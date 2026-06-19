-- ============================================================
-- 共享农庄平台 - 完整数据库初始化脚本（生产 Schema）
-- 基于代码实体类和数据库设计文档
-- 兼容 SQL Server
-- 可重复执行（幂等）
-- 本文件仅包含完整 DDL（24 张表的 CREATE/ALTER）。
-- 不包含任何 INSERT/UPDATE 语句。
-- 开发种子数据见 sql/dev_seed.sql（仅在开发环境运行）。
-- ============================================================

-- ============================================================
-- 一、会员表 (member)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'member' AND xtype = 'U')
CREATE TABLE member (
    member_id     INT           IDENTITY(1,1) PRIMARY KEY,
    username      NVARCHAR(50)  NOT NULL UNIQUE,
    password      NVARCHAR(100) NOT NULL,
    real_name     NVARCHAR(50)  NULL,
    id_card       NVARCHAR(20)  NULL,
    phone         NVARCHAR(20)  NULL,
    email         NVARCHAR(100) NULL,
    role          NVARCHAR(20)  DEFAULT N'member',
    approval_status NVARCHAR(20) DEFAULT N'待实名',
    created_at    DATETIME      DEFAULT GETDATE(),
    approved_by   INT           NULL,
    approved_at   DATETIME      NULL,
    is_deleted    BIT           DEFAULT 0,
    deleted_at    DATETIME      NULL,
    deleted_by    INT           NULL
);

-- ============================================================
-- 二、产品表 (product)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'product' AND xtype = 'U')
CREATE TABLE product (
    product_id    INT            IDENTITY(1,1) PRIMARY KEY,
    plot_id       INT            NULL,
    product_name  NVARCHAR(100)  NOT NULL,
    category      NVARCHAR(50)   NULL,
    price         DECIMAL(10,2)  DEFAULT 0,
    unit          NVARCHAR(20)   NULL,
    stock         INT            DEFAULT 0,
    origin        NVARCHAR(100)  NULL,
    organic_cert  NVARCHAR(100)  NULL,
    description   NVARCHAR(500)  NULL,
    image_url     NVARCHAR(200)  NULL,
    trace_code    NVARCHAR(100)  NULL,
    status        NVARCHAR(20)   DEFAULT N'上架'
);

-- ============================================================
-- 三、订单主表 (order_main)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'order_main' AND xtype = 'U')
CREATE TABLE order_main (
    order_id         INT            IDENTITY(1,1) PRIMARY KEY,
    member_id        INT            NOT NULL,
    order_date       DATETIME       DEFAULT GETDATE(),
    total_amount     DECIMAL(10,2)  DEFAULT 0,
    status           NVARCHAR(20)   DEFAULT N'待付款',
    shipping_address NVARCHAR(200)  NULL,
    receiver_name    NVARCHAR(50)   NULL,
    receiver_phone   NVARCHAR(20)   NULL,
    logistics_no     NVARCHAR(50)   NULL
);

-- ============================================================
-- 四、订单明细表 (order_item)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'order_item' AND xtype = 'U')
CREATE TABLE order_item (
    item_id      INT            IDENTITY(1,1) PRIMARY KEY,
    order_id     INT            NOT NULL,
    product_id   INT            NOT NULL,
    quantity     INT            DEFAULT 1,
    unit_price   DECIMAL(10,2)  DEFAULT 0
);

-- ============================================================
-- 五、购物车表 (cart)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'cart' AND xtype = 'U')
CREATE TABLE cart (
    cart_id    INT IDENTITY(1,1) PRIMARY KEY,
    member_id  INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT DEFAULT 1
);

-- ============================================================
-- 六、配送方式表 (delivery)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'delivery' AND xtype = 'U')
CREATE TABLE delivery (
    delivery_id     INT            IDENTITY(1,1) PRIMARY KEY,
    delivery_name   NVARCHAR(100)  NOT NULL,
    description     NVARCHAR(500)  NULL,
    price           DECIMAL(10,2)  DEFAULT 0,
    estimated_days  INT            DEFAULT 3,
    status          NVARCHAR(20)   DEFAULT N'启用',
    created_at      DATETIME       DEFAULT GETDATE()
);

-- ============================================================
-- 七、农田地块表 (plot)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'plot' AND xtype = 'U')
CREATE TABLE plot (
    plot_id    INT            IDENTITY(1,1) PRIMARY KEY,
    plot_name  NVARCHAR(100)  NOT NULL,
    location   NVARCHAR(200)  NULL,
    area       DECIMAL(10,2)  NULL,
    soil_type  NVARCHAR(50)   NULL,
    facilities NVARCHAR(200)  NULL,
    rent_price DECIMAL(10,2)  DEFAULT 0,
    status     NVARCHAR(20)   DEFAULT N'空闲',
    farm_id    INT            NULL
);

-- ============================================================
-- 八、认养记录表 (adoption_record)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'adoption_record' AND xtype = 'U')
CREATE TABLE adoption_record (
    record_id       INT            IDENTITY(1,1) PRIMARY KEY,
    member_id      INT            NOT NULL,
    resource_id    INT            NOT NULL,
    quantity       INT            DEFAULT 1,
    total_price    DECIMAL(10,2)  DEFAULT 0,
    apply_date     DATETIME       DEFAULT GETDATE(),
    approval_status NVARCHAR(20)  DEFAULT N'待审批'
);

-- ============================================================
-- 九、认养资源表 (adoption_resource)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'adoption_resource' AND xtype = 'U')
CREATE TABLE adoption_resource (
    resource_id    INT            IDENTITY(1,1) PRIMARY KEY,
    resource_name  NVARCHAR(100)  NOT NULL,
    resource_type  NVARCHAR(50)   NULL,
    price          DECIMAL(10,2)  DEFAULT 0,
    stock          INT            DEFAULT 0,
    description    NVARCHAR(500)  NULL,
    status         NVARCHAR(20)   DEFAULT N'上架'
);

-- ============================================================
-- 十、认养任务节点表 (adoption_task_node)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'adoption_task_node' AND xtype = 'U')
CREATE TABLE adoption_task_node (
    task_id          INT            IDENTITY(1,1) PRIMARY KEY,
    adoption_record_id INT         NOT NULL,
    task_name        NVARCHAR(100)  NULL,
    task_stage       NVARCHAR(50)   NULL,
    planned_date     DATE           NULL,
    actual_date      DATE           NULL,
    staff_id         INT            NULL,
    task_status      NVARCHAR(20)   DEFAULT N'待执行'
);

-- ============================================================
-- 十一、认养进度报告表 (adoption_progress_report)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'adoption_progress_report' AND xtype = 'U')
CREATE TABLE adoption_progress_report (
    report_id   INT            IDENTITY(1,1) PRIMARY KEY,
    task_id     INT            NOT NULL,
    staff_id    INT            NULL,
    report_date DATETIME       DEFAULT GETDATE(),
    farm_stage  NVARCHAR(50)   NULL,
    content     NVARCHAR(MAX)  NULL,
    image_url   NVARCHAR(500)  NULL
);

-- ============================================================
-- 十二、农事记录表 (farming_record)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'farming_record' AND xtype = 'U')
CREATE TABLE farming_record (
    record_id       INT            IDENTITY(1,1) PRIMARY KEY,
    member_id       INT            NOT NULL,
    plot_id         INT            NOT NULL,
    farming_mode    NVARCHAR(50)   NULL,
    apply_date      DATETIME       DEFAULT GETDATE(),
    approval_status NVARCHAR(20)  DEFAULT N'待审批',
    deposit         DECIMAL(10,2) DEFAULT 0,
    start_date      DATE           NULL,
    end_date        DATE           NULL,
    farming_status  NVARCHAR(20)   DEFAULT N'未开始',
    agreement_no    NVARCHAR(50)   NULL
);

-- ============================================================
-- 十三、农作物详情表 (farming_crop_detail)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'farming_crop_detail' AND xtype = 'U')
CREATE TABLE farming_crop_detail (
    detail_id        INT            IDENTITY(1,1) PRIMARY KEY,
    record_id        INT            NOT NULL,
    crop_name        NVARCHAR(100)  NULL,
    plant_date       DATE           NULL,
    harvest_date     DATE           NULL,
    yield_amount     DECIMAL(10,2)  DEFAULT 0,
    status           NVARCHAR(20)   DEFAULT N'种植中'
);

-- ============================================================
-- 十四、农事任务节点表 (task_node)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'task_node' AND xtype = 'U')
CREATE TABLE task_node (
    task_id       INT            IDENTITY(1,1) PRIMARY KEY,
    record_id     INT            NOT NULL,
    task_name     NVARCHAR(100)  NULL,
    task_stage    NVARCHAR(50)   NULL,
    planned_date  DATE           NULL,
    actual_date   DATE           NULL,
    assignee_id   INT            NULL,
    status        NVARCHAR(20)   DEFAULT N'待执行'
);

-- ============================================================
-- 十五、农事进度报告表 (progress_report)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'progress_report' AND xtype = 'U')
CREATE TABLE progress_report (
    report_id   INT            IDENTITY(1,1) PRIMARY KEY,
    task_id    INT            NOT NULL,
    staff_id   INT            NULL,
    report_date DATETIME       DEFAULT GETDATE(),
    farm_stage NVARCHAR(50)   NULL,
    content    NVARCHAR(MAX)  NULL,
    image_url  NVARCHAR(200)  NULL
);

-- ============================================================
-- 十六、农作物表 (crop)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'crop' AND xtype = 'U')
CREATE TABLE crop (
    crop_id         INT            IDENTITY(1,1) PRIMARY KEY,
    crop_name       NVARCHAR(100)  NOT NULL,
    variety          NVARCHAR(50)   NULL,
    growth_cycle    INT            DEFAULT 0,
    plant_season    NVARCHAR(50)   NULL,
    organic_standard NVARCHAR(100)  NULL
);

-- ============================================================
-- 十七、员工表 (worker)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'worker' AND xtype = 'U')
CREATE TABLE worker (
    worker_id   INT            IDENTITY(1,1) PRIMARY KEY,
    worker_name NVARCHAR(50)   NOT NULL,
    phone      NVARCHAR(20)   NULL,
    role       NVARCHAR(20)   DEFAULT N'worker',
    id_card    NVARCHAR(20)   NULL,
    created_at DATETIME       DEFAULT GETDATE(),
    status     NVARCHAR(20)   DEFAULT N'在职'
);

-- ============================================================
-- 十八、采收记录表 (harvest_record)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'harvest_record' AND xtype = 'U')
CREATE TABLE harvest_record (
    harvest_id    INT            IDENTITY(1,1) PRIMARY KEY,
    task_id       INT            NULL,
    harvest_date  DATETIME       DEFAULT GETDATE(),
    yield_amount  DECIMAL(10,2)  DEFAULT 0,
    quality       NVARCHAR(50)   NULL,
    notes         NVARCHAR(500)  NULL
);

-- ============================================================
-- 十九、退款申请表 (refund_request)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'refund_request' AND xtype = 'U')
CREATE TABLE refund_request (
    refund_id      INT            IDENTITY(1,1) PRIMARY KEY,
    order_id       INT            NOT NULL,
    member_id      INT            NOT NULL,
    refund_amount  DECIMAL(10,2)  DEFAULT 0,
    reason         NVARCHAR(500)  NULL,
    status         NVARCHAR(20)   DEFAULT N'待处理',
    apply_date     DATETIME       DEFAULT GETDATE(),
    process_date   DATETIME       DEFAULT NULL,
    process_by     INT            DEFAULT NULL
);

-- ============================================================
-- 二十、审批流程定义表 (approval_flow)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'approval_flow' AND xtype = 'U')
CREATE TABLE approval_flow (
    flow_id     INT            IDENTITY(1,1) PRIMARY KEY,
    flow_name   NVARCHAR(100)  NULL,
    business_type NVARCHAR(50) NULL,
    flow_steps  NVARCHAR(500)  NULL,
    created_at  DATETIME       DEFAULT GETDATE(),
    created_by  INT            NULL,
    status      NVARCHAR(20)   DEFAULT N'启用'
);

-- ============================================================
-- 二十一、审批记录表 (approval_record)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'approval_record' AND xtype = 'U')
CREATE TABLE approval_record (
    record_id         INT            IDENTITY(1,1) PRIMARY KEY,
    business_type     NVARCHAR(50)   NULL,
    business_id       INT            NULL,
    member_id         INT            NULL,
    status            NVARCHAR(20)   DEFAULT N'待审批',
    current_step      NVARCHAR(50)   NULL,
    apply_date        DATETIME       DEFAULT GETDATE(),
    approve_date      DATETIME       DEFAULT NULL,
    approver_id       INT            NULL,
    approver_comment  NVARCHAR(500)  NULL
);

-- ============================================================
-- 二十二、支付交易表 (payment_transaction)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'payment_transaction' AND xtype = 'U')
CREATE TABLE payment_transaction (
    transaction_id   INT            IDENTITY(1,1) PRIMARY KEY,
    order_id         INT            NULL,
    member_id        INT            NULL,
    type             NVARCHAR(20)   NULL,
    amount           DECIMAL(10,2)  DEFAULT 0,
    payment_method   NVARCHAR(50)   NULL,
    status           NVARCHAR(20)   DEFAULT N'待支付',
    transaction_date DATETIME       DEFAULT GETDATE(),
    remark           NVARCHAR(200)  NULL
);

-- ============================================================
-- 二十三、员工任务表 (worker_task)
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'worker_task' AND xtype = 'U')
CREATE TABLE worker_task (
    task_id         INT            IDENTITY(1,1) PRIMARY KEY,
    record_id       INT            NULL,
    worker_id       INT            NULL,
    task_type       NVARCHAR(50)   NULL,
    description     NVARCHAR(500)  NULL,
    status          NVARCHAR(20)   DEFAULT N'待执行',
    assigned_date   DATETIME       DEFAULT GETDATE(),
    completed_date  DATETIME       DEFAULT NULL
);

-- ============================================================
-- 二十四、溯源表 (traceability) - 全流程追溯
-- ============================================================
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'traceability' AND xtype = 'U')
CREATE TABLE traceability (
    trace_id      INT            IDENTITY(1,1) PRIMARY KEY,
    trace_code    NVARCHAR(50)   NOT NULL,
    product_id    INT            NULL,
    plot_id       INT            NULL,
    record_id     INT            NULL,
    stage         NVARCHAR(50)   NULL,
    stage_date    DATETIME       DEFAULT GETDATE(),
    operator_id   INT            NULL,
    content       NVARCHAR(MAX)   NULL,
    image_url     NVARCHAR(200)  NULL
);

-- ============================================================
-- （DDL 结束。共 24 张表。开发种子数据请使用 dev_seed.sql）
-- ============================================================

PRINT N'数据库 Schema 初始化完成，共创建 24 张表（无种子数据）';