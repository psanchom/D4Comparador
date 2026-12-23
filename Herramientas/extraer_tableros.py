#!/usr/bin/env python3
"""Genera Sources/TablerosDatos.swift con los planos de los tableros de Paragon del Bárbaro.
Fuente: https://github.com/DiabloTools/d4data (JSON del juego). Uso:
  python3 extraer_tableros.py RUTA_A_d4data/json  SALIDA.swift [PREFIJO [ENUM]]
PREFIJO es el de la clase en los datos: Barb (por defecto), Druid, Necro, Rogue, Sorc, Spirit, Paladin, Warlock.
ENUM es el nombre del enum Swift generado (por defecto TablerosDatos; p. ej. TablerosDatosDruid).
"""
import json, glob, os, sys, re

raiz, salida = sys.argv[1], sys.argv[2]
PREFIJO = sys.argv[3] if len(sys.argv) > 3 else "Barb"
ENUM = sys.argv[4] if len(sys.argv) > 4 else "TablerosDatos"
CLASES = {"Barb": "Barbarian", "Druid": "Druid", "Necro": "Necromancer", "Rogue": "Rogue",
          "Sorc": "Sorcerer", "Spirit": "Spiritborn", "Paladin": "Paladin", "Warlock": "Warlock"}
ES = {
    "Paragon_Barb_00": "Tablero inicial",
    "Paragon_Barb_01": "Hemorragia",
    "Paragon_Barb_02": "Rabia sangrienta",
    "Paragon_Barb_03": "Matanza",
    "Paragon_Barb_04": "Diezmador",
    "Paragon_Barb_05": "Quebrantahuesos",
    "Paragon_Barb_06": "Técnica intachable",
    "Paragon_Barb_07": "Invocaguerras",
    "Paragon_Barb_08": "Maestría armamentística",
    "Paragon_Barb_10": "Fuerza de la naturaleza",
}
STATS = {"Str": "f", "Dex": "d", "Int": "i", "Will": "v"}

def nombre_en(clave):
    f = f"{raiz}/enUS_Text/meta/StringList/ParagonNode_{clave}.stl.json"
    if os.path.exists(f):
        for s in json.load(open(f)).get("arStrings", []):
            if s["szLabel"] == "Name":
                return s["szText"]
    return ""

CLAVES = {  # atributo del juego -> clave corta (valor tal cual, sin porcentaje)
    "Strength_Core": "Str", "Dexterity_Core": "Dex", "Intelligence_Core": "Int", "Willpower_Core": "Will",
    "Resource_Max_Bonus": "recurso", "Resource_On_Kill": "recursoMatar",
    "Movement_Bonus_On_Elite_Kill_Duration": "velEliteDur",
}
PORCENTAJE = {  # atributo -> clave; el valor de la fórmula (fracción) se pasa a porcentaje
    "Damage_Percent_All_From_Skills": "todo", "Vulnerable_Health_Damage_Bonus": "vuln",
    "Damage_Percent_Bonus_Vs_Elites": "elite", "Damage_Bonus_To_Near": "near",
    "Crit_Damage_Percent": "crit", "Damage_Percent_Bonus_When_Fortified": "fort",
    "Attack_Speed_Percent_Bonus": "vel", "Crit_Percent_Bonus": "prob",
    "Damage_Bonus_At_High_Health": "sal",
    "Damage_Percent_Bonus_While_Affected_By_Power": "vesania",
    "Damage_Type_Percent_Bonus": "fisico",
    "Damage_Percent_Bonus_Against_Dot_Type": "sangrado",
    "DOT_DPS_Bonus_Percent": "dot", "Overpower_Damage_Bonus_Per_Stack": "sobrepoder",
    "Hitpoints_Max_Percent_Bonus": "vida", "Armor_Percent": "armadura",
    "Resistance_All_Bonus_Percent": "resall", "Bonus_Healing_Received_Percent": "curacion",
    "Fortified_Health_Application_Bonus": "fortificar", "CC_Duration_Reduction": "ccr",
    "Dodge_Chance_Bonus": "esquiva", "Movement_Bonus_On_Elite_Kill": "velElite",
}
PODERES = {1031902: "Terremoto", 1031625: "Tolvanera"}

BUDGET = {}
def presupuestos():
    if BUDGET: return BUDGET
    d = json.load(open(f"{raiz}/base/meta/Global/globals.glo.json"))
    b = d["ptContent"][0]["arParagonPowerBudgetMultiplier"]
    BUDGET.update({
        "ParagonPowerBudgetMultiplierNodeMagicOffensive": b[1],
        "ParagonPowerBudgetMultiplierNodeMagicDefensive": b[2],
        "ParagonPowerBudgetMultiplierNodeRareMajorOffensive": b[3],
        "ParagonPowerBudgetMultiplierNodeRareMajorDefensive": b[4],
        "ParagonPowerBudgetMultiplierNodeRareMinorOffensive": b[5],
        "ParagonPowerBudgetMultiplierNodeRareMinorDefensive": b[6],
    })
    return BUDGET

FORMULAS = {}
def formulas():
    if FORMULAS: return FORMULAS
    d = json.load(open(f"{raiz}/base/meta/GameBalance/AttributeFormulas.gam.json"))
    def rec(o):
        if isinstance(o, dict):
            if o.get("__type__") == "AttributeFormulaEntry" and o.get("tHeader") and o.get("arRanges"):
                FORMULAS[o["tHeader"]["szName"]] = o["arRanges"][0]["tFormula"]["value"]
            for v in o.values(): rec(v)
        elif isinstance(o, list):
            for v in o: rec(v)
    rec(d)
    return FORMULAS

def valor(formula):
    """Evalúa la fórmula con los multiplicadores reales de presupuesto de Paragon."""
    if not formula: return None
    s = formula
    for k, v in presupuestos().items():
        s = s.replace(k + "()", repr(v))
    if not re.fullmatch(r"[0-9eE+\-*/().\s]+", s):
        return None
    try:
        return float(eval(s, {"__builtins__": {}}))
    except Exception:
        return None

def dato(atributo, nparam, v):
    if atributo in CLAVES: return CLAVES[atributo], v
    if atributo in PORCENTAJE: return PORCENTAJE[atributo], v * 100
    if atributo == "No_Damage_Taken_Flat_Hitpoints_Regen_Per_Second":
        # Fórmula del juego 0,05 (raro) / 0,025 (mágico) escalada al valor de la guía: +215 vida cada 5 s.
        return "regen", v * 4300
    p = PODERES.get(nparam)
    if atributo == "Power_Damage_Percent_Bonus":
        return ("dano" + p if p else "poder"), v * 100
    if atributo == "Power_Duration_Bonus_Pct":
        return ("dur" + p if p else "duracion"), v * 100
    if atributo == "AoE_Size_Bonus_Per_Power":
        return ("area" + p if p else "area"), v * 100
    return None

def efectos(nombre):
    f = f"{raiz}/base/meta/ParagonNode/{nombre}.pgn.json"
    res = {}
    if not os.path.exists(f): return res
    for a in json.load(open(f)).get("ptAttributes", []):
        g = (a.get("gbidFormula") or {}).get("name")
        v = valor(formulas().get(g, "")) if g else None
        if v is None:
            v = valor((a.get("szAttributeFormula") or {}).get("value", ""))
        if v is None: continue
        d = dato(a.get("__eAttribute_name__", ""), a.get("nParam"), v)
        if d:
            clave, x = d
            res[clave] = round(res.get(clave, 0) + x, 4)
    return res

def clasifica(n):
    if "Gate" in n: return "g"
    if "Socket" in n: return "s"
    if n.startswith("StartNode"): return "e"
    if "Legendary" in n: return "l"
    if "_Rare_" in n: return "r"
    if "_Magic_" in n: return "m"
    if "_Normal_" in n: return "n"
    return "x"

tableros = []
for f in sorted(glob.glob(f"{raiz}/base/meta/ParagonBoard/Paragon_{PREFIJO}_*.pbd.json")):
    ident = os.path.basename(f).replace(".pbd.json", "")
    d = json.load(open(f))
    en = ident
    ls = f"{raiz}/enUS_Text/meta/StringList/ParagonBoard_{ident}.stl.json"
    if os.path.exists(ls):
        en = json.load(open(ls))["arStrings"][0]["szText"]
    nodos = []
    for i, e in enumerate(d["arEntries"]):
        if not e:
            continue
        n = e["name"]
        t = clasifica(n)
        stat = next((v for k, v in STATS.items() if n.endswith("_" + k)), "")
        fila = [i, t, stat, nombre_en(n) if t in "rlm" else ""]
        if t in "gmre":
            ef = efectos(n)
            if ef: fila.append(ef)
        nodos.append(fila)
    tableros.append({"id": ident, "en": en, "es": ES.get(ident, "") if PREFIJO == "Barb" else "", "w": d["nWidth"], "n": nodos})

datos = {"v": 2, "clase": CLASES.get(PREFIJO, PREFIJO), "tableros": tableros}
txt = json.dumps(datos, ensure_ascii=False, separators=(",", ":"))
assert '"""' not in txt
with open(salida, "w") as o:
    o.write("// Generado por Herramientas/extraer_tableros.py a partir de los datos del juego (d4data). No editar a mano.\n")
    o.write(f"enum {ENUM} {{\n    static let json = #\"\"\"\n" + txt + "\n\"\"\"#\n}\n")
print(len(tableros), "tableros,", sum(len(t["n"]) for t in tableros), "nodos,", len(txt), "bytes")
