# gemini 改写路径

**触发条件**：仅在用户明示「让 gemini 也看一下」「想要更地道的改写」「ネイティブ視点で書き直して」等表达时调用。**默认不走此路径。**

5 轴规则 + 行级修正建议由 Claude 按 SKILL.md 的流程做，覆盖大部分场景。gemini 的修正案同样要过 SKILL.md 的自查（6 项不变 + 不加原文没有的内容）。gemini 路径用于「想要日本人视角第二意见 / 更地道的改写」。

## 模型与环境

- 模型 ID: `gemini-3.1-pro-preview`（`gemini-3-pro-preview` 已于 2026-03 退役）
- Vertex preview 模型仅 `global` location 可用
- vertex project 取自 `$GOOGLE_CLOUD_PROJECT`，由用户自己设置
- 环境变量必须跟 `gemini` 命令同行（`env=... gemini ...`），否则会回落到 OAuth 登录并失败

**前置检查**：未设置 `GOOGLE_CLOUD_PROJECT` 环境变量或本地无 `gemini` CLI 时，直接告诉用户「缺少 `GOOGLE_CLOUD_PROJECT` 环境变量或 `gemini` CLI，gemini 路径当前不可用」，不要尝试调用。

## 调用方式

```bash
cat <<'EOF' | GOOGLE_CLOUD_PROJECT="$GOOGLE_CLOUD_PROJECT" \
  GOOGLE_GENAI_USE_VERTEXAI=true \
  GOOGLE_CLOUD_LOCATION=global \
  gemini -m gemini-3.1-pro-preview -p "<日语 prompt>"
[1] ...
[2] ...
EOF
```

## prompt 模板（日语原文）

> 以下は{文脈}の日本語です。ネイティブから見て不自然・冗長・かたい表現があれば、より自然で簡潔な日本語に直してください。技術用語（{技術用語列}）はそのまま残してください。出力は『[番号] 修正案』の形式で簡潔に。問題なければ『そのままで OK』と書いてください。

占位符自动推断，**不需要询问用户**：

- `{文脈}`：根据 review 对象推断。例「社内デザインチーム向け説明ページ」「commit message」「UI コピー」「動画ナレーション」
- `{技術用語列}`：从待 review 文本里提取出现过的英数字技术词，逗号连接，避免被改写

## 整合到报告

gemini 返回的「[番号] 修正案」与 Claude 已生成的「行级修正表」合并：

| #   | 原文 | Claude 修正案 | gemini 修正案 | 理由 |
| --- | ---- | ------------- | ------------- | ---- |
| [1] | ...  | ...           | ...           | ...  |

用户挑选哪个 apply。
