# 架构概览

> 框架阶段文档。描述模块边界、依赖方向与运行时形态，不描述尚未实现的代码。

## 一句话方案

订单服务先持久化业务订单；支付服务通过微信 API v3 创建支付单，以验签通知或主动查单确认支付事实；支付成功、订单推进和 outbox 在同一数据库事务内提交；派单消费者以 inbox 和业务唯一键保证幂等；超时关单先查单，迟到支付自动退款；T+1 对账兜底。

## 运行时形态

Demo 阶段采用**同库模块化单体**：一个 Spring Boot 进程，按包与 Maven 模块隔离领域所有权。这样可以把精力放在事务边界、幂等和状态机上，而不是分布式中间件本身。演进到多服务时，代码包边界即服务拆分边界。

```
微信小程序 / 骑手端 / 运营后台
            │
       bootstrap（组装层）
            │
  ┌─────────┼─────────┬─────────────┐
  │         │         │             │
order   payment   dispatch   reconciliation
  └─────────┴────┬────┴─────────────┘
                 │（端口）
           infrastructure
        outbox / inbox / MQ / Redis / 微信客户端
                 │
              common
```

## 依赖规则

- `bootstrap` 可以依赖所有模块，负责组装与配置。
- 领域模块 (`order` / `payment` / `dispatch` / `reconciliation`) 只依赖 `common`。
- `infrastructure` 依赖 `common`，实现 `common` 中声明的端口。
- 领域模块**不得**直接依赖 `infrastructure`，不得在领域代码里写死 MQ 或微信 SDK 调用。

## 关键机制落点

| 机制 | 所在模块 | 说明 |
|---|---|---|
| 订单幂等键 | order | 同一用户 + Idempotency-Key 唯一 |
| 支付成功统一入口 | payment | 通知与查单共用同一确认函数 |
| 事务发件箱 | infrastructure（端口在 common） | 业务更新与 outbox 同事务 |
| 消费收件箱 | infrastructure（端口在 common） | 事件 ID 去重，业务唯一键兜底 |
| 派单唯一性 | dispatch | order_no 唯一 + 条件更新 |
| 对账与退款兜底 | reconciliation | T+1 账单核对，迟到支付自动退款 |

## 演进约束

分库分表前先完成 SQL、索引、归档、MQ 消费与连接池优化。跨分库唯一性（如 transaction_id）必须有全局约束表或索引服务，不能假设分片唯一键天然全局唯一。

相关文档：[模块边界](./module-boundaries.md) · [硬约束](./invariants.md) · [ADR-0001](./adr/0001-modular-monolith.md)
