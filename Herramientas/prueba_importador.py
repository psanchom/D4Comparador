#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Prueba de acceso a los elementos reconocibles de D4Builds y Maxroll.
No modifica archivos ni crea builds.
"""

import re
import sys
import urllib.request

UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131 Safari/537.36"

URLS = [
    "https://d4builds.gg/builds/whirlwind-barbarian-endgame/?var=1",
    "https://maxroll.gg/d4/build-guides/whirlwind-barbarian-guide",
]

for url in URLS:
    print("URL", url)
    try:
        req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en-US,en;q=0.9"})
        s = urllib.request.urlopen(req, timeout=30).read().decode("utf-8", "replace")
        limpio = re.sub(r"<[^>]+>", "\n", s)
        claves = [
            "Gear Stats", "Paragon", "Skills", "Runes", "Helmet", "Helm", "Chest Armor",
            "Gloves", "Pants", "Boots", "Amulet", "Ring", "Gear", "Equipment",
            "Skill Tree", "Build Guide"
        ]
        hallados = [k for k in claves if k.lower() in limpio.lower()]
        print("bytes", len(s), "claves", ", ".join(hallados) if hallados else "ninguna")
    except Exception as e:
        print("ERROR", repr(e))
