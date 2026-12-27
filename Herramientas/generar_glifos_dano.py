#!/usr/bin/env python3
"""Genera Recursos/glifos_dano.json: qué suma al daño cada glifo de las clases que no son el Bárbaro.
Parte de los textos de Recursos/glifos_clases.json. El legendario y el bono base se clasifican por su texto;
el bono adicional se revisó a mano (tabla ADICIONAL). Uso, desde la raíz: python3 Herramientas/generar_glifos_dano.py
"""
import json, re, sys

# id sin «Rare_» → (cifra [x], condición, solo crítico). Con acumulaciones, el máximo.
# Condición: "elite", "cercanos", "vulnerable" o un texto que el usuario marca en «En combate».
ADICIONAL = """
063_Intelligence_Side|15|daño no físico, acumulado al máximo
039_Willpower_Main|20|en forma de lobo u oso y enemigo cercano
049_Dexterity_Side|20|daño físico contra no élites o jefes
049_Strength_Side|20|daño físico contra no élites o jefes
049_Strength_Main|20|daño físico contra no élites o jefes
071_Intelligence_Main|15|invocaciones, acumulado al máximo
010_Dexterity_Main|15|habilidad defensiva recién lanzada
Int_Generic|18|elite
Dex_Generic|18|elite
Will_Generic|18|elite
052_Dexterity_Main|25|habilidad no básica ni principal
127_Intelligence_Side|20|archidemonio, acumulado al máximo
002_Intelligence_Main|8|acabas de gastar 50 de maná
035_Willpower_Side_Necro|12|acabas de obtener arrollamiento
128_Strength_Side|17|demonio superior invocado
115_Intelligence_Side|10|acabas de gastar 50 de cólera
120_Willpower_Main|18|daño a vulnerables, acumulado al máximo
019_Dexterity_Side|12|golpes críticos, acumulado al máximo
116_Intelligence_Side|15|habilidad potenciada por volatilidad
123_Willpower_Main|18|en forma de sombra
050_Dexterity_Side|20|golpes críticos, acumulado al máximo
129_Strength_Side|15|habilidad esotérica con arrollamiento
046_Dexterity_Side|10|daño no físico
121_Intelligence_Side|15|habilidad potenciada por volatilidad
003_Intelligence_Main|15|fuego, frío y rayos acumulados
074_Willpower_Side|25|daño de gólems
114_Intelligence_Side|15|acabas de golpear con arrollamiento
106_Strength_Main|10|la habilidad es Castigo
006_Intelligence_Main|15|energía crepitante, acumulada al máximo
047_Dexterity_Side|35|rayos contra saludables o heridos
047_Intelligence_Side|35|rayos contra saludables o heridos
066_Dexterity_Side|22|enemigo no saludable|critico
033_Willpower_Side_Necro|10|espinas, acumulado al máximo
033_Intelligence_Side|15|espinas, acumulado al máximo
095_Dexterity_Main|15|plumas de tormenta, acumulado al máximo
046_Intelligence_Side|20|daño no físico
073_Intelligence_Main|10|enemigo maldito
132_Strength_Side|25|degollador o tirador contra élite
008_Willpower_Side|18|piromancia, acumulado al máximo
040_Willpower_Main|20|magia de la naturaleza contra controlado o vulnerable
069_Intelligence_Main|20|sin esbirros activos
072_Intelligence_Main|20|daño de invocaciones
060_Dexterity_Side|20|daño de invocaciones
062_Dexterity_Side|18|cadáveres cercanos al máximo
122_Willpower_Main|18|cercanos
124_Willpower_Main|14|demonología en forma demoníaca
126_Strength_Side|8|abismo contra embrujado, al máximo
007_Willpower_Side|25|enemigos quemándose al máximo
059_Dexterity_Main|15|control de masas, acumulado al máximo
020_Intelligence_Side|10|enemigo ralentizado, helado o aturdido
020_Dexterity_Side|10|enemigo ralentizado, helado o aturdido
020_Intelligence_Main|20|enemigo afectado por control de masas
112_Willpower_Main|15|daño de demonología
015_Dexterity_Side|10|daño no físico
017_Dexterity_Side|18|frío, acumulado al máximo
044_Willpower_Main|20|en forma humana
068_Strength_Side|12|enemigo afectado por trampa
108_Intelligence_Side|20|daño no físico contra élite
111_Willpower_Main|18|enemigo eviscerado
050_Dexterity_Main|12|golpes críticos, acumulado al máximo
050_Willpower_Side|12|golpes críticos, acumulado al máximo
051_Dexterity_Side|5|acabas de cambiar de forma|critico
055_Dexterity_Main|15|daño físico, acumulado al máximo
055_Willpower_Side|15|daño físico, acumulado al máximo
067_Strength_Side|35|daño físico contra saludables o heridos
086_Dexterity_Side|35|enemigo afectado por control de masas
094_Intelligence_Side|10|dentro de un círculo místico
105_Strength_Main|15|enemigo juzgado
110_Strength_Main|15|habilidad de discípulo contra vulnerable
041_Intelligence_Side|130|pasivo de compañero
035_Intelligence_Side|4|tienes arrollamiento
089_Willpower_Side|20|daño de sombra sobre Tierra desacralizada
102_Dexterity_Main|15|ciempiés contra control de masas
125_Willpower_Main|15|enemigo afectado por control de masas
075_Willpower_Side|10|enemigo corrupto
079_Dexterity_Side|10|vulnerables, acumulado al máximo
087_Willpower_Main|35|enemigo dañado por Rayo o Descarga danzante
057_Dexterity_Main|10|habilidad de agilidad recién lanzada
038_Intelligence_Main|10|daño físico
117_Strength_Side|15|vulnerable
"""

def regla(valor, cond, critico=False):
    r = {"v": valor, "c": cond}
    if critico:
        r["critico"] = True
    return r

def legendario(texto):
    m = re.search(r"([0-9]+(?:,[0-9]+)?)%\[x\]", texto)
    if not m:
        sys.exit("Legendario sin cifra: " + texto)
    v = float(m.group(1).replace(",", "."))
    resto = texto[m.end():].strip(" .").replace("más de daño ", "")
    if resto == "el daño": return regla(v, "")
    if resto == "el daño de golpe crítico": return regla(v, "", True)
    if resto == "el daño contra objetivos vulnerables": return regla(v, "vulnerable")
    if resto == "el daño contra enemigos de élite": return regla(v, "elite")
    if resto == "a los enemigos cercanos": return regla(v, "cercanos")
    if resto == "el daño en estado saludable": return regla(v, "saludable")
    if resto == "a enemigos saludables y heridos": return regla(v, "saludablesOHeridos")
    # Lo demás depende de la habilidad o del tipo de daño: se marca a mano.
    if "Volatilidad" in texto: return regla(v, "habilidad potenciada por volatilidad")
    if texto.startswith("Daño de"): return regla(v, "daño de fuego o sagrado")
    if texto.startswith("La forma"): return regla(v, "demonología en forma demoníaca")
    return regla(v, re.sub(r"^el ", "", resto))

# Bono base por cada 5 puntos: ya en la hoja, siempre, a mano o sin calcular.
EN_HOJA = {"más de daño a objetivos vulnerables", "más de daño de golpe crítico", "más de daño a enemigos de élite",
           "más de daño a objetivos cercanos", "más de daño en estado saludable", "más de daño mientras tienes fortificación"}

def base(que):
    if que == "más de daño": return "siempre"
    if que in EN_HOJA: return "hoja"
    if "acumulación" in que or "carga de" in que or "potencia" in que: return "no"
    return re.sub(r"^(más de |de |al )", "", que)

adicional = {}
for linea in ADICIONAL.split():
    pass
for linea in ADICIONAL.strip().splitlines():
    p = linea.split("|")
    adicional["Rare_" + p[0]] = regla(float(p[1]), p[2], len(p) > 3)

salida, usados = {}, set()
for g in json.load(open("Recursos/glifos_clases.json", encoding="utf-8")):
    d = {"legendario": legendario(g["legendario"])}
    if g["id"] in adicional:
        d["adicional"] = adicional[g["id"]]
        usados.add(g["id"])
    if g["base"][0] == "porCinco":
        d["base"] = base(g["base"][2])
    salida[g["id"]] = d
if set(adicional) - usados:
    sys.exit("Ids que no existen: %s" % sorted(set(adicional) - usados))
with open("Recursos/glifos_dano.json", "w", encoding="utf-8") as f:
    json.dump(salida, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
print(len(salida), "glifos,", len(usados), "con bono adicional")
