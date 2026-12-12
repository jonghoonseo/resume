#!/usr/bin/env python3
"""이력서 JSON을 Awesome-CV 스타일의 PDF로 렌더링한다.

사용법:
    python3 render_resume.py resume.json output.pdf [--html output.html]

필요 패키지: weasyprint (pip install weasyprint)
한글 폰트: NanumGothic, Noto Sans CJK KR, Apple SD Gothic Neo 중 설치된 것을 사용한다.
"""

from __future__ import annotations

import argparse
import html
import json
import pathlib
import sys

ACCENT = "#DC3522"  # Awesome-CV awesome-red

CSS = f"""
@page {{
  size: A4;
  margin: 14mm 14mm 16mm 14mm;
  @bottom-left {{ content: "__DATE__"; font-size: 8pt; color: #999; }}
  @bottom-center {{ content: "__NAME__"; font-size: 8pt; color: #999; }}
  @bottom-right {{ content: counter(page) " / " counter(pages); font-size: 8pt; color: #999; }}
}}
body {{
  font-family: "NanumGothic", "Noto Sans CJK KR", "Apple SD Gothic Neo", sans-serif;
  font-size: 9.5pt; line-height: 1.45; color: #333;
}}
header {{ text-align: center; margin-bottom: 6mm; }}
header h1 {{ font-size: 26pt; margin: 0; font-weight: 300; letter-spacing: 1pt; }}
header h1 b {{ font-weight: 700; }}
header .position {{ color: {ACCENT}; font-size: 10pt; margin-top: 2mm; letter-spacing: 0.5pt; }}
header .contacts {{ font-size: 8.5pt; color: #666; margin-top: 2mm; }}
header .contacts span + span::before {{ content: "  |  "; color: #bbb; }}
h2 {{
  font-size: 14pt; margin: 5mm 0 2mm; padding-bottom: 1mm;
  border-bottom: 0.6pt solid #ccc; color: #333; break-after: avoid;
}}
h2 .accent {{ color: {ACCENT}; }}
h3 {{ font-size: 10.5pt; margin: 3mm 0 1mm; color: #555; break-after: avoid; }}
.entry {{ margin-bottom: 2.2mm; break-inside: avoid; }}
.entry .row {{ display: flex; justify-content: space-between; align-items: baseline; }}
.entry .title {{ font-weight: 700; color: #333; }}
.entry .org {{ color: {ACCENT}; font-size: 8.8pt; }}
.entry .date {{ color: #888; font-size: 8.5pt; white-space: nowrap; margin-left: 4mm; font-style: italic; }}
.entry .sub {{ color: #666; font-size: 8.8pt; }}
ul {{ margin: 0.8mm 0 0 0; padding-left: 4.5mm; }}
li {{ margin: 0.3mm 0; }}
li ul {{ margin-top: 0.3mm; }}
table.skills {{ width: 100%; border-collapse: collapse; }}
table.skills td {{ vertical-align: top; padding: 0.8mm 0; }}
table.skills td.cat {{ width: 30mm; font-weight: 700; color: #333; }}
"""


def esc(text: object) -> str:
    return html.escape(str(text)) if text is not None else ""


def render_bullets(items: list) -> str:
    if not items:
        return ""
    parts = []
    for item in items:
        if isinstance(item, dict):
            children = render_bullets(item.get("items", []))
            label = item.get("label")
            body = esc(item.get("text", ""))
            if label:
                body = f"<b>{esc(label)}</b>: {body}" if body else f"<b>{esc(label)}</b>"
            parts.append(f"<li>{body}{children}</li>")
        else:
            parts.append(f"<li>{esc(item)}</li>")
    return f"<ul>{''.join(parts)}</ul>"


def render_entry(e: dict) -> str:
    sub = f'<div class="sub">{esc(e["sub"])}</div>' if e.get("sub") else ""
    org = f' <span class="org">{esc(e["org"])}</span>' if e.get("org") else ""
    return (
        '<div class="entry"><div class="row">'
        f'<div><span class="title">{esc(e.get("title", ""))}</span>{org}</div>'
        f'<div class="date">{esc(e.get("date", ""))}</div></div>'
        f'{sub}{render_bullets(e.get("bullets", []))}</div>'
    )


def render_section(sec: dict) -> str:
    title = sec["title"]
    first, _, rest = title.partition(" ")
    tail = f" {rest}" if rest else ""
    head = f'<h2><span class="accent">{esc(first)}</span>{esc(tail)}</h2>'
    kind = sec.get("type", "entries")
    if kind == "entries":
        body = "".join(render_entry(e) for e in sec.get("entries", []))
    elif kind == "groups":
        body = ""
        for g in sec.get("groups", []):
            body += f'<h3>{esc(g["title"])}</h3>'
            body += "".join(render_entry(e) for e in g.get("entries", []))
    elif kind == "skills":
        rows = "".join(
            f'<tr><td class="cat">{esc(s["category"])}</td><td>{esc(s.get("text", ""))}'
            f'{render_bullets(s.get("items", []))}</td></tr>'
            for s in sec.get("skills", [])
        )
        body = f'<table class="skills">{rows}</table>'
    elif kind == "bullets":
        body = render_bullets(sec.get("items", []))
    else:
        raise ValueError(f"알 수 없는 섹션 type: {kind}")
    return head + body


def css_str(text: str) -> str:
    return str(text).replace("\\", "\\\\").replace('"', '\\"')


def render_html(data: dict) -> str:
    p = data["person"]
    name = p.get("name_html") or esc(p["name"])
    contacts = "".join(f"<span>{esc(c)}</span>" for c in p.get("contacts", []))
    sections = "".join(render_section(s) for s in data.get("sections", []))
    css = CSS.replace("__DATE__", css_str(data.get("date", ""))).replace("__NAME__", css_str(p["name"]))
    return f"""<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8">
<style>{css}</style></head><body>
<header><h1>{name}</h1>
<div class="position">{esc(p.get('position', ''))}</div>
<div class="contacts">{contacts}</div></header>
{sections}</body></html>"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("json_path")
    ap.add_argument("pdf_path")
    ap.add_argument("--html", dest="html_path")
    args = ap.parse_args()

    data = json.loads(pathlib.Path(args.json_path).read_text(encoding="utf-8"))
    doc = render_html(data)
    if args.html_path:
        pathlib.Path(args.html_path).write_text(doc, encoding="utf-8")

    try:
        from weasyprint import HTML
    except ImportError:
        print("weasyprint가 필요합니다: pip install weasyprint", file=sys.stderr)
        return 1
    HTML(string=doc).write_pdf(args.pdf_path)
    print(args.pdf_path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
