# Credits

本 skill 现为 rime-craft 的一部分，名为 rime-prose；原名 jp-review，2026-11 重组为中日通用的 prose。各上游的追踪状态（已看到的 commit、上次检查日期）以 `sources.md` 为准，这里只记复制了谁的文件、协议在哪。

## 复制的文件

### iKora128/stop-ai-slop-jp（MIT，见 `LICENSE`）

- `lang/ja/phrases.md`、`lang/ja/structures.md`、`lang/ja/examples.md` 的底稿，以及 5 轴（立場 / リズム / 主体性 / 具体性 / 削減）
- 作者 Daichi Nagashima；首次取用 commit `e09d32796f253a62693885757cea484c275d06f2`（2026-06-26）
- 着想元 [hardikpandya/stop-slop](https://github.com/hardikpandya/stop-slop)；日语模式整理见 [note「その文章、AIに書かせただろ」](https://note.com/ikora/n/n0bbb2828b91e)
- 之后在本 skill 内改过：加了信号强度、误检注意、「review 时只指出、不代写」的说明，新增若干模式

### coji/natural-japanese（MIT，见 `scripts/LICENSE`）

- `scripts/lint.py`、`textcore.py`、`newfacts.py`、`calques.py`、`paragraphs.py` 原样复制，未修改
- `fixtures/ja/ai-smelly.md`、`fixtures/ja/natural.md` 原样复制
- 取用 commit `840bd400cbcb64c8b64d492a144da54fc05776c5`（2026-11-30）

## 参考了思路的仓库

只吸收做法、用自己的话写，没有复制文件。每一节具体参考了谁，写在该节末尾的「出典」。

- 日语：nanaism/yomiyasu、owayo/noslop、textlint-ja/textlint-rule-preset-ai-writing、53able/no-ai-slop-ja、kyaukyuai/stop-slop-ja
- 中文：MrGeDiao/shuorenhua、op7418/Humanizer-zh、Raymondhou0917/speak-human-tw
- 通用：blader/humanizer、conorbronsdon/avoid-ai-writing、Nanako0129/sepia

## 本 skill 自己加的

- `lang/ja/gemini-rewrite.md`（来自原 `.claude/commands/jp-review.md` 的 gemini 调用方式）
- SKILL.md 的流程、core/、contexts/、voice/、sources.md、`scripts/check-upstream.sh`
