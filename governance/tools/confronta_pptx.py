"""Estrae il testo di un .pptx slide per slide e, se si passano due file, li confronta.

Uso:
  python -I governance/tools/confronta_pptx.py DECK.pptx                 # elenco slide e testi
  python -I governance/tools/confronta_pptx.py NUOVO.pptx RIFERIMENTO.pptx  # differenze testuali

Esce con codice 1 se i due deck differiscono (numero di slide o testi).
"""
import difflib
import sys

from pptx import Presentation


def testi(path):
    """Lista di slide; ogni slide e' la lista dei testi delle forme, nell'ordine del file."""
    slides = []
    for slide in Presentation(path).slides:
        righe = []
        for shape in slide.shapes:
            if shape.has_text_frame and shape.text_frame.text.strip():
                righe.append(shape.text_frame.text.strip())
            if getattr(shape, "has_table", False) and shape.has_table:
                for row in shape.table.rows:
                    righe.append(" | ".join(c.text.strip() for c in row.cells))
        slides.append(righe)
    return slides


def main(argv):
    sys.stdout.reconfigure(encoding="utf-8")
    if len(argv) == 2:
        for i, righe in enumerate(testi(argv[1]), 1):
            print(f"--- slide {i} ({len(righe)} testi)")
            for r in righe:
                print("  " + r.replace("\n", " / "))
        return 0
    if len(argv) != 3:
        print(__doc__)
        return 2
    a, b = testi(argv[1]), testi(argv[2])
    diverso = False
    print(f"slide: {len(a)} vs {len(b)}")
    if len(a) != len(b):
        diverso = True
    for i in range(max(len(a), len(b))):
        sa = a[i] if i < len(a) else []
        sb = b[i] if i < len(b) else []
        if sa == sb:
            print(f"slide {i + 1}: identica ({len(sa)} testi)")
            continue
        diverso = True
        print(f"slide {i + 1}: DIFFERENZE")
        for d in difflib.unified_diff(sb, sa, "riferimento", "nuovo", lineterm="", n=0):
            print("  " + d.replace("\n", " / "))
    return 1 if diverso else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
