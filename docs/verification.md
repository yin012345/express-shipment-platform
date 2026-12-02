# 验证命令与提交门禁

## 快速检查（每次改动）

```bash
mvn -q -DskipTests compile
git diff --check
```

## 完整验证（提交前）

```bash
mvn -B verify
```

`mvn -B verify` 必须通过才能提交。若本机 JDK 不是 17，先设置 `JAVA_HOME` 指向 JDK 17 再执行。

## 按改动类型追加的检查

| 改动 | 必须追加 |
|---|---|
| 状态枚举 / 状态迁移 | 合法与非法迁移测试；状态流水断言 |
| 幂等键 / 唯一键 | 并发重放测试；同键不同请求体冲突测试 |
| 支付通知 / 查单 | 验签失败、金额不一致、商户不一致、重复通知、凭证轮换 |
| outbox / inbox | 发布器宕机、消费者宕机、重复投递、死信重投保留 event_id |
| DDL | 经 `ddl-guardian` 子智能体审查；检查 expand-migrate-contract |
| 接单 / 派单 | 并发接单只有一个赢家；乱序事件不覆盖新状态 |
| 日志 / 配置 | 敏感字段脱敏扫描；密钥不入代码库 |

## 自动化钩子

- `PreToolUse(Bash)`：拦截 `git push --force`、`git reset --hard`、`rm -rf`。
- `PostToolUse(Write|Edit)`：`git diff --check` + 疑似密钥扫描。
- `Stop`：收尾清单提醒 + 再次 `git diff --check`。

钩子是确定性约束，不替代上面的显式验证命令。钩子报错时不要用提示词说服自己跳过，先修问题。

## 上线门槛

P0 功能、并发和故障注入用例 100% 通过；无未解决的资金与重复履约缺陷；压测达到基线；监控、告警、死信处理、对账、回滚和人工补偿手册均完成演练。
