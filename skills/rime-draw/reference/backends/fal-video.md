# fal 视频：Seedance 2.5（配合 [fal.md](fal.md) 用）

draw 的**视频**能力。只接 **ByteDance Seedance 2.5**（2026-08 上 fal，Flash 档 / 1080p / 4K / Draft 是之后陆续加的）。
认证、密钥规则、curl 用法全部沿用 [fal.md](fal.md)——本文件只讲视频**特有**的：异步队列、按秒计价、成本闸门、模型与参数。

价格 / 端点 / 参数**核于 2026-12-11**（fal 模型页 + openapi schema），以 fal.ai 各模型页 Pricing 为准。视频每次都贵，**没有便宜的抽卡档**，跟图片心智不同（见下「成本闸门」）。

## 图片三铁律在视频上的变化

| 维度     | 图片（fal.md）                | 视频（本文件）                                                                     |
| -------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| 调用     | 同步 `fal.run`，一发一收      | **异步 `queue.fal.run`**，submit→轮询→取结果，几分钟级                             |
| 抽卡地板 | 有旋钮拧最低 / 选便宜兄弟     | **flash tier · 480p · 最短时长（4–5s）**                                           |
| 报价时机 | 抽卡随便出，**定稿才报价**    | **每次提交前都强制报价拿 OK**（无便宜档）                                          |
| 落盘     | `.png` 进 `files/gen/<案件>/` | `.mp4` 同样进 `files/gen/<案件>/`（图+视频同目录共用画廊，见 file-conventions.md） |

## 模型与端点（Seedance 2.5）

无 `fal-ai/` 前缀。只做 **t2v / i2v** 两个模式（reference-to-video 不做）。

| 模式                 | model-id                                      | 必填                   |
| -------------------- | --------------------------------------------- | ---------------------- |
| **t2v 快档**（抽卡） | `bytedance/seedance-2.5/flash/text-to-video`  | `prompt`               |
| **i2v 快档**（抽卡） | `bytedance/seedance-2.5/flash/image-to-video` | `image_url`（+prompt） |
| t2v 标准档           | `bytedance/seedance-2.5/text-to-video`        | `prompt`               |
| i2v 标准档           | `bytedance/seedance-2.5/image-to-video`       | `image_url`（+prompt） |

> **flash vs standard**：flash 更快更便宜但**封顶 720p**；standard 多出 **1080p / 4K** 与 `draft` 模式。抽卡走 flash。
> 各端点另有 `bytedance/seedance-2.5/us/...` 美国托管版（fal 官方文章主推这组），现价相同，本 skill 用不带 `us` 的。

## 参数

| 参数             | 取值                                            | 默认    | 说明                                                                            |
| ---------------- | ----------------------------------------------- | ------- | ------------------------------------------------------------------------------- |
| `prompt`         | string                                          | —       | t2v 描述画面；i2v 描述**运动/动作**。可写时间轴分镜（`0–2.5s …`）               |
| `image_url`      | string                                          | —       | **i2v 必填**，起始帧。本地图走 base64 data URI（同图片）                        |
| `end_image_url`  | string                                          | —       | i2v 可选结束帧，视频从起始帧过渡到它                                            |
| `resolution`     | flash `480p`/`720p`；standard 另有 `1080p`/`4k` | `720p`  | **抽卡设 `480p`**                                                               |
| `duration`       | **字符串** `"4"`–`"30"` 或 `"auto"`             | `auto`  | ⚠️ **必须显式给秒数**（auto 可能出到 30s），抽卡 `"4"`/`"5"`；脚本拒收缺省/auto |
| `aspect_ratio`   | `auto`/`21:9`/`16:9`/`4:3`/`1:1`/`3:4`/`9:16`   | `auto`  | 七个值只对 t2v；**i2v 固定 `auto`**（跟随静图，传别的会被拒）                   |
| `generate_audio` | bool                                            | `true`  | 原生音频（含对口型台词；日语未核实），**不额外计费**                                    |
| `draft`          | bool（仅 standard）                             | `false` | 先出 480p 预览 + `draft_id`，14 天内补成 1080p/4K（补全计价未核实）                 |

> **无 `seed` 输入**——不能锁种子复现；结果 JSON 仍回带实际 seed，只作记录。

## 成本闸门（强制 · 视频专属）

视频按 **token 计价**（≈ 像素 × 帧率 × 时长），fal 模型页标的 16:9 约值：

| 档           | 480p       | 720p       | 1080p     | 4K        | 5s 480p / 5s 720p |
| ------------ | ---------- | ---------- | --------- | --------- | ----------------- |
| **flash**    | $0.1345/秒 | $0.3024/秒 | —         | —         | ~$0.67 / ~$1.51   |
| **standard** | $0.2205/秒 | $0.4730/秒 | $1.164/秒 | $1.840/秒 | ~$1.10 / ~$2.37   |

> 更宽的画幅 token 更多、价更高；**报价时注明是 16:9 估值、以 fal 实扣为准**。

**铁律**：

1. **每次提交前报价拿 OK**——报价 = 单价 × 时长 × 档位（区别于图片只在定稿报价）。
2. **抽卡地板 = flash / 480p / 最短时长**，绝不高档起手。升 720p/1080p/4K、加时长、换 standard 前重新报价。
3. fal 响应体**不回带金额**，成本按上表估算。

## 调用：用 scripts/fal_video.sh（异步后台轮询）

payload 走 **JSON 文件**（i2v 的 base64 data URI 很大，不能塞命令行）。脚本负责 submit→轮询→下载→sidecar→**自动记录到画廊**。耗时几分钟，**用 `run_in_background` 起、别让用户干等**。

第 4 个参数是**估算成本 USD**（提交前按上表 `单价×时长` 算好传入，写进画廊记录）。

### t2v 例

```bash
cat > /tmp/seedance.json <<'JSON'
{"prompt":"<动作/画面描述>","resolution":"480p","duration":"5","aspect_ratio":"16:9"}
JSON
bash $DRAW/scripts/fal_video.sh \
  bytedance/seedance-2.5/flash/text-to-video \
  /tmp/seedance.json \
  "files/gen/<案件slug>/fal-seedance-<主体>-v1.mp4" \
  0.67
```

### i2v 例（本地静图 → 动起来）

```bash
B64=$(base64 -i input.png)
cat > /tmp/seedance.json <<JSON
{"prompt":"<运动描述>","image_url":"data:image/png;base64,$B64","resolution":"480p","duration":"5"}
JSON
bash $DRAW/scripts/fal_video.sh \
  bytedance/seedance-2.5/flash/image-to-video \
  /tmp/seedance.json \
  "files/gen/<案件slug>/fal-seedance-<主体>-v1.mp4" \
  0.67
```

> 落盘后脚本会内置调 `record.py` 把这条记录写进同目录的 `records.json` + `_gallery.html`（视频硬卡点，无需手动记录）。

> **draw 串联工作流**：先用图片后端（FLUX/Ideogram/Nano Banana…）出一张满意的静图，再把它喂给 i2v 让画面动起来——这是最自然的用法。

### 队列细节（脚本已封装，了解即可）

- 提交 `POST https://queue.fal.run/<model-id>`，响应回带 `request_id` / `status_url` / `response_url`。
- 轮询 `status_url`：`IN_QUEUE` / `IN_PROGRESS` / `COMPLETED`；脚本每 10s 查一次，封顶 ~10 分钟超时。
- `COMPLETED` 后取 `response_url`，视频在响应的 `.video.url`（顶层，无 `result` 包裹）→ curl 下载落盘。

## 不做（YAGNI · 要了再加）

- reference-to-video（标准档最多 30 图 + 10 视频 + 10 音频，Flash 档 10 / 5 / 5；`@Image1` 标签语法另一套）、视频编辑 / 延长。
- 其它 fal 视频模型（Kling / MiniMax H3 / Veo / Wan）——管线通用，加一行 model-id 即可，但当前不文档化。
