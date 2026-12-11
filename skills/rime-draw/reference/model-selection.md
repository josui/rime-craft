# 模型选型（轴 1：能力）

> 本页只定**能力**——哪个模型能胜任任务。单价 / 端点 / 尺寸上限在 [facts.json](facts.json)（`scripts/facts_check.sh <别名>` 查看），消费档见 [SKILL.md](../SKILL.md)。
>
> **本页是带日期的证据，不是长期结论。** 调研于 2026-12-11；Nano Banana 3 才发布 3 天、gpt-image-2.6 约一个月，很多格子只有单次博客测试。超过 30 天没复核时，`facts_check.sh` 会提醒，流程见 [fact-review.md](fact-review.md)。

别名：`gi25s` / `gi25f` = gpt-image 2.5 sunburst / flare，`gi26s` / `gi26f` = 2.6，`nb3` = Nano Banana 3，`g3p` = Nano Banana Pro，`sd5pro` / `sd5lite` / `sd45` = Seedream 5 Pro / 5 Lite / 4.5，`ideo4` / `ideo3` = Ideogram v4 / v3。

## 盲测榜快照

名次越小越好；两个榜的分数刻度不同，只能比名次。LMArena 测的 gpt-image 是 medium 档，Artificial Analysis（AA）测的是 max 档。

| 模型               | LMArena 文生图（2026-12-08，89 个） | LMArena 改图（2026-12-08） | AA 文生图（2026-12-11，87 个） |
| ------------------ | ----------------------------------- | -------------------------- | ------------------------------ |
| gi25s              | 1                                   | 1                          | 3                              |
| gi26s              | 2                                   | 3                          | 1                              |
| gi25f              | 3                                   | 2                          | —                              |
| gpt-image-2(codex) | 4                                   | 6                          | —                              |
| gi26f              | 6                                   | 7                          | 2                              |
| nb3                | 7（票数仅 2,341）                   | 4                          | 5                              |
| sd5pro             | 20                                  | 16                         | 25                             |
| g3p                | 21                                  | 18                         | 21                             |
| ideo4              | 26                                  | —                          | 45                             |
| FLUX.2 max / pro   | 34 / 38                             | 40 名之后                  | 49 / 55                        |
| sd45 / sd5lite     | 42 / 45                             | 33 / 37                    | 39 / —                         |
| Kontext max / pro  | 68 / 71                             | 57 / 59                    | —                              |
| ideo3              | 74                                  | —                          | —                              |

- LMArena 的文字渲染、写实、商业设计、人像、艺术、卡通六个分类榜，前 6 名几乎全是 gpt-image 2.x，gi25s 都是第 1；nb3 在 7 名上下。
- **2.5 和 2.6 谁更好没有定论**：LMArena（medium 档）2.5 sunburst 在前，AA（max 档）2.6 sunburst 在前。按任务和实测选，必要时并列给用户挑。
- 来源：LMArena 官方数据集 <https://huggingface.co/datasets/lmarena-ai/leaderboard-dataset>（两列均已二次复核）；AA <https://artificialanalysis.ai/image/leaderboard/text-to-image>（由调研子 agent 抓取，未二次复核）。AA 的 `—` 是没查到该条目。

## 按任务选模型

「首选」一栏的记号：**`/` = 证据接近、并列**（用 `AskUserQuestion` 把差别和单价摆给用户选）；**`→` = 备选顺序**（前一个不可用或不行时再用后一个）。只有一个首选且后端可用就直接用。这是按证据排的，不是固定路由。「证据」一栏的日期是来源日期（均为 2026 年）。

| 任务 | 首选（前 2–3） | 证据 | 常见翻车点 | 不行时换谁 |
| --- | --- | --- | --- | --- |
| **文字渲染 / 排版**（海报、缩略图、含日文中文） | gi25s / gi25f → nb3 / g3p / sd5pro | LMArena 文字渲染榜前 6 全是 gpt-image（12-08）。电商海报中文基准：gpt-image 2 / 2.5 flare、g3p、sd5pro 10/10 全对；FLUX.2 max / pro 6/10、ideo3 3/10，错在中文字形（sandbase，10-03）。gi26 的中日文没有受控测试。Reddit：多人认可 gpt-image 2 的文字第一（r/artificial，07-20）；**g3p 在幻灯片、信息图这类密集文字上有多条「糊字、不可靠」的抱怨**（r/kimi，08-03 等 3 条），与上面海报基准的 10/10 不一致——密集文字别首选 g3p；另有人推荐 ideo4 做文字版式（r/StableDiffusion，07-24，单人带例图） | 小字、价格、日期最容易错。自动校验会把错的中文「看成对的」，中日文必须人眼过一遍。ideo4 的 prompt 扩写会凭空加字（segmind，06-09）。Reddit 上多人的做法是长文案和小字一律后期合成，不指望模型（r/StableDiffusion，07-24） | gpt-image 出错字 → 换 g3p 或 sd5pro 重出。出图后还要改字 → nb3 的分层 SVG（文字可编辑）。关键文案（价格、法务）→ 不靠模型，出图后叠字 |
| **图标与扁平插画** | gi25s → sd5pro / sd5lite → ideo4（logo） | 6 图标集提示词遵循度：gpt-image 2 / 2.5、sd5pro、sd5lite 满分，g3p 与 FLUX.2 pro 4.3，ideo3 3.0，sd45 2.0（img.ly，LLM 评委，无日期）。logo：ideo4 与 gpt-image 2 平手，ideo4 更克制（segmind，06-09）。**nb3、gi26、ideo4 没有图标集数据**。Reddit：有人整套游戏 UI 资产都用 g3p（r/aigamedev，08-16，单条高赞）；也有人说 gpt-image 能出图标但跨图风格不稳（r/aigamedev，09-29，单条） | 一组图标里描边粗细、配色漂移。nb3 的 SVG 内嵌整页 JPEG，大部分不是真矢量；gi26 的 SVG 是纯矢量但字会溢出（cellcog，12-08） | 一组漂移 → 一次出整张图标图集再切。要透明底 → 见「透明背景」。要真矢量 → 范围内没有好选择，告诉用户（范围外 Recraft 更强） |
| **风格一致的插图系列** | nb3 / g3p（多参考图）→ gi25s | **证据不足**：没有任何来源测过「同一风格出一套」。nb3 / g3p 最多 14 张参考图（官方）。nb3 的水彩和手绘「比 2.1 和 gpt-image 2.5 明显更干」（gptunnel，12-09） | 画风、线条、配色逐张漂移 | 仍漂移 → 先出一张「母版图」定风格，后面每张都引用它（Reddit r/SideProject，07-20，单条）；或把上一张满意的图当参考图链式逐张出。nb3 画风偏干 → 换 gi25s。经验见 [prompt-craft.md](prompt-craft.md) |
| **角色 / IP 一致性** | g3p / nb3 → gi26f / gi26s → sd5pro | 三格角色故事：g3p 96、gpt-image 2 95、sd5pro 82（weshop，08-11）。换场景保脸：gi26f 的人脸相似度更好（beatapi，12-09，单次）。三步编辑链 nb3 与 gi26 都保住了脸（cellcog，12-08）。nb3 的优势主要来自 Google 自家 model card。Reddit：g3p 的一致性评价最高（r/aicomicmakers 08-11 等多人）；常见做法是先做角色表再进后续图或视频（r/Seedance_AI，07-22） | 局部换装时脸变「大众脸」（nb3，博客转述）。Seedream 会改物件比例和细节。多视角角色表上 g3p、Seedream 5、gpt-image 都会出畸形（r/StableDiffusion，08-16，单条）；g3p 两人以上同框会掉身份（r/StableDiffusion，09-20，单条） | 脸漂移 → 在 Google 系与 gpt-image 之间互换（各有胜负）。物件形状变了 → 换 gpt-image |
| **写实**（人物、产品） | gi25s / gi26s → g3p → sd5pro | LMArena 写实榜与人像榜 gi25s 第 1、nb3 第 7（12-08）。nb3 对 gi26 的单次对比：gi26 的光影层次和皮肤纹理更好（beatapi 12-09、cellcog 12-08）。8 题首出平均分：gpt-image 2 92.1、g3p 88.0、sd5pro 86.5；人物氛围题 sd5pro 最高（weshop，08-11）。FLUX.2 只有一条与 g3p 平局的旧证据（vidguru，01-06） | nb3：皮肤过度平滑、白底变浅灰。gpt-image：颗粒感、锐化过度、摆拍感，4K 下偶有噪点；**gpt-image 2 的鳞片 / 斑点状纹理伪影是 Reddit 上证据最强的一条**（r/ChatGPT 07-26，82 赞，有人专门训练了去纹理工具），2.5 是否修好说法不一（r/codex 09-09 说好转，r/singularity 09-16 说没有）。Seedream：结构漂移、数量不准 | 白底商品图出灰底 → 换 gpt-image。皮肤太光 → prompt 加 `no retouching` 或换 gpt-image / g3p。摆拍感重 → 换 sd5pro 或 g3p |
| **参考图编辑**（指令改图、局部、多轮） | gi25s / nb3（要「其余一律不动」选 nb3，要色值准选 gpt-image）→ gi26s → Kontext pro | LMArena 改图榜：gi25s 第 1，nb3 第 4（与第 3 名差 1 分）（12-08）。「只改一处」：nb3 改动 0.8% 像素、gi26 2.7%（cellcog，12-08）；三轮编辑后未动区域 nb3 只变 0.45%（lobehub，12-10）。换成指定色值：gi26 更准（色差 7.9 对 nb3 的 16.3），但立体感变平（dev.to，12-09）。精确换表带：gpt-image 2 96、g3p 84、sd5pro 78（weshop，08-11）。Kontext 只有 fal 自家文章，无今年的交叉对比。Reddit：一位出过 5 万张图的 g3p 用户说它做稍复杂的编辑（移动人物、改姿势、改机位）很差，「gpt-image 2 / 2.5 一次就对的，g3p 十次都可能失败」（r/StableDiffusion，09-21，单条）；FLUX.2 klein 9B 被认为改图画质最好但换新场景连贯性差（r/StableDiffusion，08-15，18 赞） | gpt-image：涉及材质和颜色的编辑会让其余部分轻微偏移。nb3：换色溢到旁边、色值不准。g3p：缩放和背景偏移。Seedream：整张被重画 | 要「其余一律不动」→ nb3；nb3 仍改多了 → 换 gpt-image。要精确品牌色 → gpt-image，仍需后期校色。要硬蒙版或分层 → nb3 |
| **透明背景** | nb3 → gi25s / gi26s | nb3 原生 RGBA（官方；dev.to 12-09 实测 1024² 出 RGBA）。gpt-image 2.5 官方支持 `background="transparent"`（OpenAI cookbook）。透明贴纸两者都出了真透明（cellcog，12-08）。抠图保持原位：gi26 0.986、nb3 0.535（nb3 放大并偏色，改写 prompt 后追平）（dev.to，12-09）。**gpt-image-2（codex）的透明预览已停用**（OpenAI 论坛，10-01）。Seedream、FLUX 没有 alpha。Reddit：nb3 之前的 Gemini 出不了真 alpha，会画棋盘格或加实底（r/GeminiAI，07-21，多人）——**所以 g3p 和更早的 Gemini 模型别用来要透明，Google 系只有 nb3（google 后端）行** | prompt 里写了背景就会画出背景（OpenAI cookbook）。nb3 抠图首轮会放大并改色。边缘毛边、头发、玻璃没有任何量化数据 | nb3 抠图变形 → 换 prompt 重试一次，再不行换 gpt-image。Seedream / FLUX / codex 要透明 → 纯色底再抠，见 [post-processing.md](post-processing.md) |
| **视频** | Seedance 2.5 标准档 → Seedance 2.5 Flash | AA 图生视频 Seedance 2.5 第 2（与第 1 差 2 分，区间重叠），文生视频第 6，Flash 第 19（12-11）。LMArena 文生视频第 6、图生视频并列第 3（11-30）。单镜头最长 30 秒；3 张参考图撑起两分钟短片的角色一致（MindStudio，08-06）。Flash 与标准档同分辨率的质量差没有数据。Reddit：Seedance 2.0 的动作和复杂场景口碑很好（r/Seedance_AI，08-05，评论者没测 2.5）；有人用 2.5 做 30 秒长镜头，画面变化大时会变形，最后回退到 2.0 完成 90 秒项目（r/Seedance_AI，08-16，单条）；2.5 比 2.0 贵约一半、同一演员换代后特写长相有偏差（单条） | 快动作变形；画面内小字和 UI 元素不稳（血条乱变，r/StableDiffusion 08-09）；声线和口音不可控，日语台词会被改词（vidney，11-26）；快剪式 prompt 不适合 | 小字错 → 后期叠字。快动作变形 → 拆成多个 4–8 秒镜头。Flash 细节糊 → 换标准档。本 skill 只接了 Seedance；榜上更靠前的 Kling 4.0、Gemini Omni Flash 等未接入 |

来源全称：

- sandbase <https://blog.sandbase.ai/ai-image-text-rendering-benchmark-ecommerce-2026/>（2026-10-03）
- cellcog <https://cellcog.ai/blog/nano-banana-3-vs-gpt-image-2-6/>（2026-12-08）
- lobehub <https://lobehub.com/blog/nano-banana-3-vs-gpt-image>（2026-12-10）
- dev.to <https://dev.to/aihubmix/nano-banana-3-vs-gpt-image-26-text-swap-hex-recolour-and-cutout-tested-via-one-api-key-2ea7>（2026-12-09）
- beatapi <https://beatapi.io/blog/nano-banana-3-vs-gpt-image-2-6>（2026-12-09）
- gptunnel <https://www.gptunnel.ru/en/blog/nano-banana-3>（2026-12-09）
- weshop <https://www.weshop.ai/solutions/models/seedream-5-0-pro-review-8-real-world-tests>（2026-08-11）
- segmind <https://blog.segmind.com/ideogram-4-vs-gpt-image-2-a-design-and-text-showdown/>（2026-06-09）
- img.ly <https://img.ly/ai-benchmarks/prompts/l01-icon-set/>（LLM 评委，无日期）
- vidguru <https://www.vidguru.ai/blog/nano-banana-pro-vs-flux-2-max-comparison.html>（2026-01-06）
- OpenAI cookbook <https://developers.openai.com/cookbook/examples/multimodal/transparent-image-assets-for-campaigns-and-presentations>；OpenAI 论坛 <https://community.openai.com/t/is-transparent-background-support-broken-in-gpt-image-2/1402707/5>（2026-10-01）
- MindStudio <https://www.mindstudio.ai/blog/seedance-2-5-review-guide>（2026-08-06）；vidney <https://vidney.ai/blog/seedance-2-5-flash-review>（2026-11-26）
- Reddit：本站被抓取工具和浏览器扩展拦截，改从 PullPush 存档（<https://api.pullpush.io>，免费、无需 key）读取，2026-12-11 取到约 500 条相关评论。**存档只到 2026-10-13**，所以没有 nb3 和 gi26 的帖子；可搜到的讨论集中在 7–8 月（gpt-image 2、g3p、Seedream 5、Seedance 2.0 / 2.5）。帖子里推广内容很多，已剔除；标「单条」的只是个人意见。
- 博客类对比几乎都是「每个模型每题出 1 次」，不是社区共识。

## 只有 Nano Banana 3 能做的事

这几项是功能有无，不用比较；都走 google 后端（按量），命令见 [google.md](backends/google.md)。文档核于 2026-12-11，本机均未实测。

- **放大已有的图**（任何来源，构图不变）：`upscale` 到 2K / 4K / 8K，只给图不给文字。
- **图层分割**：一张图拆成 3–6 层全画布透明 PNG；thinking high。分层再叠回原图的误差 nb3 2.3%、gi26 23.3%（lobehub，12-10）。
- **分层 SVG**：带可编辑 `<text>` 的 SVG + PNG 预览（注意内嵌位图，不是真矢量）。
- **硬蒙版编辑**：白色区域可改、黑色保留。
- **信息图 / 密集版式**：thinking high；sd5pro 是原生多语种文字的备选。

## 已接入但榜上靠后的模型

FLUX.2、Ideogram、Kontext、Seedream 4.5 / 5 Lite 在两个盲测榜上都排在 25 名之后，今年下半年几乎没有独立测试。不再作为任何任务的首选，只在下面的情况用：

- **FLUX.2 klein**：单价最低档之一、出图快，适合不带文字的大量方向探索；Reddit 上被认为改已有图的画质很好，但换新场景连贯性差。
- **FLUX.2 dev**：需要 LoRA 或固定 `seed` 复现。
- **ideo4**：logo、需要留白克制的字标（单次证据）。
- **Kontext pro**：单张图的短指令多轮编辑，未动区域稳定（仅厂商文）。
- **sd5lite / sd45**：便宜的大图；但精确编辑弱、没有 alpha。

## 榜上靠前但没接入的模型

复核时看看它们是否已能通过现有后端调用，再决定要不要接：Seedream 5.5（LMArena 文生图第 12）、FLUX 3.1（AA 第 8 / 9）、Ideogram 4.5（LMArena 改图第 27）、Microsoft MAI-Image-2.7（两榜前 6，AA 改图第 1）；视频的 Kling 4.0、Gemini Omni Flash、MiniMax H3、Wan 3.0。

## 能力 vs 消费档

- **文字不清晰、排版错、风格不对、脸不像** = 能力问题 → 换模型（上表「不行时换谁」），不是把 quality 调高。
- **同一张图想更大更精** = 消费问题 → 拧轴 2 旋钮（quality↑ / image_size↑ / MP↑）。
- **同族不同成员**（klein↔max、nb3↔g3p、Lite↔5 Pro、2.5↔2.6）既是能力差也是价差，属于换模型。**不预设新的或贵的更好**：nb3 比 g3p 新、便宜，榜上也更靠前；gpt-image 2.5 和 2.6 互有胜负。

## 出图不理想时

用户说不满意时，先判断是哪一种，再给建议：

1. **能力问题**（上面第一条那几类）：主动给 1–2 个换模型的建议，各附一句理由（引上表的证据）和单价（`facts_check.sh <别名>`），让用户选。不要只提「升 quality」。
2. **消费问题**：按 SKILL.md 第 9 步升档，先报价。
3. **说不清**：同一个 prompt 用另一个首选模型的最低档再出一张做对比，比在一个模型里反复调更快。
4. 换模型后把结果好坏写进画廊的 feedback，下次同类任务先看 `records.json` 里哪个模型被认可过。
