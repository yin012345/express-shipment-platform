# 快递寄件平台（express-shipment-platform）

> 当前状态：**仅项目框架**。目录、模块边界、Harness 配置与工程规范已就绪，业务逻辑尚未实现。

依据 `KD-EXPRESS-PRD-001` 与 `KD-EXPRESS-TDD-001` 搭建，采用「Claude Code 的壳 + Codex 的规矩」：

- **壳（Claude Code 式）**：分层指令、Skills、Hooks、权限、子智能体，做进运行时。
- **规矩（Codex 式）**：`AGENTS.md` 只做目录页，细节拆到 `docs/`，硬约束与验证命令入库，环境边界靠配置强制。

## 技术基线

Java 17 · Spring Boot 3.x · Maven 多模块 · MySQL 8 · Redis 7 · RocketMQ 5 · 微信支付 API v3

## 目录地图

| 路径 | 作用 |
|---|---|
| `AGENTS.md` | 规范目录页（先读它） |
| `CLAUDE.md` | Claude Code 会话入口，指向 AGENTS.md |
| `docs/invariants.md` | 不可违反的硬约束 |
| `docs/verification.md` | 验证命令与提交门禁 |
| `.claude/` | 权限、钩子、技能、子智能体 |
| `modules/` | 业务模块骨架（common / order / payment / dispatch / reconciliation / infrastructure / bootstrap） |

## 快速开始

```bash
mvn -B verify          # 完整验证
mvn -q -DskipTests compile
git diff --check
```

需要本机 JDK 17；若 `JAVA_HOME` 指向 JDK 8，请先切换到 JDK 17 再执行 Maven。

## 设计原则

1. 同库模块化单体起步，按领域所有权拆包与拆表，不提前分布式化。
2. 支付事实、订单状态、派单状态三者分离，各自只由所属领域修改。
3. 本地事务 + 事务发件箱 + 幂等消费 + 主动查单 + T+1 对账，构成最终一致闭环。
4. 任何状态迁移、幂等、金额相关改动，必须同步更新测试与 `docs/` 规范。

详细规则见 `AGENTS.md`。
