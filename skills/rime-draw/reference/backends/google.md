# 后端：Google AI API（Google 系模型唯一后端）

走 Gemini Developer API，用个人 `$GOOGLE_API_KEY`（存 `~/.config/api/.env`）。
GA 模型 ID **不带 `-preview` 后缀**。Imagen 4 全系已于 2026-08-17 关停，Google 生图只剩 Nano Banana 系。

> ⚠️ API 侧 image 模型**都按量付费、无免费 tier**（$300 Cloud 试用 credit 自 2026-03 起不能用于 Gemini API）。nb3 约 1K 的抽卡 / 草稿 → 先走订阅内的 [agy](agy.md)；要 2K 以上、透明、图层、放大、g3p → 走本后端。

**密钥**：变量名取 `GOOGLE_API_KEY`（SDK 默认认这个名），用时单命令内 `set -a; . ~/.config/api/.env; set +a` 临时加载、用完即焚，**绝不输出值/长度/前缀**。临时加载后 `genai.Client()` 会自动读取，**无需显式传 `api_key=`**。

## 抽卡默认（轴 2 · 见 SKILL.md 旋钮速查）

nb3 / g3p 是**独立模型**，能力由它定（轴 1）；选定后的旋钮：

- **nb3**：`image_size` 1K($0.0336) / 2K($0.0504) / 4K($0.113) / 8K($0.340)——抽卡 1K。**thinking level**（`minimal` / `medium` 默认 / `high`）按 $7.50/1M token 另计 → 抽卡 `minimal`；图层分割、多物体抠图、密集排版用 `high`（官方推荐）。
- **g3p**：**1K 与 2K 同价**($0.134)——文字任务抽卡可直接 2K 不吃亏；只有 **4K**($0.24) 才是升档。

升任何档（升 `image_size`、调高 thinking 或换更贵模型）前先报预估费用拿 OK。

## 模型一览（核于 2026-12-11 · USD/张 · 仅图片输出 token）

`image_size` 走 `"1K"/"2K"/"4K"`（nb3 另有 `"8K"`；**K 必须大写**，默认 `1K`）。`aspect_ratio`：

- **nb3**：`1:1` `1:4` `1:8` `2:3` `3:2` `3:4` `4:1` `4:3` `4:5` `5:4` `8:1` `9:16` `16:9` `21:9`。分辨率档按**面积**定义（16:9 @8K = 10880×6120）。
- **g3p**：`1:1` `2:3` `3:2` `3:4` `4:3` `4:5` `5:4` `9:16` `16:9` `21:9`。

| 别名  | 模型 ID              | USD/张                                         | 说明                                                                                                            |
| ----- | -------------------- | ---------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `nb3` | gemini-nano-banana-3 | 0.0336 / 0.0504 / 0.113 / 0.340（1K/2K/4K/8K） | Nano Banana 3（2026-12）· 原生透明 PNG · 图层分割 · 抠图 · 放大 · 分层 SVG · 硬蒙版编辑 · 图搜接地 · 可输入视频 |
| `g3p` | gemini-3-pro-image   | **0.134（1K=2K）** / 0.24（4K）                | Nano Banana Pro · 文字最强 · thinking                                                                           |

> 搜索接地（Google Search grounding）每月 5,000 次免费（Gemini 3 及更新模型共享，另有每天 1,500 次上限），超出 $14/1,000 次；其中 Image Search 接地只有 nb3 有，g3p 只有网页搜索。nb3 输入 $1.50/1M token（一张输入图 = 1,120 token ≈ $0.0017；官方只在放大场景写了这个数，通用编辑未核实）。

## 脚本 A：g3p（generate_content，可带参考图）

```python
from google import genai          # 自动读环境变量 GOOGLE_API_KEY
from google.genai import types
from pathlib import Path
client = genai.Client()
# 带参考图：contents 里混入字节 Part + 文本字符串
contents = [
    types.Part.from_bytes(data=Path("ref.png").read_bytes(), mime_type="image/png"),
    PROMPT,  # ← 直接传字符串，不要用 types.Part.from_text()
]
cfg = types.GenerateContentConfig(response_modalities=["TEXT", "IMAGE"])
# 升分辨率：image_config.image_size = "1K"/"2K"/"4K"（默认 1K）
# cfg.image_config = types.ImageConfig(image_size="4K")
r = client.models.generate_content(model=MODEL_ID, contents=contents, config=cfg)
for part in r.candidates[0].content.parts:
    if part.inline_data is not None:
        Path(OUT).write_bytes(part.inline_data.data); break
```

## 脚本 B：nb3（Interactions API · v1beta）

nb3 一律走 Interactions API：透明 / 图层 / 抠图 / 放大 / SVG / 蒙版**只有 nb3 + `v1beta` 可用**（`generateContent` 也有对应的 `imageConfig` 字段，本 skill 统一用 Interactions）。参数放 `response_format` 和 `generation_config`（dict），**不用**脚本 A 的 `types.ImageConfig`，两套别混。需 `google-genai` 带 `client.interactions`（3.8.0 已确认有）。

```python
import base64
from pathlib import Path
from google import genai
client = genai.Client(http_options={"api_version": "v1beta", "timeout": 300_000})  # 4K/8K/图层/SVG 要 ≥300s

def img(path, mime="image/png", ref=None):
    d = {"type": "image", "mime_type": mime, "data": base64.b64encode(Path(path).read_bytes()).decode()}
    if ref: d["annotations"] = [{"type": "image_metadata", "reference_type": ref}]  # "base_image" / "mask"
    return d

it = client.interactions.create(
    model="gemini-nano-banana-3",
    input=PROMPT,  # 带图：[img("ref.png"), {"type": "text", "text": PROMPT}]
    generation_config={"thinking_level": "minimal"},  # 特殊任务另加 "image_config": {"task": ...}
    response_format={"type": "image", "mime_type": "image/png", "aspect_ratio": "3:4", "image_size": "1K"},
    # ↑ mime_type 必填 png：不填时不透明图默认回 JPEG。透明：再加 "background": "transparent"
)

# 多图（图层 / SVG+预览 / 多物体抠图）按 z 序遍历 steps；steps 里没有就退回 output_image
outs = [c for s in (it.steps or []) if s.type == "model_output" for c in (s.content or []) if c.type == "image" and c.data]
if not outs and it.output_image and it.output_image.data: outs = [it.output_image]
for i, c in enumerate(outs):
    ext = "svg" if "svg" in str(c.mime_type or "") else ("jpg" if "jpeg" in str(c.mime_type or "") else "png")
    Path(f"{OUT_STEM}-{i}.{ext}" if len(outs) > 1 else f"{OUT_STEM}.{ext}").write_bytes(base64.b64decode(c.data))

# 实测成本（写进 record.py --cost）：图片输出 $30/1M · 文字+thinking $7.50/1M · 输入 $1.50/1M
u = it.usage
if u is None: raise SystemExit("usage 为空：cost 按单价表估算")
img_out = sum(m.tokens for m in (u.output_tokens_by_modality or []) if str(m.modality).upper().endswith("IMAGE"))
cost = img_out * 30e-6 + ((u.total_output_tokens or 0) - img_out + (u.total_thought_tokens or 0)) * 7.5e-6 + (u.total_input_tokens or 0) * 1.5e-6
print(f"cost≈${cost:.4f}", u)
```

> 成本那段的 usage 字段名取自 SDK 类型定义，**未实测**：第一次跑先 `print(u)` 对一下 `total_output_tokens` 是否已含 thinking，再信这个数。

### nb3 专属任务（文档核于 2026-12-11，均**未实测**）

| 任务       | 怎么开                                                                                                | 要点                                                                                                                                                                                                                                                      |
| ---------- | ----------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 透明 PNG   | `response_format.background="transparent"`（`"auto"` 默认 / `"opaque"`）                              | 只能 PNG（配 jpeg → 400）。prompt **只写主体**，或写 `isolated on a transparent background`；别写 checkerboard / white·black·solid background。玻璃烟雾写明 `semi-transparent in the alpha channel`。切图时 `alpha < 16` 当空。编辑 RGBA 输入会保留 alpha |
| 图层分割   | 输入 1 张图 + 文字逐层点名；`thinking_level="high"`；`mime_type="image/png"`；`aspect_ratio` 对齐原图 | 3–6 层：第 0 层=补全后的背景，1–N 层=各主体在原位的全画布透明 PNG。**`background` 不填或 `"auto"`**（填 transparent 背景层也透明）。prompt 写明 `keep every element at its EXACT original pixel coordinates and scale`                                    |
| 抠图       | 输入图 + `Segment and extract only <对象> onto a transparent background` + `background="transparent"` | 写明「保持原画布位置」（回贴用）还是「居中单独」（贴纸/图标用）。多个对象一次出多张，遍历 steps                                                                                                                                                           |
| 放大       | `generation_config.image_config.task="upscale"`；`image_size` 选 `2K`/`4K`/`8K`（不填默认 2K）        | **只给图、不给文字**（带文字 → 400），**不填 `aspect_ratio`**（→ 400）。一次 1–14 张，任意来源的图都行。构图不变、细节会被补（模型自写增强 prompt）。8K 需 ≥2K 输入，1K 要先到 2K 再到 8K。按实际输出档计费；thinking 无效                                |
| 分层 SVG   | `image_config.task="svg_layering"`，`response_modalities=["text","image"]`                            | 出可编辑 SVG（`<text>` + `<g>`）+ 一张 PNG 预览。单轮（不能 `previous_interaction_id`）、不能用工具。计费 = 文字+图片 token，**先出 1 张读 usage 再报批量价**                                                                                             |
| 硬蒙版编辑 | 输入 `img(base, ref="base_image")` + `img(mask, ref="mask")` + 文字                                   | 蒙版 PNG、与原图同尺寸（相机 JPEG 先做 EXIF 转正）；**白(>127)=可改、黑=保留**。原图 512² ～ 2K 档以内，长宽比 ≤ 8:1                                                                                                                                      |
| 多轮编辑   | `previous_interaction_id=it.id`                                                                       | 不用重传图                                                                                                                                                                                                                                                |

多图输出的报价 = 张数 × 单价（图层 3–6 张）；先出 1 次读实测 usage，再决定批量。

## 运行

单命令内加载密钥（SDK 从 env 自动读 `GOOGLE_API_KEY`）：

```bash
set -a; . ~/.config/api/.env; set +a; uv run --no-project --with 'google-genai>=3.8' python3 /tmp/draw_google.py
```

> 依赖由 `uv run --with` 临时提供（有缓存，不装进全局）；本机 python3 是 uv 管理的 externally-managed 环境，`pip install` 会被拒。422/404 时到 aistudio.google.com/docs/models 核对 ID。脚本 A 的 i2i/编辑 + 参考图场景下 `image_size="2K"` 偶被忽略退回 1K（社区报告，未核实；看返回是否生效），第三方 proxy 要确认 `image_config` 被透传。
