# Runbooks

每个 P0/P1 告警必须有对应 Runbook。这里只放骨架，内容随实现补齐。

## 待补齐清单

| 文件 | 触发告警 | 状态 |
|---|---|---|
| `payment-amount-mismatch.md` | INV-01 金额不一致 | TODO |
| `duplicate-success-payment.md` | 同订单多笔成功支付 | TODO |
| `duplicate-dispatch.md` | 重复有效派单 | TODO |
| `outbox-backlog.md` | outbox 最老事件超阈值 | TODO |
| `mq-dlq.md` | 消费死信 | TODO |
| `refund-failed.md` | 退款持续失败 | TODO |
| `reconciliation-diff.md` | T+1 对账差异未清零 | TODO |

## 每个 Runbook 必须包含

1. 影响判断：是否涉及资金、是否涉及重复履约。
2. 临时止血：关闭新订单入口 / 暂停消费者 / 暂停自动退款。
3. 标准补偿命令：只能调用领域命令，禁止直接 SQL 改状态。
4. 验证 SQL 或指标：确认补偿生效。
5. 升级联系人。

禁止在 Runbook 中提供 `UPDATE payment_order SET payment_status='SUCCESS'` 之类绕过领域校验的操作。
