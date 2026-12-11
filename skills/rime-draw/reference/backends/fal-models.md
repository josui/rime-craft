# fal 模型明细（配合 [fal.md](fal.md) 用）

**单价、端点、尺寸上限都在 [facts.json](../facts.json)**——用哪个模型就跑 `bash $DRAW/scripts/facts_check.sh <别名> --probe`，报价只用它打印的数。本文件只讲各模型的**计价方式、旋钮和参数坑**（核于 2026-12-11）。哪个模型适合什么任务见 [model-selection.md](../model-selection.md)。

**用前先认计价方式**：A 组按 MP / 尺寸档（越大越贵），B 组按张固定，C 组按 quality。下面各表的「别名」就是 `facts_check.sh` 认的名字。

## A 组 · 按 MP / 尺寸档计价

### FLUX.2 家族

全部按 MP（向上取整到整 MP）。`max` / `pro` 是「**首 MP + 每增 1 MP**」阶梯价，其余线性。

| 别名      | model-id                 | 计价       | 定位                                   |
| --------- | ------------------------ | ---------- | -------------------------------------- |
| **klein** | `fal-ai/flux-2/klein/9b` | 线性 / MP  | 家族里最便宜·含 native 编辑·**抽卡用** |
| dev       | `fal-ai/flux-2`          | 线性 / MP  | 开源轻量·支持 LoRA + seed              |
| pro       | `fal-ai/flux-2-pro`      | 首 MP + 增 | 零配置（不可调 steps）                 |
| flex      | `fal-ai/flux-2-flex`     | 线性 / MP  | 可调 steps / guidance                  |
| **max**   | `fal-ai/flux-2-max`      | 首 MP + 增 | 家族最高质·含高级编辑                  |

> **尺寸上限**：pro / flex / max 文生图最大 4MP（单边 ≤ 2560），dev 单边 ≤ 2048——**出不了 4K**（klein 上限未核实）。**steps / guidance 不影响价**，计价纯按 MP。

### Ideogram v4（别名 `ideo4` · 按 MP × rendering_speed）

model-id `ideogram/v4`（**无 `fal-ai/` 前缀**）。能力自述「native 2K、原生透明、JSON prompt + bounding box」未核实（fal schema 里没有透明参数）。

- `rendering_speed`：`TURBO` / `BALANCED`（默认）/ `QUALITY`，每 MP 单价逐档升。
- prompt 扩写由 `expansion_model`（`None` / `Medium` 默认 / `Large`）控制：开着另收扩写费（金额未核实），还会改写 prompt、可能凭空加字——**严格可控或要省这笔时传 `"None"`**。
- LoRA 变体 `ideogram/v4/lora` 每 MP 更贵。
- 图生图端点 `ideogram/v4/image-to-image`（`image_url` + `strength`，无 mask）。

### Seedream 5 Pro（别名 `sd5pro` · 按尺寸档）

model-id `bytedance/seedream/v5/pro/text-to-image`（**无 `fal-ai/` 前缀**），编辑 `bytedance/seedream/v5/pro/edit`（最多 10 张参考图）。原生多语种文字、可出分层图。

> ⚠️ `image_size` **默认 `auto_2K`（贵档）**——抽卡显式传 `auto_1.5K` 或 ≤1536² 的对象。编辑时第 2 张起每张参考图另加钱；分层输出按层计价。fal 页面把这组价格标为 tentative（最终价未定）。

## B 组 · 按张固定（尺寸不影响单价）

### Ideogram v3（别名 `ideo3`）

model-id `fal-ai/ideogram/v3`。edit / 扩图 / 换背景端点齐全，蒙版局部重绘用它。按张计价，随 `rendering_speed` 三档变。

> ⚠️ **v3 按张、v4 按 MP**——同名 speed 档计价单位不同，别算错成本。

### Seedream 5 Lite / 4.5

| 别名        | model-id                                          | 分辨率上限         |
| ----------- | ------------------------------------------------- | ------------------ |
| **sd5lite** | `fal-ai/bytedance/seedream/v5/lite/text-to-image` | 4096²（`auto_4K`） |
| sd45        | `fal-ai/bytedance/seedream/v4.5/text-to-image`    | 4096²（`auto_4K`） |

> 两者都能出 4K（Lite 的 README 还写着 3072²，以 schema 为准）。`image_size` 接受对象或枚举：`square_hd`…`landscape_16_9`、`auto_2K`、`auto_4K`（Lite 另有 `auto_3K`，默认 `auto_2K`）。edit 端点最多 10 张参考图（超出只取最后 10 张）。

### Kontext（对话式编辑：追加指令迭代，不用重写 prompt）

| 别名        | model-id                      |
| ----------- | ----------------------------- |
| kontext-pro | `fal-ai/flux-pro/kontext`     |
| kontext-max | `fal-ai/flux-pro/kontext/max` |

只接单张输入图。

## C 组 · OpenAI gpt-image 系（旋钮 = `quality`）

fal 托管 OpenAI gpt-image 2 / 2.5 / 2.6——**gpt-image 默认走 [openai 直连](openai.md)，直连不可用时走这里**。走 fal 只需 `$FAL_API_KEY`，不必自己过 OpenAI org verification。按 token 计价，图片 token 费率与 OpenAI 直连相同。

| 别名      | model-id                                      | 编辑端点                             |
| --------- | --------------------------------------------- | ------------------------------------ |
| **gi25s** | `openai/gpt-image-2.5/sunburst/text-to-image` | `openai/gpt-image-2.5/sunburst/edit` |
| **gi25f** | `openai/gpt-image-2.5/flare/text-to-image`    | `openai/gpt-image-2.5/flare/edit`    |
| **gi26s** | `openai/gpt-image-2.6/sunburst/text-to-image` | `openai/gpt-image-2.6/sunburst/edit` |
| **gi26f** | `openai/gpt-image-2.6/flare/text-to-image`    | `openai/gpt-image-2.6/flare/edit`    |

> **2.5 还是 2.6、sunburst 还是 flare** 按任务选（[model-selection.md](../model-selection.md)），不按「新的更好」；两代各档的价差看 `facts_check.sh gi25s` 和 `gi26s`。2.6 的每张价 fal 没有表（未核实）。sunburst 与 flare 的 token 单价相同，别为省钱在两者间切。
> ⚠️ `quality` 6 档（`auto/low/medium/high/xhigh/max`），fal 上**默认 `high`**——抽卡必须显式传 `quality=low`；`auto` 的花费可到最高档。宽高必须是 16 的倍数（1920×1080 会被生成为 1920×1072）。
> fal 把 OpenAI 的 `complexity` 叫 **`reasoning_effort`**（仅 2.6；low/medium/high，默认 high，不影响价）；`image_size` 默认 `landscape_4_3`，要方图显式传。2.6 另有 `output_format=svg/gif`、编辑端 `markup_image_url`（标注改图）。
> 参考图走 `image_urls`（最多 16 张）。**gpt-image 全系无 `seed`**。`fal-ai/gpt-image-1-mini` 已下线。

## 编辑 / 参考图端点（t2i 路径后加 `/edit`）

| 用途                 | model-id                                 | 参考图传法                      |
| -------------------- | ---------------------------------------- | ------------------------------- |
| gpt-image 精修       | `openai/gpt-image-2.{5,6}/sunburst/edit` | `image_urls` + 可选 `mask_url`  |
| gpt-image 快改       | `openai/gpt-image-2.{5,6}/flare/edit`    | `image_urls` + 可选 `mask_url`  |
| Seedream 5 Pro 编辑  | `bytedance/seedream/v5/pro/edit`         | `image_urls` 数组（最多 10 张） |
| Ideogram 4 图生图    | `ideogram/v4/image-to-image`             | `image_url` + `strength`        |
| Ideogram 3 局部重绘  | `fal-ai/ideogram/v3/edit`                | `image_url` + `mask_url`        |
| FLUX.2 max 编辑      | `fal-ai/flux-2-max/edit`                 | `image_urls` 数组               |
| FLUX.2 pro 编辑/合成 | `fal-ai/flux-2-pro/edit`                 | `image_urls` 数组（最多 9 张）  |
| FLUX.2 flex 编辑     | `fal-ai/flux-2-flex/edit`                | `image_urls` 数组（最多 10 张） |
| FLUX.2 klein 编辑    | `fal-ai/flux-2/klein/9b/edit`            | `image_urls` 数组（最多 4 张）  |
| Kontext 对话式编辑   | `fal-ai/flux-pro/kontext`                | `image_url` 单张 + 追加指令     |
| Seedream 5 Lite 编辑 | `fal-ai/bytedance/seedream/v5/lite/edit` | `image_urls` 数组（最多 10 张） |
| Seedream 4.5 编辑    | `fal-ai/bytedance/seedream/v4.5/edit`    | `image_urls` 数组（最多 10 张） |

## 特有参数速查

- **Ideogram**：`rendering_speed`(TURBO/BALANCED/QUALITY) 两代都有。prompt 扩写：**v3 `enable_prompt_expansion`**（默认 true）/ **v4 `expansion_model`**（`None`/`Medium` 默认/`Large`）——都会改写 prompt。`style`(AUTO/GENERAL/REALISTIC/DESIGN)、`style_preset`、`negative_prompt`、`image_urls`(风格参考) **只有 v3 有**。
- **FLUX.2 flex**：`num_inference_steps`(28)、`guidance_scale`(3.5)、`output_format`(jpeg/png)、`safety_tolerance`(1-5)——均不影响计价。
- **Seedream**：`num_images`(1-6)；`enhance_prompt_mode`(standard/fast) 只有 5 Pro 有。
- 多数模型有 `prompt`、`num_images`、`seed`、`output_format`、`enable_safety_checker`，例外：FLUX.2 pro / flex / max 文生图无 `num_images`；Seedream 5 Pro 与 gpt-image 无 `seed`；Kontext 无 `enable_safety_checker`（只有 `safety_tolerance` 1-6）。
