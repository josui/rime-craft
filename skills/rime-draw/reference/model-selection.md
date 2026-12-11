# 模型选型（轴 1：能力）

> 本页只定**能力**——哪个模型族能胜任任务。**消费档（轴 2 旋钮、抽卡/定稿、单价）见 [SKILL.md](../SKILL.md) 消费旋钮速查 + 各后端文件价格表。**

## 按场景选模型

「能力族」由任务定，不为省钱降级；同一族里再按轴 2 选抽卡/定稿成员。

| 场景                            | 能力族（轴 1）                               | 🎰 抽卡成员            | 🏆 定稿成员           | 备注                                                                       |
| ------------------------------- | -------------------------------------------- | ---------------------- | --------------------- | -------------------------------------------------------------------------- |
| 带文字缩略图/海报（日文等）     | Nano Banana Pro / gpt-image                  | g3p @1K/2K · gi25 low  | g3p @4K · gi25 high   | 文字渲染最强；g3p 有 thinking + Google 搜索接地                            |
| 信息图/密集排版                 | Nano Banana 3 / Seedream 5 Pro               | nb3 @1K · 5 Pro ≤1536² | nb3 @2K/4K · 5 Pro 2K | nb3 密集版式用 thinking high；5 Pro 原生多语种文字 + 可出分层图            |
| 设计稿/排版密集（logo、banner） | Ideogram 4                                   | v4 TURBO·小尺寸        | v4 QUALITY·大尺寸     | JSON prompt + bounding box + HEX 精确控制                                  |
| 写实人像/产品图                 | FLUX.2                                       | klein                  | pro/max               | klein 也能出，先探方向不够再上 pro/max                                     |
| 带文字的写实图                  | FLUX.2 flex                                  | flex 小尺寸            | flex 大尺寸           | flex 文字能力优于 pro，可调 steps/guidance                                 |
| 角色一致的系列图                | Seedream / Nano Banana 3 / Pro               | v5 Lite · nb3 @1K      | v4.5 · g3p @4K        | 多参考图：nb3 / g3p 最多 14 张（nb3：物体 10 + 角色 4；g3p：物体 6 + 角色 5 + 风格 3），fal 上 Seedream 最多 10 张 |
| 参考图合成/换背景               | Nano Banana Pro / gpt-image sunburst         | g3p @1K/2K · gi25 low  | g3p @4K · gi25 high   | 多模态理解强；sunburst 多轮改图保持主体与构图                              |
| 透明素材（图标/贴纸/多色插图）  | Nano Banana 3                                | nb3 @1K                | nb3 @2K/4K            | 原生 RGBA PNG（`background=transparent`），免抠图                          |
| 抠图 / 图层分割                 | Nano Banana 3                                | nb3 @1K/2K             | nb3 @4K               | 输入已有图：抠指定对象 / 拆 3–6 层全画布 PNG；thinking high                |
| 放大已有的图（构图不变）        | Nano Banana 3 upscale                        | —                      | nb3 2K/4K/8K          | 任何来源的图；只给图不给文字                                               |
| 可编辑矢量海报                  | Nano Banana 3 svg_layering                   | nb3 @1K                | nb3 @2K               | 出带 `<text>`/`<g>` 的分层 SVG + PNG 预览                                  |
| 快速原型/大量迭代               | gpt-image / FLUX.2 klein / Nano Banana 3     | —                      | —                     | OpenAI 默认走 openai 直连（不可用时 fal）；codex 仅开 Plus 时免计费；klein <1s（未核实）；nb3 @1K $0.0336 |
| 通用插画/KV                     | gpt-image (openai / fal)                     | gi25 low               | gi25 medium/high      | openai 直连可用就走它，否则 fal。sunburst 为默认；2.6 要显式指定           |

## 能力 vs 消费档：怎么区分（关键 · 别再混）

- **「文字不清晰 / 排版错」是能力问题** → 换更强的模型族（上 g3p / Ideogram），不是把 quality 调高就行。
- **「同一张图想更大更精」是消费问题** → 拧轴 2 旋钮（quality↑ / image_size↑ / MP↑），同模型放大、能锁 seed。
- **同族不同成员**（klein↔max、nb3↔g3p、Lite↔4.5↔5 Pro）：既是能力差也是价差，属**换模型**——抽卡先用便宜成员探方向，能力真不够再换贵的。

## prompt 写法差异

| 模型                    | prompt 风格              | 要点                                                                                                                                                    |
| ----------------------- | ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **gpt-image 2.5 / 2.6** | 结构化自然语言           | Scene/Subject/Composition/Lighting/Style 分段；sunburst 多轮编辑指令追随性最强；2.6 局部改图配 `complexity=low`；无 seed                                |
| **Ideogram 4**          | **JSON 结构化**（满血）  | 训练用的就是 JSON caption，支持 bounding box 坐标 + HEX 色值；纯文本也行但效果弱一档；引号包裹要渲染的文字                                              |
| **FLUX.2**              | 自然语言（非关键词）     | Subject + Action + Style + Context；单 prompt 字段（VLM 驱动）；支持 JSON + HEX 色值；参考图上限因成员而异（flex 10 / pro 9 / klein 4）                                                  |
| **Seedream**            | 自然语言（**简洁优先**） | 官方建议「精准简短优于堆砌华丽词汇」；引号包裹文字；编辑时明确指定不变区域；fal 上最多 10 张参考图                                                            |
| **Nano Banana 3 / Pro** | 自然语言（可长可细）     | [主体+动作] in [场景]. [构图]. [光线]. [风格]；有 thinking 推理，复杂指令理解力强；最多 14 张参考图；有搜索 grounding。nb3 透明出图时只写主体、不写背景 |
