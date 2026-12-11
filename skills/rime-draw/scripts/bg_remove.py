#!/usr/bin/env python3
"""单色 logo/图形用亮度抠图做成透明 PNG。
多色插图不可用（会把白色一起抠掉）。

usage: python3 bg_remove.py <src> <dst> [--lo 120] [--hi 205]
  --lo: 此亮度以下完全不透明（文字）
  --hi: 此亮度以上完全透明（背景）。中间线性羽化。
"""
import sys
from PIL import Image


def main():
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(1)
    src, dst = sys.argv[1], sys.argv[2]
    lo, hi = 120, 205
    if "--lo" in sys.argv:
        lo = int(sys.argv[sys.argv.index("--lo") + 1])
    if "--hi" in sys.argv:
        hi = int(sys.argv[sys.argv.index("--hi") + 1])

    im = Image.open(src).convert("RGB")
    w, h = im.size
    px = list(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())

    def lum(p):
        return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]

    dark = [p for p in px if lum(p) < lo]
    if not dark:
        print("没找到暗色前景。请调高 --lo。"); sys.exit(1)
    n = len(dark)
    gr = (sum(p[0] for p in dark) // n, sum(p[1] for p in dark) // n, sum(p[2] for p in dark) // n)

    out = Image.new("RGBA", (w, h))
    od = []
    for p in px:
        L = lum(p)
        a = 255 if L <= lo else (0 if L >= hi else int(255 * (hi - L) / (hi - lo)))
        od.append((gr[0], gr[1], gr[2], a))
    out.putdata(od)
    out.save(dst)
    print(f"检测前景色 RGB{gr} / 已保存 {dst} ({w}x{h})")


if __name__ == "__main__":
    main()
