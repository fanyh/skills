---
name: pipeline
description: 无人值守流水线:输入需求文档或定稿 handoff,串行跑 plan → coding → review → 测试,各段各自产出、提交,直到跑出可交付内容。用户要跑流水线,要从需求直接做出成品,或要求完整走 coding、review、测试时使用。
---

输入定稿 handoff 时,不确认、不提问,一路跑到可交付;输入其他内容时先跑 plan 段产出定稿 handoff,只有意图矛盾才停下等用户。结果偏了由用户决定:整体重写或自己接手;本 skill 不做中途纠偏。

各段职责边界:plan 段把输入收束成定稿 handoff;coding 管代码正确、能启动;review 不启动工程、不跑端到端,靠读代码(必要时加与工程无关的独立代码,如 benchmark)指出问题,由 coder 修,不推给测试段;测试段是独立的一环,按项目的端到端或用例把功能跑通。

## 参数

| 参数 | 说明 |
|---|---|
| `input` | 输入:文件路径(需求文档、计划、handoff,任意格式)或一句话需求;省略则用工程根目录 `plan.md` |
| `coder:<模型>` | coding 段模型 |
| `reviewer:<模型>` | review 段模型 |
| `tester:<模型>` | 测试段模型 |

模型参数优先于项目配置,都没有就继承当前会话模型。模型引用按运行环境的写法(如 OpenCode 的 `providerID/modelID`、Claude Code 的 `sonnet`/`opus`)。

## 项目配置

配置文件由项目 `AGENTS.md`/`CLAUDE.md` 中的 `pipeline 配置:<路径>` 一行指出,格式见 [assets/pipeline.md](assets/pipeline.md),所有子 agent 共用。找不到配置文件就停止,告诉用户按模板建一份。各项缺失时:

| 配置 | 缺失时 |
|---|---|
| 构建、启动命令与启动成功判据 | 停止,报告缺项;无法判断"能构建、能启动" |
| 停止命令 | 停止,报告缺项 |
| 提交规范(含提交类型前缀、作者与 AI 标识) | 沿用仓库最近提交的风格 |
| 受保护分支 | 视 `main`、`master` 为受保护 |
| 开发流程 | coder 按 handoff 自行安排 |
| 编码约束 | reviewer 不查第 5 项 |
| 准则 skill(如 `ub-mode`) | 不加载;辩护格式去掉准则一项 |
| 测试段(测试 skill 或测试方法) | 跳过第 4 节,输出注明"未跑测试段" |
| 通知 skill | 不通知 |
| 资源约束 | 按项目或全局规则,都没有就默认串行 |
| 各段模型(coder / reviewer / tester) | 继承当前会话模型 |

下文的"启动""停止""通知"均指按项目配置执行;"功能提交""修复提交"等的类型前缀按项目提交规范。

## 0. 前置与准则

1. 启动时已跟踪文件无未提交改动(`git status --short -uno` 为空),否则停止;暂停后继续不再检查。未跟踪文件一律不读、不动、不提交;例外:输入文件(只读)、本流水线自己产出的文件(plan 段的工作目录与 handoff、第 3 节的 benchmark)。
2. 启动时记 `S0 = HEAD`。全程绝不 push,只追加提交,不 amend、rebase、reset。当前分支不得是受保护分支。
3. 暂存只用 `git add <具体路径>`。提交按项目提交规范。
4. coding、review、测试段每段用**新开的子 agent**,按该段的模型派出,**不继承主会话上下文**(如 Codex 的 `spawn_agent` 传 `fork_turns: none`);段间只传提交范围和 handoff 路径,不传推理过程。运行环境不能派出隔离的子 agent 时停止,说明原因。
5. 配置了准则 skill 时,每个子 agent 开工前加载并遵守;偏离 handoff 必须有依据。
6. 资源约束、启停与日志按项目配置,所有子 agent 都遵守。
7. 从 coding 段起,选定的 handoff 是唯一输入;多任务按其依赖顺序在 coding 段内完成。

## 1. plan

输入是定稿 handoff(含 `状态:已确认` 一行,即 plan-handoff 的定稿)时跳过本段。否则主 agent 按 [references/planner.md](references/planner.md) 产出定稿 handoff。工作目录 `./docs/pipeline/<slug>/`,无写权限时按项目或全局规则约定的 handoff 目录下的 `pipeline/<slug>/`。

本段由主 agent 执行,不派 planner 子 agent:双读和 minds 都要派子 agent,由主 agent 派最稳。

选定的 handoff 进入 coding,备选(如有)路径写入输出。

## 2. coding

coder 新开,按 [references/coder.md](references/coder.md) 执行,输入 handoff 路径。

- S1 起不来就不进 review。
- coder 提交完记 `S1 = HEAD`。**保留其 `sessionID`**,直到 review 结束。
- 运行环境不能续接子 agent 时(如子 agent 跑完即返回),每次追问都新开 coder,输入 handoff 路径、`S0..HEAD`、当前问题与此前的问答原文;问答原文由主 agent 保存。

## 3. review(答辩,多轮)

reviewer 新开,不得是 coder,按 [references/reviewer.md](references/reviewer.md) 执行,输入 handoff 路径与 `S0..S1`。reviewer 不改生产代码;两个 agent 由主 agent 转接(子 agent 间不直接对话),用 `sessionID` 追问;不能续接时按第 2 节的方式新开。

**每个问题的流程**:
1. reviewer 先问 coder 原因,原文转给 coder。
2. coder 按 `references/coder.md`「回答问题」先查证,再回答**不成立**、**认错**或**辩护**。
3. reviewer 核对:不成立或辩护的依据成立 → 接受。不接受可继续追问,**同一问题最多往返 3 轮**。
4. 3 轮仍不接受,reviewer 给出**建议**(怎么改、为什么),转给 coder;coder 自决改或不改,不改须说明原因,不再追问。

**每个问题的终态,四选一**:
- **不成立**:reviewer 核对了 coder 给出的排除位置,撤回问题,不改代码。
- **已修**:一个完整的修复提交(message 列对应问题),构建并启动验证通过。**必须经 reviewer 复核**(以最新 `HEAD` 重读):复核不过则 coder 再修,同一问题"修→复核"最多 3 轮,仍不过按"未修"。
- **已接受偏离**:reviewer 接受,不改代码,记依据、代价、准则条款。
- **未修**:不改代码(coder 不采纳建议,或修不好——丢弃未提交的已跟踪文件改动),工程保持当前 `HEAD` 的可启动状态,记 coder 原因与 reviewer 建议。

**循环**:coding(修)→ review(复核)→ coding → review …,直到 reviewer 声明无未决问题(所有问题已落入四种终态),才释放 coder 并进入测试段。记 `S2 = HEAD`(无新提交则 `S2 = S1`)。

**验收项**:handoff 的验收项,能静态验收的(读代码、读 diff 即可判定)由 reviewer 逐条核对;需要动态验收的(如数据覆盖、运行结果)reviewer 整理成"动态验收清单"交给第 4 节。

**benchmark**:由 reviewer 自己写,可把自己的改法写成对照实现一起比较。与主体无关,不作为性能改动提交。默认**不提交**,作为未跟踪文件留在工作区(一次性的放临时目录),路径写入输出,由用户事后决定;确属长期可复用的才单独作为测试或杂项提交。

## 4. 测试段

新开子 agent,在 `S2` 上按项目配置的测试段执行,第 3 节的动态验收清单作为必须覆盖的项:

- **测试 skill**:执行它,传 `BASE = S0`、`START = S2` 与清单,并告知它由 pipeline 调用:不自己停止、不发通知。
- **测试方法**:按配置写的方法执行(如启动后用浏览器工具逐条操作);发现的 bug、未覆盖项只报告,不改代码。

其输出并入第 6 节。

## 5. 暂停、中止与通知

- **暂停**:
  - plan 段遇到意图矛盾:通知待确认项,本轮结束等用户;用户回答后按 `references/planner.md`「暂停」接着做。
  - coding 段发现缺了 agent 不能自己补的东西(写明缺项清单),已提交批次与工作区原样保留,先停止,再通知缺项清单,本轮结束等用户。用户说"继续"后,主 agent 在同一会话里让 coder(`sessionID`)接着做;`S0`、`S1` 等仍在上下文中。
- **中止**:handoff 不可行(写"不可行,原因 X")、需动对外契约或意图,或修到构建、启动不过且无法恢复。停止,写明原因,先停止再通知。
- **结束**:先停止再通知一条简报。
- 阶段间不通知。需用户决定的事记入"待用户裁决"并继续。

## 6. 输出

- plan 段(跑了时):选定的 handoff 路径;`select.md`(适配度比较过程,有 minds 时);备选 handoff 路径(如有)。结果偏了,损失大就换备选重跑 pipeline,损失小就在选定版上改。
- `S0`、`S1`、`S2`、结束 `HEAD`;各段提交列表;已接受的偏离(依据、代价、准则条款)。
- **待用户裁决**(单列):
  - 未修的 review 问题(位置、coder 原因、reviewer 建议);
  - 测试段发现但未修的 bug、既有问题、未覆盖项(原因)。
- 未跟踪的 benchmark 路径(如有)。
- 分段审:`git diff S0..S1`(功能)、`S1..S2`(review)、`S2..HEAD`(测试);合成一个:`git reset --soft S0`。
- 不 push。
