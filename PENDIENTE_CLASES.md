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

