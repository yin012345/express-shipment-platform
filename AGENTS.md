# AGENTS.md — 快递寄件平台

本文件是**目录页**，不是百科全书。细节写在 `docs/`，硬约束写在 `docs/invariants.md`。新增知识先建文档，再在这里加一行链接。

## 项目状态

- 阶段：framework-only，仅框架，不含业务实现。
- 依据：`KD-EXPRESS-PRD-001`、`KD-EXPRESS-TDD-001`。
- 技术基线：Java 17 / Spring Boot 3.x / MySQL 8 / Redis 7 / RocketMQ 5 / 微信支付 API v3。

## 先读什么

| 任务 | 必读 |
|---|---|
| 任何改动 | 本文件 + `docs/invariants.md` |
| 改表、状态机、幂等 | `docs/invariants.md` + `docs/module-boundaries.md` |
| 写接口、写应用服务 | `docs/coding-conventions.md` |
| 提交前 | `docs/verification.md` |

## 模块地图

| 模块 | 所有权 | 依赖 |
|---|---|---|
| `common` | 共享内核：金额类型、状态枚举、幂等键、端口接口、错误码 | 无 |
| `order` | `express_order`、`biz_status_log`、订单 API | → common |
| `payment` | `payment_order`、`payment_notify_inbox`、支付 API 与统一确认入口 | → common |
| `dispatch` | `dispatch_order`、`rider_offer`、派单与接单 API | → common |
| `reconciliation` | 对账差异、退款兜底、补偿命令 | → common |
| `infrastructure` | outbox 发布、inbox、MQ、Redis、微信客户端、安全配置 | → common |
| `bootstrap` | 组装与启动、对外配置 | → 全部 |

依赖方向只允许 `bootstrap → 领域模块 → common`，`infrastructure` 实现 `common` 中的端口。领域模块不得直接依赖 `infrastructure`。

## 硬约束（摘要，完整版见 docs/invariants.md）

1. 金额一律 `BIGINT` 存分，禁止浮点；币种固定 CNY。
2. 订单 / 支付 / 派单状态分离，各自只由所属领域修改。
3. 通知与查单必须汇入同一个支付成功确认入口，不得各自写状态。
4. 业务更新与 outbox 同一本地事务；事务内禁止远程调用。
5. MQ 至少一次投递；消费端 inbox + 业务唯一键双重幂等。
6. 关单先查微信；关单后收到成功支付走退款，禁止派单。
7. 骑手接单用条件更新，只有一个赢家；旧事件不得覆盖新状态。
8. 密钥不入代码、不入日志；个人信息日志脱敏。
9. 回滚不得删除支付事实、状态流水与 outbox。

## 验证命令

```bash
mvn -B verify
mvn -q -DskipTests compile
git diff --check
```

提交前必须通过上面的命令；改动状态机或幂等逻辑时必须新增对应测试。

## 工作方式

1. 先读目录页与对应文档，再动手；不要凭印象猜状态机。
2. 小步改动。每个状态迁移、幂等、金额相关改动都要有测试。
3. 新增规范写进 `docs/`，再回到本文件加链接；不要往本文件堆长规则。
4. 不确定时提问，不要自行假设业务规则。

## Harness 配置

| 位置 | 作用 |
|---|---|
| `.claude/settings.json` | 权限与生命周期钩子 |
| `.claude/hooks/` | 确定性检查脚本（危险命令拦截、改动检查、收尾检查） |
| `.claude/skills/` | 按需加载的能力包：`harness-check`、`tdd-align` |
| `.claude/agents/` | 子智能体：`code-reviewer`、`ddl-guardian`、`test-writer` |

不要随意修改 `.claude/hooks/`；修改后必须重跑 `docs/verification.md` 的全部检查。
