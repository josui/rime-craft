# prompt 设计经验（所有后端通用）

- **参考图会同时「传染」内容和画风**。只附想要的画风的参考图。方正 logo、3D、带真实文字的参考图别附（画风会被带得死板）。
  - 例：KV logo 附了方正参考图，结果也死板 → 撤掉参考、只用文字，动感就出来了。
- **纯文字 prompt** 往往更自由、更有动感（无参考图也是有力选项）。
- 只想借画风时，明确写：`Match the drawing style of the attached image ... Apply to a NEW scene, do NOT copy its content.`
- gpt-image 用**结构化**：
  ```
  Scene / Subject / Composition / Lighting / Style / In-image text / Constraints / Aspect ratio
  ```
- Nano Banana 系用**完整句子的自然叙事**（像写分镜），把要素揉进同一段，不用标签式结构。
- **五要素（Scene / Subject / Composition / Lighting / Style）至少齐全**，别跳过构图和光线。
- **图内文字**：
  - 要精确出字就 `"文字" ... render verbatim, no substitutions`，逐字列出。
- **避免的词**：premium feel / high quality / masterpiece / tag soup。换成具体的镜头、光线、画风词。
- **想分图层**就按要素分别生成（人物 / 放大手机等）。「先生成一整张再切」在要素相接时不可行。
- 想要「和 v1 一模一样的某个元素」**靠重生做不到** → 把那张 v1 当参考图附上，说「只把这个◯◯单独、正面重画，其他都去掉」（不是像素级一致，但很接近）。

## 编辑现有图

用 Change / Preserve / Constraints 三段：

```
Change: 明确要改什么，越具体越好
Preserve: face, pose, lighting, background, text, layout ... 所有要保留的都列出来
Constraints: no extra objects, no redesign, no watermark
```

**Preserve 比 Change 更重要**：漏写 Preserve，模型就会自由发挥。

## 多参考图合成

- 给每张参考图一个角色标签：`Image 1: base scene to preserve` / `Image 2: product reference` / `Image 3: color palette reference`。
- 指令里显式引用这些标签来描述如何组合。
- 每张图各写一条约束，说明哪些部分不能变。

## N 版变体

所有变体共享同一份 Preserve 清单，只在 Change 里差异化（grid / 配色 / 风格词等）。每版一个代码块，前面加一行短标题（如 `Variant 1 — 紧凑网格`）。prompt 里不必复述原稿：渲染时把原稿作为参考图附上，只出 prompt 时由用户自己附。
