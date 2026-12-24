# skills

我日常用的 agent skill:把复杂问题收敛成清晰结论,收束成可交给执行者的 handoff,再无人值守地落地。

| skill | 做什么 | 什么时候用 |
|---|---|---|
| [minds](./skills/minds/SKILL.md) | 决策辅助。派独立 planner 出方案、反对者攻击、仲裁者比较,产出 2–4 个带证据的候选方向 | 一件事有多种可能,或一种都没想出来 |
| [plan-handoff](./skills/plan-handoff/SKILL.md) | 把讨论收束成 handoff:矛盾和混淆必须解决,边界由用户选补不补 | 方向已定,要交给执行者落地 |
| [pipeline](./skills/pipeline/SKILL.md) | 输入需求文档或定稿 handoff,串行跑 plan → coding → review(答辩)→ 测试,各段各自产出、提交 | 要从需求无人值守跑到可交付 |

## 怎么配合

手动用:

```
复杂问题 → minds → 候选方向 → 使用方裁决 → plan-handoff → handoff → pipeline → 可交付提交
日常需求 ─────────────────────────────────→ plan-handoff → handoff → pipeline → 可交付提交
```

交给 pipeline 一条龙:输入不是定稿 handoff(没有 `状态:已确认`)时,pipeline 的 plan 段自己调用 minds 和 plan-handoff,只在需求意图矛盾时停下问你:

```
需求文档 → 双读找分歧 → minds(有设计选择时)→ 按适配度裁决 → plan-handoff(选定的一份,加上必要的备选)→ coding → review → 测试
```

裁决依次比三项:满足需求原文、贴合现有系统、原文之外的假设少。只在最后一项才输给选定方向的,会落地成备选 handoff:结果偏得厉害就换备选重跑,偏得不多就在原结果上改。

minds 的输入可以是一个观点、一份文档、一个或多个 git 提交,或者整个仓库。它只给候选方向,不替你选;选完的结果作为 plan-handoff 的讨论材料。

## 安装

```bash
npx skills@latest add <github-user>/skills
```

或者克隆后跑 `scripts/link-skills.sh`,把 `skills/` 下的目录软链接到 `~/.claude/skills/` 和 `~/.agents/skills/`。Claude Code 只读前者;Codex、Gemini CLI 读后者;OpenCode 两个都读。只要其中一个就用 `SKILLS_DEST=<目录>` 指定,多个用 `:` 分隔。

minds 和 pipeline 会派子 agent,需要运行环境能派出不继承主会话上下文的子 agent(Claude Code 的 `Task`、OpenCode 的 `subagent`、Codex 的 `spawn_agent` 传 `fork_turns: none`)。Gemini CLI 的子 agent 需要预先定义,还没实测过。

## 依赖

pipeline 的 plan 段调用同仓库的 minds 和 plan-handoff,三个要一起装。

plan-handoff 在 handoff 文档上做收束,推荐配合 [mattpocock/skills](https://github.com/mattpocock/skills) 的 `handoff`:

```bash
npx skills@latest add mattpocock/skills   # 安装时选 handoff
```

`handoff` 只能手动触发,用法是先 `/handoff` 把讨论压成文档,再用 plan-handoff 收束它。没有 `handoff` 时,plan-handoff 按自己的产出结构直接从讨论起草,能用,但草稿质量取决于当前会话,收束要补的东西更多。

## pipeline 的项目配置

pipeline 依赖一份项目配置文件。按 [assets/pipeline.md](./skills/pipeline/assets/pipeline.md) 在项目里建一份,再在项目 `AGENTS.md`/`CLAUDE.md` 里加一行 `- pipeline 配置:<路径>`。找不到配置文件时 pipeline 会停下,提示你按模板建。各项缺失时的行为见 [SKILL.md「项目配置」](./skills/pipeline/SKILL.md#项目配置)。

- **必须提供**:构建、启动命令与启动成功判据,停止命令。缺了 pipeline 会停下报告缺项。
- **可选**:提交规范、受保护分支、开发流程、编码约束、准则 skill(如 `ub-mode`)、测试段(测试 skill 或测试方法)、通知 skill、资源约束。

测试段配测试 skill 时,它会收到 `BASE`、`START` 和必须覆盖的动态验收清单,并被告知由 pipeline 调用,不自己停服务、不发通知;配测试方法时(如启动后用浏览器工具逐条验收),发现的问题只报告,不改代码。

## 可选的全局规则

skill 不依赖其他外部规则就能用。如果你的项目或全局 `AGENTS.md`/`CLAUDE.md` 里约定了以下内容,它们会照着走:

- handoff 的格式和存放目录;
- 回复语言;
- 跑重活时的资源约束。

## 许可

[MIT](./LICENSE)
