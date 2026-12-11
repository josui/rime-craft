# 事实复核（防陈旧）

模型、价格、端点和「谁更好」都会变。本 skill 把会过期的东西集中在两处，各带日期：

- **[facts.json](facts.json)**：模型 id、端点、单价、尺寸上限、默认值。每条有 `verified_at`、`basis`（依据）、`source`。md 里不重复这些数字。
- **[model-selection.md](model-selection.md)**：按任务的推荐和盲测榜快照，每条带来源日期。

## 每次使用时（自动、免费）

`scripts/facts_check.sh` 只提醒、不拦截：

- 三个出图脚本（`openai_image.sh`、`agy_image.sh`、`fal_video.sh`）启动时自动调。
- 内联调用的后端（google、fal 图片、codex）在报价前手动跑 `bash $DRAW/scripts/facts_check.sh <别名>`；走 fal 时加 `--probe`，对要用的端点做一次免费的 schema 查询，404 就先停下来告诉用户。
- 提示「未核实」或依据是 `measured` / `fal-same-rate` 的价格，报价时要说明不是官方价、以实扣为准。

## 超过 30 天没全量复核时

`facts_check.sh` 会打印提醒。这时**先问用户要不要现在复核**（一次全量复核要派几个联网查证的子 agent，耗时十几分钟、消耗不小，不自动跑）：

- 用户同意 → 按下面的流程复核，然后继续原任务。
- 用户不同意 → 照常出图，报价时注明「价格核于 `<reviewed_at>`」。

## 全量复核流程

全程只读查证，不出图、不调付费 API、不打印任何 key。

1. **事实**：逐条核对 `facts.json` 和各后端 md 里的客观事实——模型名与 id、端点是否还在、单价与计价方式、尺寸与参数、CLI flag（本机只跑 `--help`）。先查官方文档、定价页、模型页的 schema（fal 用 `https://fal.ai/api/openapi/queue/openapi.json?endpoint_id=<id>`），再看社区。不从记忆下结论：有抓到的来源才判对错，查不到就标未核实。
2. **榜单与实践**：重抓 LMArena（官方数据集 `lmarena-ai/leaderboard-dataset`）和 Artificial Analysis 的文生图、改图、视频榜；找近三个月按任务的实测对比。看「榜上靠前但没接入的模型」是否已能通过现有后端调用。
3. **更新**：改 `facts.json`（数字、`verified_at`、`source`，最后改 `reviewed_at`）和 `model-selection.md`（榜单快照、按任务表、来源日期）；prompt 写法有变再改 `prompt-craft.md`。与旧内容冲突的以新证据为准，旧说法删掉。
4. **验证**：`jq . reference/facts.json`、`bash -n scripts/*.sh`，再用 `openai_image.sh gen … --quality high`（不加 `--yes`，只报价不出图）确认报价读到了新数字。
5. 向用户报告改了哪些、哪些仍未核实。
