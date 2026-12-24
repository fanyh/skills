每个 skill 是 `skills/<名字>/`,含 `SKILL.md`(frontmatter 必须有 `name`、`description`)。

- skill 不依赖维护者的私人规则或某个项目。需要外部约定的地方写"按项目或全局规则约定,没有就 X",缺了约定也能用。
- 加、删、改名 skill 时同步 `README.md` 的表格,并重跑 `scripts/link-skills.sh`。
- 改 skill 行为时,先确认没有改变另一个 skill 依赖的接口:minds 的 `directions.md` 是 plan-handoff 的输入;plan-handoff 定稿的 `状态:已确认` 一行是 pipeline 判断"输入已定稿"的依据;pipeline 的 plan 段调用 minds 与 plan-handoff,并代替用户裁决。
- pipeline 的配置项增删时,同步 `skills/pipeline/SKILL.md`「项目配置」表和 `skills/pipeline/assets/pipeline.md`。
- skill 目录按 Agent Skills 规范:根目录只放 `SKILL.md`,子 agent 模板和按需读的文档放 `references/`,要拷进项目的模板放 `assets/`,脚本放 `scripts/`。frontmatter 只用规范字段。
- 写给运行环境的动作按动作描述(派子 agent、问用户),工具名只作举例;派子 agent 必须写明不继承主会话上下文。
