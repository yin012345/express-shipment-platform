# CLAUDE.md

本项目的规范入口是 [`AGENTS.md`](./AGENTS.md)。会话开始时先读它，再按任务类型按需读 `docs/`。

## 分层约定

- 组织/用户级规则由外部配置提供，不在本仓库重复声明。
- 项目级规则只放在 `AGENTS.md` 与 `docs/`，子目录不重复写一份。
- 需要新规则时：写进 `docs/`，再在 `AGENTS.md` 加一行链接。

## 运行时扩展

- 权限与钩子：`.claude/settings.json`
- 按需技能：`.claude/skills/`
- 子智能体：`.claude/agents/`
- 验证命令：`docs/verification.md`

## 禁忌

- 不要把整套规范粘进系统提示或本文件。
- 不要绕过 `docs/invariants.md` 里的硬约束。
- 不要在未验证的情况下宣告完成。
