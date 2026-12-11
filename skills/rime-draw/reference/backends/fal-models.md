# fal 模型明细（配合 [fal.md](fal.md) 用）

价格以 fal.ai 各模型页 Pricing 为准；FLUX.2 / Ideogram / Kontext / Seedream Lite·4.5 核于 2026-06-12，Seedream 5 Pro 与 C 组核于 2026-11-29。**用前先认计价机制**（见 fal.md「抽卡省钱」表）：A 组按 MP / 尺寸档、B 组按张固定。

## A 组 · 按 MP 计价（尺寸越大越贵）

### FLUX.2 家族

独立能力变体，全部按 MP（向上取整到整 MP）。`max`/`pro` 是「**首 MP + 每增 1 MP**」阶梯，其余线性。

| 别名      | model-id                 | 计价                | 1MP 基准 | 定位                                   |
| --------- | ------------------------ | ------------------- | -------- | -------------------------------------- |
| **klein** | `fal-ai/flux-2/klein/9b` | $0.006/MP           | $0.006   | 最便宜·<1s·含 native 编辑·**抽卡首选** |
| dev       | `fal-ai/flux-2`          | $0.012/MP           | $0.012   | 开源轻量·支持 LoRA + seed              |
| pro       | `fal-ai/flux-2-pro`      | 首 $0.03 +增 $0.015 | $0.03    | 旗舰商用·零配置（不可调 steps）        |
| flex      | `fal-ai/flux-2-flex`     | $0.05/MP            | $0.05    | 可调 steps/guidance·**文字最强**       |
| **max**   | `fal-ai/flux-2-max`      | 首 $0.07 +增 $0.03  | $0.07    | 最高质·含高级编辑                      |

> 4K(≈15MP) 估算：klein $0.09 / dev $0.18 / pro $0.24 / flex $0.75 / max $0.49。**steps/guidance 不影响价**（只影响质量），计价纯按 MP。

### Ideogram v4（按 MP × rendering_speed）

model-id `ideogram/v4`（**无 `fal-ai/` 前缀**）。native 2K + 原生透明 + 文字强；JSON prompt + bounding box 满血。

| rendering_speed  | $/MP |
| ---------------- | ---- |
| TURBO            | 0.03 |
| BALANCED（默认） | 0.06 |
| QUALITY          | 0.10 |

> prompt expansion 开启额外 **+$0.03 flat**（也影响复现，严格可控时设 false）。LoRA 变体 `ideogram/v4/lora` 更贵：TURBO 0.045 / BALANCED 0.09 / QUALITY 0.15 每 MP。

### Seedream 5 Pro（按尺寸档）

model-id `bytedance/seedream/v5/pro/text-to-image`（**无 `fal-ai/` 前缀**），编辑 `bytedance/seedream/v5/pro/edit`（最多 10 张参考图）。信息图 / 密集排版 / 14 语种原生文字（含日文）/ 可出分层图。

| 输出面积    | $/张   |
| ----------- | ------ |
| ≤ 1536×1536 | 0.0675 |
| ≤ 2048×2048 | 0.135  |

> ⚠️ `image_size` **默认 `auto_2K`（贵档）**——抽卡显式传 `auto_1.5K` 或 ≤1536² 的对象。编辑时第 2 张起每张参考图 +$0.0045。分层输出按层计价（≤1536² $0.03375/层）。

## B 组 · 按张固定（尺寸不影响单价）

### Ideogram v3

model-id `fal-ai/ideogram/v3`。edit / 扩图 / 换背景端点齐全。

| rendering_speed | $/张 |
| --------------- | ---- |
| TURBO           | 0.03 |
| BALANCED        | 0.06 |
| QUALITY         | 0.09 |

> ⚠️ **v3 按张、v4 按 MP**——同名 speed 档计价单位不同，别算错成本。

### Seedream

| 别名        | model-id                                          | $/张  | 分辨率上限          |
| ----------- | ------------------------------------------------- | ----- | ------------------- |
| **v5 Lite** | `fal-ai/bytedance/seedream/v5/lite/text-to-image` | 0.035 | 3072²（~9MP）       |
| v4.5        | `fal-ai/bytedance/seedream/v4.5/text-to-image`    | 0.04  | **native 4K 4096²** |

> ⚠️ **要 4K 走 v4.5**（不是 Lite——Lite 只到 3072²）。v5 Lite / v4.5 的 `image_size` 只接受对象（5 Pro 另接枚举，见 A 组）。角色一致性好，最多 14 张参考图；生成前会先推理 + web search。

### Kontext（对话式编辑：追加指令迭代，不用重写 prompt）

| 别名 | model-id                      | $/张                          |
| ---- | ----------------------------- | ----------------------------- |
| pro  | `fal-ai/flux-pro/kontext`     | 0.04                          |
| max  | `fal-ai/flux-pro/kontext/max` | 0.08（更强 prompt 追随/排版） |

## C 组 · OpenAI gpt-image 系（旋钮 = `quality`）

fal 也托管 OpenAI 全系——**OpenAI 生图默认就走这里**（始终可用、无需订阅；codex 只在你当前开着 Plus 时作省钱替代，订阅内免计费）。走 fal 只需 `FAL_KEY`，不必自己过 OpenAI org verification（fal 代调）。旋钮是 `quality`(low/med/high) + 尺寸，按 token 计，**fal 比 OpenAI 直连略加价**。

| 别名      | model-id                                      | quality 旋钮价                                                         | 编辑端点                             |
| --------- | --------------------------------------------- | ---------------------------------------------------------------------- | ------------------------------------ |
| **gi25s** | `openai/gpt-image-2.5/sunburst/text-to-image` | low(1024²) $0.006（**抽卡用这代**）· high $0.211（核于 06-12）         | `openai/gpt-image-2.5/sunburst/edit` |
| **gi25f** | `openai/gpt-image-2.5/flare/text-to-image`    | 同 2.5 sunburst                                                        | `openai/gpt-image-2.5/flare/edit`    |
| **gi26s** | `openai/gpt-image-2.6/sunburst/text-to-image` | OpenAI 实测 1024²：low $0.025 · med $0.043 · high $0.053（fal 略加价） | `openai/gpt-image-2.6/sunburst/edit` |
| **gi26f** | `openai/gpt-image-2.6/flare/text-to-image`    | 同 sunburst（**两者同价**）                                            | `openai/gpt-image-2.6/flare/edit`    |
| gi1m      | `fal-ai/gpt-image-1-mini`                     | **low $0.005(1024²)/$0.006(其他)** · med $0.011/$0.015（核于 06-12）   | `fal-ai/gpt-image-1-mini/edit`       |

> **版本按档选**（同 openai 直连）：抽卡 **2.5 low**，定稿 **2.6 medium/high**（各档取更便宜的一代）。细节多的构图与多轮精修走 **sunburst**，要快走 **flare**——同价，**别为省钱在两者间切**。
> ⚠️ `quality` 6 档（`auto/low/medium/high/xhigh/max`）且**默认 `high`**——抽卡必须显式传 `quality=low`。`xhigh`/`max` 与非 1024² 尺寸未实测，先出 1 张读 fal 实扣再批量。
> fal 把 OpenAI 的 `complexity` 叫 **`reasoning_effort`**（low/medium/high，默认 high，不影响价）；`image_size` 默认 `landscape_4_3`，要方图显式传。另有 `output_format=svg/gif`、编辑端 `markup_image_url`（标注改图）。
> 抽卡最省是 **gi1m low($0.005)**，能力不够再上 gi25 low。参考图走 `image_urls`。**gpt-image 全系无 `seed`**。

## 编辑 / 参考图端点（t2i 路径后加 `/edit`）

| 用途                 | model-id                                 | 参考图传法                      |
| -------------------- | ---------------------------------------- | ------------------------------- |
| gpt-image 精修       | `openai/gpt-image-2.{5,6}/sunburst/edit` | `image_urls` + 可选 `mask_url`  |
| gpt-image 快改       | `openai/gpt-image-2.{5,6}/flare/edit`    | `image_urls` + 可选 `mask_url`  |
| Seedream 5 Pro 编辑  | `bytedance/seedream/v5/pro/edit`         | `image_urls` 数组（最多 10 张） |
| Ideogram 3 局部重绘  | `fal-ai/ideogram/v3/edit`                | `image_url` + `mask_url`        |
| FLUX.2 max 编辑      | `fal-ai/flux-2-max/edit`                 | `image_urls` 数组               |
| FLUX.2 pro 编辑/合成 | `fal-ai/flux-2-pro/edit`                 | `image_urls` 数组（最多 9 张）  |
| FLUX.2 flex 编辑     | `fal-ai/flux-2-flex/edit`                | `image_urls` 数组               |
| FLUX.2 klein 编辑    | `fal-ai/flux-2/klein/9b/edit`            | `image_urls` 数组               |
| Kontext 对话式编辑   | `fal-ai/flux-pro/kontext`                | `image_url` 单张 + 追加指令     |
| Seedream 5 Lite 编辑 | `fal-ai/bytedance/seedream/v5/lite/edit` | `image_urls` 数组（最多 10 张） |
| Seedream 4.5 编辑    | `fal-ai/bytedance/seedream/v4.5/edit`    | `image_urls` 数组（最多 10 张） |

> Ideogram 4 edit 端点尚未确认，编辑暂用 v3。

## 特有参数速查

- **Ideogram**：`rendering_speed`(TURBO/BALANCED/QUALITY)、`style`(AUTO/GENERAL/REALISTIC/DESIGN)、`style_preset`、`expand_prompt`(默认 true·会改写 prompt·v4 还 +$0.03)、`negative_prompt`、`image_urls`(风格参考)。
- **FLUX.2 flex**：`num_inference_steps`(28)、`guidance_scale`(3.5)、`output_format`(jpeg/png)、`safety_tolerance`(1-5)——均不影响计价。
- **Seedream**：`num_images`(1-6)、`enhance_prompt_mode`(standard/fast)。
- 共性：`prompt`、`num_images`、`seed`、`output_format`、`enable_safety_checker`。
