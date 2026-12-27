# Qué falta de cada clase

Para continuar: sube este proyecto (zip) a un chat nuevo y di «continúa con <clase>».
Este archivo es la memoria del trabajo: léelo primero y actualízalo al terminar cada paso.

## Qué incluye una clase completa (como el Bárbaro)
| Pieza | Dónde está (Bárbaro) | Qué hace falta por clase |
|---|---|---|
| Tableros del Paragon | TablerosDatos*.swift | 10 tableros en JSON |
| Lista de habilidades | CatalogoHabilidades (Habilidades.swift) | nombres ES + categoría; activar en `Clase.tieneListaHabilidades` |
| Árbol de habilidades | HabilidadesArbolDatos.swift + ArbolHabilidadesVista.swift | textos, mejoras, iconos `hab_*` y `mej_*`; la vista está atada al Bárbaro |
| Glifos | Glifos.swift + Recursos/gl_* | lista de glifos, niveles, radio, bonos, iconos |
| Guía de nodos | GuiaNodos.swift | nodos raros y legendarios por tablero |
| Pericia con armas | PericiaVista.swift | solo existe para Bárbaro (¿cada clase la tiene? comprobar) |
| Todo activado | `Clase.tieneGuiaCompleta` | pasar a true al tener glifos, guía y árbol |

## Estado
| Clase | Tableros | Lista habilidades | Árbol | Glifos | Guía nodos | Pericia |
|---|---|---|---|---|---|---|
| Bárbaro | ✅ | ✅ 24 | ✅ | ✅ 23 | ✅ | ✅ |
| Druida | ✅ | ✅ 26 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Nigromante | ✅ | ✅ 23 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Hechicero | ✅ | ✅ 25 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Pícaro | ✅ | ✅ 24 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Espiritista | ✅ | ✅ 24 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Paladín | ✅ | ✅ 24 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |
| Brujo | ✅ | ✅ 28 (nombres de d4guides.gg) | ❌ | ❌ | ❌ | ❌ |

## Siguiente paso por clase
- **Druida**: árbol. Ojo: sus habilidades tienen 7 mejoras (en d4guides.gg salen 9 con las formas Hombre lobo / Humano en Tornado), no las 3 variantes + 2 pares del Bárbaro. Hay que adaptar el modelo `HabilidadArbol` y la vista. Luego glifos y guía de nodos. Fuente de nombres ES: https://d4guides.gg/es/base-de-datos/clases/druida
- **Nigromante**: igual que el Druida: árbol (mejoras), glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/nigromante. Ojo: sus categorías son Cadáver, Macabra y Maldición (no Defensiva).
- **Hechicero**: igual: árbol, glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/hechicero. Categorías: Básica, Principal, Defensiva, Evocación, Maestría, Definitiva.
- **Pícaro**: árbol, glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/picaro. Categorías: Básica, Principal, Agilidad, Subterfugio, Imbuición, Definitiva.
- **Espiritista**: árbol, glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/espiritualista (la web la llama «Espiritualista»; la app dice «Espiritista»: comprobar cuál es el nombre oficial). Categorías: Básica, Principal, Focalización, Defensiva, Potencia, Definitiva.
- **Paladín**: árbol, glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/paladin. Categorías: Básica, Principal, Aura, Valor, Justicia, Definitiva.
- **Brujo**: árbol, glifos y guía de nodos. Fuente: https://d4guides.gg/es/base-de-datos/clases/brujo. Incluye una categoría «Invocaciones innatas» (4 invocaciones) que la web da en inglés; el nombre en español lo puse yo.
- **Todas**: las listas de habilidades ya están hechas; falta el resto. (Antes: empezar por la lista de habilidades.) Se saca de `https://d4guides.gg/es/base-de-datos/clases/<clase>` (nombres ES y categorías). Añadir `lista<Clase>` en Habilidades.swift, la clase en `categorias(de:)`, `lista(de:)`, `buscar` y `Clase.tieneListaHabilidades`, y los nombres de categoría en `RangosEquipo.raices`.

## Límites conocidos de este entorno
- No hay compilador de Swift: nada se ha compilado.
- El shell no llega a webs; solo se leen páginas con la herramienta de búsqueda/lectura (en inglés y resumidas). Los iconos hay que aportarlos.
- Los datos exactos (cifras de Lord of Hatred, iconos) conviene aportarlos como capturas o volcados.

## Glifos: lo que se ha comprobado (21-dic-2026)
- d4guides.gg tiene una página por glifo (ej. /es/base-de-datos/glifos/arruinador-druida) con atributo, umbral, bono base y bono adicional.
- NO trae el bono legendario, el radio ni el escalado por nivel, y la herramienta de lectura resume y parafrasea: no da el texto literal.
- Son ~160 glifos fuera del Bárbaro (una lectura por glifo). Sin iconos propios (solo hay gl_* del Bárbaro en Recursos).
- Decisión pendiente: o se aporta un volcado/capturas de los glifos de cada clase, o se cargan solo atributo, umbral y bono base (sin legendario) con icono genérico.
- Glifos del Druida vistos en la lista: Aplomo, Aventajar, Arruinador, Cambiaformas, Cazacabezas (+ otros en las páginas 2-4).

## Revisión de compilación (hecha)
- Se corrigieron 3 riesgos en Habilidades.swift (inicializadores estáticos y tipo explícito). Un revisor independiente no halló errores seguros en AparienciaD4, Fondo, Estilo, Clase y Datos.
- Nota: Fondo.swift usa API de iOS 26 (scrollEdgeEffectHidden); requiere Xcode 26 (codemagic.yaml usa xcode: latest).

## Sin hacer todavía
- Glifos de las clases (ver arriba), ficha de habilidades y guía de nodos.

## Glifos: fuente exacta encontrada (d4data, 21-dic-2026)
Los datos del juego (versión 3.3.1.74542, la de la temporada 16) están en https://github.com/DiabloTools/d4data y SÍ se pueden descargar desde aquí con git (el shell llega a github.com por git; curl a raw.githubusercontent.com no).
Descarga mínima:
  git clone --depth 1 --filter=blob:none --sparse https://github.com/DiabloTools/d4data repo
  git sparse-checkout set --no-cone '/json/base/meta/ParagonGlyph/' '/json/base/meta/ParagonGlyphAffix/' '/json/base/meta/Power/ParagonGlyph*' '/json/base/meta/ParagonThreshold/' '/json/enUS_Text/meta/StringList/Item_ParagonGlyph*' '/json/enUS_Text/meta/StringList/ParagonGlyph*' '/json/enUS_Text/meta/StringList/Power_ParagonGlyph*'
Estructura:
- json/base/meta/ParagonGlyph/*.gph.json: 161 glifos. `fUsableByClass` (máscara de 8 clases: Barb, Druid, Necro, Rogue, Sorc, Spirit, Paladin, Warlock), `arAffixes` = [bono base, bono adicional (Power_NNN_<Atributo>_<Main|Side>), bono legendario]. El atributo y Main/Side salen del nombre del archivo.
- Nombre: enUS_Text/.../Item_ParagonGlyph_<archivo>.stl.json (etiqueta Name, «Glyph: X»). SOLO hay textos en inglés (no hay esES).
- Texto del bono base/legendario: StringList ParagonGlyphAffix_<afijo>.stl.json; del adicional: Power_ParagonGlyph_NNN.stl.json.
- Números exactos (validados con el Bárbaro del proyecto):
  - Legendario: start + perLevel*99 (nivel 100). Ej. MultDmgPercentAll_Legendary: 0,005+0,001*99 = 10,4 % ✓.
  - Nodos (Nodes_BonusTo*): (start + perLevel*99)/10. Ej. Magic_Lesser 250+25*99 = 2725 → 272,5 % ✓; Rare_Lesser → 218 ✓; Normal → 100 ✓.
  - Por cada 5 de atributo: start + perLevel*~98 (6,5 ✓ en vulnerable, 8,1 ✓ en saludable): comprobar si es 98 o 99.
  - Bono adicional: las cifras salen de `ptScriptFormulas[].tFormula` del Power (legible, p. ej. «5/10 * ParagonPowerBudgetMultiplierGlyphThresholdBonusRare()»), y hace falta el multiplicador de GameBalance (no descargado aún).
- Falta decidir: los textos del juego están en inglés; la app muestra español. Opciones: traducirlos (plantillas de afijo, unas 150) usando el vocabulario del Bárbaro, o mostrarlos en inglés. Los nombres en español salen de d4guides.gg (https://d4guides.gg/es/base-de-datos/glifos, 4 páginas, filtro por clase).
- Iconos de glifo: solo existen los 23 gl_* del Bárbaro en Recursos; para el resto habría que usar un icono genérico o aportar los iconos.
- Cableado en la app (cuando haya datos): Glifos.todos es del Bárbaro; ParagonVista.swift:602 y Glifos.buscar hay que hacerlos por clase (`Glifos.todos(de: clase)`), y GlifoDano.swift (condiciones de armas/categorías) solo entiende los textos del Bárbaro: para otras clases se mostrarían base, umbral y adicional sin entrar en el daño.

## Iconos desde la web (en curso)
- Hecho: capa Sprites (descarga + caché), glifos de todas las clases (clave gl_<archivo del juego>, p. ej. gl_Rare_001_Intelligence_Main) y del Bárbaro (gl_<id en español>), hab_*.
- Comprobado por el usuario: wow.zamimg.com/d4/texture/hash/<id%256>/<id>.webp funciona (con y sin el segundo «d4/»), y el icono de glifo se ve.
- Falta: mej_* (161 mejoras del Bárbaro) y attr_* (60 nodos del Paragon): sacar sus ids de d4data (mejoras de habilidad: Power / SkillTree; nodos: ParagonNode). Luego: tal_*, per_*, leg_*, sil_* parecen recortes de interfaz propios; revisar si existen en la web.
- Índice de clases de fUsableByClass en d4data: 0 Hechicero, 1 Druida, 2 Bárbaro, 3 Pícaro, 4 Nigromante, 5 Espiritista, 6 Paladín, 7 Brujo.

### Resultado de la búsqueda de ids de mej_* y attr_ (21-dic-2026)
- Mejoras (mej_*): las páginas de Wowhead de cada habilidad NO traen URL de icono de las mejoras (solo el de la habilidad). En d4data, SkillKit/<clase>.skl.json tiene los nodos del árbol sin icono directo. Sin resolver.
- Nodos del Paragon (attr_*): ParagonNode/*.pgn.json solo trae `hIcon`/`hIconMask` (manejadores de un atlas de interfaz, no ids de textura). Sin resolver; los attr_* son además insignias compuestas.
- Iconos de habilidad: Wowhead da el icono de Lunging Strike como texture/hash/61/4284023101.webp, y el proyecto usa hab_3162284554 (Acometida): ids distintos. COMPROBADO por el usuario: .../hash/10/3162284554.webp SÍ existe (los hab_* valen); si no, sacar los ids de cada habilidad de Wowhead (una página por habilidad: https://www.wowhead.com/diablo-4/skill/<nombre>-<sno>) y poner el mapa en iconos_web.json.

## Paragon y árbol de las demás clases (21-dic-2026, sin compilar)
- Hecho: nombres ES de tableros y nodos, icono del legendario propio, lista de glifos con icono (Recursos/paragon_es.json, iconos_web.json) y árbol (ArbolClaseVista.swift, arboles_clases.json). Sustituye en parte las ❌ de «Árbol» y «Glifos» de la tabla.
- Falta: efectos de los glifos; textos de nodos raros y legendarios; descripciones de las mejoras y sus nombres en español (el árbol usa ya la pantalla del Bárbaro; que cada grupo sea «elige 1» está supuesto); tablero Paragon_Spirit_10; invocaciones innatas y Centinela profano del Brujo en el árbol.

## Builds de Wowhead (Recursos/builds_wowhead.json)
- 198 builds (equipo, aspectos, únicos, engarces). Barra de habilidades y glifos van en «Notas de la build».
- Sin Paragon: Wowhead lista los nodos pero no en qué casilla está cada uno.
- Los afijos sin dato propio en la app se listan en las notas; unos 500 de 6.000 no tienen texto en los datos.
- Ranura «Arma a distancia» para el Pícaro. Cada clase ve solo sus ranuras. No hay silueta de arco: sale 🏹.
- Afijos nuevos en la app: Inteligencia, Destreza y Voluntad.

## Iconos y engarces
- Catálogos de iconos ampliados con los objetos de las 8 clases (+296 armas, +21 armaduras).
- Recursos/gemas_runas.json: 35 gemas con efecto y runas solo con nombre.

## Ronda del 22-dic-2026: 5 mejoras pedidas (sin compilar: aquí no hay Xcode)
Detalle completo en `CAMBIOS_RONDA2.txt`. Resumen:
1. **Engarce de daño físico** (R1): las dos formas de texto valen — «daño físico» y «de daño físico».
   Tocados Sources/Modelo.swift, Sources/CatalogoObjetos.swift, Sources/Dano.swift.
2. **Perfiles con clase fija** (R2): struct `Personaje` en Sources/Datos.swift con `personajes` y
   `personajeActivo` (UserDefaults), `crearPersonaje` / `seleccionarPersonaje` / `borrarPersonaje`,
   sincronización en el `didSet` de equipo, Paragon, dijes, daño, clase y nombre. Migración automática
   del dato antiguo (un solo personaje) al abrir la app por primera vez. Sources/Copias.swift guarda y
   restaura los personajes.
3. **«Tus personajes»** (R3): Sources/App.swift — sección con las clases que tengan personajes
   (cabecera plegable con el número; si una clase no tiene ninguno no aparece), nombre + clase,
   «en uso», deslizar para borrar, y botón «Añadir personaje» → pantalla nueva `NuevoPersonaje`
   (nombre + clase, que ya no se cambia). Navegación con un solo `navigationDestination` (enum `Destino`).
4. **Mecánica por clase** (R4): Sources/Clase.swift tiene `mecanicaNombre` y `mecanicaIcono`;
   en FilasPerfil la clase es de solo lectura cuando es un personaje (se eligió al crearlo) y la fila
   «Pericia con armas» pasa a ser la mecánica de cada clase: Bárbaro → PericiaVista, resto →
   Sources/MecanicaVista.swift con Recursos/mecanicas_clases.json (nombres y textos oficiales en
   español de las 8 mecánicas + iconos de wow.zamimg.com; el Brujo solo lleva introducción porque
   d4guides no publica sus opciones).
5. **Textos en español de Wowhead** (R5): Sources/DatosES.swift + Recursos/datos_es.json
   (271 descripciones de habilidad, 531 textos de nodo del Paragon y 133 nombres internos que
   estaban en inglés traducidos). Cableado en Sources/ArbolClaseVista.swift (descripción del árbol de
   las 7 clases), Sources/Planos.swift (nombre en español de los nodos) y Sources/TableroExacto.swift
   (texto de los nodos raros y legendarios de las clases sin guía).
- **Imágenes borradas**: 56 PNG que ya no se usaban (~1,9 MB); quedan 266, todos referenciados.

## Ronda del 25-dic-2026: textos oficiales en español (Hechicero, Brujo y Espiritista), sin compilar
Fuente principal: Infinitybuilds (`inf_*_class.json`, juego 3.3.1.74542), contraste con D4guides ES/EN; sin traducir a mano.
1. **Encantamientos del Hechicero**: 22 efectos pasivos oficiales en `Recursos/mecanicas_clases.json` (campo `efectos` = `[{habilidad, texto}]`, solo en Sorcerer). `MecanicaVista` lo decodifica como opcional (`Efecto`) y muestra el efecto de la habilidad bajo cada selector; se quitó el aviso «Aún no están en la app los textos del efecto de cada encantamiento.». Labels internos corregidos (`Fire Ball`→Bola de fuego, `Firebolt`→Descarga de fuego, `Frostbolt`→Descarga de escarcha); «Familiar» sale del nodo `X1_Sorcerer_Familiar` (25%) y coincide con Wowhead ES. En Ventisca se pasó «1,5 s» a «1.5 s» (separador decimal del proyecto).
2. **Esquirlas y fragmentos del Brujo**: `Sources/Eleccion.swift` usa los 4 nombres y textos oficiales de esquirlas y los 12 fragmentos (Legión/Vanguardia/Mente maestra/Ritualista). `MecanicaVista` muestra `f.nombre` sin anteponer «Fragmento ». `Elecciones.leer` migra al vuelo los nombres ingleses antiguos guardados (`Spawn`, `Hellguard`…) para no perder la elección.
3. **Árbol del Brujo**: añadidas a `Recursos/arboles_clases.json` las 5 habilidades que faltaban: `Centinela profano` (icono 3723320970) con sus 7 mejoras y las 4 invocaciones (`Invocar a Valloch` 241376332, `Invocar a Laalish` 2863501078, `Invocar a Abodian` 1051684465, `Invocar a Ae'grom` 194505182). En `datos_es.json`: 7 mejoras (`warlock|centinelaprofano|<inglés normalizado>`) con cifras de Infinitybuilds (Visión demoníaca 414%, Centinela 126%) y las 4 descripciones de invocación («Coste de Dominio: …»; D4guides + Infinitybuilds). `Summon Taz'Rauth` sigue fuera (no está en `listaBrujo`).
4. **Glifos**: añadido `Superioridad` (`Rare_133_Intelligence_Side`: Int, umbral 25, base 327.0% a nodos mágicos, adicional 10% reducción de daño y 2.0% de regeneración de dominio, legendario +10.4%[x]) a `Recursos/glifos_clases.json` y a `paragon_es.glifos.Warlock` (icono 2456702841). No confundir con el nodo del tablero `superioridad` de `datos_es.json.nodos`, que ya existía y no se tocó.
5. **Tablero `Paragon_Spirit_10` (Enjambre de tormentas)**: completado en `Recursos/paragon_es.json` (`es`, icono 599956464, nodos `112` Artrópodo 4073752204, `118` Aviario 4073752204, `283` Enjambre de tormentas 599956464). Descripciones nuevas en `datos_es.json.nodos`: `artropodo`, `aviario`, `enjambredetormentas` (texto visible de D4guides ES, 100%[x]/200%[x]; el JSON embebido inglés tenía 80%/150% obsoletos). `TableroExacto.swift` (nodos raro y legendario) ahora busca `DatosES.nodoDescripcion(p.nombreEs(n))` en vez del nombre inglés.
- **Decisiones pendientes**: cifras de las mejoras 806/828 (Infinitybuilds da 414%/126%; D4guides da daño absoluto); 7.ª mejora de algunas habilidades del Brujo sin añadir; `Artrópodo` sin la línea «También requiere 255 de inteligencia» (no está en el texto ES visible ni en el formato de `nodos`); textos de glifos y guías de nodos del resto de clases siguen pendientes.
- **Formatos**: `datos_es.json` y `glifos_clases.json` con `indent=1`; `paragon_es.json` y `arboles_clases.json` minificados; `mecanicas_clases.json` con CRLF y estilo ConvertTo-Json; sin BOM. No hay compilador Swift en este entorno.



## Ronda del 25-dic-2026 (2): builds de Wowhead en español y poderes de únicos/míticos, sin compilar
Sin compilador Swift ni Xcode en este entorno; los cambios están en disco y pasan la auditoría de formatos (`audit_changes.py`).
1. **Nombres de las 198 builds traducidos al español** en `Recursos/builds_wowhead.json`:
   - Se usan los nombres oficiales ES de habilidades de `Sources/Habilidades.swift` y `Recursos/arboles_clases.json` (p. ej. Whirlwind→Torbellino, HotA→Martillo de los Ancestros, Mighty Throw→Lanzamiento poderoso, Lunging Strike→Acometida, Flay→Desollar, Earthquake→Terremoto, Dust Devil→Tolvanera, Rake→Arpar, Quill Volley→Salva de cálamos, Evade→Evadir, Wing Strike→Golpe de ala, Zeal→Ahínco, Zenith→Cénit, Brandish→Blandir, Divine Lance→Lanza divina, Fist of the Heavens→Puño de los cielos, Judgement→Sentencia, Shield Charge→Carga con escudo, Shield Bash→Golpe de escudo, Blessed Shield/Hammer→Escudo/Martillo bendito, Chain Lightning→Cadena de rayos, Lightning Spear→Lanza de rayos, Ball Lightning→Bola de rayos, Crackling Energy→Energía crepitante, Hydra→Hidra, Familiar→Familiar, Incinerate→Incinerar, Frozen Orb→Orbe congelado, Fireball→Bola de fuego, Blizzard→Ventisca, Ice Shards→Esquirlas de hielo, Meteor→Meteorito, Heartseeker→Buscacorazones, Flurry→Aluvión, Penetrating Shot→Disparo penetrante, Twisting Blades→Hojas retorcidas, Dance of Knives→Danza de cuchillos, Death Trap→Trampa mortal, Rain of Arrows→Lluvia de flechas, Barrage→Ráfaga, Blood Wave→Ola de sangre, Bone Spear→Lanza de hueso, Bone Spirit→Espíritu de hueso, Golem→Gólem, Shadowblight→Pestesombra, Minion→esbirros, Companion→compañeros, Boulder→Peñasco, Landslide→Alud, Pulverize→Pulverizar, Cataclysm→Cataclismo, Hurricane→Huracán, Lightning Storm→Tormenta de rayos, Ravens→Cuervos, Wolves→Lobos, Crushing Hand→Mano aplastante, Touch of Death→Toque de la muerte, Payback→Resarcimiento, Withering Fist→Puño marchitador, Razor Wings→Alas afiladas, Rake→Arpar).
   - Términos de estructura: Endgame→(fin de juego), Leveling→para subir de nivel, Season N→Temporada N, Torment N→Tormento N, T1/T2-3/T4→Tormento 1/2-3/4, OHNE Mythic→sin míticos, Mythic→con míticos, S10/S11→Temporada 10/11, HC→modo Extremo, Pit→Foso (El Foso), «Max Dmg»→daño máximo, «Speed Build Hohe Pit»→versión rápida para Foso alto, «Push Version»→versión de fin de juego para empujar, «mythic, unique and legendary»→míticos, únicos y legendarios. Hammerdin/Hammadin→martillero; Auradin→Paladín de auras; AuraLancer→Lancero de auras disciplinado; RazoRake→Arpar afilado; Quill AviaKong→Salva de cálamos AviaKong; Cpt. America→Capitán América; juggernaught→Juggernaut (término que el juego deja en inglés en ES); Diablo IV (시즌11) 팔라딘：전진/천사/방패 빌드→Diablo IV (Temporada 11) Paladín: build de Avanzar/ángel/escudo; 시즌 12 해머딘 스타터→Temporada 12 - Martillero inicial; S11-Paladin-Richter-Max Dmg→Temporada 11 - Paladín de judicante - daño máximo (Richter = Judicante en DE).
   - Los nombres propios de creadores y marcas (Bochanan, Conall, Einar, Chandra, Aureus, Chrix1848, Rivadin, AviaKong, CHAOS, Hammadin) se conservan; «123» se deja tal cual.
   - `Sources/BuildsWowhead.swift`: footer reducido a «Al tocar una se guarda en tus builds.», prompt de búsqueda «Buscar por habilidad o nombre», búsqueda insensible a mayúsculas y tildes (`.folding(options: [.caseInsensitive, .diacriticInsensitive])`) y `titulo` comprueba `"Temporada \(temporada)"` (antes `"Season \(temporada)"`). 28 builds sin la temporada en el nombre reciben el sufijo `(TN)` de `titulo`.
   - Correcciones de la revisión posterior: Flurry es «Aluvión» y Barrage es «Ráfaga» en ES (confirmado en `Sources/Habilidades.swift` y en la API de D4guides: `flurry`→Aluvión, `barrage`→Ráfaga), Evade es «Evadir» (así aparece en las mejoras de `datos_es.json` y en los afijos de D4guides), «Invocador Tormento 1 - 4»→«Invocador - Tormento 1-4», «Paladín de fanático…»→«Paladín fanático…». `Árbitro` se mantiene en los nombres (el glifo y «forma de Árbitro» usan «Árbitro»; la habilidad definitiva completa es «Árbitro justiciero»).
   - **Pendiente**: las builds ya guardadas por un usuario con el título antiguo en inglés no se migran (al volver a tocarlas en la lista se crea una nueva); no se ha compilado.
2. **`poderTexto` para los poderes de únicos/míticos** (117 textos extraídos que quedan en 116 claves, 732 usos; antes vacío):
   - Fuente: tooltip ES de D4guides (`<template class="db-detail__ttcard-tpl">` → último `div.it-powers` → div.gt; sin `stat-range`; `[x]`/`[+]`/`[300%]` conservados; `<br/>`→salto de línea; sin zero-width/NBSP). Para `Cayado de guerra manchado por el sol` se usó la página ES de talismán (`/es/base-de-datos/talismanes/cayado-de-guerra-manchado-por-el-sol`). Para `Sepulflora` (antes `Gravebloom`): nombre ES del nodo de Gólem (`necromancer|golem|gravebloom`) y texto oficial de Infinitybuilds/D4guides (`Gólem ahora alza 3 gólems más pequeños que infligen un 60% de daño normal y obtienen un 30% de velocidad de ataque.`); la página del objeto en D4guides no está traducida y la cláusula antigua «Golems respawn 50% faster» ya no está en los datos actuales.
   - Claves renombradas de inglés a español: `Gravebloom`→`Sepulflora` y `Yen's Blessing`→`Bendición de Yen` (misma clave que ya existía; sus 2 usos comparten texto). Quedan 116 claves de único/mítico con texto, todas con el mismo texto por clave.
   - Normalización aplicada a los textos de D4guides: comas decimales→punto (`2,0 s`→`2.0 s`, `20,0%[x]`→`20.0%[x]`, etc.); concatenaciones corregidas (`35Astillas`→`35 Astillas`, `4acumulaciones`→`4 acumulaciones`); `Atuendo del infinito`: «un 50 de reducción»→«un 50% de reducción» (d4data confirma `%`); `Noche hendida`: «un 90%aura»→«un 90% de potencia del aura» (el original ES omite la palabra; se usa el término de `Sanctis de Kethamar` y coincide con DE/FR/IT/PT); `Manto de lealtad` (4 líneas) y `Vidrio invernal fracturado` (3 líneas de lista) llevan «• » en las líneas de viñeta; `Esquirla de Verathiel / La tercera hoja` conserva sus dos párrafos con un salto simple; `Invocaluz putrefacta` mantiene «un 0%[x] adicional» porque es el valor real de los datos ES/EN (`[Affix_Value_2|%x|*100]` = 0); se conservan los decimales dobles de D4guides (`80.00%[x]`, `1.00%[x]`, `60.0%[x]`) como ya hacían los textos de legendarios.
   - Formato de `builds_wowhead.json`: minificado `separators=(",", ":")`, sin LF final, sin BOM; roundtrip comprobado en la auditoría.
3. **Observaciones de datos de Wowhead (no tocadas)**: varias builds traen en `avisos`/`metas` habilidades o equipo de otra clase (p. ej. 54991, 54992, 54426, 10073, 52656, 55768, 53901, 44795, 52369, 51717, 52291), señal de que la ficha de Wowhead o su lectura está mezclada; los nombres se han traducido según su título. Los 503 avisos «N afijo(s) sin nombre en los datos» de 172 builds siguen pendientes.
4. **Para revisar por el usuario**: traducciones creativas (`Lancero de auras disciplinado`, `Arpar afilado`, `Salva de cálamos AviaKong`, `Martillo de los Ancestros cargado`, `Torbellino con salto`, `Espíritu destrozado de Aureus`, `Invocador - Tormento 1-4`), `(HC)`→«modo Extremo», `Pit`→«Foso», `Shadowblight`→«Pestesombra» y el nombre ES de `Gravebloom`→«Sepulflora».

## Ronda del 25-dic-2026 (3): correcciones de compilaci?n, sin recompilar
Sin compilador Swift ni Xcode en este entorno; los cambios est?n en disco y pasan la auditor?a de formatos (`audit_changes.py` ? OK).
1. **`Sources/Dano.swift`**: `DatosDano` recupera `var automatico: Bool?` (nil = s?) y `var usaAutomaticos: Bool { automatico ?? true }`, que necesitaban `Automatico.swift` y `DanoVista.swift` (se hab?an perdido respecto a `dee26c95`).
2. **`Sources/Automatico.swift`**: nuevo `Datos.autoAjustar()` (lo llaman `App.swift:128` y `DanoVista.swift:62`): al abrir las pantallas de da?o quita una velocidad de arma guardada imposible y los ceros escritos en `dano.valores` (los ceros ya contaban como dato vac?o en `completarDano`). No rellena valores ni toca datos escritos a mano.
3. **`Sources/DanoVista.swift`**: recuperadas de `dee26c95` las piezas perdidas: `campoDestacado`/`enfasisHabilidad` con `init(campoDestacado:enfasisHabilidad:)`, `yaDesplazado`, `destinoAviso`, `ScrollViewReader`/`proxy.scrollTo`, `seccionAutomaticos` (toggle ?Completar solos los datos que falten?), resaltado del campo en ?Valores le?dos?, ?nfasis de la habilidad y `faltan` calculado con `completarDano`. Se conservan el destino `DestinoAvisoVista` del enlace ?Falta: ??, el toggle ?Se cumple? de las l?neas de glifo (`l.marca` + `Elecciones.leer/guardar`) y `datos.leerHoja(imgs)`.
4. **`Sources/Mejoras.swift`**: creado `struct DestinoAvisoVista: View` (reutiliza `Datos.DestinoAviso` y el `switch` de `destino(_:)`: `DanoVista(campoDestacado:)`, `DanoVista(enfasisHabilidad:)`, `EditarTablero`, `EditarObjeto`). `AvisosDatosSeccion` navega a ?l.
5. **`Sources/GlifoDano.swift`**: `LineaGlifoDano` a?ade `var marca: String? = nil` (clave de `Elecciones` para la casilla ?Se cumple?; nil = la l?nea no la muestra). No se ha rellenado `marca` en ning?n efecto todav?a: el toggle solo aparece si alg?n constructor la pasa.
6. **`Sources/App.swift`**: creado `struct ElegirPuesto: View` (adaptado de `ElegirObjetoEquipado` de `dee26c95`, con `NavigationStack`, Cancelar y `@Environment(\.dismiss)`) para la hoja de `CompararVista` que espera el closure `(Ranura, Objeto) -> Void`.
7. **`Sources/Sprites.swift`**: la descarga guarda el resultado en una `let bajada: (imagen: UIImage, datos: Data)?` antes de `MainActor.run`, en vez de capturar las variables mutables `imagen`/`datos`; elimina los avisos `[#SendableClosureCaptures]` de la l?nea 84.
- **Pendiente**: recompilar en macOS/Xcode 27.2 e iOS SDK 27.2.7; no hay compilador Swift en este entorno. Si aparecen errores nuevos, adjuntar el log.

## Bonos por umbral de los nodos raros (0.75)
- Hecho para las 7 clases: Recursos/umbrales_clases.json (Herramientas/extraer_umbrales.py, d4data 3.3.1.74542). Sin compilar todavía.
- Revisar en el juego: 11 nodos con dos requisitos posibles (los lista el script) y los nombres puestos a mano (A_MANO y GENERICAS).
- Posibles erratas en la guía del Bárbaro (GuiaNodos.swift), sin tocar: 8 requisitos no coinciden con d4data (Tenacidad en tableros 00, 05 y 10; Fuerza interior 05; Fugaz 01; Pillaje 04; Postura defensiva y Asesino 06, o sus nombres equivalentes).
- Pendiente en las demás clases: nombre y efecto de los legendarios en el cálculo de daño, y glifos en el daño.

## Ronda del 27-dic-2026 (0.79): vesania, furia y conjuntos en combate para las 8 clases, sin compilar
- `Sources/CombateDano.swift`: `efectosCombate(equipo:)` ya no sale en las clases sin Bárbaro. La vesania (25%[x] base; ×1,5 con 2 piezas de «Crisol de vesania»; +200%[x] a los 5 s y +10%[x] a élites con 5 piezas si «élite» está activo en «Qué bonus cuentan») y el +80%[x] de «Furia de Sescheron» (2 piezas y 100 o más de furia) cuentan en las 8 clases. Gritos, Cólera de berserker y Pericia con armas siguen siendo solo del Bárbaro.
- `Sources/Dano.swift`: `DatosDano.vesaniaCombate: Bool?` (nil = sin vesania; se guarda con el personaje/build y el decoder lo lee). El Bárbaro sigue activando la vesania en «Qué bonus cuentan»; las demás clases tienen «Tengo vesania activa en combate» y «Tengo 100 o más de furia (Furia de Sescheron)» en Daño → «En combate».
- `Sources/CombateDano.swift` (`CombateSeccion`): una sola sección «En combate» para las 8 clases. El Bárbaro ve sus 4 interruptores y sus líneas; las demás, los de vesania/furia, sus legendarios con condición, glifos y mecánica, y las líneas de todo junto (efectos de combate + legendarios + mecánica).
- `Sources/LectorAspecto.swift`: «cuando obtienes vesania… otorga un X% más de daño» en las clases sin Bárbaro solo cuenta con «Tengo vesania activa en combate».
- `Sources/DanoTotal.swift`: detalle de la fuente «En combate» según la clase.
- `project.yml`: versión 0.79. `LEEME.md`: «Novedades 0.79».
- Pendiente: recompilar en macOS con Xcode 27.2 (SDK iphoneos 27.2). Los conjuntos de talismán conocidos (`ConjuntosTalisman.todos`) son los 5 del Bárbaro; si aparecen conjuntos de otras clases, añadirlos ahí y sus tramos en `efectosCombate`.

## Ronda del 27-dic-2026 (0.80): los 45 conjuntos de talismán (8 clases + 5 genéricos), sin compilar
Fuente: d4guides.gg (base de datos ES y EN de talismanes y guía del talismán, parche 3.3.0). Los textos EN traen las marcas `[x]` (multiplicador) y `[+]` (aditivo); los ES no.
1. **`Sources/ConjuntosTalisman.swift`**: `ConjuntoTalisman` gana `clase: Clase?` (nil = genérico) y `sirve(para:)`. `todos` pasa de 5 a 45 conjuntos: 5 por clase (Bárbaro, Druida, Nigromante, Pícaro, Hechicero, Espiritista, Paladín, Brujo) y 5 genéricos (Matanza, Técnica practicada, Supervivencia, Pacto oscuro, Maestría, con tramos de 2 y 3 piezas: no tienen 5). Se conservan los nombres ES que ya tenía la app (Armas de Arreat, Flujo del Desangrador, Crisol de vesania, Furia de Sescheron, Orgullo de Bul-Kathos) y se añaden alias de d4guides. `para(clase)` devuelve los de la clase + genéricos; `cuentas(dijes:equipo:clase:)` no suma conjuntos conocidos de otra clase (los desconocidos, sin ficha, siguen pasando). «Caldero de Habalva» se muestra como «Caldero de Habacalva» (nombre EN) con ambos alias.
2. **`Sources/ConjuntosBonos.swift`** (NUEVO): tabla de bonos de los 45 conjuntos, clave = nombre EN normalizado (`ConjuntoTalisman.clave`). `BonoConjunto` tiene `piezas` (desde), `hasta` (deja de aplicarse al llegar), tipo (`mult`, `suma`, `critico`, `probCritico`, `velAtaque`, `info`), `valor`, `texto`, `cond` (`siempre`, `vesania`, `furia`, `elite`, `vesaniaElite`, `manual(texto)`, `info(motivo)`) y `nota`. Regla de las marcas: con `[x]` en el texto EN → multiplicador (o `critico` si es daño crítico); sin marca o con `[+]` → aditivo (`suma`, va a «Todo el daño»). Excepciones documentadas con nota: `Peace of the Black Shroud` 2p y `Breath of the Frozen Sea` 2p (convierten un % del daño directo en corrupción/hipotermia: manual y solo cuentan si el enemigo recibe todo el daño en el tiempo) y `Cain's Wild Lightning` 2p (sin `[x]` en EN, pero el 5p sí lo marca para el mismo bonus de Golpes salvajes: se cuenta como multiplicador). Las casillas manuales se guardan en `DatosDano.legendariosCumplidos` con clave `set:<conjunto canónico>:<condición canónica>` (se comparte casilla si el texto coincide, p. ej. Cain 2p/5p o Madre del Cubil 2p/5p).
3. **`Sources/CombateDano.swift`**: `aplicarConjuntos` recorre los tramos activos de los conjuntos de tu clase y los genéricos: lo calculable entra en el golpe (con ✓), lo condicionado sin casilla sale con ✗ y lo no calculable como ≡ informativo; solo se muestran los tramos alcanzados. `conjuntosConCondicion` da las casillas manuales de los tramos activos. La vesania del Bárbaro sigue en «Qué bonus cuentan» (Cólera ×2 y 2 piezas del Crisol +50%); en las demás clases se marca «Tengo vesania activa en combate» (solo 25%[x] base). Ya no hay interruptor de furia en las clases sin Bárbaro (Sescheron es solo del Bárbaro). Gritos, Cólera y Pericia siguen siendo solo del Bárbaro. `CombateSeccion` añade las casillas de conjuntos para todas las clases.
4. **Resto de llamadas**: `Comparador.comparar/contarConjuntos`, `App.swift`, `RangoHabilidad.fuentesRango`, `DijesVista` (conjuntos, ficha del dije y `EditarNodoHoja` con `clase:` para ofrecer solo los conjuntos de tu clase y los genéricos), `Entrada.swift` (`EditarNodoHoja.clase`), `ResumenVista` (conjuntos y dijes de otra clase aparte; los de otra clase no salen como sueltos), `Mejoras.cambioEquipo` (avisa de los conjuntos de tu clase y genéricos con bono calculable) y `DanoTotal.fuentes` (detalle de «En combate» y «Dijes y sello»).
5. **Repaso de coherencia (misma ronda)**: en `ResumenVista`, «Dijes sueltos (sin conjunto)» vuelve a ser solo los dijes sin conjunto conocido (antes se colaban los de tu clase y los genéricos), los de otra clase salen aparte con «es de <clase>, no de <la tuya>: no cuenta» y el pie de la suma de afijos aclara que los afijos de los dijes de otra clase sí cuentan (lo que no cuenta es su bono de conjunto). En `DijesVista`, la ficha del dije de otra clase dice «es de <clase>, no de <la tuya>: no cuenta». En `LectorAspecto`, los aspectos «por cada punto de furia» solo se leen en el Bárbaro (las demás clases ya no tienen casilla de furia). Comprobado con scripts que los 45 conjuntos tienen su `nombreEs` y su `nombreEn` entre los alias, sin alias compartidos, y que las 139 llamadas a las factorías de `BonoConjunto` tienen los argumentos y etiquetas correctos.
6. **`project.yml`**: versión 0.80. `LEEME.md`: «Novedades 0.80».
- **Pendiente**: recompilar en macOS con Xcode 27.2 (SDK iphoneos 27.2). No hay compilador Swift en este entorno. Comprobar en el juego las cifras de los bonos manuales y si «Voluntad justiciera de Cathan», «Rush of the Red Wolf Moon» 3p, etc. coinciden con los textos vigentes.
