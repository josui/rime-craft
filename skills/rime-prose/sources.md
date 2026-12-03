# 上游清单

`scripts/check-upstream.sh` 读下表，列出每个上游在「已看到」之后的新提交。表格格式不要改：脚本按 `| owner/repo |` 开头的行解析，第 4 列是 commit。

- **已看到**：读到这个 commit 为止，之后的改动还没看
- **上次检查**：最后一次跑检查、确认过的日期
- **取了什么**：本 skill 用到的内容；「—」表示看过、目前没取

检查完后，更新「已看到」「上次检查」两列，再改 SKILL.md 开头的「上游上次检查」日期。

这些更新（跑 check-upstream、改本文件和 SKILL.md 的日期与规则）一律在 rime-craft 的开发仓库里做，不在已安装的插件目录里做：插件升级时安装目录会被整个替换，改动会丢。

## 日语

| repo                                        | 协议   | 取了什么                                                                                                           | 已看到  | 上次检查   |
| ------------------------------------------- | ------ | ------------------------------------------------------------------------------------------------------------------ | ------- | ---------- |
| iKora128/stop-ai-slop-jp                    | MIT    | lang/ja 的语汇、结构、对比例的底稿；5 轴                                                                           | e09d327 | 2026-12-01 |
| coji/natural-japanese                       | MIT    | scripts/ 的 lint、newfacts、calques、paragraphs、textcore；fixtures/ja；不加原文没有的内容这条规则；词表的语料校准 | 840bd40 | 2026-12-01 |
| nanaism/yomiyasu                            | MIT    | 改写前后的意思核对；直訳語分类；新说法                                                                             | 3979c75 | 2026-12-01 |
| owayo/noslop                                | MIT    | 信号强弱分档、不算总分；规则的误检条件                                                                             | dded6bf | 2026-12-01 |
| textlint-ja/textlint-rule-preset-ai-writing | MIT    | 格式类检测（列表、强调、冒号）                                                                                     | ded0e23 | 2026-12-01 |
| 53able/no-ai-slop-ja                        | MIT    | 每条规则附误检注意的写法                                                                                           | 1773df9 | 2026-12-01 |
| kyaukyuai/stop-slop-ja                      | 未声明 | 只借思路（确信度不变），不搬原文                                                                                   | 8e68e8d | 2026-12-01 |

## 中文

| repo                          | 协议 | 取了什么                                                                | 已看到  | 上次检查   |
| ----------------------------- | ---- | ----------------------------------------------------------------------- | ------- | ---------- |
| MrGeDiao/shuorenhua           | MIT  | 保真规则（否定范围、确信度、来源不明的论断）；lang/zh；写回后按编号撤销 | d09d909 | 2026-12-01 |
| op7418/Humanizer-zh           | MIT  | lang/zh 的模式表                                                        | f4518a8 | 2026-12-01 |
| Raymondhou0917/speak-human-tw | MIT  | lang/zh 里适用于简体中文的部分                                          | 36a29c9 | 2026-12-01 |

## 通用方法论

| repo                           | 协议 | 取了什么                                                                                          | 已看到  | 上次检查   |
| ------------------------------ | ---- | ------------------------------------------------------------------------------------------------- | ------- | ---------- |
| blader/humanizer               | MIT  | 改完后的自查；弱信号要叠加才报；语气样本                                                          | a32f244 | 2026-12-01 |
| conorbronsdon/avoid-ai-writing | MIT  | 修正案不能添加的内容清单；只标 / 句内 / 结构三种模式；最多改 2 轮；约数与对冲的核对、句尾意义说明 | 251f138 | 2026-12-01 |
| Nanako0129/sepia               | MIT  | 别反着做；新出现的 AI 腔类型（自问自答、结尾总结标签）                                            | 2768ddc | 2026-12-01 |
| hardikpandya/stop-slop         | MIT  | stop-ai-slop-jp 的思想源头                                                                        | 8da1f03 | 2026-12-01 |

## 发现新上游

检查更新时也搜一次 GitHub，看有没有新的高星书写 skill：

```bash
gh api -X GET search/repositories -f q="humanizer OR ai-slop OR AI臭 OR 去AI味 pushed:>YYYY-MM-DD" -f sort=stars -f per_page=15 --jq '.items[] | "\(.stargazers_count)★ \(.pushed_at[:10]) \(.full_name) — \(.description)"'
```

`YYYY-MM-DD` 填上次检查日期。值得长期追踪的，加进上表。
