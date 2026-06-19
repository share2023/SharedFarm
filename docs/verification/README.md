# 验证清单（Verification Checklist）

> 适用范围：SharedFarm3 共享农庄系统的每次交付前自检。
> 维护者：项目 owner。任一步失败，必须修好后再交付；不要"先上线后修"。

## 一键自检表

| Step | 检查项       | 命令                                                                                                                                                        | 期望                                                              |
| ---- | ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| 1    | 编译         | `mvn -q -DskipTests compile`                                                                                                                                | exit 0                                                            |
| 2    | 跑测试       | `mvn -q test`                                                                                                                                               | exit 0，所有用例全绿                                              |
| 3    | 打 WAR       | `mvn -q package`                                                                                                                                            | exit 0，`target/SharedFarm.war` 生成                              |
| 4    | JSP 静态检查 | `node <workspace>/work/verify_sharedfarm_static.js`                                                                                       | 无输出 / pass                                                    |
| 5    | 部署同步检查 | `node <workspace>/work/check_sharedfarm_deploy_sync.js`                                                                                    | 无输出 / pass                                                    |
| 6    | 敏感字段扫描 | `rg -n "admin123\|test123\|123456\|JSESSIONID\|-P\s+\S+\|DB_PASSWORD\s*=" <project-root> -uuu -g "!target/**" -g "!wtpwebapps/**" -g "!*.log"` | 无真实凭据 / 真实 Cookie / 真实 PII；允许 `YOUR_PASSWORD_HERE` / `YOUR_DB_USER_HERE` / `BCRYPT_HASH_REPLACE_ON_FIRST_LOGIN` 占位符与元规则说明命中，并逐条解释 |
| 7    | SQL 敏感扫描 | `rg -n "admin123\|test123\|member123\|110101\|138001\|139000\|@test\.com\|@farm\.com" <project-root>/sql`                                            | 仅 `dev_seed.sql` / `migration_test_users.sql`（合成种子，非生产） |

## 何时加测试

下列任一变更**必须**同步加测试 / 更新测试：

1. 业务状态白名单新增或重命名（参考 `StatusWhitelists`）
2. 角色判定逻辑变更（参考 `RoleUtil`）
3. 入参校验收紧或放宽（如长度上限、正则）
4. 数据库 CHECK 约束调整
5. 新增 servlets / DAO 的关键判空与状态流转

> 测试是合同。先改测试让它红，再改实现让它绿，最后再交付。

## 已有最小回归

- `src/test/java/com/sharedfarm/util/RoleUtilTest.java`：20 个用例，覆盖 RBAC 三角色 + 闸门 + null/空串/非 String 输入
- `src/test/java/com/sharedfarm/util/SeedPlaceholderTest.java`：8 个用例，覆盖占位符常量 / 真实 BCrypt / 空串 / null / 大小写差异 / 前后空白 / 前缀
- `src/test/java/com/sharedfarm/util/StatusWhitelistTest.java`：17 个用例，覆盖 5 类业务白名单 + flow_steps JSON 形态与长度

总计 **45 个用例**。执行 `mvn -q test` 一次跑完。

> FR3-2 (2026-06-19) 重跑结果：45/45 passed、0 failures、0 errors、0 skipped；日志见 `build_final_sync.log`（git-ignored via `*.log`）。

## 已知阻塞（截至 2026-06-19 FR3 收尾）

- 本机未安装 Maven（`mvn` 不在 PATH）；构建机统一安装 mvn 3.9.x 之前，由 IDE 自带 Maven 入口触发。
- **Tomcat + SQL Server 运行时验收矩阵未执行 / 阻塞**（5 角色 × ~10 链路）。阻塞原因：当前会话无运行中的 Tomcat + SQL Server 不可达；启动 SQL Server + Tomcat 后按本文件 + `2026-06-19-acceptance.md` 第五节补跑。
- 任何调用方尚未替换为 `StatusWhitelists`（硬编码 if/switch 仍存在于 servlets）——属于 P1-2 范围，本轮不动。