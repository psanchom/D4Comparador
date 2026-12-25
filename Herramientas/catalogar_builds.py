#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Descubre builds actuales de D4Builds.gg y Maxroll.gg y guarda una lista verificable.

Ejemplos:
  python Herramientas/catalogar_builds.py
  python Herramientas/catalogar_builds.py --autor rob2628
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sys
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36"

FUENTES = {
    "d4builds": "https://d4builds.gg/",
    "maxroll": "https://maxroll.gg/d4/build-guides",
}


def descargar(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", errors="replace")


def texto_titulo(s: str) -> str:
    m = re.search(r"<title[^>]*>(.*?)</title>", s, re.I | re.S)
    if not m:
        return ""
    t = re.sub(r"<[^>]+>", "", m.group(1))
    return html.unescape(re.sub(r"\s+", " ", t)).strip()


def links_html(s: str, base: str, patron: re.Pattern) -> set[str]:
    r = set()
    for m in re.finditer(r"href=[\"']([^\"']+)[\"']", s, re.I):
        h = html.unescape(m.group(1))
        h = urllib.parse.urljoin(base, h)
        h = h.split("#", 1)[0]
        if patron.search(h):
            r.add(h)
    return r


def d4builds(timeout: int) -> list[dict]:
    base = FUENTES["d4builds"]
    s = descargar(base, timeout)
    patron = re.compile(r"^https://d4builds\.gg/builds/[^/?#]+/?(?:\?[^#]*)?$", re.I)
    enlaces = links_html(s, base, patron)
    res = []
    for u in sorted(enlaces):
        slug = urllib.parse.urlparse(u).path.strip("/").split("/")[-1]
        nombre = slug.replace("-", " ").strip()
        res.append({"fuente": "D4Builds.gg", "nombre": nombre, "url": u})
    return res


def maxroll(timeout: int) -> list[dict]:
    base = FUENTES["maxroll"]
    s = descargar(base, timeout)
    patron = re.compile(r"^https://maxroll\.gg/d4/build-guides/[^/?#]+/?$", re.I)
    enlaces = links_html(s, base, patron)
    res = []
    for u in sorted(enlaces):
        slug = urllib.parse.urlparse(u).path.strip("/").split("/")[-1]
        nombre = slug.replace("-", " ").strip()
        res.append({"fuente": "Maxroll.gg", "nombre": nombre, "url": u})
    return res


def buscar_rob2628(timeout: int) -> list[dict]:
    candidatos = [
        "https://d4builds.gg/builds/whirlwind-barbarian-endgame/",
        "https://d4builds.gg/builds/hota-barbarian-endgame/",
        "https://d4builds.gg/builds/ancients-barbarian-endgame/",
        "https://d4builds.gg/builds/frenzy-barbarian-endgame/",
        "https://d4builds.gg/builds/charge-barbarian-endgame/",
        "https://d4builds.gg/builds/rend-barbarian-endgame/",
        "https://d4builds.gg/builds/double-swing-barbarian-endgame/",
    ]
    res = []
    for u in candidatos:
        try:
            s = descargar(u, timeout)
            if re.search(r"rob2628|rob\s*#?2628", s, re.I):
                slug = urllib.parse.urlparse(u).path.strip("/").split("/")[-1]
                res.append({"fuente": "D4Builds.gg", "autor": "Rob2628",
                            "nombre": slug.replace("-", " ").strip(), "url": u})
        except Exception:
            continue
    return res


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--autor", choices=["rob2628", "todas"], default="todas")
    ap.add_argument("--salida", default="Recursos/builds_catalogo.json")
    ap.add_argument("--timeout", type=int, default=30)
    args = ap.parse_args()

    listas = []
    errores = []
    try:
        listas.extend(d4builds(args.timeout))
    except Exception as e:
        errores.append({"fuente": "D4Builds.gg", "error": str(e)})
    try:
        listas.extend(maxroll(args.timeout))
    except Exception as e:
        errores.append({"fuente": "Maxroll.gg", "error": str(e)})
    if args.autor in ("rob2628", "todas"):
        try:
            listas.extend(buscar_rob2628(args.timeout))
        except Exception as e:
            errores.append({"fuente": "Rob2628", "error": str(e)})

    unique = {}
    for b in listas:
        unique[b["url"]] = b

    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    doc = {
        "catalogado": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "cantidad": len(unique),
        "errores": errores,
        "builds": list(unique.values()),
    }
    salida.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print("Guardado", salida, "-", len(unique), "builds")
    for e in errores:
        print("ERROR", e["fuente"], e["error"], file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
