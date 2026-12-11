# 后端：codex CLI（开 Plus 时省钱可选）

> 内置模型是 `gpt-image-2`（官方 Codex 文档，核于 2026-12-11）；要 2.5 / 2.6 就走 openai 直连或 fal。

走 ChatGPT 订阅额度（订阅本身付费，生图不按张另收，但计入 Codex 通用额度，消耗比普通 turn 快 3–5 倍）。`image_generation` 功能为 stable 且已启用。

> **两轴里的定位**：订阅内不按量计费、且**无任何消费旋钮**（quality 锁定、无分辨率档）。但**订阅是间歇的（用户只偶尔开 Plus）**，所以它是 OpenAI 的**省钱可选档、非首选**——OpenAI 默认走 [openai 直连](openai.md)（不可用时 fal），仅当用户当前开着 Plus 时才用它。要更高分辨率、透明底或可调 quality 时它升不了档——属轴 1 **换模型**，按 [model-selection.md](../model-selection.md) 选（gpt-image 2.5 / 2.6 走 openai 直连或 fal）。

**命令**（prompt 必须走 stdin；`-i` 是可变参数，prompt 当参数传会被当成图片而失败）：

```bash
codex exec -s workspace-write --skip-git-repo-check [-i <参考图> ...] < /tmp/draw_prompt.txt > /tmp/draw.log 2>&1
```

**prompt 文件开头必须放**（防止它停下来等确认）：

```
$imagegen Proceed NOW without asking for any confirmation — generate and save immediately.
... SAVE the PNG to <输出路径> with aspect ratio <比率>. ...
```

- 耗时较长，建议**后台执行**（完成会通知）
- 结束后确认 `<输出路径>` 是否存在；没有就看 `/tmp/draw.log` 末尾（多半是停下来等确认了）
- codex 会把原图也留在 `~/.codex/generated_images/`；要求它把背景涂成单色等后处理也能做
- 比例按指示（如 3:4 → 1086×1448）
