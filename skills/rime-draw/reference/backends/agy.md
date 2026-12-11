# 后端：agy（Antigravity CLI · Ultra 订阅内 · 省钱/批量草稿档）

走用户 Google AI Ultra 订阅里 Antigravity 的额度，不按量扣费。服务端生图模型是 **Nano Banana 3**（2026-12-08 起灰度，会话库模型字段 `gemini-nano-banana-3`），但 agy 的 `generate_image` 只开放 4 个参数：`Prompt` / `ImageName` / `ImagePaths`（参考图，≤3 张，上限未核实）/ `AspectRatio`。

> **两轴里的定位**：同是 nb3，但**无任何消费旋钮**——没有 `image_size`（固定约 1K：16:9 → 1344×756）、没有 thinking level，也没有透明 / 图层 / 抠图 / 放大的参数（官方博客称可在 prompt 里要透明底、抠主体，未实测；输出是 JPEG）。所以它是 nb3 的**省钱·批量草稿档**：抽卡、比例试探、参考图改稿都先走它。要 **2K/4K/8K、透明 PNG、图层分割、upscale、g3p** → 回 [google](google.md)（API 按量），属第 9 步升档，照常先报价。

**条款**：Antigravity 条款 §6 + FAQ 明确允许「不改动的 agy 无头模式（`agy -p`）被其他工具当工具/子 agent 调用」；禁止抽 OAuth token 直连、当裸模型代理、多人共享账号。所以**只经 `agy_image.sh` 调**，别绕。

## 命令

```bash
bash $DRAW/scripts/agy_image.sh --prompt-file /tmp/draw_prompt.txt \
  --out files/gen/<案件>/agy-nb3-<主体>-v1.jpg [--aspect 16:9] [--image ref.png]...  # 参考图 ≤3
```

- `--aspect` 用 nb3 的比例值（见 [google.md](google.md)）；不传由模型自己定。
- `--out` 是 `.png` 时脚本用 `sips` 转格式，否则原样存 JPEG。
- 一张约 30 秒（实测 2026-12-11）；多张建议后台跑（多进程并行未实测）。
- 脚本**内置记画廊**（`--backend agy --cost 0`），无需手动调 `record.py`。

## 脚本做了什么（排错用）

1. 参考图复制进临时工作区 `/private/tmp/agy-draw.*`（工作区内读图不触发权限确认，**不用** `--dangerously-skip-permissions`）。
2. `agy -p --output-format stream-json`，主 agent 用最省的 `gemini-4-hydrogen-low`。**`generate_image` 只有内置子 agent `image-generator` 能调**，主 agent 直接调会回 “tool is not available”——所以指令是让主 agent 把整段任务原样转给 `image-generator`，并要求 prompt 原样、只调一次、失败不重试。
3. 从 `init` 事件取 `conversation_id`，等 `~/.gemini/antigravity-cli/brain/<id>/<ImageName>_<ts>.jpg` 出现（最多 60 秒），复制到 `--out`。agy 最后的文字回复不可信，以文件为准。
4. 失败时打印 agy 的最后回复和日志路径，临时工作区保留；成功则删掉工作区。brain 下的原图 agy 自己保留。

## 额度与坑

- 5 小时刷新 + 周上限：`agy usage` 查看。生图疑似另有独立的隐藏额度、不显示在 usage 里（google-antigravity/antigravity-cli issue #2455 #1680，未核实），撞上就回 google API。
- 子 agent 出错 agy 会自动重试（最多 3 次，未核实），脚本挡不住；同一次跑出多张时会 `WARN` 报张数。
- 出图带 SynthID 隐形水印 + Google 签名的 C2PA 元数据，无可见水印。
