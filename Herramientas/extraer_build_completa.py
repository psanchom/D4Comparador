#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extrae equipo, afijos, valores, habilidades, Paragon y rutas de una página.

No modifica nombres ni JSON oficiales. Conserva inglés en campos originales y
prepara etiquetas conocidas para traducción posterior.

Uso:
  python Herramientas/extraer_build_completa.py --url "https://..." --salida archivo.json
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

RANURAS = {
    "helmet": "Helm", "helm": "Helm", "chest": "Chest Armor", "chest armor": "Chest Armor",
    "gloves": "Gloves", "pants": "Pants", "boots": "Boots", "amulet": "Amulet",
    "ring1": "Ring 1", "ring2": "Ring 2", "ring": "Ring",
    "bludgeoning": "Bludgeoning Weapon", "slashing": "Slashing Weapon",
    "ranged": "Ranged Weapon", "mainhand": "Dual-Wield Weapon 1", "offhand": "Dual-Wield Weapon 2",
}


def descargar(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", errors="replace")


def titulo_html(s: str) -> str:
    m = re.search(r"<title[^>]*>(.*?)</title>", s, re.I | re.S)
    if not m:
        return ""
    t = re.sub(r"<[^>]+>", "", m.group(1))
    return html_lib.unescape(re.sub(r"\s+", " ", t)).strip()


def limpiar_texto(s: str) -> str:
    s = html_lib.unescape(s)
    s = re.sub(r"<script[^>]*>.*?</script>", "\n", s, flags=re.I | re.S)
    s = re.sub(r"<style[^>]*>.*?</style>", "\n", s, flags=re.I | re.S)
    s = re.sub(r"<[^>]+>", "\n", s)
    s = re.sub(r"[ \t]+", " ", s)
    s = re.sub(r"\n\s*\n+", "\n", s)
    return "\n".join(x.strip() for x in s.splitlines() if x.strip())


def json_embebido(s: str) -> list:
    hallados = []
    for m in re.finditer(r"<script[^>]+type=[\"']application/(?:ld\+)?json[\"'][^>]*>(.*?)</script>", s, re.I | re.S):
        try:
            hallados.append(json.loads(m.group(1)))
        except Exception:
            pass
    for m in re.finditer(r"(?:__remixContext|__NEXT_DATA__|gatsby)\s*=\s*({.*?})(?:;|</script>)", s, re.I | re.S):
        try:
            hallados.append(json.loads(m.group(1)))
        except Exception:
            pass
    return hallados


def numeros(linea: str) -> list[float]:
    vals = []
    for m in re.findall(r"(?<![A-Za-z])(-?\d+(?:[\.,]\d+)?(?:%)?)", linea):
        m = m.replace("%", "")
        try:
            vals.append(float(m.replace(".", "").replace(",", ".")))
        except Exception:
            pass
    return vals


def extraer_afijos(texto: str) -> dict:
    lineas = [x.strip() for x in texto.splitlines() if x.strip()]
    actual = None
    salida = {}
    ranura_re = re.compile(r"(?i)^(.{0,30})?(Helm|Chest Armor|Gloves|Pants|Boots|Amulet|Ring ?[12]?|Bludgeoning Weapon|Slashing Weapon|Ranged Weapon|Dual-Wield Weapon ?[12]?|Weapon 1|Weapon 2)$")
    for linea in lineas:
        m = ranura_re.match(linea)
        if m:
            actual = next((v for k, v in RANURAS.items() if k.lower() in linea.lower()), linea)
            salida.setdefault(actual, {"afijos": [], "poderes": [], "engarces": [], "valores": []})
            continue
        if not actual:
            continue
        if re.search(r"(?i)(gem|rune|sapphire|ruby|emerald|topaz|diamond|skull)", linea):
            salida[actual]["engarces"].append(linea)
        elif re.search(r"(?i)(aspect|unique|mythic|power|effect)", linea):
            salida[actual]["poderes"].append(linea)
        elif numeros(linea):
            salida[actual]["afijos"].append({"texto": linea, "numeros": numeros(linea)})
    return salida


def extraer_habilidades(texto: str) -> list:
    lineas = [x.strip() for x in texto.splitlines() if x.strip()]
    res = []
    dentro = False
    for linea in lineas:
        if re.search(r"(?i)^skills?$", linea):
            dentro = True
            continue
        if dentro:
            if re.search(r"(?i)^paragon$|^gear stats$|^gear$", linea):
                break
            if not re.search(r"(?i)(build|guide|rank|active|passive)", linea):
                if 2 <= len(linea) <= 80:
                    res.append(linea)
    return list(dict.fromkeys(res))[:30]


def extraer_paragon(texto: str) -> dict:
    lineas = [x.strip() for x in texto.splitlines() if x.strip()]
    puntos = None
    restantes = None
    tableros = []
    actual = None
    for linea in lineas:
        m = re.search(r"(?i)points\s*:?\s*(\d+)", linea)
        if m:
            puntos = int(m.group(1))
        m = re.search(r"(?i)remaining\s*:?\s*(\d+)", linea)
        if m:
            restantes = int(m.group(1))
        if re.search(r"(?i)board|tablero", linea) and len(linea) < 100:
            actual = {"nombre": linea}
            tableros.append(actual)
        elif actual:
            if re.search(r"(?i)glyph|glifo", linea):
                actual["glifo"] = linea
            elif re.search(r"(?i)\b(?:str|dex|int|will)\b", linea):
                actual.setdefault("atributos", []).append(linea)
    return {"puntos": puntos, "restantes": restantes, "tableros": tableros}


def fuente(url: str) -> str:
    u = url.lower()
    if "d4builds.gg" in u:
        return "D4Builds.gg"
    if "maxroll.gg" in u:
        return "Maxroll.gg"
    if "op.gg" in u:
        return "op.gg"
    return "desconocida"


def extraer(url: str, timeout: int = 30) -> dict:
    pagina = descargar(url, timeout)
    texto = limpiar_texto(pagina)
    titulo = titulo_html(pagina)
    return {
        "fuente": fuente(url),
        "url": url,
        "titulo": titulo,
        "extraido": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "afijos_por_ranura": extraer_afijos(texto),
        "habilidades": extraer_habilidades(texto),
        "paragon": extraer_paragon(texto),
        "json_embebido": len(json_embebido(pagina)),
        "texto_visible_longitud": len(texto),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", required=True)
    ap.add_argument("--salida", default="Recursos/build_extraida_completa.json")
    ap.add_argument("--timeout", type=int, default=30)
    args = ap.parse_args()
    try:
        r = extraer(args.url, args.timeout)
    except Exception as e:
        print("ERROR", e, file=sys.stderr)
        return 1
    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text(json.dumps(r, ensure_ascii=False, indent=1), encoding="utf-8")
    print("Guardado", salida)
    print("Texto visible", r["texto_visible_longitud"])
    print("Ranuras", len(r["afijos_por_ranura"]))
    print("Habilidades", len(r["habilidades"]))
    print("Tableros", len(r["paragon"]["tableros"]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
