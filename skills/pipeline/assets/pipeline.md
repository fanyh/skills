# pipeline 配置

`pipeline` skill 的项目配置。拷到项目里(如 `wiki/pipeline.md`),在项目 `AGENTS.md`/`CLAUDE.md` 里加一行指向它:`- pipeline 配置:<路径>`。

取值可以直接写命令,也可以指向项目里已有的文档章节。可选项不需要就删掉整行,pipeline 按 `SKILL.md`「项目配置」的缺失行为处理。

| 配置 | 取值 |
|---|---|
| 构建、启动命令(必填) | <如 `make && ./run.sh start`> |
| 启动成功判据(必填) | <如 退出码 0、错误日志无新增> |
| 停止命令(必填) | <如 `./run.sh stop`> |
| 提交规范 | <文档路径,含类型前缀、作者与 AI 标识> |
| 受保护分支 | <如 `main`、`release/*`> |
| 开发流程 | <如 定义协议 → 生成代码 → 实现 → 测试用例> |
| 编码约束 | <文档路径或章节> |
| 准则 skill | <如 `ub-mode`> |
| 测试段 | <测试 skill 名(需接受 `BASE`、`START` 和必须覆盖清单);或测试方法(如 启动后用浏览器工具逐条验收)> |
| 通知 skill | <skill 名> |
| 资源约束 | <文档路径或章节> |
| 各段模型 | <如 planner:`opus`,coder:`sonnet`,reviewer:`opus`,tester:`sonnet`> |
