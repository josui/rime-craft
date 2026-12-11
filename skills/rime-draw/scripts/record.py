#!/usr/bin/env python3
"""draw 生成記録 — records.json 追記 + 画廊 HTML 生成 + feedback 書き込み。自己完結。

draw は中央 runner を持たない（後端ごとに curl/codex を組む）ため、各生成フローの
「落盘後」に本スクリプトを 1 回呼んで記録を残す。video は fal_video.sh が内蔵で呼ぶ。

1 ディレクトリ 1 セット:
  - データソース: records.json（AI が過去の prompt を読むのはこれ。低ノイズ）
  - 人が見る薄いシェル: _gallery.html（fetch で records.json を読む。file:// では CORS で
    読めないのでローカルサーバ経由で開く: python -m http.server）
画像も動画も同じ records.json / _gallery.html に混在記録する（type で区別、画廊は両対応）。

使い方:
  # 1件記録（画像でも動画でも。type は拡張子から自動判定）
  record.py add --out files/gen/<案件>/fal-seedance-ocean-v1.mp4 \
    --prompt "..." --model "bytedance/seedance-2.5/flash/text-to-video" \
    --backend fal --cost 0.67 --resolution 480p --duration 5 --aspect 16:9 --seed 123

  # 直近レコードに feedback を書き込む（Haiku の要約を渡す）
  record.py feedback --out files/gen/<案件>/fal-seedance-ocean-v1.mp4 --text "ユーザーは構図を気に入った。"
"""
from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path

RECORDS_FILE = "records.json"
GALLERY_FILE = "_gallery.html"
VIDEO_EXTS = {".mp4", ".webm", ".mov"}


def _load(directory: Path) -> list[dict]:
    path = directory / RECORDS_FILE
    if not path.exists():
        return []
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, ValueError):
        return []


def _write(directory: Path, records: list[dict]) -> None:
    path = directory / RECORDS_FILE
    path.write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def save_record(directory: Path, record: dict) -> None:
    records = _load(directory)
    # 存在しない出力ファイルのレコードを除去（削除時の自動クリーンアップ）
    records = [r for r in records if (directory / r["output"]).exists()]
    # 同一 output の重複を除去してから追記（再生成・上書き時）
    records = [r for r in records if r["output"] != record["output"]]
    records.append(record)
    _write(directory, records)


def set_feedback(directory: Path, output: str, text: str | None) -> bool:
    records = _load(directory)
    target = None
    for r in records:
        if r["output"] == output:
            target = r  # 同名なら最後（最新）を採用
    if target is None:
        return False
    target["feedback"] = text or None
    _write(directory, records)
    return True


def build_gallery(directory: Path) -> None:
    """画廊は records.json を fetch するだけの薄いシェル。ユーザーデータを持たないので、
    テンプレート更新が既存ディレクトリにも反映されるよう常に上書きする。"""
    (directory / GALLERY_FILE).write_text(_GALLERY_TEMPLATE, encoding="utf-8")


def main() -> None:
    ap = argparse.ArgumentParser(description="draw 生成記録")
    sub = ap.add_subparsers(dest="cmd", required=True)

    a = sub.add_parser("add", help="1件記録して画廊を整備")
    a.add_argument("--out", required=True, help="保存済みファイルのパス（.png / .mp4 等）")
    a.add_argument("--prompt", required=True)
    a.add_argument("--model", required=True)
    a.add_argument("--backend", required=True, help="agy / codex / google / fal / openai")
    a.add_argument("--cost", type=float, default=0.0, help="見積もり USD")
    a.add_argument("--aspect")
    a.add_argument("--size")
    a.add_argument("--quality")
    a.add_argument("--resolution")
    a.add_argument("--duration")
    a.add_argument("--seed")

    f = sub.add_parser("feedback", help="直近レコードに feedback を書き込む")
    f.add_argument("--out", required=True, help="対象ファイルのパス")
    f.add_argument("--text", default="", help="要約テキスト（空なら null）")

    args = ap.parse_args()
    out = Path(args.out)
    directory = out.parent
    directory.mkdir(parents=True, exist_ok=True)

    if args.cmd == "feedback":
        ok = set_feedback(directory, out.name, args.text.strip() or None)
        print(f"feedback {'set' if ok else 'no-match'}: {out.name}")
        return

    record: dict = {
        "prompt": args.prompt,
        "model": args.model,
        "backend": args.backend,
        "type": "video" if out.suffix.lower() in VIDEO_EXTS else "image",
    }
    for k, v in (("aspect", args.aspect), ("size", args.size), ("quality", args.quality),
                 ("resolution", args.resolution), ("duration", args.duration), ("seed", args.seed)):
        if v:
            record[k] = v
    record["cost_usd"] = round(args.cost, 4)
    record["output"] = out.name
    record["generated_at"] = datetime.now().isoformat(timespec="seconds")
    record["feedback"] = None

    save_record(directory, record)
    build_gallery(directory)
    print(f"recorded: {directory / RECORDS_FILE}  ({out.name})")


_GALLERY_TEMPLATE = """\
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>draw records</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
body{background:#fafffa;font-family:Inter,system-ui,sans-serif;color:#121613}
.g-wrap{max-width:1400px;margin:0 auto;padding:40px 32px}
/* 左右 12px は .g-card の padding と揃える（見出しとカード本文の左端を一致させる） */
.g-header{display:flex;justify-content:space-between;align-items:baseline;padding:0 12px 12px;border-bottom:1px solid #121613}
.g-title{font-size:13px;font-weight:700;text-transform:uppercase;letter-spacing:.08em}
.g-count{font-size:13px;color:#516254}
.g-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:0}
.g-card{display:flex;flex-direction:column;padding:20px 12px;border-top:1px solid #c8d2c8}
.g-head{padding-bottom:8px}
.g-fname{font-size:12px;font-weight:600;line-height:1.35;word-break:break-all}
.g-tools{display:flex;align-items:center;flex-wrap:wrap;gap:5px;margin-top:6px}
.g-badge{font-size:9px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;padding:1px 5px;border:1px solid}
.g-badge-image{color:#3d6b4a;border-color:#a8c8b0;background:#eef5f0}
.g-badge-video{color:#8a5a1f;border-color:#dcc49a;background:#f7f0e4}
.g-copy{border:1px solid #c8d2c8;background:none;color:#516254;font-size:10px;padding:0 5px;cursor:pointer;font-family:inherit}
.g-date{font-size:10px;color:#516254}
.g-img{width:100%;display:block;background:#eef2ee}
.g-body{padding-top:10px}
.g-prompt{font-size:13px;line-height:1.4;display:-webkit-box;-webkit-line-clamp:3;-webkit-box-orient:vertical;overflow:hidden}
.g-prompt.is-clamped{cursor:pointer}
.g-prompt.is-clamped:hover{background:#eef2ee}
/* 全文は modal で見る：カードのレイアウトも罫線も一切動かさない */
.g-modal{position:fixed;inset:0;background:rgba(18,22,19,.45);display:flex;align-items:center;justify-content:center;padding:32px;z-index:100}
.g-modal[hidden]{display:none}
.g-mbox{background:#fafffa;border:1px solid #121613;width:100%;max-width:720px;max-height:80vh;display:flex;flex-direction:column}
.g-mhead{display:flex;align-items:flex-start;justify-content:space-between;gap:12px;padding:12px 16px;border-bottom:1px solid #c8d2c8}
.g-mtitle{font-size:12px;font-weight:600;line-height:1.35;overflow-wrap:anywhere}
.g-mactions{display:flex;gap:6px;flex-shrink:0}
.g-mbody{padding:16px;overflow-y:auto;font-size:13px;line-height:1.6;white-space:pre-wrap;overflow-wrap:anywhere}
.g-row{display:grid;grid-template-columns:1fr;gap:6px;margin-top:10px;padding-top:8px;border-top:1px solid #c8d2c8}
.g-label{font-size:9px;font-weight:700;text-transform:uppercase;letter-spacing:.05em}
/* anywhere は空白優先で折り返し、長すぎる時だけ強制分割（break-all は数値の途中でも切る） */
.g-val{font-size:12px;color:#516254;margin-top:1px;line-height:1.45;overflow-wrap:anywhere}
.g-fb-label{font-size:9px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;margin-top:8px;padding-top:8px;border-top:1px solid #c8d2c8}
.g-fb{font-size:12px;color:#516254;line-height:1.45;margin-top:1px}
.g-err{padding:40px;text-align:center;color:#516254;font-size:14px}
</style>
</head>
<body>
<div class="g-wrap">
<div class="g-header">
<div class="g-title">draw records</div>
<div class="g-count" id="count"></div>
</div>
<div class="g-grid" id="grid"></div>
</div>
<div class="g-modal" id="modal" hidden>
<div class="g-mbox">
<div class="g-mhead">
<div class="g-mtitle" id="mtitle"></div>
<div class="g-mactions">
<button class="g-copy" id="mcopy">Copy</button>
<button class="g-copy" id="mclose">Close</button>
</div>
</div>
<div class="g-mbody" id="mbody"></div>
</div>
</div>
<script>
function esc(s){var d=document.createElement('div');d.textContent=s;return d.innerHTML}
function media(o){
  var ext=(o.split('.').pop()||'').toLowerCase();
  if(ext==='mp4'||ext==='webm'||ext==='mov'){
    return '<video class="g-img" src="'+encodeURI(o)+'" controls preload="metadata"></video>';
  }
  return '<img class="g-img" src="'+encodeURI(o)+'" alt="">';
}
function card(r,i){
  var pf=['aspect','size','quality','resolution','duration','seed'];
  var ps=pf.map(function(k){return r[k]}).filter(Boolean);
  if(r.cost_usd!=null)ps.push('$'+Number(r.cost_usd).toFixed(2));
  var dt=(r.generated_at||'').slice(0,16).replace('T',' ');
  var fb=r.feedback
    ?'<div class="g-fb-label">Feedback</div><div class="g-fb">'+esc(r.feedback)+'</div>'
    :'';
  return '<div class="g-card"><div class="g-head">'
    +'<div class="g-fname">'+esc(r.output)+'</div>'
    +'<div class="g-date">'+dt+'</div>'
    +'<div class="g-tools"><span class="g-badge g-badge-'+esc(r.type||'image')+'">'+esc(r.type||'image')+'</span>'
    +'<button class="g-copy" data-copy="name" data-idx="'+i+'">Name</button>'
    +'<button class="g-copy" data-copy="prompt" data-idx="'+i+'">Prompt</button></div></div>'
    +media(r.output)
    +'<div class="g-body"><div class="g-prompt" data-idx="'+i+'">'+esc(r.prompt)+'</div>'
    +'<div class="g-row">'
    +'<div><div class="g-label">Model</div><div class="g-val">'+esc(r.model)+'</div></div>'
    +'<div><div class="g-label">Params</div><div class="g-val">'+esc(ps.join(' \\u00b7 '))+'</div></div>'
    +'</div>'+fb+'</div></div>';
}
function copyText(t,btn){
  var done=function(){var o=btn.textContent;btn.textContent='OK';setTimeout(function(){btn.textContent=o},1000)};
  if(navigator.clipboard&&window.isSecureContext){navigator.clipboard.writeText(t).then(done);return}
  var ta=document.createElement('textarea');ta.value=t;ta.style.position='fixed';ta.style.opacity=0;
  document.body.appendChild(ta);ta.select();try{document.execCommand('copy');done()}catch(e){}
  document.body.removeChild(ta);
}
var modal=document.getElementById('modal'),mtitle=document.getElementById('mtitle'),
    mbody=document.getElementById('mbody'),mcopy=document.getElementById('mcopy'),
    mclose=document.getElementById('mclose'),curPrompt='';
function openModal(rec){
  curPrompt=rec.prompt||'';
  mtitle.textContent=rec.output;
  mbody.textContent=curPrompt;
  mbody.scrollTop=0;
  modal.hidden=false;
}
function closeModal(){modal.hidden=true}
mclose.addEventListener('click',closeModal);
mcopy.addEventListener('click',function(){copyText(curPrompt,mcopy)});
modal.addEventListener('click',function(e){if(e.target===modal)closeModal()});
fetch('records.json').then(function(r){return r.json()}).then(function(R){
  R.sort(function(a,b){return(b.generated_at||'').localeCompare(a.generated_at||'')});
  var usd=R.reduce(function(s,r){return s+(r.cost_usd||0)},0);
  document.getElementById('count').textContent=R.length+' items \\u00b7 $'+usd.toFixed(2);
  document.getElementById('grid').innerHTML=R.map(card).join('');
  // 3 行に収まらないものだけ展開可能にする
  Array.prototype.forEach.call(document.querySelectorAll('.g-prompt'),function(el){
    if(el.scrollHeight>el.clientHeight+1)el.classList.add('is-clamped');
  });
  document.getElementById('grid').addEventListener('click',function(e){
    var btn=e.target.closest('.g-copy');
    if(btn){
      var rec=R[+btn.dataset.idx];
      copyText(btn.dataset.copy==='prompt'?(rec.prompt||''):rec.output,btn);
      return;
    }
    var p=e.target.closest('.g-prompt.is-clamped');
    if(p)openModal(R[+p.dataset.idx]);
  });
  document.addEventListener('keydown',function(e){if(e.key==='Escape')closeModal()});
}).catch(function(){
  document.getElementById('grid').innerHTML='<div class="g-err">records.json not found.<br>Open via a local server: python -m http.server</div>';
});
</script>
</body>
</html>
"""


if __name__ == "__main__":
    main()
