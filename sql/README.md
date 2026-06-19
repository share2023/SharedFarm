# SQL 目录说明

> 共享农庄平台 (SharedFarm3) 数据库脚本导航。
> 写于 2026-06-19，由 G-1 任务汇总：读 PDF 设计文档 + 当前 `sql/` + 当前 Java DAO 实际访问，三方对齐。

---

## 1. 文件总览

| 类别 | 文件 | 用途 | 执行环境 |
|------|------|------|---------|
| **新权威 Schema** | `init_project_full.sql` | 一站式全新库建表（基于当前 DAO 实况） | DEV / 新建库 |
| 旧权威 Schema | `init_full.sql` | 4 张表的历史快照（PDF 命名口径） | DEV / 历史追溯 |
| 旧增量 Schema | `init.sql` | 仅含 `ALTER TABLE member ...` 补丁 | DEV / 历史追溯 |
| Dev 种子 | `dev_seed.sql` | 6 角色 × 多账号占位种子（密码均为 `BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN`） | **DEV ONLY** |
| 旧 dev 种子 | `migration_test_users.sql` | 早期 test 用户，已被 `dev_seed.sql` 取代 | DEV / 历史追溯 |
| 迁移脚本 | `migration_*.sql` | 18 个增量 ALTER / UPDATE / CREATE INDEX | DEV（已上线库按顺序跑） |
| 密码兜底 | `migration_2026_06_19_wipe_residual_passwords.sql` | 把残留的真密码统一刷成占位符 | DEV ONLY |

`migration_*` 列表（按目录时间序）：
- `migration_worker_assign.sql` — worker 表加 `assigned_plot_id`
- `migration_farming_reserved.sql` — farming_record 加 `reserved`
- `migration_member_deleted_by.sql` — member 加 `deleted_by`
- `migration_perf_indexes.sql` — 性能索引合集
- `migration_refund_bank.sql` — refund_request 加银行字段
- `migration_review.sql` — review 表
- `migration_refund_original.sql` — refund_request 加 original_payment_*
- `migration_product_limit.sql` — product 字段长度限制
- `migration_offline_at.sql` — product / plot 加 `offline_at`
- `migration_coupon.sql` — coupon + member_coupon 表
- `migration_farming_settle.sql` — farming_record 加结算字段
- `migration_refund_unique.sql` — refund_request 唯一约束
- `migration_username_unique.sql` — member username 部分唯一索引
- `migration_product_emoji_image.sql` — product.image_url 支持 emoji
- `migration_superadmin.sql` — admin 账号角色升级
- `migration_farming_reserved.sql` / `migration_refund_*` — 见上

---

## 2. 执行顺序

### 2.1 全新数据库（推荐）

```bash
# 1) 建表（幂等，IF NOT EXISTS）
sqlcmd -S <host> -d <db> -U <user> -P <pwd> -C -i sql/init_project_full.sql

# 2) 种数据（DEV ONLY，密码均为占位符）
sqlcmd -S <host> -d <db> -U <user> -P <pwd> -C -i sql/dev_seed.sql
```

`init_project_full.sql` 已包含 PDF 设计文档 + init_full 旧表 + 所有 migration 演化列，
**不需要再跑任何 migration_*.sql**。

### 2.2 现有 dev 库（已有 init_full + migration 历史）

```bash
# 不要跑 init_project_full.sql（会与已存在的表冲突，尽管 IF NOT EXISTS 兜底）
# 沿用旧顺序：
sqlcmd ... -i sql/init.sql
sqlcmd ... -i sql/init_full.sql
sqlcmd ... -i sql/migration_*.sql   # 按时间序
sqlcmd ... -i sql/dev_seed.sql
```

如果想做"重置对齐"，可以：

```sql
-- 仅限 dev 库！
DROP DATABASE SharedFarm3;
CREATE DATABASE SharedFarm3;
-- 然后按 2.1 走
```

### 2.3 生产库

**禁止执行** `init_project_full.sql` / `init_full.sql` / `dev_seed.sql` /
`migration_test_users.sql` / `migration_2026_06_19_wipe_residual_passwords.sql`。
生产迁移按 DBA 评审过的 migration 子集执行。

---

## 3. 与 PDF 设计文档的 3 处刻意偏离

PDF（`sharedfarm3_pdf_extract.txt`，2026-05 版）定义了业务范围 + 基础命名，
但**不是当前代码的真相**。`init_project_full.sql` 按当前 DAO 代码实际访问为准：

| # | 表名 | PDF / init_full 写法 | 当前 DAO 写法 | 原因 |
|---|------|---------------------|---------------|------|
| 1 | `farming_task` | `task_node` / `worker_task`，字段 `task_name` / `planned_date` / `assignee_id` | `farming_task`，字段 `task_type` / `plan_date` / `staff_id` / `task_status` | 业务侧重命名后未回写 PDF |
| 2 | `adoption_task` | `adoption_task_node` | `adoption_task`，字段 `task_name` / `planned_date` / `staff_id` / `task_status` | 同上 |
| 3 | `farming_crop_detail` | `crop_name` / `plant_date` / `harvest_date` / `yield_amount` | `crop_id` / `plant_area` / `sow_date` / `expected_harvest_date` | DAO 改为外键引用 `crop` 表，产量迁到 `harvest` 表 |

**这三处偏离在 `init_project_full.sql` 顶部注释里再次明确**，避免后续 Agent 按 PDF 重构。

---

## 4. 新增表（init_full 缺、代码依赖）

| 表 | 说明 | 关键字段 |
|----|------|---------|
| `coupon` | 优惠券模板 | `coupon_id`, `name`, `discount_amount`, `valid_from`, `valid_to`, `is_disabled` |
| `member_coupon` | 用户领券 | `member_coupon_id`, `member_id`, `coupon_id`, `used_order_id`, `claim_date` |
| `review` | 商品评价 | `review_id`, `product_id`, `member_id`, `rating`, `content`, `created_at` |
| `crop` | 作物字典 | `crop_id`, `crop_name`, `growth_days` |
| `progress_report` | 通用进度上报 | `report_id`, `business_type`, `business_id`, `content`, `created_at` |
| `adoption_progress_report` | 认养进度上报（独立表） | 同上，分表存 |

---

## 5. Dev 种子账号约定

`dev_seed.sql` 中所有密码均为占位符：

```
BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN
```

- 应用层 `LoginServlet` 首次登录时检测到该占位符会强制改密（详见 `SeedPlaceholder` 工具类）。
- 不要把任何真实 BCrypt 哈希或明文口令写进 SQL / 文档 / 源码 / 日志。
- 历史残留兜底：`migration_2026_06_19_wipe_residual_passwords.sql`。

---

## 6. 维护约定

1. **DDL 优先放 init_project_full.sql**：新表 / 新字段先在它里面 `ALTER TABLE ... IF NOT EXISTS`，
   再单独抽 migration_*.sql 走历史库升级路径。
2. **不改 init.sql / init_full.sql**：它们是历史快照，错了就错着留档；新需求去 init_project_full。
3. **加新 migration 文件命名**：`migration_<feature>.sql`，头部写清楚目的 + 日期 + 风险点。
4. **加新 dev 种子**：往 `dev_seed.sql` 加，**不要**新建第二个种子文件。
5. **不要在本目录放真实 PII / 真实 Cookie / 真实口令**：项目根 `.gitignore` 已覆盖 `outputs/` 等本地临时区，
   SQL 文件本身必须保持占位符或合成数据。

---

## 7. 验收交叉引用

- `docs/verification/2026-06-19-acceptance.md` — 历年整改记录
- `docs/minmax/2026-06-19-minmax-remediation-framework.md` — P0/P1 整改框架
- `context/对话上下文.md` — 历次会话接力 + 用户偏好
- `logs/踩坑日志.md` — 已知踩坑（DB 残留密码 / WTP 部署同步 / Tomcat JSP 缓存等）
- `resources/资源清单.md` — 物理路径速查