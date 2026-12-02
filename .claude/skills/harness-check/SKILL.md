---
name: harness-check
description: 检查本仓库的 Harness 是否完整：AGENTS.md 目录页、docs 规范、钩子、技能、子智能体与验证命令是否齐备且未失配。
---

# Harness Check

用于检查「Claude Code 的壳 + Codex 的规矩」是否落地完整。按需加载，不要常驻上下文。

## 触发

- 新增/修改 `.claude/` 下的配置
- 怀疑 AGENTS.md 变成巨型指令文件
- 提交前想确认工程规范没有漂移

## 步骤

1. 读 `AGENTS.md`，确认它是目录页：总长度控制在约 100 行内，细节通过链接指向 `docs/`。
2. 确认 `docs/invariants.md`、`docs/verification.md`、`docs/module-boundaries.md` 存在且被 AGENTS.md 链接。
3. 读 `.claude/settings.json`，确认三类钩子齐全：`PreToolUse(Bash)`、`PostToolUse(Write|Edit)`、`Stop`。
4. 确认 `.claude/skills/`、`.claude/agents/` 下至少各有一个能力包/子智能体。
5. 运行 `docs/verification.md` 中的全部快速检查。

## 输出

只输出「缺失项 + 修复建议」，不要复述整个仓库结构。若全部通过，回复一行：`harness OK`。
