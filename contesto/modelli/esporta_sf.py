"""Esporta la SF (o il DP) di un'iniziativa in una cartella autonoma, da consegnare o esportare da sola.

Uso:  python contesto/modelli/esporta_sf.py <id> [sf|dp]     (default sf)

Con dp fa lo stesso per il Documento di Progettazione (DP_*.docx) in
iniziative/<id>/documento-progettazione/.

Legge il Word della SF in iniziative/<id>/documenti/ (generato da md2docx.py), lo converte in
markdown con docx2md.py e ricrea iniziative/<id>/specifiche-funzionali/ con:
  <nome SF>.md     la SF in markdown, con i link a immagini e allegati relativi alla cartella
  immagini/        le figure estratte dal Word
  allegati/        i file citati nella tabella "Allegati" della SF, cercati in documenti/ e cliente/

Gli allegati senza file (es. "non allegato") restano solo testo. La cartella si rigenera ogni volta
che si rigenera il Word: non si modifica a mano.
"""
import os
import re
import shutil
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.dirname(os.path.dirname(QUI))


CARTELLE = {"sf": ("SF_", "specifiche-funzionali"), "dp": ("DP_", "documento-progettazione")}


def main(iid, tipo="sf"):
    prefisso, cartella = CARTELLE[tipo]
    base = os.path.join(RADICE, "iniziative", iid)
    doc = os.path.join(base, "documenti")
    word = sorted(f for f in os.listdir(doc) if f.startswith(prefisso) and f.endswith(".docx"))
    if len(word) != 1:
        raise SystemExit(f"atteso un solo Word {prefisso}*.docx in {doc}, trovati: {word}")
    out = os.path.join(base, cartella)
    if os.path.isdir(out):
        shutil.rmtree(out)
    os.makedirs(out)
    md_path = os.path.join(out, os.path.splitext(word[0])[0] + ".md")
    subprocess.run([sys.executable, os.path.join(QUI, "docx2md.py"), os.path.join(doc, word[0]), md_path], check=True)

    cartelle = [doc, os.path.join(base, "cliente")]
    md = open(md_path, encoding="utf-8").read()
    testa, sep, coda = md.partition("\n# Allegati\n")
    if not sep:
        print("sezione Allegati non trovata: nessun allegato copiato")
        return
    righe = []
    for riga in coda.split("\n"):
        celle = riga.split(" | ")
        if riga.startswith("| ") and len(celle) >= 4 and not set(celle[-1].strip(" |")) <= set("-"):
            nome = celle[-1].strip(" |")
            trovato = trova(cartelle, nome)
            if trovato:
                os.makedirs(os.path.join(out, "allegati"), exist_ok=True)
                dest = os.path.basename(trovato)
                shutil.copy2(trovato, os.path.join(out, "allegati", dest))
                celle[-1] = f"[{dest}](allegati/{dest.replace(' ', '%20')}) |"
                riga = " | ".join(celle)
                print("allegato:", dest)
            elif nome and not nome.startswith("**"):
                print("senza file:", nome)
        righe.append(riga)
    open(md_path, "w", encoding="utf-8").write(testa + sep + "\n".join(righe))
    print("ok", os.path.relpath(out, RADICE))


def trova(cartelle, nome):
    """File con quel nome, anche senza estensione nella tabella (es. ICD_..._v2.6 -> ICD_..._v2.6.md)."""
    if not nome or "/" in nome or "\\" in nome:
        return None
    for c in cartelle:
        if not os.path.isdir(c):
            continue
        for f in sorted(os.listdir(c)):
            if f == nome or os.path.splitext(f)[0] == nome:
                return os.path.join(c, f)
    return None


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3) or (len(sys.argv) == 3 and sys.argv[2] not in CARTELLE):
        raise SystemExit(__doc__)
    main(*sys.argv[1:])
