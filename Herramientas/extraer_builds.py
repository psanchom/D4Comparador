#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Extrae enlaces y datos básicos de builds de D4Builds, Maxroll y páginas de texto.

Uso:
  python Herramientas/extraer_builds.py --entrada enlaces.txt --salida Recursos/builds_extraidas.json
  python Herramientas/extraer_builds.py --url "https://..."

No modifica nombres ni traducciones del proyecto. Conserva el texto recibido y añade
solo metadatos de origen y fecha.
"""

from __future__ import annotations

import argparse
import html as html_lib
import json
import re
import sys
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

UA = (
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
    "AppleWebKit/537.36 (KHTML, like Gecko) "
    "Chrome/131.0.0.0 Safari/537.36"
)

RANURAS = {
    "helm": "Yelmo", "chest": "Peto", "gloves": "Guantes", "pants": "Pantalones", "boots": "Botas",
    "amulet": "Amuleto", "ring1": "Anillo 1", "ring2": "Anillo 2",
    "bludgeoning": "Contundente 2 manos", "slashing": "Cortante 2 manos",
    "ranged": "Arma a distancia", "mainhand": "Mano derecha", "offhand": "Mano izquierda",
}

CLASES = {
    "barbarian": "Barbarian", "druid": "Druid", "necromancer": "Necromancer",
    "rogue": "Rogue", "sorcerer": "Sorcerer", "spiritborn": "Spiritborn",
    "paladin": "Paladin", "warlock": "Warlock",
}


def descargar(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", errors="replace")


def limpiar_texto(s: str) -> str:
    s = html_lib.unescape(s)
    s = re.sub(r"<script[^>]*>.*?</script>", " ", s, flags=re.I | re.S)
    s = re.sub(r"<style[^>]*>.*?</style>", " ", s, flags=re.I | re.S)
    s = re.sub(r"<[^>]+>", "\n", s)
    s = re.sub(r"[ \t]+", " ", s)
    s = re.sub(r"\n\s*\n+", "\n", s)
    return "\n".join(x.strip() for x in s.splitlines() if x.strip())


def titulo_html(texto: str) -> str:
    m = re.search(r"<title[^>]*>(.*?)</title>", texto, re.I | re.S)
    if m:
        return html_lib.unescape(re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", m.group(1))).strip())
    return ""


def detectar_fuente(url: str) -> str:
    host = urllib.parse.urlparse(url).hostname or ""
    if "d4builds.gg" in host:
        return "d4builds"
    if "maxroll.gg" in host:
        return "maxroll"
    if "op.gg" in host:
        return "opgg"
    return "desconocida"


def detectar_clase(url: str, titulo: str, texto: str) -> str:
    hay = (url + " " + titulo + " " + texto).lower()
    for clave, clase in CLASES.items():
        if re.search(r"(^|[^a-z])" + re.escape(clave) + r"([^a-z]|$)", hay):
            return clase
    return ""


def extraer_json_embebido(html_texto: str) -> list:
    resultados = []
    patrones = [
        r"<script[^>]+type=[\"']application/(?:ld\+)?json[\"'][^>]*>(.*?)</script>",
        r"window\.__remixContext\s*=\s*(.*?)(?:;|$)",
    ]
    for patron in patrones:
        for m in re.finditer(patron, html_texto, re.I | re.S):
            t = m.group(1).strip()
            try:
                obj = json.loads(t)
                resultados.append(obj)
            except Exception:
                continue
    return resultados


def extraer_d4builds(url: str, html_texto: str, titulo: str) -> dict:
    texto = limpiar_texto(html_texto)
    nombre = titulo or "Build de D4Builds"
    nombre = re.sub(r"\s+-\s+Diablo 4.*$", "", nombre, flags=re.I).strip()

    obj = {"fuente": "D4Builds.gg", "url": url, "nombre": nombre,
           "clase": detectar_clase(url, titulo, texto), "metas": {}, "avisos": [],
           "datos_extraidos": "solo título/clase/enlaces; la página carga el equipo por JavaScript"}

    # JSON embebido o claves conocidas: búsqueda limitada, sin adivinar traducciones.
    for clave, ranura in RANURAS.items():
        patrones = [
            rf'"{re.escape(clave)}"\s*:\s*\{{([^}}]*)\}}',
            rf'\b{re.escape(clave)}\b',
        ]
        for p in patrones:
            if re.search(p, html_texto, re.I | re.S):
                obj["metas"].setdefault(ranura, {"detectada": True})
                break

    return obj


def extraer_maxroll(url: str, html_texto: str, titulo: str) -> dict:
    texto = limpiar_texto(html_texto)
    nombre = titulo or "Build de Maxroll"
    nombre = re.sub(r"\s+\|\s+Maxroll\.gg.*$", "", nombre, flags=re.I).strip()

    obj = {"fuente": "Maxroll.gg", "url": url, "nombre": nombre,
           "clase": detectar_clase(url, titulo, texto), "metas": {}, "avisos": [],
           "datos_extraidos": "solo título/clase/enlaces; el contenido puede estar en loaders/scripts"}

    # Detecta secciones conocidas sin traducir ni convertir nombres.
    secciones = re.findall(r"(?im)^.{0,80}(gear|equipment|skills|paragon|runewords|runes).{0,200}$", texto)
    if secciones:
        obj["avisos"] = ["Secciones detectadas: " + ", ".join(sorted(set(s[0] for s in secciones)))]

    # Conserva enlaces internos relevantes encontrados en la página.
    enlaces = []
    for m in re.finditer(r"href=[\"']([^\"']+)[\"']", html_texto, re.I):
        h = html_lib.unescape(m.group(1))
        if h.startswith("/"):
            h = urllib.parse.urljoin(url, h)
        if "maxroll.gg/d4" in h:
            enlaces.append(h)
    obj["enlaces_relacionados"] = sorted(set(enlaces))[:100]
    return obj


def extraer_opgg(url: str, html_texto: str, titulo: str) -> dict:
    texto = limpiar_texto(html_texto)
    return {"fuente": "op.gg", "url": url,
            "nombre": titulo or "Build de op.gg", "clase": detectar_clase(url, titulo, texto),
            "metas": {}, "avisos": ["Usar el importador HTML de la app o extraer el bloque JSON \"items\"."]}


def extraer(url: str, timeout: int = 30) -> dict:
    html_texto = descargar(url, timeout=timeout)
    titulo = titulo_html(html_texto)
    fuente = detectar_fuente(url)
    if fuente == "d4builds":
        return extraer_d4builds(url, html_texto, titulo)
    if fuente == "maxroll":
        return extraer_maxroll(url, html_texto, titulo)
    if fuente == "opgg":
        return extraer_opgg(url, html_texto, titulo)

    texto = limpiar_texto(html_texto)
    return {"fuente": "desconocida", "url": url, "nombre": titulo,
            "clase": detectar_clase(url, titulo, texto), "metas": {}, "avisos": [], "texto": texto[:3000]}


def leer_entrada(path: Path) -> list:
    urls = []
    if path.is_file():
        if path.suffix.lower() == ".json":
            try:
                obj = json.loads(path.read_text(encoding="utf-8"))
                if isinstance(obj, list):
                    urls.extend(x if isinstance(x, str) else x.get("url", "") for x in obj)
            except Exception as e:
                print(f"Error JSON: {e}", file=sys.stderr)
        else:
            urls.extend(path.read_text(encoding="utf-8").splitlines())
    return [u.strip() for u in urls if u.strip() and not u.strip().startswith("#")]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", action="append", default=[])
    ap.add_argument("--entrada")
    ap.add_argument("--salida", default="Resources/builds_extraidas.json")
    ap.add_argument("--timeout", type=int, default=30)
    args = ap.parse_args()

    urls = list(args.url)
    if args.entrada:
        urls.extend(leer_entrada(Path(args.entrada)))

    if not urls:
        ap.print_help()
        return 2

    resultados = []
    errores = []
    for url in urls:
        try:
            resultados.append(extraer(url, timeout=args.timeout))
            print("OK", url)
        except Exception as e:
            errores.append({"url": url, "error": str(e)})
            print("ERROR", url, e, file=sys.stderr)

    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    doc = {
        "extraido": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "cantidad": len(resultados),
        "errores": errores,
        "builds": resultados,
    }
    salida.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print("Guardado", salida, "-", len(resultados), "builds")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
