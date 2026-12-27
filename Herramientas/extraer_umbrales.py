#!/usr/bin/env python3
"""Genera Recursos/umbrales_clases.json: bono adicional de cada nodo raro y su requisito, para las
clases distintas del Bárbaro (el Bárbaro sigue en Sources/GuiaNodos.swift).
Fuente: https://github.com/DiabloTools/d4data. Los textos en español salen de Recursos/datos_es.json.
Uso (desde la raíz del proyecto):  python3 Herramientas/extraer_umbrales.py RUTA_A_d4data/json
"""
import glob, json, os, re, sys, unicodedata

raiz = sys.argv[1]
aqui = os.path.dirname(os.path.abspath(__file__))
proyecto = os.path.dirname(aqui)
meta = f"{raiz}/base/meta"

# Se reutilizan las fórmulas y claves de extraer_tableros.py (solo sus definiciones).
codigo = open(f"{aqui}/extraer_tableros.py", encoding="utf-8").read()
codigo = codigo[codigo.index("STATS = {"):codigo.index("def clasifica")]
T = {"raiz": raiz, "json": json, "os": os, "re": re}
exec(codigo, T)

# Índice de clase en `arUsableByClass`.
CLASES = {"Sorc": 0, "Druid": 1, "Barb": 2, "Rogue": 3, "Necro": 4, "Spirit": 5, "Paladin": 6, "Warlock": 7}
ATRIBUTOS = {"Strength_Total": "Fuerza", "Dexterity_Total": "Destreza",
             "Intelligence_Total": "Inteligencia", "Willpower_Total": "Voluntad"}

def clave(s):
    s = unicodedata.normalize("NFD", s.lower())
    return "".join(c for c in s if c.isalnum())

def cargar(ruta):
    with open(ruta, encoding="utf-8") as f:
        return json.load(f)

textos = cargar(f"{proyecto}/Recursos/datos_es.json")["nodos"]
paragon = cargar(f"{proyecto}/Recursos/paragon_es.json")["tableros"]

def texto_es(nombre_es):
    """«Otro +17.5% de daño a X si…» → (17.5, «Daño a X»)."""
    m = re.search(r"Otro \+([0-9.,]+)%?\s+(.*?)\s+si se cumplen", textos.get(clave(nombre_es), ""), re.S)
    if not m:
        return None
    etiqueta = re.sub(r"^de ", "", m.group(2).strip())
    return float(m.group(1).replace(",", ".")), etiqueta[0].upper() + etiqueta[1:]

crudos, ambiguos = [], []
for pref, idx in CLASES.items():
    if pref == "Barb":
        continue
    for ruta in sorted(glob.glob(f"{meta}/ParagonBoard/Paragon_{pref}_*.pbd.json")):
        tablero = os.path.basename(ruta).replace(".pbd.json", "")
        for casilla, e in enumerate(cargar(ruta)["arEntries"]):
            if not e or "_Rare_" not in e["name"]:
                continue
            n = cargar(f"{meta}/ParagonNode/{e['name']}.pgn.json")
            indices = sorted(set(n.get("ptBonusAttributeIndices") or []))
            umbrales = [cargar(f"{meta}/ParagonThreshold/{s['name']}.pth.json")
                        for s in n.get("arThresholdSelector") or []]
            mios = [u for u in umbrales if u["arUsableByClass"][idx]]
            if not indices or not mios:
                sys.exit(f"Caso no previsto: {tablero} {e['name']} bonos={indices} umbrales={len(mios)}")
            if len(mios) > 1:   # el juego da dos para la misma clase: vale el primero de la lista
                ambiguos.append((tablero, e["name"]))
            requisitos = []
            for t in mios[0]["ptThresholds"]:
                m = re.fullmatch(r"(\d+) \+ \((\d+) \* ParagonBoardEquipIndex\)", t["tThresholdValueFormula"]["value"])
                if not m:
                    sys.exit(f"Fórmula no prevista: {t['tThresholdValueFormula']['value']}")
                requisitos.append([ATRIBUTOS[t["tThresholdAttribute"]["__eAttribute_name__"]],
                                   int(m.group(1)), int(m.group(2))])
            nombre_es = (paragon.get(tablero, {}).get("nodos", {}).get(str(casilla)) or [""])[0]
            for i in indices:    # algún nodo repite dos bonos al cumplir el requisito
                a = n["ptAttributes"][i]
                formula = (a.get("gbidFormula") or {}).get("name")
                v = T["valor"](T["formulas"]().get(formula, "")) if formula else None
                if v is None:
                    v = T["valor"]((a.get("szAttributeFormula") or {}).get("value", ""))
                if v is None:
                    sys.exit(f"Sin valor: {tablero} {e['name']}")
                conocido = T["dato"](a["__eAttribute_name__"], a.get("nParam"), v)
                crudos.append({"tablero": tablero, "en": T["nombre_en"](e["name"]), "es": nombre_es,
                               "casilla": casilla,
                               "atr": (a["__eAttribute_name__"], a.get("nParam")),
                               "clave": conocido[0] if conocido else None,
                               "valor": round(conocido[1] if conocido else v * 100, 4),
                               "req": requisitos})

# Etiqueta en español por tipo de bono: solo se acepta el texto si su cifra coincide con la del juego.
etiquetas = {}
for c in crudos:
    t = texto_es(c["es"])
    if t and abs(t[0] - c["valor"]) < 0.05:
        etiquetas.setdefault(c["atr"], {}).setdefault(t[1], 0)
        etiquetas[c["atr"]][t[1]] += 1

# Bonos sin texto en español en datos_es.json: nombre puesto a mano.
GENERICAS = {"Block_Chance": "Probabilidad de bloqueo", "Thorns_Flat": "espinas",
             "Power_Cooldown_Reduction_Percent_All": "Reducción de tiempo de reutilización",
             "Resource_Gain_Bonus_Percent_All_Primary": "Generación de recurso",
             "Resource_Gain_And_Regen_Bonus_Percent_All_Primary": "Generación y regeneración de recurso",
             "Resource_All_Primary_Max_Bonus": "recursoMax"}
# Según las etiquetas de habilidad del nodo (arSkillTags).
A_MANO = {("Crushing Weight", "Damage_Percent_Bonus_Per_Skill_Tag"): "Daño de Hombre oso",
          ("Reservoir", "Skill_Tag_Cooldown_Reduction_Percent"): "Reducción de reutilización (algunas habilidades)",
          ("Ferocity", "Skill_Tag_Cooldown_Reduction_Percent"): "Reducción de reutilización de Compañero",
          ("Spring-loaded", "Skill_Tag_Cooldown_Reduction_Percent"): "Reducción de reutilización de Trampa",
          ("Acrobat", "Skill_Tag_Cooldown_Reduction_Percent"): "Reducción de reutilización de Agilidad",
          ("Skulker", "Skill_Tag_Cooldown_Reduction_Percent"): "Reducción de reutilización de Subterfugio"}
salida, nodos, sin_etiqueta = {}, {}, []
for c in crudos:
    posibles = etiquetas.get(c["atr"], {})
    etiqueta = max(posibles, key=posibles.get) if posibles else None
    clave_nodo = c["clave"] or etiqueta or A_MANO.get((c["en"], c["atr"][0])) or GENERICAS.get(c["atr"][0])
    if not clave_nodo:
        sin_etiqueta.append((c["tablero"], c["en"], c["atr"], c["valor"]))
        continue
    nodos.setdefault((c["tablero"], c["casilla"]), (c, []))[1].append(
        {"clave": clave_nodo, "valor": c["valor"]})

for (tablero, _), (c, bonos) in nodos.items():
    nodo = {"es": c["es"] or c["en"], "bonos": bonos, "req": c["req"]}
    previo = salida.setdefault(tablero, {}).setdefault(c["en"], nodo)
    if previo != nodo:
        sys.exit(f"Dos nodos distintos con el mismo nombre: {tablero} {c['en']}")

with open(f"{proyecto}/Recursos/umbrales_clases.json", "w", encoding="utf-8") as f:
    json.dump(salida, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
print(len(salida), "tableros,", sum(len(v) for v in salida.values()), "nodos raros,", len(sin_etiqueta), "sin etiqueta")
print("con dos requisitos posibles:", ambiguos)
for s in sin_etiqueta:
    print("  sin etiqueta:", s)
