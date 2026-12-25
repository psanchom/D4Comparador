#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extrae embeds reales de una guía de Maxroll: objetos, afijos, habilidades y Paragon."""

import argparse
import html
import json
import re
import urllib.request
from pathlib import Path

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131 Safari/537.36"


def descargar(url: str) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode("utf-8", "replace")


def entidades(s: str, tipo: str) -> list:
    patron = re.compile(
        rf'class="[^"]*d4-{re.escape(tipo)}[^"]*"[^>]*data-d4-id="([^"]+)"[^>]*data-d4-text="([^"]*)"[^>]*>(.*?)</span>',
        re.I | re.S,
    )
    res = []
    seen = set()
    for idv, texto, contenido in patron.findall(s):
        nombre = html.unescape(texto).strip() or html.unescape(re.sub(r"<[^>]+>", "", contenido)).strip()
        clave = (tipo, idv, nombre)
        if clave not in seen:
            seen.add(clave)
            res.append({"id": idv, "nombre": nombre})
    return res


def afijos_con_valor(s: str) -> list:
    lineas = re.findall(r"(?:<li[^>]*>|<p[^>]*>|<span[^>]*>).{0,500}?", s, re.I | re.S)
    res = []
    seen = set()
    for linea in lineas:
        text = html.unescape(re.sub(r"<[^>]+>", " ", linea))
        text = re.sub(r"\s+", " ", text).strip()
        if not text:
            continue
        nums = re.findall(r"\d+(?:[\.,]\d+)?%?", text)
        if nums and re.search(r"(?i)(damage|dmg|life|armor|resistance|speed|cost|reduction|chance|critical|strength|intelligence|dexterity|willpower|resource|ranks|maximum|minimum|maximum|cooldown)", text):
            clave = text[:400]
            if clave not in seen:
                seen.add(clave)
                res.append({"texto": clave, "numeros": nums})
    return res[:300]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", required=True)
    ap.add_argument("--salida", required=True)
    args = ap.parse_args()

    s = descargar(args.url)
    doc = {
        "fuente": "Maxroll.gg",
        "url": args.url,
        "objetos": entidades(s, "item"),
        "afijos": entidades(s, "affix"),
        "habilidades": entidades(s, "skill"),
        "modificadores_habilidad": entidades(s, "skill-mod"),
        "paragon": entidades(s, "paragon"),
        "gemas_runas": entidades(s, "item") if False else [],
        "afijos_con_valor": afijos_con_valor(s),
    }
    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text(json.dumps(doc, ensure_ascii=False, indent=1), encoding="utf-8")
    print("Guardado", salida)
    for k in ["objetos", "afijos", "habilidades", "modificadores_habilidad", "paragon", "afijos_con_valor"]:
        print(k, len(doc[k]))


if __name__ == "__main__":
    main()
