# 背景 / 透明 / 图层

## 首选：根本不抠

把背景烤成页面底色的单色（如 `#f7f5f2`）。prompt 里写
`fill the entire background edge-to-edge with one flat solid color #f7f5f2, nothing else`。
只要多个元素不互相重叠，放在同色页面上就无缝＝免抠图。

## 需要透明时

### Nano Banana 3 → 原生透明（多色也行）

新出图：`background="transparent"` 直接出 RGBA PNG。已有图：nb3 抠图（segmentation）把指定对象抠到透明底。命令与要点见 [google.md](backends/google.md) nb3 专属任务。
此时 prompt 只写主体，上面「烤底色」那句别加（背景描述会在轮廓留白边/黑边）。

### 单色 logo → 亮度抠图（干净）

`uv run --no-project --with pillow python3 $DRAW/scripts/bg_remove.py <src> <dst> [--lo 120] [--hi 205]`（本机 python3 没装 Pillow，由 uv 临时提供）

- 暗色文字=不透明，亮色背景=透明，中间线性羽化。
- 自动检测文字色，半透明边缘统一上该色（不留灰边）。
- 阈值：边缘有锯齿/残留就调 `--lo`/`--hi`。

### 多色插图 → 亮度抠图不可用

会把白衬衫之类一起抠掉。对策：

- 把背景烤成页面底色（最有力）
- 要透明 → 走上面 Nano Banana 3
- nb3 不可用时：chroma 背景生成 → 色键抠（边缘有色边风险）

### 经 OpenRouter 的 gpt-image「透明」＝棋盘格

openai 直连用 `--background transparent` 能出真透明（见 [openai.md](backends/openai.md)）。经 OpenRouter 指定透明时，它会把透明棋盘格**当成图案画出来**。
把那个棋盘格（亮灰/白）当作背景用亮度抠图抠掉即可。

## 图层分割

**已有一整张图要拆层** → Nano Banana 3 图层分割：一次出 3–6 张全画布 PNG（第 0 层=补全的背景，其余=各主体在原位的透明层），按 z 序叠回即还原，可直接做视差/单层替换。见 [google.md](backends/google.md)。

**从零做、要各层独立摆放**（下面几条）：

人物 / 放大手机等**分别生成**，就能在 CSS 里独立定位、缩放、旋转。

- 「先生成一整张再切」→ 要素相接时切不干净（中间没有一整列底色的缝就不行）。
- 「和 v1 同一个◯◯单独」→ 把 v1 当参考图附上，说「只把这个◯◯单独、正面重画，其他都去掉」。
- 多个图层**不重叠**摆放，就能各自保留底色实底直接放、无缝（免透明）。
