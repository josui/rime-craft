# 后端：openai 直连（gpt-image 2.5 / 2.6 · gpt-image 的默认后端）

判定：`~/.local/bin/openai-req status` 输出 `KEY: FOUND` → 本后端可用，OpenAI 生图默认走这里；不可用时走 fal 或 codex CLI。

## 认证

- key 在钥匙串 `openai-api-key`，只信任 `~/.local/bin/openai-req`；脚本经它代发请求，不接触 key。安装与登记见 m3-mono `tools/openai-req/README.md`
- Claude 不直接跑 `security find-generic-password`（会弹窗，点了就是泄露）

## 模型（代数和型号都按任务选）

脚本不判断「哪一代更好」。别名 `sunburst` / `flare` 的代数取 [facts.json](../facts.json) 的 `defaults.gpt-image-version`（带依据和核实日期，运行时会打印），用 `--gen 2.5|2.6` 或完整 id 覆盖。两代在盲测榜上互有胜负（见 [model-selection.md](../model-selection.md)），拿不准就并列给用户选，各附当前单价。

| 别名         | 2.5 / 2.6 model-id                                  | 选它当                               |
| ------------ | --------------------------------------------------- | ------------------------------------ |
| **sunburst** | `gpt-image-2.5-sunburst` / `gpt-image-2.6-sunburst` | **默认**：细节多的构图、多轮精修改图 |
| flare        | `gpt-image-2.5-flare` / `gpt-image-2.6-flare`       | 要快、快速迭代                       |

- sunburst 与 flare 的 token 单价相同，别为省钱切（官方提示同档 token 数可能不同，每张价是否完全一致未核实）。
- 脚本只走 Image API 的 `v1/images/generations` / `v1/images/edits`，都支持 `mask` inpainting。模型本身也能在 Responses API 的 image generation tool 里用（脚本未接）。
- **无 seed** → 升档会重抽、构图可能变；强制换到 2.6 还换了一代模型，变样更明显。事前告知用户。
- 两代都支持标注改图（edits 端点的 `markup` 字段：透明 PNG 上画圈/箭头指位置，prompt 写改什么；不能和 `mask` 同用）；脚本未接，要用时查官方 image-generation guide「Guide an edit with markup」。

## 轴 2 旋钮：`quality` 6 档

`auto / low / medium / high / xhigh / max`。⚠️ **API 自身默认 `auto`**（由模型自选，花费可落到最贵档）——`openai_image.sh` 已把默认压到 `low`。

**每张价不写在这里**——看 `bash $DRAW/scripts/facts_check.sh gi25s`（2.6 用 `gi26s`）。要点：

- 两代的图片 token 单价相同，但同一档用的 token 数不同，所以每张价不同；差多少以 `facts_check.sh` 当前打印的为准。
- 2.5 的表是由 fal 同费率表反推的，2.6 的表是本机实测，都不是 OpenAI 官方每张价表——**以脚本出图后打印的 usage 实价为准**。

**尺寸约束**：宽高必须是 16 的倍数（`1920x1080` 不合法，用 `1920x1072`；脚本会拦），单边 ≤ 3840，长宽比 1:3～3:1，总像素 655,360～8,294,400。2.5 上超过 2560×1440 属实验性。

**价表里没有的尺寸 / 档位不要编数字**。先出 1 张，脚本会按 `usage.output_tokens` 打印实测单价，再决定是否批量。

> 脚本成本只算图片输出 token；`edit` 的参考图另有输入 token（费率见 facts.json 的 `rates`），未计入。

## `complexity`（2.6 · low / medium / high · 不传 = high）

控制出图前的规划量。**不影响价格**（实测 low/high 同 token），只影响能力与延迟。官方只在 2.6 一节介绍它，2.5 是否接受未核实，脚本对 2.5 直接拒收。

- 只改局部（换背景、改招牌字）→ `low`，改动更克制。
- 文字密集、复杂版式、多物体关系 → 保持默认 `high`。

## 调用

`$DRAW` = 本 skill 目录（见 SKILL.md 开头）。

```bash
# 抽卡（默认 sunburst + low；代数取 facts.json 的默认，可加 --gen 2.6）
bash $DRAW/scripts/openai_image.sh gen \
  --prompt-file /tmp/draw_prompt.txt --out "files/gen/<案件>/openai-gi25-<主体>-v1.png" \
  [--model flare] [--size 1024x1024] [-n 3]

# 定稿升档（同一代内升；不加 --yes 只报价不出图）
... gen --prompt-file /tmp/p.txt --out "<路径>" --quality high --size 3840x2160 --yes

# 编辑 / 参考图
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png [--image ref2.png] [--mask m.png]

# 局部改图用 2.6 + complexity low
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png --gen 2.6 --complexity low

# 透明底（gen / edit 通用，自动 output_format=png；官方也允许 webp）
... gen --prompt-file /tmp/p.txt --out "<路径>" --background transparent
```

脚本自动：落盘 b64（`n>1` 补 `-1`/`-2`）→ 按 usage 算**真实成本** → 调 `record.py`（`--backend openai`，cost 写实测值）。

## 坑

- `size` 透传字符串，不支持的尺寸由 API 报错兜底。
- prompt 必须走 `--prompt-file`。
- `edit` 的参考图字段是 `image[]`，单张也用这个（multipart 字段名来自本机使用；官方参考页只写了 JSON 形态的 `images`，未核实）。
- `--background transparent` 时 prompt 不得描述背景（底色、场景、纸纹）——prompt 优先于参数，写了背景就会画出背景。改写成「isolated subject on a fully transparent background, no backdrop」。
