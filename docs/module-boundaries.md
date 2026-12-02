# 模块边界与所有权

## 所有权表

| 模块 | 拥有的表 | 拥有的对外接口 | 不得做的事 |
|---|---|---|---|
| `common` | 无 | 共享类型、端口接口、错误码 | 依赖任何上层模块 |
| `order` | `express_order`、`biz_status_log` | `POST /api/v1/express-orders`、`GET /api/v1/express-orders/{orderNo}`、取消 | 直接调用微信或 MQ |
| `payment` | `payment_order`、`payment_notify_inbox` | `POST /api/v1/payments/prepare`、`POST /api/v1/callbacks/wechat-pay` | 直接创建派单任务 |
| `dispatch` | `dispatch_order`、`rider_offer` | `POST /internal/v1/dispatches/{dispatchNo}/accept`、`/pickup` | 修改支付状态 |
| `reconciliation` | 对账差异、退款单 | 运营补偿命令 | 直接 SQL 改 SUCCESS |
| `infrastructure` | 无领域表 | outbox 发布、inbox 去重、MQ、Redis、微信客户端 | 定义业务状态语义 |
| `bootstrap` | 无 | 应用启动、配置装配 | 写业务逻辑 |

## 依赖规则

```
bootstrap → order / payment / dispatch / reconciliation / infrastructure → common
```

- 领域模块之间不直接依赖；协作通过命令或事件。
- 领域模块只依赖 `common` 中的端口接口，由 `infrastructure` 实现。
- 包命名：`com.example.express.<module>`，跨模块公开类型放 `.api` 子包。

## 事务边界

- 支付成功统一事务：`payment_order` → `express_order` → `biz_status_log` → `event_outbox`，固定顺序访问，降低死锁。
- 事务内只包含必要 SQL，不访问微信、Redis、MQ 或骑手服务。
- 消费者本地事务：先插 `mq_consume_inbox`，再做业务条件更新与流水写入。

## 新增功能的落位判断

1. 是用户可感知的业务能力？→ 放对应领域模块。
2. 是外部系统适配或通用机制？→ 放 `infrastructure`，并在 `common` 定义端口。
3. 只是共享类型或错误码？→ 放 `common`。
4. 只是启动装配？→ 放 `bootstrap`。

判断不清时先提问，不要临时建模块。
