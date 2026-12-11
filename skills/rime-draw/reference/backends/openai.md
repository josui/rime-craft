# 后端：openai 直连（gpt-image-2.5 抽卡 / 2.6 定稿 · OpenAI 默认）

判定：`~/.local/bin/openai-req status` 输出 `KEY: FOUND` → 本后端可用，OpenAI 生图默认走这里；不可用时走 fal 或 codex CLI。

## 认证

- key 在钥匙串 `openai-api-key`，只信任 `~/.local/bin/openai-req`；脚本经它代发请求，不接触 key。安装与登记见 m3-mono `tools/openai-req/README.md`
- Claude 不直接跑 `security find-generic-password`（会弹窗，点了就是泄露）

## 模型（版本按 quality 自动选 · 型号按目的选）

两代各档价位交叉：**2.5 的 low 最便宜，2.6 的 medium/high 更便宜**。所以脚本按 quality 自动选版本——`low` → **2.5**（大量抽卡），`medium` 以上 → **2.6**（定稿）。`--model` 传完整 id 可强制版本（如抽卡要 2.6 的能力）。

| 别名         | 2.5 / 2.6 model-id                                  | 选它当                               |
| ------------ | --------------------------------------------------- | ------------------------------------ |
| **sunburst** | `gpt-image-2.5-sunburst` / `gpt-image-2.6-sunburst` | **默认**：细节多的构图、多轮精修改图 |
| flare        | `gpt-image-2.5-flare` / `gpt-image-2.6-flare`       | 要快、快速迭代                       |

- sunburst 与 flare 同价，别为省钱切。
- 只走 `v1/images/generations` / `v1/images/edits`，都支持 `mask` inpainting。
- **无 seed** → 升档会重抽、构图可能变；从 2.5 抽卡升 2.6 定稿还换了一代模型，变样更明显。事前告知用户。
- 两代都支持标注改图（edits 端点的 `markup` 字段：透明 PNG 上画圈/箭头指位置，prompt 写改什么）；脚本未接，要用时查官方 image-generation guide「Guide an edit with markup」。

## 轴 2 旋钮：`quality` 6 档

`auto / low / medium / high / xhigh / max`。⚠️ **API 自身默认 `high`**——`openai_image.sh` 已把默认压到 `low`。

$/张（2.5：官方表，核于 2026-09-09；2.6：sunburst 2026-11-29 实测 usage × $30/1M，flare 只测了 low、与 sunburst 同 token）：

| 尺寸      | 2.5 low | 2.5 medium | 2.5 high | 2.6 low | 2.6 medium | 2.6 high  |
| --------- | ------- | ---------- | -------- | ------- | ---------- | --------- |
| 1024×768  | 0.005   | 0.037      | 0.145    | —       | —          | —         |
| 1024×1024 | 0.006   | 0.053      | 0.211    | 0.025   | **0.043**  | **0.053** |
| 1024×1536 | 0.005   | 0.042      | 0.165    | 0.020   | —          | —         |
| 1920×1080 | 0.005   | 0.040      | 0.158    | —       | —          | —         |
| 2560×1440 | 0.007   | 0.056      | 0.222    | —       | —          | —         |
| 3840×2160 | 0.012   | 0.101      | 0.401    | —       | —          | —         |

> 自动选版下实际走的是：**抽卡 2.5 low，定稿 2.6 medium/high**（加粗）。2.6 high 只比 2.5 low 贵 ~9×（2.5 内部是 ~35×）。

**`—` 与 `xhigh` / `max` 未实测——不要编数字**。先出 1 张，脚本会从 `usage.output_tokens` × $30/1M 打印实测单价，再决定是否批量。

> 脚本成本只算图片输出 token；`edit` 的参考图另有输入 token（$8/1M，1 张 1024² 参考图约 +$0.01），未计入。

## `complexity`（仅 2.6 · low / medium / high · 不传 = high）

控制出图前的规划量。**不影响价格**（实测 low/high 同 token），只影响能力与延迟。2.5 传它脚本会报错。

- 只改局部（换背景、改招牌字）→ `low`，改动更克制。
- 文字密集、复杂版式、多物体关系 → 保持默认 `high`。

## 调用

`$DRAW` = 本 skill 目录（见 SKILL.md 开头）。

```bash
# 抽卡（默认 sunburst + low → 2.5）
bash $DRAW/scripts/openai_image.sh gen \
  --prompt-file /tmp/draw_prompt.txt --out "files/gen/<案件>/openai-gi25-<主体>-v1.png" \
  [--model flare] [--size 1024x1024] [-n 3]

# 定稿升档 → 2.6（不加 --yes 只报价不出图）
... gen --prompt-file /tmp/p.txt --out "<路径>" --quality high --size 3840x2160 --yes

# 编辑 / 参考图
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png [--image ref2.png] [--mask m.png]

# 局部改图用 2.6 + complexity low（low 档要强制 2.6 时传完整 id）
... edit --prompt-file /tmp/p.txt --out "<路径>" --image ref.png --model gpt-image-2.6-sunburst --complexity low

# 透明底（gen / edit 通用，自动 output_format=png）
... gen --prompt-file /tmp/p.txt --out "<路径>" --background transparent
```

脚本自动：落盘 b64（`n>1` 补 `-1`/`-2`）→ 按 usage 算**真实成本** → 调 `record.py`（`--backend openai`，cost 写实测值）。

## 坑

- `size` 透传字符串，不支持的尺寸由 API 报错兜底。
- prompt 必须走 `--prompt-file`。
- `edit` 的参考图字段是 `image[]`，单张也用这个。
- `--background transparent` 时 prompt 不得描述背景（底色、场景、纸纹）——prompt 优先于参数，写了背景就会画出背景。改写成「isolated subject on a fully transparent background, no backdrop」。
