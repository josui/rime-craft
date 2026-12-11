# prompt 设计

两部分：**通用经验**（来自本机做过的案件，标「本机经验」）和**各模型的写法**（来自官方指南，核于 2026-12-11，每节末尾有来源；标「实测文章」的来自第三方评测，不是官方指南）。模型的写法会随版本变，复核流程见 [fact-review.md](fact-review.md)。

## 通用经验（本机经验）

- **参考图会同时「传染」内容和画风**。只附想要的画风的参考图。方正 logo、3D、带真实文字的参考图别附（画风会被带得死板）。
  - 例：KV logo 附了方正参考图，结果也死板 → 撤掉参考、只用文字，动感就出来了。
- **纯文字 prompt** 往往更自由、更有动感（无参考图也是有力选项）。
- 只想借画风时，明确写：`Match the drawing style of the attached image ... Apply to a NEW scene, do NOT copy its content.`
- **五要素（Scene / Subject / Composition / Lighting / Style）至少齐全**，别跳过构图和光线。
- **避免的词**：premium feel / high quality / masterpiece / tag soup。换成具体的镜头、光线、画风词。
- **想分图层**就按要素分别生成（人物 / 放大手机等）。「先生成一整张再切」在要素相接时不可行。已有整张图要拆层用 Nano Banana 3 的图层分割。
- 想要「和 v1 一模一样的某个元素」**靠重生做不到** → 把那张 v1 当参考图附上，说「只把这个◯◯单独、正面重画，其他都去掉」（不是像素级一致，但很接近）。
- **风格一致的一套图**：固定一段风格描述原样复用；先出一张「母版图」定风格，后面每张都引用它，或把上一张满意的图当参考图链式出下一张（Reddit 单条经验 + 本机做法，没有受控测试支持）。
- **角色一致**：先单独做一张角色表（正 / 侧 / 背），主要角色各一张，再把它当参考图用到后续的图和视频里（Reddit r/Seedance_AI，2026-07-22，多人做法）。多视角角色表本身容易出畸形，出来先人眼检查。

## 所有模型通用（各家官方指南都这么说）

- **写完整句子，不写标签堆**。要写实就写 `photo of …`，别写 `photorealism / hyperrealistic / 4k`（Reddit 两条独立经验，2026-08 / 09）。
- **图内文字放引号里**，逐字给出，写清位置和字体气质；越短越稳。要精确出字时加 `render verbatim, no substitutions`（本机经验）。小字、价格、日期出图后人眼核对，关键文案后期叠字。
- **版式复杂时先分区**：先把画面分成几个区域，再逐区说明放什么，比一句 prompt 包办稳（Reddit r/StableDiffusion，2026-07-24）。
- **不写否定式**。多数新模型没有 negative prompt：把「no crowds」改写成正面描述「an empty promenade」。
- **要透明背景时 prompt 里不描述任何背景**（底色、场景、纸纹、棋盘格都不要）——prompt 会压过透明参数。
- **多张参考图逐张说明用途**：`Image 1: base scene to preserve` / `Image 2: product reference`，指令里按这个编号引用；每张图各写一条约束，说明哪些部分不能变。

## 编辑现有图

用 Change / Preserve / Constraints 三段：

```
Change: 明确要改什么，越具体越好（"change only X"）
Preserve: face, pose, lighting, background, text, layout ... 所有要保留的都列出来
Constraints: no extra objects, no redesign, no watermark
```

**Preserve 比 Change 更重要**：漏写 Preserve，模型就会自由发挥。改文字用 `Replace '旧' with '新'` 的句式。

## N 版变体

所有变体共享同一份 Preserve 清单，只在 Change 里差异化（grid / 配色 / 风格词等）。每版一个代码块，前面加一行短标题（如 `Variant 1 — 紧凑网格`）。prompt 里不必复述原稿：渲染时把原稿作为参考图附上，只出 prompt 时由用户自己附。

## 各模型的写法

### gpt-image（2.5 / 2.6 · sunburst / flare）

- 分段写：`Scene / Subject / Details / Constraints`（本机习惯再加 `Composition / Lighting / Style / In-image text / Aspect ratio`）。
- 图内文字：放引号，写明出现几次，末尾加 `No extra text`。
- 编辑：`change only X` + 保留清单；多图按 `image 1` / `second image` 分配角色。
- 2.6 的 `complexity`：文字密集、复杂版式保持默认 high；只改局部（换背景、改招牌字）用 low，改动更克制。
- 标注改图（`markup`）：另传一张透明叠加层画圈指位置，prompt 写改什么并要求去掉标注。
- 透明：`background="transparent"` 和 prompt 两处都要对——参数要传，prompt 不能写背景；写成 `isolated subject on a fully transparent background, no backdrop`。
- 反例：把棋盘格当透明要求写进 prompt（会被画出来）；堆质量形容词。
- 来源：<https://developers.openai.com/api/docs/guides/image-prompting>、<https://developers.openai.com/cookbook/examples/multimodal/image-gen-models-prompting-guide>、<https://developers.openai.com/cookbook/examples/multimodal/transparent-image-assets-for-campaigns-and-presentations>（官方指南现为 2.6 版，2.5 的差异未逐项核对）

### Nano Banana 3 / Pro

- **完整句子的自然叙事**（像写分镜），把要素揉进同一段：`[主体 + 动作] in [场景]. [构图]. [光线]. [风格]`。两个模型共用官方模板。
- 不写 `no X`，用「语义否定」：正面描述想要的样子。
- 图内文字放引号并描述字体。文字多、要求准时：先让它把文案生成成文字，再让它出图。
- 角色一致：给每个角色起名字，后续一直用这个名字指它。角色参考图 nb3 最多 4 个、Pro 最多 5 个。
- 透明（仅 nb3）：靠 `response_format.background`，prompt 只写主体和边缘（如 `zero white outline`），不写背景。
- 图层分割（仅 nb3）：**逐层点名**（「背景 / 人物 / 标题」），只写 `split into layers` 不行；`background` 保持 auto。`thinking_level` 用 high。
- `thinking_level`（minimal / medium / high）只有 nb3 可调；Pro 的思考默认开着、不可关。
- 来源：<https://aistudio.google.com/docs/image-generation>、<https://deepmind.google/models/nano-banana/prompt-guide/>

### FLUX.2 / Kontext

- 没有 negative prompt，全部写成正向描述。靠前的词权重高，主体先写。
- 可用 JSON 结构化 prompt：`scene / subjects / style / color_palette / lighting / camera`。HEX 色值要绑定到具体物体（「the jacket is #1F4E79」），单独列色板不稳。
- klein 写成散文，不要关键词堆。
- Kontext 编辑：只写「改什么」，显式列出保留项；改字用 `Replace '...' with '...'`。
- 来源：<https://docs.bfl.ai/guides/prompting_guide_flux2>、<https://docs.bfl.ml/guides/prompting_summary>（klein 与 Kontext 的专门指南已下线，只剩速查；BFL 文档主线已转向 FLUX 3）

### Ideogram v3 / v4

- 写句子。要渲染的文字放引号、**写在 prompt 靠前的位置**、保持简短。
- v4 没有负面字段（v3 有 `negative_prompt`）；风格参考图只有 v3 支持。
- v4 的 JSON prompt：`high_level_description` / `style_description` / `compositional_deconstruction`；元素的 bounding box 是 `[y_min, x_min, y_max, x_max]`，0–1000 网格；色板整图最多 16 色、每元素最多 5 色。
- **手写了精确 prompt 或 JSON 就关掉扩写**（fal 上 v4 传 `expansion_model:"None"`，v3 传 `enable_prompt_expansion:false`），否则会被重写、还可能凭空加字。
- 来源：<https://docs.ideogram.ai/prompting/prompting>

### Seedream（4.5 / 5 Lite / 5 Pro）

- 自然语言描述，并说明用途（「用于电商主图」）。官方原话：简洁精确的 prompt 通常好过反复堆砌华丽复杂的词。
- 图内文字用双引号。
- 编辑避免模糊指代（「它」「那个」），写清对象和保留项。多图写明 `Image 1 / 2 / 3` 各自的用途。
- 要一套图时写 `a series` / `a set`。
- 来源：<https://docs.byteplus.com/en/docs/modelark/seedream-4-0-5-0-prompt-guide>（官方指南只覆盖到 4.5；5 Lite / 5 Pro 没有官方指南，是否完全适用未核实）

### Seedance 2.5（视频）

- 有固定角色或构图要求时，先用图片模型做好起始帧再走 i2v，不直接文生视频（Reddit 单条经验，2026-08）。
- 结构：**一句话摘要 + 分镜或时间轴**。时间轴用整数秒（`0–3s …`、`3–7s …`），区间之间不留空档；别用时间码去控制很快的连续动作。
- **每个镜头只用一种运镜**。
- 快剪式 prompt 不适合 2.5；2.0 时代的 prompt 直接套用可能出坏片（实测文章：MindStudio，2026-08-06）。
- i2v 只写运动和动作，不复述画面（本机经验；官方没有单独的 i2v 章节）。
- 参考素材按上传顺序叫 `Image 1` / `Video 1` / `Audio 1`，在 prompt 里逐个说明它参考什么；不能指望图里的文字标注角色名。
- 对白写在 `{}` 里。对白后面重复台词或加语气描述容易触发字幕。
- 不要背景音乐：只写 `no BGM` 不可靠，把 `music / BGM / score` 这些同义词都列上，开头和结尾各写一次。否定式只对字幕和音频有效。
- 画面内的小字、价格、产品名会拼错 → 后期叠字。
- 来源：<https://docs.byteplus.com/en/docs/modelark/seedance-2-5-prompt-guide>、<https://fal.ai/learn/devs/how-to-use-seedance-2-5>（没有单独的 i2v 运动提示章节；`{}` 的对白约定沿自 2.0 指南）
