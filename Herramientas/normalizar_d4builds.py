#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Convierte el documento REST de D4Builds al modelo normalizado de la app.
No modifica nombres ni JSON oficiales; conserva strings desconocidos.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

RANURAS = {
    "Helm": "Helm", "Chest Armor": "Chest Armor", "Gloves": "Gloves", "Pants": "Pants", "Boots": "Boots",
    "Amulet": "Amulet", "Ring 1": "Ring 1", "Ring 2": "Ring 2",
    "Bludgeoning Weapon": "Bludgeoning Weapon", "Slashing Weapon": "Slashing Weapon",
    "Dual-Wield Weapon 1": "Dual-Wield Weapon 1", "Dual-Wield Weapon 2": "Dual-Wield Weapon 2",
    "Ranged Weapon": "Ranged Weapon", "Weapon": "Weapon", "Offhand": "Offhand", "Shield": "Shield",
}


def firestore(v):
    if not isinstance(v, dict):
        return v
    if "stringValue" in v:
        return v["stringValue"]
    if "integerValue" in v:
        return int(v["integerValue"])
    if "doubleValue" in v:
        return float(v["doubleValue"])
    if "booleanValue" in v:
        return v["booleanValue"]
    if "nullValue" in v:
        return None
    if "arrayValue" in v:
        return [firestore(x) for x in v["arrayValue"].get("values", [])]
    if "mapValue" in v:
        return {k: firestore(x) for k, x in v["mapValue"].get("fields", {}).items()}
    return v


def normalizar(doc: dict) -> dict:
    raw_fields = doc.get("fields", {})
    fields = {k: firestore(v) for k, v in raw_fields.items()} if isinstance(raw_fields, dict) else {}
    gear = fields.get("gear", {}) if isinstance(fields.get("gear", {}), dict) else {}
    stats = fields.get("stats", {}) if isinstance(fields.get("stats", {}), dict) else {}
    temper = fields.get("temperingStats", {}) if isinstance(fields.get("temperingStats", {}), dict) else {}
    greater = fields.get("greaterAffixes", {}) if isinstance(fields.get("greaterAffixes", {}), dict) else {}
    master = fields.get("masterworking", {}) if isinstance(fields.get("masterworking", {}), dict) else {}
    paragon = fields.get("paragon", {}) if isinstance(fields.get("paragon", {}), dict) else {}
    gems = fields.get("gems", {}) if isinstance(fields.get("gems", {}), dict) else {}
    new_gems = fields.get("newGems", {}) if isinstance(fields.get("newGems", {}), dict) else {}

    piezas = {}
    for r in RANURAS:
        entrada = {}
        if r in gear:
            entrada["poder"] = gear[r]
        if r in stats:
            entrada["stats"] = stats[r]
        if r in temper:
            entrada["tempering"] = temper[r]
        if r in greater:
            entrada["greaterAffixes"] = greater[r]
        if r in master:
            entrada["masterworking"] = master[r]
        if r in gems:
            entrada["gems"] = gems[r]
        if r in new_gems:
            entrada["newGems"] = new_gems[r]
        if entrada:
            piezas[r] = entrada

    return {
        "fuente": "D4Builds.gg",
        "nombre": fields.get("name", ""),
        "clase": fields.get("class", ""),
        "temporada": fields.get("season", 0),
        "nivelacion": bool(fields.get("leveling", False)),
        "variante": fields.get("variantName", ""),
        "gear": piezas,
        "paragon": paragon,
        "skills": fields.get("skills", []),
        "skillTree": fields.get("skillTree", ""),
        "runes": fields.get("newGems", {}),
        "charms": fields.get("charms", []),
        "seal": fields.get("seal", {}),
        "notes": fields.get("notes", ""),
        "tuningStones": fields.get("tuningStones", []),
        "horadricSpells": fields.get("horadricSpells", []),
        "elixirs": fields.get("elixirs", []),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--entrada", required=True)
    ap.add_argument("--salida", required=True)
    args = ap.parse_args()
    try:
        doc = json.loads(Path(args.entrada).read_text(encoding="utf-8"))
    except Exception as e:
        print("ERROR lectura", e, file=sys.stderr)
        return 1
    resultado = normalizar(doc)
    salida = Path(args.salida)
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text(json.dumps(resultado, ensure_ascii=False, indent=1), encoding="utf-8")
    print("Guardado", salida)
    print("Piezas", len(resultado["gear"]), "habilidades", len(resultado["skills"]))
    print("Paragon tableros", len(resultado["paragon"].get("boards", [])))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
