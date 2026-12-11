---
name: rime-draw
description: 实际渲染输出图片或视频（生成 / 参考图编辑 / 背景处理 / 图层分割 / 文生视频 / 图生视频）。五后端：openai(gpt-image-2.5/2.6·钥匙串直连)、codex(私人订阅·开 Plus 时省钱)、agy(Ultra 订阅内 Nano Banana 3·约 1K 草稿档)、google(Nano Banana 系·含透明/图层/放大)、fal(付费·模型多·含 Seedance 2.5 视频)。Use when 用户要生成、做、画一张图、插图、海报、mockup、icon、KV、logo，或要编辑/抠图/放大/拆图层现有图片，或要生成视频/动画、让图动起来（Seedance / MP4）时。只要 prompt 文本（不渲染）时，本 skill 只输出 prompt、不渲染。
---

# rime-draw — 图片 / 视频 生成·编辑

实际输出图片或视频文件的技能。**只要 prompt 文本**时，走第 4 步组 prompt，放进代码块给用户，不生成、不报价、不记画廊。

本文和 reference 里命令中的 `$DRAW` 指本 skill 目录（加载时给出的 Base directory），执行前换成实际路径。

> **要生成视频 / 动画 / 让图动起来** → 直接看 **[视频（fal · Seedance 2.5）](#视频-fal--seedance-25)** 一节，流程和成本心智跟图片不同（异步、按秒计价、每次都报价），别套用下面的图片抽卡逻辑。

## 先查这台机器能用哪些后端（选模型之前）

逐个后端查凭据，**查不到的后端连模型都别提**。只查存在性，不输出值：

| 后端       | 判定                                                                   |
| ---------- | ---------------------------------------------------------------------- |
| **openai** | `~/.local/bin/openai-req status` 输出 `KEY: FOUND`                     |
| **fal**    | `grep -qE '^(export )?FAL_API_KEY=' ~/.config/api/.env && echo SET`    |
| **google** | `grep -qE '^(export )?GOOGLE_API_KEY=' ~/.config/api/.env && echo SET` |
| **codex**  | `command -v codex` 存在，且用户明说当前开着 Plus                       |
| **agy**    | `command -v agy` 存在，且 `agy usage` 能输出额度（已登录；套餐以用户说的为准） |

## 事实和默认值都有保质期（报价之前）

模型、价格、端点和「谁更好」都会变，所以本 skill **不把它们写死在规则里**：

- **单价 / 端点 / 尺寸上限 / 默认值**只存在 [reference/facts.json](reference/facts.json)，每条带核实日期和依据。要用哪个模型，就先跑 `bash $DRAW/scripts/facts_check.sh <别名>`（别名见 `facts_check.sh list`）拿当前数字——**报价只用它打印的数**，不凭记忆、不抄 md。
- **谁适合什么任务**在 [reference/model-selection.md](reference/model-selection.md)，是带日期的证据，不是固定路由。
- `facts_check.sh` 提示「已 N 天没全量复核」时：**先问用户要不要现在复核**（流程见 [reference/fact-review.md](reference/fact-review.md)）；不复核就照常做，报价时注明价格的核实日期。提示「未核实」或依据不是官方来源的，报价时照实说。
- 走 fal 时加 `--probe`，确认端点还在（免费）；提示 404 就停下来告诉用户，别硬调。

## 成本心智：两个轴（先懂这个，全程贯穿）

控制生图成本 = 分清两个**独立**的轴，别混：

**轴 1 · 能力选型（用哪个模型）** —— 由任务定，**不为省钱降级**，也**不预设新的或贵的更好**：按 [model-selection.md](reference/model-selection.md) 的当前证据选，证据接近时并列给用户挑。这是「能不能做到」，省不掉。

**轴 2 · 消费档（选定模型后的省钱旋钮）** —— 默认拧到**最低抽卡**，**定稿才拧高**。每个模型旋钮维度不同，**而且有的模型根本没有旋钮**（见下表）。

> ⚠️ **最易错的点**：很多看似「升档」的动作其实是**换模型（轴 1）**，不是调旋钮（轴 2）——`nb3↔g3p`、`klein→max`、`Lite→5 Pro`、`2.5↔2.6` 全是换模型、换能力、换价位（新的、贵的不一定更强，见 model-selection.md）。把两件事分清，报价才不会乱。

### 消费旋钮速查（轴 2）

每个模型的旋钮维度不同，有的根本没有旋钮。各档的实际单价看 `facts_check.sh <别名>`。

| 模型族                                    | 轴 2 旋钮                     | 🎰 抽卡默认           | 🏆 定稿升                |
| ----------------------------------------- | ----------------------------- | --------------------- | ------------------------ |
| **gpt-image 2.5 / 2.6**（sunburst·flare） | `quality` 6 档 + 尺寸         | low · 1024²           | medium / high（再往上先出 1 张读实价） |
| **Nano Banana 3** nb3                     | `image_size` + thinking level | 1K · thinking minimal | 2K / 4K / 8K             |
| **Nano Banana Pro** g3p                   | `image_size`                  | 1K（2K 同价）         | 4K                       |
| **Seedream 5 Pro**                        | 尺寸档                        | ≤1536²（`auto_1.5K`） | 2K                       |
| **FLUX.2** 全家                           | 按 MP                         | 1MP                   | 升 MP（上限 4MP）        |
| **Ideogram v4**                           | rendering_speed × MP          | TURBO · 小尺寸        | BALANCED / QUALITY · 升 MP |
| **Ideogram v3 / Seedream Lite·4.5 / Kontext** | ⚠️ 无（按张固定）         | 选便宜的兄弟版本      | 换兄弟版本 = **换模型**  |

**两条铁律**：

1. **默认永远抽卡档**——有旋钮就拧到最低，没旋钮就在兄弟里选便宜的。绝不高档起手。
2. **升定稿档前必须报预估费用拿 OK**——无论是拧旋钮（low→high、1K→4K）还是换模型（klein→max、nb3↔g3p），都先报价。**报价 = 单价 × 张数**（抽卡一次多出几张也要乘，别只盯单价）。

## 流程

### 1. 轴 1 · 选模型（能力 · 参考 [model-selection.md](reference/model-selection.md)）

按任务（文字多？写实？要改已有的图？要透明？）在 model-selection.md 的「按任务选模型」表里找首选。规则：

- **首选只有一个且后端可用** → 直接用，不打扰。
- **同一格有多个模型、证据接近**（典型：gpt-image 2.5 对 2.6、nb3 对 gpt-image）→ 用 `AskUserQuestion` 并列给用户，每个选项写一句差别和当前单价（`facts_check.sh` 的数）。用户选过一次，同一案件内沿用，不再问。
- **表里写「证据不足」的任务** → 照实告诉用户哪个是推测，建议先各出一张最低档对比。
- 看一眼案件目录的 `records.json`：同类任务里有 feedback 认可过的模型，优先用它。

### 2. 选后端（先按机器过滤 · 再按模型归属）

模型定了，后端基本就定了；能唯一确定就**自动定、不打扰**。

| 后端       | 计费                           | 能调的模型                                                   | 什么时候用                                  |
| ---------- | ------------------------------ | ------------------------------------------------------------ | ------------------------------------------- |
| **openai** | 按量                           | gpt-image 2.5 / 2.6（sunburst·flare）                        | gpt-image 的默认后端                        |
| **codex**  | ChatGPT 订阅内（要开着 Plus）  | gpt-image-2（无旋钮、不能透明）                              | 仅用户明说开着 Plus 时的省钱可选档          |
| **agy**    | Google AI 订阅内               | Nano Banana 3（约 1K·只有比例 + 参考图）                     | nb3 的抽卡、比例试探、参考图改稿            |
| **google** | 按量                           | Nano Banana 3 / Pro                                          | 2K 以上、透明、图层、抠图、放大、g3p        |
| **fal**    | 按量                           | FLUX.2 / Ideogram / Seedream / Kontext / gpt-image / Seedance | fal 独有模型 + openai 不可用时的 gpt-image |

**后端归属**：

- **gpt-image**：openai 可用就走 **openai**，不可用走 **fal**；用户明说当前开着 Plus 且 gpt-image-2 够用时可走 **codex**（用 `AskUserQuestion` 问一次，选项带单价）。
- **Google 系**：nb3 约 1K 够用（抽卡 / 批量草稿 / 参考图改稿）→ **agy**；要 2K 以上、透明、图层分割、抠图、放大、g3p → **google**（按量，照常先报价）。
- **Seedream / FLUX.2 / Ideogram / Kontext / 视频**：走 **fal**。

→ 各后端的具体命令和参数（按需只读所选后端那一份）：
**[openai](reference/backends/openai.md)** · **[codex](reference/backends/codex.md)** · **[agy](reference/backends/agy.md)** · **[google](reference/backends/google.md)** · **[fal](reference/backends/fal.md)**

### 3. 轴 2 · 定消费档 → **默认抽卡档（最低）**

模型 + 后端定下后，按上面「消费旋钮速查」把旋钮拧到该模型最低（详见各后端文件「抽卡默认」一节）。**没有旋钮的模型**（Seedream Lite·4.5 / Kontext / Ideogram v3）抽卡就选便宜的兄弟版本。升档只发生在第 9 步。

### 4. 组 prompt → **先给用户确认（强制）**

按所选模型的写法组 prompt：通用经验、编辑三段式和各模型的写法都在 **[reference/prompt-craft.md](reference/prompt-craft.md)**（只读通用部分 + 所选模型那一节）。

⚠️ **生成前必须把完整 prompt + 方向性给用户看、拿到 OK 再生成**（要花钱/花时间，且用户一贯要求先确认）。除非用户明确说「直接生成 / 不用看」。

### 5. 生成（抽卡）

耗时较长就后台执行，别让用户干等。抽卡阶段可一次多出几张（同 prompt 多 seed / 微调方向）让用户挑。

### 6. 背景 / 后处理

把页面底色烤进图里就免抠图。要透明再抠。
单色 logo → `scripts/bg_remove.py`。多色插图透明 / 抠图 / 图层分割 / 棋盘格 → **[reference/post-processing.md](reference/post-processing.md)**（Nano Banana 3 能原生出透明 PNG、分层、抠图）

### 7. 保存 & 报告

保存路径按 **[reference/file-conventions.md](reference/file-conventions.md)**（`files/gen/<案件>/<出处>-<主体>-<版>.png`，图+视频同目录）。
报告用中文：保存路径 / 尺寸 / 后端 / 档位(抽卡 or 定稿) / (付费的话)成本。**不评判图好不好看，视觉判断留给用户。**

### 8. 记录到画廊（自动 · 强制不可跳过）

每次落盘后调 **`scripts/record.py`** 追加记录到同目录的 `records.json` + `_gallery.html`（图+视频一套画廊）。**取代旧的手动 PROMPT.md/PROMPTS.md**。

- **openai 后端**：`openai_image.sh` **已内置调用**，无需手动（cost 写 usage 实测值，非估算）。
- **agy 后端**：`agy_image.sh` **已内置调用**（cost 记 0）。
- **图片其余三后端（codex/google/fal 内联）**：落盘后**手动调一次**：
  ```bash
  python3 $DRAW/scripts/record.py add \
    --out "files/gen/<案件>/<文件名>.png" --prompt "<完整 prompt>" \
    --model "<model-id>" --backend <codex|google|fal> --cost <估算USD> \
    [--aspect 1:1] [--size 1MP] [--quality low]
  ```
- **视频**：`fal_video.sh` 落盘后**已内置调用**，无需手动。
- 一次出多个文件（nb3 图层 / SVG + 预览）→ 每个文件各调一次，cost 按文件均摊。
- 失败的尝试不入画廊（画廊只记成功落盘的产物）；删除某文件后下次记录自动清理失效记录。
- 详见 **[reference/file-conventions.md](reference/file-conventions.md)** 的「生成记录 / 画廊」节。

### 8b. feedback 记录（Haiku 外包）

把用户对刚生成产物的反应总结成 1-2 句写进记录，便于以后复盘。**触发点**：下次生成前 / 对话结束时，若最新记录 `feedback==null`。

1. 读 `files/gen/<案件>/records.json` 找到最新 `feedback==null` 的那条。
2. 用 **`Agent(model="haiku")`** 总结：「就上一张生成产物，把用户的反应用 1-2 句日语总结，含肯定/否定/改善要求；没有反应就返回 null。」
3. 写回：`python3 .../record.py feedback --out "<该文件路径>" --text "<总结>"`（总结为空则不写，留 null）。

### 8c. 用户不满意时：先分清是能力还是档位

- **文字错、排版乱、风格不对、脸不像、改图动了不该动的** = 能力问题 → 按 [model-selection.md](reference/model-selection.md) 的「不行时换谁」，**主动给 1–2 个换模型的建议**，各附理由和当前单价，让用户选。不要只提升档。
- **只是想更大更精** = 档位问题 → 走第 9 步。
- **说不清** → 同一个 prompt 用另一个首选模型的最低档再出一张做对比。

### 9. 定稿升档（仅当用户挑中某张并要放大 / 出成品）

只对**用户点名的那一张**升，不要整批升。升档动作分三类（对照「成本心智」节的「最易错的点」）：

- **拧旋钮**（同模型）：quality low→high（gpt-image 在同一代内升档；价表里没有的档位**先出 1 张读实测再决定批量**）、image_size 1K→4K、升 MP。⚠️ 只有 **fal 能锁 `seed`** 保证「放大不变样」；**OpenAI(gpt-image) 无 seed，Gemini 也按无 seed 处理（未核实）**，升档会重抽、构图可能变——**提前告知用户**，别让他以为只是放大。
- **直接放大**（Nano Banana 3 `upscale` · 见 [google.md](reference/backends/google.md)）：把**选中的那张原图**（任何模型出的都行）放到 2K/4K/8K，构图不变、细节会被补，不是重抽。gpt-image / Gemini 的图想「只放大」走这条。
- **换模型**（轴 1）：klein→max、nb3↔g3p、Lite→5 Pro、2.5↔2.6——换模型会变样，不是单纯放大；换谁按 model-selection.md 的证据定。

⚠️ **升档前必须**：用 `facts_check.sh` 的当前单价报出预估费用和相对抽卡档的倍率 → 拿到 OK → 再出。

## 视频（fal · Seedance 2.5）

要生成视频 / 动画 / 让静图动起来时走这条线（**只有 fal 后端 · 只接 Seedance 2.5**）。完整模型表、参数、价格、队列细节 → **[reference/backends/fal-video.md](reference/backends/fal-video.md)**。

跟图片**根本不同**的三点，先记死：

1. **异步**：走 `queue.fal.run` 提交→轮询→下载，几分钟级。用 `scripts/fal_video.sh` 封装，**`run_in_background` 后台跑、别让用户干等**。
2. **每次都贵、没有抽卡档**：抽卡地板 = **flash tier · 480p · 显式最短时长（4–5s，duration 默认 auto 可能出到 30s）**。**每次提交前都强制报价拿 OK**（区别于图片只在定稿报价）。
3. **落盘 `.mp4`** 进 `files/gen/<案件slug>/`（与图片同目录，落盘后 `fal_video.sh` 自动记录到画廊）。

模式：**t2v**（文生视频）/ **i2v**（图生视频）。串联用法——先用图片后端出满意静图，再喂 i2v 让它动起来。prompt 同样**先给用户确认再提交**。

## 铁则

- **先查凭据过滤后端**：查不到凭据的后端连模型都别提。
- **事实只信 `facts.json`**：单价、端点、上限用 `facts_check.sh` 现查；过期提醒出现时先问用户要不要复核。规则里不写死「哪个更好、哪个更便宜」。
- **不预设新版更好**：2.5 对 2.6、nb3 对 g3p 这类按任务证据和实测选，接近时并列给用户。
- **不满意先判断能力还是档位**：能力问题主动推荐换模型并说明理由，不只调档。
- **默认抽卡档**：有旋钮拧最低、没旋钮选便宜兄弟，绝不高档起手。⚠️ **gpt-image 的 OpenAI API 默认是 `auto`（可落到最贵档；fal 上默认 `high`）**，`openai_image.sh` 已压到 low，别绕过脚本直接 curl。
- **升定稿档前必须报价拿 OK**：low→high、1K→4K、换更贵的模型都可能是数倍跳价。
- **「升档」分清是拧旋钮还是换模型**：拧旋钮=同模型重出、只有 fal 可锁 seed；Nano Banana 3 upscale=原图放大、构图不变；换模型=换能力会变样。
- **生成前先给用户看 prompt + 方向、拿到 OK 再生成**（除非用户说直接生成）。
- **agy 只走 `agy_image.sh`**：订阅内 nb3 约 1K、无旋钮；条款只允许不改动的 `agy -p` 被调用，别抽 token 直连。要 2K 以上 / 透明 / 图层 / 放大就回 google。
- **codex 是间歇订阅、非首选**:codex CLI 走用户私人 ChatGPT 订阅，**用户只偶尔开 Plus**——skill 不假设它可用、不探测订阅状态。OpenAI 生图默认走 openai（不可用时 fal），仅当用户明说当前开着 Plus 时才走 codex(订阅内免费、更省)。
- 密钥只从 env 用 `$VAR` 引用，**绝不输出值、长度、前缀**（见 ~/.claude/CLAUDE.md 密钥规则）；`$FAL_API_KEY` 和 `$GOOGLE_API_KEY` 都存 `~/.config/api/.env`，用时单命令内 `set -a; . ~/.config/api/.env; set +a` 临时加载，用完即焚。
- codex 的 prompt 必须走 **stdin**（`-i` 是可变参数会把 prompt 吞掉）；prompt 开头加免确认句。
- fal 用 **curl**（python urllib 在这台 Mac 上 SSL 校验失败），auth header 是 `Authorization: Key $FAL_API_KEY`（`Key` 前缀非 `Bearer`）。
- **视频例外于图片心智**：异步队列(后台跑)、按秒计价**无抽卡档、每次提交前都报价**、抽卡地板 flash/480p/显式最短时长、落盘 `.mp4` 进 `files/gen/`（详见 [fal-video.md](reference/backends/fal-video.md)）。
- **落盘必记画廊**：成功出图/出片后调 `record.py`（openai / agy / 视频三个脚本自动，codex / google / fal 图片手动），写进 `files/gen/<案件>/` 的 `records.json`+`_gallery.html`。

## 用例

```
画一张沙发上看手机的男人，休闲手绘风，3:4，背景 #f7f5f2        # → 抽卡档低价出几张
这张第 2 版不错，放大出成品                                    # → 定稿：拧旋钮重出（fal 可锁 seed）；只想放大且 google 可用 → nb3 upscale；先报价
要带日文文字的海报，文字必须清晰                               # → 轴 1 按 model-selection 的文字任务首选（能力），抽卡仍走低档
把这张 logo 抠成透明（单色）
把海报拆成背景 + 人物 + 标题几层透明 PNG                       # → nb3 图层分割，thinking high
做个 5 秒的视频，海浪拍打礁石                                  # → Seedance t2v，抽卡 flash/480p/5s，先报价
把这张静图做成动起来的视频                                     # → Seedance i2v，先报价再后台跑
```
