# fal 模型明细（配合 [fal.md](fal.md) 用）

价格以 fal.ai 各模型页 Pricing 为准，全部核于 2026-12-11。**用前先认计价机制**（见 fal.md「抽卡省钱」表）：A 组按 MP / 尺寸档、B 组按张固定。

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

> **尺寸上限**：pro / flex / max 文生图最大 4MP（单边 ≤ 2560），dev 单边 ≤ 2048——**出不了 4K**（klein 上限未核实）。4MP 估算：dev $0.048 / pro $0.075 / flex $0.20 / max $0.16。**steps/guidance 不影响价**（只影响质量），计价纯按 MP。

### Ideogram v4（按 MP × rendering_speed）

model-id `ideogram/v4`（**无 `fal-ai/` 前缀**）。native 2K + 原生透明 + 文字强；JSON prompt + bounding box 满血（这句能力描述未核实，fal schema 里没有透明参数）。

| rendering_speed  | $/MP   | 2048² 整张 |
| ---------------- | ------ | ---------- |
| TURBO            | 0.0075 | 0.03       |
| BALANCED（默认） | 0.015  | 0.06       |
| QUALITY          | 0.025  | 0.10       |

> prompt 扩写由 `expansion_model`（`None` / `Medium` 默认 / `Large`）控制，开着另收扩写费（金额未核实，旧记为 +$0.03），也影响复现——严格可控或要省这笔时传 `"None"`。LoRA 变体 `ideogram/v4/lora` 更贵：TURBO 0.01125 / BALANCED 0.0225 / QUALITY 0.0375 每 MP（2048² 整张 0.045 / 0.09 / 0.15）。

### Seedream 5 Pro（按尺寸档）

model-id `bytedance/seedream/v5/pro/text-to-image`（**无 `fal-ai/` 前缀**），编辑 `bytedance/seedream/v5/pro/edit`（最多 10 张参考图）。信息图 / 密集排版 / 14 语种原生文字（含日文）/ 可出分层图。

| 输出面积    | $/张   |
| ----------- | ------ |
| ≤ 1536×1536 | 0.0675 |
| ≤ 2048×2048 | 0.135  |

> ⚠️ `image_size` **默认 `auto_2K`（贵档）**——抽卡显式传 `auto_1.5K` 或 ≤1536² 的对象。编辑时第 2 张起每张参考图 +$0.0045。分层输出按层计价（≤1536² $0.03375/层）。fal 页面把这组价格标为 tentative（最终价未定）。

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
| **v5 Lite** | `fal-ai/bytedance/seedream/v5/lite/text-to-image` | 0.035 | 4096²（`auto_4K`）  |
| v4.5        | `fal-ai/bytedance/seedream/v4.5/text-to-image`    | 0.04  | **native 4K 4096²** |

> **两者都能出 4K**（Lite 的 schema 已加 `auto_3K` / `auto_4K`；它的 README 还写着 3072²，以 schema 为准）。`image_size` 接受对象或枚举：`square_hd`…`landscape_16_9`、`auto_2K`、`auto_4K`（Lite 另有 `auto_3K`，默认 `auto_2K`）。角色一致性好，edit 端点最多 10 张参考图（超出只取最后 10 张）；生成前会先推理 + web search。

### Kontext（对话式编辑：追加指令迭代，不用重写 prompt）

| 别名 | model-id                      | $/张                          |
| ---- | ----------------------------- | ----------------------------- |
| pro  | `fal-ai/flux-pro/kontext`     | 0.04                          |
| max  | `fal-ai/flux-pro/kontext/max` | 0.08（更强 prompt 追随/排版） |

## C 组 · OpenAI gpt-image 系（旋钮 = `quality`）

fal 也托管 OpenAI gpt-image 2 / 2.5 / 2.6——**OpenAI 生图默认走 [openai 直连](openai.md)，直连不可用时走这里**（codex 只在你当前开着 Plus 时作省钱替代，订阅内免计费）。走 fal 只需 `$FAL_API_KEY`，不必自己过 OpenAI org verification（fal 代调）。旋钮是 `quality`（6 档）+ 尺寸，按 token 计，**图片 token 费率与 OpenAI 直连相同**（输入 $8 / 输出 $30 每 1M）。

| 别名      | model-id                                      | quality 旋钮价                                                         | 编辑端点                             |
| --------- | --------------------------------------------- | ---------------------------------------------------------------------- | ------------------------------------ |
| **gi25s** | `openai/gpt-image-2.5/sunburst/text-to-image` | 1024²：low $0.006（**抽卡**）· medium $0.013 · high $0.053 · xhigh $0.094 · max $0.211 | `openai/gpt-image-2.5/sunburst/edit` |
| **gi25f** | `openai/gpt-image-2.5/flare/text-to-image`    | 同 2.5 sunburst                                                                         | `openai/gpt-image-2.5/flare/edit`    |
| **gi26s** | `openai/gpt-image-2.6/sunburst/text-to-image` | fal 无每张价表；参考 OpenAI 直连实测 1024²：low $0.025 · med $0.043 · high $0.053（未核实） | `openai/gpt-image-2.6/sunburst/edit` |
| **gi26f** | `openai/gpt-image-2.6/flare/text-to-image`    | 同 2.6 sunburst（token 单价相同）                                                       | `openai/gpt-image-2.6/flare/edit`    |

> `fal-ai/gpt-image-1-mini` 已下线（2026-12-11 查 404）；fal 上 OpenAI 系抽卡最省就是 **gi25 low（$0.006）**。
> **默认用 2.5**（同 openai 直连）：2.5 在每一档都不比 2.6 贵，抽卡 **2.5 low**，定稿 **2.5 medium/high**；要 2.6 的能力（`reasoning_effort`、svg、标注改图）再换。细节多的构图与多轮精修走 **sunburst**，要快走 **flare**——token 单价相同，**别为省钱在两者间切**。其它尺寸的每张价见 [openai.md](openai.md) 的 2.5 表（同一张表）。
> ⚠️ `quality` 6 档（`auto/low/medium/high/xhigh/max`）且 fal 上**默认 `high`**——抽卡必须显式传 `quality=low`；`auto` 的花费可到 max 档。宽高必须是 16 的倍数（1920×1080 会被生成为 1920×1072）。
> fal 把 OpenAI 的 `complexity` 叫 **`reasoning_effort`**（仅 2.6；low/medium/high，默认 high，不影响价）；`image_size` 默认 `landscape_4_3`，要方图显式传。2.6 另有 `output_format=svg/gif`、编辑端 `markup_image_url`（标注改图）。
> 参考图走 `image_urls`（最多 16 张）。**gpt-image 全系无 `seed`**。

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

> Ideogram 4 有图生图端点 `ideogram/v4/image-to-image`（`image_url` + `strength`，无 mask）；要蒙版局部重绘仍用 v3 edit。

## 特有参数速查

- **Ideogram**：`rendering_speed`(TURBO/BALANCED/QUALITY) 两代都有。prompt 扩写：**v3 `enable_prompt_expansion`**（默认 true）/ **v4 `expansion_model`**（`None`/`Medium` 默认/`Large`，开着另收费）——都会改写 prompt。`style`(AUTO/GENERAL/REALISTIC/DESIGN)、`style_preset`、`negative_prompt`、`image_urls`(风格参考) **只有 v3 有**。
- **FLUX.2 flex**：`num_inference_steps`(28)、`guidance_scale`(3.5)、`output_format`(jpeg/png)、`safety_tolerance`(1-5)——均不影响计价。
- **Seedream**：`num_images`(1-6)；`enhance_prompt_mode`(standard/fast) 只有 5 Pro 有。
- 多数模型有 `prompt`、`num_images`、`seed`、`output_format`、`enable_safety_checker`，例外：FLUX.2 pro / flex / max 文生图无 `num_images`；Seedream 5 Pro 与 gpt-image 无 `seed`；Kontext 无 `enable_safety_checker`（只有 `safety_tolerance` 1-6）。
