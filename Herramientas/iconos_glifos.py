#!/usr/bin/env python3
"""Genera Recursos/iconos_web.json con la ruta del icono (wow.zamimg.com/d4/) de cada glifo.
Fuente: https://github.com/DiabloTools/d4data (json/base/meta/ParagonGlyph y los nombres en inglés).
Uso: python3 iconos_glifos.py RUTA_A_d4data/json SALIDA.json
Claves: gl_<id del glifo del Bárbaro en español> (como los PNG antiguos) y gl_<archivo del juego> para todas las clases.
La ruta se calcula: texture/hash/<id % 256>/<id>.webp (arIcons[1] = icono del glifo raro).
"""
import json, os, sys

raiz, salida = sys.argv[1], sys.argv[2]
G = raiz + "/base/meta/ParagonGlyph/"

# id español del Bárbaro (los de Sources/Glifos.swift) -> archivo del juego
BARBARO = {
    "ambidiestro": "Rare_021_Strength_Main", "poderio": "Rare_022_Strength_Main", "tajador": "Rare_023_Strength_Main",
    "hirviente": "Rare_024_Strength_Main", "triturador": "Rare_025_Strength_Main", "verdugo": "Rare_026_Strength_Main",
    "ira": "Rare_027_Strength_Main", "mariscal": "Rare_028_Strength_Main", "zampasangre": "Rare_029_Dexterity_Side",
    "colera": "Rare_030_Dexterity_Side", "maestro_de_armas": "Rare_031_Dexterity_Side",
    "atraccion_mortal": "Rare_032_Dexterity_Side", "venganza": "Rare_033_Willpower_Side",
    "impavido": "Rare_034_Willpower_Side", "dominar": "Rare_035_Willpower_Side", "desentranar": "Rare_036_Willpower_Side",
    "pelear": "Rare_037_Willpower_Side", "remolino": "Rare_080_Strength_Main", "retumbo": "Rare_081_Strength_Main",
    "bebedor": "Rare_011_Willpower_Side", "territorial": "Rare_014_Dexterity_Side", "explotar": "Rare_016_Dexterity_Side",
    "contendiente": "Rare_Str_Generic",
}

def ruta(i):
    return f"texture/hash/{i % 256}/{i}.webp"

salida_json = {}
for f in sorted(os.listdir(G)):
    d = json.load(open(G + f))
    ic = d.get("arIcons") or []
    if len(ic) > 1 and ic[1]:
        salida_json["gl_" + f[:-9].replace(" ", "_")] = ruta(ic[1])
for es, archivo in BARBARO.items():
    k = "gl_" + archivo
    if k in salida_json:
        salida_json["gl_" + es] = salida_json[k]
    else:
        print("FALTA", es, archivo)
json.dump(salida_json, open(salida, "w"), indent=0, sort_keys=True)
print(len(salida_json), "iconos")
