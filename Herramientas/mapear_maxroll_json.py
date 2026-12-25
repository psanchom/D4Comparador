#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Convierte el perfil embebido de Maxroll a estructuras compatibles con el modelo Swift.

No traduce nombres ni asigna valores numéricos inventados.
"""

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REC = ROOT / "Recursos"

CAT_ALMAS = {}
CAT_ARMAS = {}
try:
    CAT_OBJETOS = json.loads((REC / "catalogo_objetos.json").read_text(encoding="utf-8"))
except Exception:
    CAT_OBJETOS = {}
try:
    CAT_ARMAS = json.loads((REC / "catalogo_armas.json").read_text(encoding="utf-8"))
except Exception:
    CAT_ARMAS = {}

CLASES = {2: "Barbarian", 1: "Druid", 3: "Rogue", 0: "Sorcerer", 4: "Necromancer", 5: "Spiritborn", 6: "Paladin", 7: "Warlock"}

RANURAS_POR_ID = {
    4: "Helm", 5: "Chest Armor", 8: "Gloves", 9: "Pants", 11: "Boots", 12: "Amulet",
    13: "Ring 1", 14: "Ring 2", 15: "Ring 1", 16: "Ring 2",
    17: "Bludgeoning Weapon", 18: "Slashing Weapon", 20: "Weapon 1", 21: "Weapon 2",
    22: "Ranged Weapon", 23: "Ranged Weapon", 24: "Bludgeoning Weapon", 25: "Slashing Weapon", 26: "Weapon 1",
}


def normalizar_habilidad(s: str) -> str:
    s = s.split("_", 2)[-1] if s.startswith(("Barbarian_", "Druid_", "Rogue_", "Sorcerer_", "Necromancer_", "Spiritborn_", "Paladin_", "Warlock_")) else s
    return re.sub(r"([a-z])([A-Z])", r"\1 \2", s)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--entrada", required=True)
    ap.add_argument("--salida", required=True)
    args = ap.parse_args()

    entrada = json.loads(Path(args.entrada).read_text(encoding="utf-8"))
    perfiles = []

    for lista in entrada.get("perfiles", []):
        for p in lista:
            equipos = {}
            for clave, item in p.get("items", {}).items():
                nombre_ranura = RANURAS_POR_ID.get(int(clave), "Unknown")
                equipos[nombre_ranura] = {"itemId": item, "nombre": "", "afijos": [], "engarces": []}

            habilidades = [normalizar_habilidad(x) for x in p.get("skillBar", [])]
            skill_tree = []
            for paso in p.get("skillTree", {}).get("steps", []):
                skill_tree.append({"name": paso.get("name", ""), "data": paso.get("data", [])})

            paragon = {"steps": []}
            for paso in p.get("paragon", {}).get("steps", []):
                data = paso.get("data", {})
                tableros = []
                for b in data.get("boards", []):
                    tableros.append({
                        "id": b.get("id", ""),
                        "rotation": b.get("rotation", 0),
                        "position": b.get("position", {}),
                        "glyph": b.get("glyph", ""),
                        "glyphLevel": b.get("glyphLevel", 0),
                        "nodes": b.get("nodes", {}),
                        "order": b.get("order", data.get("order", [])),
                    })
                paragon["steps"].append({"name": paso.get("name", ""), "boards": tableros})

            perfiles.append({
                "name": p.get("name", ""),
                "class": CLASES.get(p.get("class"), ""),
                "level": p.get("level", 0),
                "items": equipos,
                "itemIdsPendientes": {k: v["itemId"] for k, v in equipos.items()},
                "skillBar": habilidades,
                "skillTree": skill_tree,
                "paragon": paragon,
            })

    salida = {"fuente": "Maxroll.gg", "titulo": entrada.get("titulo", ""), "perfiles": perfiles}
    Path(args.salida).write_text(json.dumps(salida, ensure_ascii=False, indent=1), encoding="utf-8")
    print("Guardado", args.salida)
    print("Perfiles", len(perfiles))


if __name__ == "__main__":
    main()
