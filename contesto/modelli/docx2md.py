"""Converte un .docx in markdown: titoli, paragrafi (grassetto/corsivo), elenchi, tabelle, immagini."""
import os, re, sys
import docx
from docx.oxml.ns import qn

src, out = sys.argv[1], sys.argv[2]
outdir = os.path.dirname(out)
imgdir = os.path.join(outdir, "immagini")
d = docx.Document(src)
rels = d.part.rels
n_img = 0


def esc(t):
    return t.replace("|", "\\|")


def run_text(r):
    t = r.text
    if not t.strip():
        return t
    lead = t[: len(t) - len(t.lstrip())]
    trail = t[len(t.rstrip()):]
    core = t.strip()
    if r.bold and r.italic:
        core = "***" + core + "***"
    elif r.bold:
        core = "**" + core + "**"
    elif r.italic:
        core = "*" + core + "*"
    return lead + core + trail


def images(p_el):
    global n_img
    res = []
    for blip in p_el.iter(qn("a:blip")):
        rid = blip.get(qn("r:embed"))
        if not rid or rid not in rels:
            continue
        part = rels[rid].target_part
        ext = os.path.splitext(part.partname)[1] or ".png"
        n_img += 1
        name = "figura-%d%s" % (n_img, ext)
        os.makedirs(imgdir, exist_ok=True)
        open(os.path.join(imgdir, name), "wb").write(part.blob)
        res.append("![Figura %d](immagini/%s)" % (n_img, name))
    return res


def para_text(p):
    txt = "".join(run_text(r) for r in p.runs)
    # ipertesti
    for h in p._p.iter(qn("w:hyperlink")):
        pass
    txt = re.sub(r"\*\*\s*\*\*", "", txt)
    return txt


def table_md(t):
    rows = []
    for r in t.rows:
        cells = []
        seen = set()
        for c in r.cells:
            if id(c._tc) in seen:
                continue
            seen.add(id(c._tc))
            cells.append(esc(" <br> ".join(para_text(p).strip() for p in c.paragraphs if p.text.strip())))
        rows.append(cells)
    if not rows:
        return ""
    w = max(len(r) for r in rows)
    rows = [r + [""] * (w - len(r)) for r in rows]
    lines = ["| " + " | ".join(rows[0]) + " |", "|" + "---|" * w]
    lines += ["| " + " | ".join(r) + " |" for r in rows[1:]]
    return "\n".join(lines)


body = d.element.body
out_lines = []
from docx.text.paragraph import Paragraph
from docx.table import Table

for el in body.iterchildren():
    if el.tag == qn("w:p"):
        p = Paragraph(el, d)
        style = (p.style.name if p.style is not None else "") or ""
        imgs = images(el)
        txt = para_text(p).strip()
        if imgs:
            out_lines += imgs + [""]
        if not txt:
            continue
        m = re.match(r"(?:Heading|Titolo)\s*(\d)", style, re.I)
        if m:
            out_lines += ["#" * min(int(m.group(1)), 6) + " " + re.sub(r"\*+", "", txt), ""]
        elif style.lower() in ("title", "titolo"):
            out_lines += ["# " + re.sub(r"\*+", "", txt), ""]
        elif el.find(qn("w:pPr")) is not None and el.find(qn("w:pPr")).find(qn("w:numPr")) is not None or "list" in style.lower() or "elenco" in style.lower():
            lvl = 0
            ilvl = el.find(qn("w:pPr")).find(qn("w:numPr")) if el.find(qn("w:pPr")) is not None else None
            if ilvl is not None and ilvl.find(qn("w:ilvl")) is not None:
                lvl = int(ilvl.find(qn("w:ilvl")).get(qn("w:val")))
            out_lines.append("  " * lvl + "- " + txt)
        else:
            out_lines += [txt, ""]
    elif el.tag == qn("w:tbl"):
        out_lines += ["", table_md(Table(el, d)), ""]
    elif el.tag == qn("w:sdt"):
        continue  # sommario automatico

md = "\n".join(out_lines)
md = re.sub(r"(\n- [^\n]*)\n(?=[^-\n ])", r"\1\n\n", md)
md = re.sub(r"\n{3,}", "\n\n", md).strip() + "\n"
open(out, "w", encoding="utf-8").write(md)
print("righe", md.count("\n"), "immagini", n_img)
