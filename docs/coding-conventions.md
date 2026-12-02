# 编码约定

## Java / 构建

- Java 17，Spring Boot 3.x，Maven 多模块；`maven.compiler.release=17`。
- 包前缀 `com.example.express`；领域模块按 `com.example.express.<module>` 划分。
- 不在领域模块引入基础设施实现依赖；需要外部能力时在 `common` 定义端口。
- 不新增 Lombok 之外的代码生成魔法；如引入须先更新本文件。

## 金额与时间

- 金额类型统一 `Money`（内部 `long amountInCents` + `Currency`），数据库 `BIGINT`。
- 时间统一 `DATETIME(3)`，全系统一种时区口径；接口用 ISO 8601。
- 对外编号使用带业务前缀的 26～32 位 ID，不暴露数据库自增主键。

## 状态机

- 状态用枚举类表达，数据库存 `VARCHAR`；非法迁移直接拒绝。
- 状态推进使用 `UPDATE ... WHERE status = <expected>`，影响行数为 0 时重新读取并返回真实状态。
- 每次迁移写 `biz_status_log`，只追加。

## 事务与外部调用

- 数据库事务内禁止远程调用（微信、MQ、Redis、骑手服务）。
- 所有外部调用必须设置连接、读取、总耗时上限；重试必须有幂等键与指数退避。
- 网络超时不等于失败；先查单再决定，不盲目换号重试。

## DDL

- MySQL 8 / InnoDB / utf8mb4；金额 `BIGINT`，币种 `CHAR(3)`。
- 交易数据默认不物理删除；状态流水只追加。
- JSON 只存快照，不替代需要检索的核心列。
- 变更走 expand-migrate-contract：先加可空字段与索引，再发布兼容代码，回填验证，最后移除旧字段。

## 日志与错误码

- 统一字段：`trace_id`、`request_id`、`order_no`、`payment_no`、`event_id`、`dispatch_no`。
- 禁止输出完整地址、手机号、openid、paySign、商户私钥、APIv3 密钥、原始明文支付通知。
- 响应结构 `code` / `message` / `data` / `traceId`；409 表示状态或幂等冲突，客户端应重新查询真实状态。

## 提交前

见 [验证命令](./verification.md) 与 [硬约束](./invariants.md)。
