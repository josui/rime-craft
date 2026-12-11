# 后端：openai 直连（gpt-image-2.5 默认 / 2.6 可选 · OpenAI 默认）

判定：`~/.local/bin/openai-req status` 输出 `KEY: FOUND` → 本后端可用，OpenAI 生图默认走这里；不可用时走 fal 或 codex CLI。

## 认证

- key 在钥匙串 `openai-api-key`，只信任 `~/.local/bin/openai-req`；脚本经它代发请求，不接触 key。安装与登记见 m3-mono `tools/openai-req/README.md`
- Claude 不直接跑 `security find-generic-password`（会弹窗，点了就是泄露）

## 模型（默认 2.5 · 型号按目的选）

按下面的价表，**2.5 在每一档都不比 2.6 贵**（low / medium 便宜 3~4 倍，high 同价）。所以别名 `sunburst` / `flare` 一律展开成 **2.5**，抽卡和定稿都在同一代里拧 `quality`。要 2.6 的能力（`complexity`、更新一代）时 `--model` 传完整 id。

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

图片输出 $30/1M token，两代相同（核于 2026-12-11）。

**2.5** $/张——取自 fal 模型页的每张价表（同为 $30/1M，核于 2026-12-11）。OpenAI 定价页现已不列 2.5 的每张价，直连未逐档实测，以脚本打印的 usage 实价为准：

| 尺寸      | low   | medium | high  | xhigh | max   |
| --------- | ----- | ------ | ----- | ----- | ----- |
| 1024×768  | 0.004 | 0.009  | 0.036 | 0.064 | 0.144 |
| 1024×1024 | 0.006 | 0.013  | 0.053 | 0.094 | 0.211 |
| 1024×1536 | 0.005 | 0.010  | 0.041 | 0.074 | 0.165 |
| 1920×1072 | 0.004 | 0.010  | 0.039 | 0.070 | 0.158 |
| 2560×1440 | 0.006 | 0.014  | 0.055 | 0.098 | 0.221 |
| 3840×2160 | 0.011 | 0.026  | 0.100 | 0.178 | 0.400 |

**2.6** $/张——sunburst 2026-11-29 实测 usage × $30/1M（flare 只测了 low、与 sunburst 同 token）；官方没有 2.6 的每张价表，未核实：

| 尺寸      | low   | medium | high  |
| --------- | ----- | ------ | ----- |
| 1024×1024 | 0.025 | 0.043  | 0.053 |
| 1024×1536 | 0.020 | —      | —     |

> 2.5 内部 low→high 是 ~9×、low→max ~35×。2.6 的 low / medium 比 2.5 贵 3~4 倍，high 同价。

**尺寸约束**：宽高必须是 16 的倍数（`1920x1080` 不合法，用 `1920x1072`；脚本会拦），单边 ≤ 3840，长宽比 1:3～3:1，总像素 655,360～8,294,400。2.5 上超过 2560×1440 属实验性。

**`—`、2.6 的 `xhigh` / `max` 未实测——不要编数字**。先出 1 张，脚本会从 `usage.output_tokens` × $30/1M 打印实测单价，再决定是否批量。

> 脚本成本只算图片输出 token；`edit` 的参考图另有输入 token（$8/1M，1 张 1024² 参考图约 +$0.01），未计入。

## `complexity`（2.6 · low / medium / high · 不传 = high）

控制出图前的规划量。**不影响价格**（实测 low/high 同 token），只影响能力与延迟。官方只在 2.6 一节介绍它，2.5 是否接受未核实，脚本对 2.5 直接拒收。

- 只改局部（换背景、改招牌字）→ `low`，改动更克制。
- 文字密集、复杂版式、多物体关系 → 保持默认 `high`。

## 调用

`$DRAW` = 本 skill 目录（见 SKILL.md 开头）。

```bash
# 抽卡（默认 sunburst + low，2.5）
bash $DRAW/scripts/openai_image.sh gen \
  --prompt-file /tmp/draw_prompt.txt --out "files/gen/<案件>/openai-gi25-<主体>-v1.png" \
  [--model flare] [--size 1024x1024] [-n 3]

# 定稿升档（仍是 2.5；不加 --yes 只报价不出图）
... gen --prompt-file /tmp/p.txt --out "<路径>" --quality high --size 3840x2160 --yes

# 编辑 / 参考图
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png [--image ref2.png] [--mask m.png]

# 局部改图用 2.6 + complexity low（要 2.6 一律传完整 id）
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png --model gpt-image-2.6-sunburst --complexity low

# 透明底（gen / edit 通用，自动 output_format=png；官方也允许 webp）
... gen --prompt-file /tmp/p.txt --out "<路径>" --background transparent
```

脚本自动：落盘 b64（`n>1` 补 `-1`/`-2`）→ 按 usage 算**真实成本** → 调 `record.py`（`--backend openai`，cost 写实测值）。

## 坑

- `size` 透传字符串，不支持的尺寸由 API 报错兜底。
- prompt 必须走 `--prompt-file`。
- `edit` 的参考图字段是 `image[]`，单张也用这个（multipart 字段名来自本机使用；官方参考页只写了 JSON 形态的 `images`，未核实）。
- `--background transparent` 时 prompt 不得描述背景（底色、场景、纸纹）——prompt 优先于参数，写了背景就会画出背景。改写成「isolated subject on a fully transparent background, no backdrop」。
