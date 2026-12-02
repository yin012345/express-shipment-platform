---
name: tdd-align
description: 当改动涉及状态机、事务边界、幂等键、DDL 或支付事实时加载，先对齐 KD-EXPRESS-TDD-001 的设计约束再动手。
---

# TDD Align

本项目最容易出错的不是语法，而是把状态、资金和消息边界混在一起。改动前必须对齐设计文档。

## 触发

- 新增或修改状态枚举、状态迁移
- 新增/修改 DDL、唯一键、索引
- 改动支付通知、查单、outbox、inbox、退款
- 改动骑手接单或派单唯一性

## 步骤

1. 读 `docs/invariants.md`，逐条比对本次改动是否触碰硬约束。
2. 读 `docs/module-boundaries.md`，确认改动落在正确的模块，依赖方向未被破坏。
3. 若涉及数据库，读 `docs/coding-conventions.md` 中的 DDL 规则；金额必须为 `BIGINT` 分，状态流水只追加。
4. 输出三件事再动手：
   - 受影响的硬约束编号
   - 需要新增/修改的测试清单
   - 需要同步更新的 `docs/` 文件

## 禁止

- 不得用 `UPDATE ... SET payment_status='SUCCESS'` 之类的直接改库代替领域命令。
- 不得在数据库事务内调用微信、MQ、Redis 或骑手服务。
- 不得用滚动截断丢弃支付事实；状态推进必须可重放。
