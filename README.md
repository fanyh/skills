# skills

我日常用的 agent skill:把复杂问题收敛成清晰结论,收束成可交给执行者的 handoff,再无人值守地落地。

| skill | 做什么 | 什么时候用 |
|---|---|---|
| [minds](./skills/minds/SKILL.md) | 决策辅助。派独立 planner 出方案、反对者攻击、仲裁者比较,产出 2–4 个带证据的候选方向 | 一件事有多种可能,或一种都没想出来 |
| [plan-handoff](./skills/plan-handoff/SKILL.md) | 把讨论收束成 handoff:矛盾和混淆必须解决,边界由用户选补不补 | 方向已定,要交给执行者落地 |
| [spec](./skills/spec/SKILL.md) | 把需求变成定稿 handoff:双读找分歧、minds 论证、plan-handoff 收束,再对照原文复审。直接调用时交互式 | 有需求文档或想法,要一份可交给执行者的规格 |
| [pipeline](./skills/pipeline/SKILL.md) | SDD(spec-driven development)式开发流水线。以定稿 handoff 为规格,无人值守串行跑 plan → coding → review(答辩)→ 测试 → 最终复审,各段由独立子 agent 执行 | 要从需求无人值守跑完并得到交付结论 |

## pipeline 是什么

pipeline 是一条 SDD 式的开发流水线:先把需求定成规格,再按规格实现、审查、验收。规格就是定稿 handoff;输入还不是定稿 handoff 时,plan 段先调用 `spec` 收束成一份。

- **规格先行**:从 coding 段起,handoff 是唯一输入。偏离 handoff 必须申报依据与代价;要动对外契约或意图就中止。
- **段段隔离**:planner、coder、reviewer、tester 各是一个新开的子 agent,不继承主会话上下文,段间只传 handoff 路径和提交范围。reviewer 没参与实现,只读代码提问,coder 答辩或修复。
- **按规格验收**:reviewer 对能静态判定的验收项逐项记录结果与依据,其余交给测试段实跑;最终复审按结束 `HEAD` 给出需评估、待验证或可交付的结论。
- **三层复审**:`spec` 核对 handoff 与需求原文;框架复审只在有遗留问题时判断是否影响落地;最终复审核对代码与 handoff。
- **无人值守**:定稿 handoff 进来后不提问,一路跑完并报告交付结论;只有遗留问题严重影响落地、缺了 agent 补不了的东西、或规格不可行时才停下。
- **产出**:当前分支上的一串本地提交,按段可审(`S0..S1` 功能、`S1..S2` review 修复、`S2..HEAD` 测试),附交付结论和待你裁决的清单。不 push,不改写已有提交。

和典型 SDD 的区别:handoff 是这一次交付的规格,跑完即消费,不作为长期维护的 spec,代码也不随它同步演进。

## 怎么配合

两个入口都可以,出发点不同:

| 入口 | 适合 | 规格怎么定 |
|---|---|---|
| 先 `spec`,再 `pipeline` | 想自己把关方向和取舍 | 交互式,问题当场解决 |
| 直接 `pipeline` | 想无人值守拿到一版结果 | 由 `spec` 代为决定,只有严重影响落地的问题才停下 |

```
spec(交互)→ handoff → pipeline → coding → review → 测试 → 最终复审
pipeline  → spec(代决)→ 框架复审(有遗留问题时)→ coding → review → 测试 → 最终复审
```

`minds` 和 `plan-handoff` 由 `spec` 调用,也可以单独用。

`spec` 被 pipeline 调用时,裁决方向依次比三项:满足需求原文、贴合现有系统、原文之外的假设少。只在最后一项才输给选定方向的,会落地成备选 handoff:结果偏得厉害就换备选重跑,偏得不多就在原结果上改。

minds 的输入可以是一个观点、一份文档、一个或多个 git 提交,或者整个仓库。它只给候选方向,不替你选;选完的结果作为 plan-handoff 的讨论材料。

## 安装

```bash
npx skills@latest add fanyh/skills
```

或者克隆后跑 `scripts/link-skills.sh`,把 `skills/` 下的目录软链接到 `~/.claude/skills/` 和 `~/.agents/skills/`。Claude Code 只读前者;Codex、Gemini CLI 读后者;OpenCode 两个都读。只要其中一个就用 `SKILLS_DEST=<目录>` 指定,多个用 `:` 分隔。

minds、spec 和 pipeline 会派子 agent,需要运行环境能派出不继承主会话上下文的子 agent(Claude Code 的 `Task`、OpenCode 的 `subagent`、Codex 的 `spawn_agent` 传 `fork_turns: none`)。Gemini CLI 的子 agent 需要预先定义,还没实测过。

## 依赖

pipeline 的 plan 段调用同仓库的 spec,spec 调用 minds 和 plan-handoff,四个要一起装。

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
