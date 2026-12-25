#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extrae estructuras completas de builds embebidas en una página de Maxroll.

No modifica nombres ni JSON oficiales. Conserva IDs ingleses y genera JSON plano.
Uso:
  python Herramientas/parsear_maxroll.py --url "https://maxroll.gg/d4/build-guides/..." --salida archivo.json
"""

from __future__ import annotations

import argparse
import html as html_lib
import json
import re
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36"


def descargar(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", "replace")


def titulo(s: str) -> str:
    m = re.search(r"<title[^>]*>(.*?)</title>", s, re.I | re.S)
    if not m:
        return ""
    t = re.sub(r"<[^>]+>", "", m.group(1))
    return html_lib.unescape(re.sub(r"\s+", " ", t)).strip()


def buscar_perfiles(s: str) -> list:
    salidas = []
    patron = re.compile(r'"profiles"\s*:\s*(\[(?:[^\]]|\](?!\s*[,}]))*\])', re.I)
    for m in patron.finditer(s):
        texto = m.group(1)
        try:
            obj = json.loads(texto)
            if isinstance(obj, list):
                salidas.append(obj)
        except Exception:
            pass

    # Fallback: buscar desde "profiles" hasta el cierre conocido y balancear corchetes JSON.
    ini = s.find('"profiles"')
    if ini >= 0:
        cor = s.find('[', ini)
        if cor >= 0:
            nivel = 0
            dentro = False
            esc = False
            fin = cor
            for i in range(cor, len(s)):
                c = s[i]
                if dentro:
                    if esc:
                        esc = False
                    elif c == "\\":
                        esc = True
                    elif c == '"':
                        dentro = False
                else:
                    if c == '"':
                        dentro = True
                    elif c == '[':
                        nivel += 1
                    elif c == ']':
                        nivel -= 1
                        if nivel == 0:
                            fin = i + 1
                            break
            try:
                obj = json.loads(s[cor:fin])
                if isinstance(obj, list):
                    salidas.append(obj)
            except Exception:
                pass
    unica = []
    for lista in salidas:
        if not lista:
            continue
        clave = json.dumps(lista, sort_keys=True)
        if clave not in {json.dumps(x, sort_keys=True) for x in unica}:
            unica.append(lista)
    return unica


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", required=True)
    ap.add_argument("--salida", default="Recursos/build_maxroll_parseada.json")
    ap.add_argument("--timeout", type=int, default=30)
    args = ap.parse_args()

    pagina = descargar(args.url, args.timeout)
    perfiles = buscar_perfiles(pagina)
    doc = {
        "fuente": "Maxroll.gg",
        "url": args.url,
        "titulo": titulo(pagina),
        "extraido": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "perfiles": perfiles,
    }

    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text(json.dumps(doc, ensure_ascii=False, indent=1), encoding="utf-8")
    print("Guardado", salida)
    print("Perfiles", sum(len(x) for x in perfiles))
    for i, lista in enumerate(perfiles):
        for p in lista:
            print("-", p.get("name", ""), "items", len(p.get("items", {})), "skillTree", bool(p.get("skillTree")), "paragon", bool(p.get("paragon")))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
