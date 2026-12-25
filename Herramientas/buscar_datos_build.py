#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Busca claves dinámicas de build (gear, affixes, skills, paragon) en HTML/JS.
"""

import argparse
import re
import urllib.request

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", required=True)
    args = ap.parse_args()

    req = urllib.request.Request(args.url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
    s = urllib.request.urlopen(req, timeout=30).read().decode("utf-8", "replace")
    claves = [
        r'"items"', r'"gear"', r'"equipment"', r'"affix(?:es)?"', r'"skills?"',
        r'"paragon"', r'"glyph(?:s)?"', r'"board(?:s)?"', r'"tempering"', r'"run(?:e|es)?"',
        r'Gear Stats', r'Build Guide', r'Active Runes', r'Points:', r'Remaining:'
    ]
    print("bytes", len(s))
    for clave in claves:
        n = len(re.findall(clave, s, re.I))
        print(clave, n)
        if n:
            for m in list(re.finditer(clave, s, re.I))[:3]:
                inicio = max(0, m.start() - 180)
                fin = min(len(s), m.end() + 420)
                print(" ", re.sub(r"\s+", " ", s[inicio:fin])[:600])


if __name__ == "__main__":
    main()
