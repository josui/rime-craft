# 文件规范

- 生成总目录: `files/gen/`（图片与视频**统一**放这里，共用画廊）。
- 按案件分子文件夹: `files/gen/<案件slug>/`
- 文件名: `<出处>-<主体>-<版>.<ext>`
  - 出处: `chatgpt-web` / `gpt-image` / `codex` / `google` / `fal` / `fal-seedance` 等
  - 扩展名: 图片 `.png`、视频 `.mp4`
  - 状态后缀: 透明版加 `-transparent`
  - 例:
    - `files/gen/multidevice-login-kv/illust-person-v1.png`
    - `files/gen/multidevice-login-kv/chatgpt-web-transparent.png`
    - `files/gen/wave-hero/fal-seedance-ocean-v1.mp4`
- 案件 slug 用能看懂内容的短英文（logo 专用加 `-kv`，通用就用案件名）。
- 每次生成不覆盖旧文件，版本递增 `-v2` `-v3`（保留原本便于对比）。

> 历史资产（旧的 `files/imagen/` / `files/video/`）不迁移，新生成一律走 `files/gen/`。

## 生成记录 / 画廊（自动）

每个案件目录由 `scripts/record.py` 自动维护两份文件（图+视频同放一套）：

```
files/gen/<案件slug>/
├── illust-person-v1.png        # 图片
├── fal-seedance-ocean-v1.mp4   # 视频
├── records.json                # 记录（1 目录 1 文件，JSON 数组，AI 读这个）
└── _gallery.html               # 画廊（1 目录 1 文件，人浏览用，fetch JSON）
```

- **数据源是 `records.json`**（低噪音，AI 要查过去 prompt 读它，别去解析 HTML）。
- `_gallery.html` 是静态薄壳，`fetch` 读 JSON；`file://` 下被 CORS 拦，看图用 `python -m http.server`。
- 记录字段（扁平）：`prompt / model / backend / type(image|video) / aspect|size|quality|resolution|duration|seed / cost_usd / output / generated_at / feedback`。
- 删除某个图/视频后，下次记录时 `record.py` 自动清理对应的失效记录。
- 视频由 `fal_video.sh` 落盘后**内置调用** record.py（硬卡点）；图片的 openai / agy 两个脚本同样内置调用，codex / google / fal 内联出图在生成流程里**手动调** record.py（见 SKILL.md 强制步骤）。
- 另：视频还会写一份同名 `.json` sidecar（model / request_id / seed / 参数）便于精确复现，与画廊记录互不冲突。
