# 后端：fal（按量付费 · 模型最多 · OpenAI 默认）

要 **Ideogram 4 / FLUX.2 / Seedream / Kontext** 这些 Google 没有的模型时用；**OpenAI gpt-image 系在 openai 直连不可用时走 fal**（codex 只在你当前开着 Plus 时作省钱替代，见 [fal-models.md](fal-models.md) C 组）。
**完整模型表 / 价格 / 编辑端点 / 特有参数 → [fal-models.md](fal-models.md)（按需读）。** 本文件只讲认证、调用、省钱机制和操作坑。

## 认证 & 调用

- 密钥 `$FAL_API_KEY` 存 `~/.config/api/.env`，**用时单命令内临时 source、用完即焚，绝不输出值**：`set -a; . ~/.config/api/.env; set +a`（同条命令内引用）。
- **统一用 curl**（python urllib 在这台 Mac 上 SSL 校验失败）。
- header：`Authorization: Key $FAL_API_KEY`（是 `Key` 前缀，**不是** `Bearer`）。
- 同步直连（CLI 首选）：`POST https://fal.run/<model-id>`，一发一收，几秒~几十秒返回。
- 返回 `{"images":[{"url":...}], "seed":...}`，图是 **URL**（托管 v3.fal.media，有时效）→ 立即 curl 下载落盘。
- 长任务/批量再用队列 `https://queue.fal.run/<model-id>`（submit→轮询 status→取 result），单张一般用不上。

完整流程（同步，jq 提取再下载）：

```bash
set -a; . ~/.config/api/.env; set +a
RESP=$(curl -s -X POST "https://fal.run/ideogram/v4" \
  -H "Authorization: Key $FAL_API_KEY" -H "Content-Type: application/json" \
  -d '{"prompt":"<PROMPT>","image_size":"square_hd"}')
URL=$(echo "$RESP" | jq -r '.images[0].url')
curl -s -o "<输出路径>" "$URL"
```

## 抽卡省钱（轴 2）：先认「计价机制」

fal 上的省钱旋钮分两类，**搞错就算错成本、也用错省钱策略**：

| 计价机制                       | 哪些模型                                           | 抽卡怎么省                                                                                                              |
| ------------------------------ | -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| **按 MP / 尺寸档**（越大越贵） | FLUX.2 全家 · Ideogram **v4** · Seedream **5 Pro** | 压**尺寸**（抽卡 1MP / ≤1536²）；FLUX 选 `klein`($0.006/MP)；Ideogram v4 用 TURBO；Seedream 5 Pro 默认 `auto_2K` 是贵档 |
| **按 quality**                 | OpenAI gpt-image 2.5 / 2.6 / 1-mini                | 抽卡 2.5 `quality=low`（gi1m low $0.005 最省）；定稿换 2.6 medium/high。⚠️ **6 档且默认 high**，必须显式传 low          |
| **按张固定**（尺寸不影响价）   | Ideogram **v3** · Seedream Lite/4.5 · Kontext      | v3 仍可调 `rendering_speed`(TURBO 省)；Seedream/Kontext 无旋钮 → **抽卡选便宜兄弟**（v5 Lite / kontext pro）            |

- **按 MP 的**：抽卡压尺寸；FLUX `max`/`pro` 是「首 MP + 每增 1MP」阶梯，4K(~15MP) 能到 $0.24~0.49，**定稿才用**。
- **按张的**：尺寸调大不加钱，定稿可直接出大图；省钱**只在抽卡阶段先用便宜版本**这一步。
- 升档（升 MP / 换更贵兄弟）前按「实际单价 × 张数」报预估，拿 OK。

## 尺寸字段（各家不同，最容易踩的坑）

- **Ideogram / FLUX.2** → `image_size`：枚举 `square_hd`/`square`/`portrait_4_3`/`portrait_16_9`/`landscape_4_3`/`landscape_16_9`，**或**自定义对象 `{"width":1280,"height":720}`。
- **Seedream v5 Lite / v4.5** → `image_size` **只接受对象** `{"width":2048,"height":2048}`（像素总量约 960²~4096²）。**5 Pro** 另接 `auto_1K`/`auto_1.5K`/`auto_2K` 等枚举。
- **gpt-image-2.6** → `image_size` 枚举或对象，默认 `landscape_4_3`（2.5 端点以模型页为准）。
- 422 报错多半就是尺寸字段用错（给 Seedream 传了枚举、或字段名搞混）。

## 参考图 / image-to-image

本地图走 **base64 data URI** 塞进 `image_urls`（数组）或 `image_url`（单张）；公网可访问 URL 也可直接填。fal CDN 上传只有 SDK 接口，纯 curl 没有干净的上传端点。

```bash
B64=$(base64 -i input.png)
... -d "{\"prompt\":\"make it night\",\"image_urls\":[\"data:image/png;base64,$B64\"]}"
```

## 坑 & 最佳实践

- 求可复现：传固定 `seed`（gpt-image / Seedream 5 Pro 无 seed 输入）；返回 JSON 会回带实际 seed，写进文件名/sidecar 便于复现。
- Ideogram `expand_prompt:true`（v4 叫 prompt expansion，且 **+$0.03**）会自动扩写 prompt 影响复现 → 要严格可控设 `false`。
- 报告成本时按 [fal-models.md](fal-models.md) 的实际单价×张数（按 MP 的先算 MP）估算——fal 不在响应里回带 cost。
- 接新模型/新版本前到 fal.ai/models 模型页核对 endpoint、参数与 Pricing。
