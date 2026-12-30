# D4 Comparador (versión 0.85)

## Instalar
1. Sube el CONTENIDO de esta carpeta a GitHub (codemagic.yaml en la raíz). Borra antes lo que hubiera.
2. En Codemagic lanza el flujo "IPA sin firmar (SideStore)" y descarga Descarga.zip.
3. Instala el .ipa con SideStore encima de la app anterior (se conservan los datos).
Si falla la compilación, pega el error en el chat.

## Entrada de datos (en todas partes)
- Hacer foto, elegir VARIAS de Fotos o VARIAS de Archivos a la vez.
- Web: Perfiles → Crear desde un enlace (equipo y Paragon), Perfiles → Mi personaje → Paragon → «Pegar texto de una web»,
  Daño → «Leer de una web» (% de daño de la habilidad).

## Pestañas
- Comparar (la primera): elige «Yo» y/o varias builds (la primera que toques es la referencia) y mira equipo, Paragon y dijes lado a lado con colores.
- Objeto: lee un objeto, veredicto por build y, si hay datos de Daño, cuánto cambia golpe y DPS.
- Mi equipo: «Editar» cambia nombre, números, golpe maestro (desliza), poderes y engarces. «Bonus»: conjuntos de talismán.
- Builds: crear, mezclar, comparar, importar. «Traducciones de nombres».
- Paragon: «Mi Paragon» siempre disponible (puntos, tableros, fotos, texto de web). Todo se puede corregir tocándolo.
- Dijes: fotos varias; toca un dije para corregirlo.
- Daño: hoja de estadísticas por foto, habilidad por foto o web, multiplicadores [x]%, calibración.

## Glifos
- Paragon → Mi Paragon → Glifo: elige el glifo de la lista (23 del Bárbaro) y pon su nivel. El radio sale del nivel (3 / 4 desde el 25 / 5 desde el 50) y el legendario se activa desde el 51.
- Se dibuja en el hueco del tablero con la zona del radio, y se calcula el atributo en el radio, el bono base, el bonus adicional (25 o 40 de atributo) y los nodos potenciados (Ambidiestro, Contendiente…), que suman al total.
- Los números base son los del nivel 100; si tu glifo es de otro nivel, añádelo con foto para usar tus cifras.

## Habilidades y glifos en el daño (nuevo en 0.55)
- Perfil → «Árbol de habilidades»: las 24 habilidades del Bárbaro en 6 bandas, con el nodo principal y su rango x/15, 3 rombos de variante (el tercero, de Lord of Hatred, marcado LoH) y 2 pares de modificadores redondos. Arrastra para mover, pellizca o usa + / − para el zoom; toca un nodo de una habilidad activa para elegir variante o modificador, y toca el nodo principal (o cualquier nodo de una habilidad sin puntos) para abrir su ficha con puntos, «En la barra», textos y mejoras.
- Daño → «Mis habilidades (lista)»: las 24 del Bárbaro por categoría (básica, principal, defensiva, refriega, dominio de las armas, definitiva). Pon a mano los puntos gastados y marca las que llevas. Se suman los puntos del equipo que se lean del texto de las piezas («+3 a Torbellino», «+1 a todas las habilidades [principales]»).
- Daño → «Glifos en el cálculo»: los bonos condicionales de los glifos entran en el daño según el arma que usa la habilidad (cortante 2M, contundente 2M o las dos de una mano) y la categoría de la habilidad elegida. ✓ cuenta, ✗ no se cumple la condición, ≡ ya va en tu hoja o no se calcula.
- Las puertas del Paragon ya suman +5 a las cuatro estadísticas al marcarlas.

Qué falta de cada clase: ver PENDIENTE_CLASES.md

## Novedades 0.85
- Descripciones base de las habilidades puestas al día con el juego 3.3.1. Muchas tenían el daño antiguo (p. ej. Lanza de hueso pasa del 130 % al 175 %), así que el cálculo de daño de esas habilidades sube.
- Bárbaro: corregidas Vorágine de hierro (daños de cada arma) y la duración de Grito desafiante.
- Sin verificar: probabilidad de golpe de suerte y algunas cifras que el juego calcula con bonus del personaje.

## Novedades 0.84
- Árbol de habilidades de las 7 clases sin Bárbaro puesto al día con el juego 3.3.1: se añaden 84 mejoras y se quitan las que ya no existen. Conviene repasar las que tenías elegidas.
- Textos en español de las mejoras actualizados. Están traducidos del inglés, así que pueden no coincidir palabra por palabra con los del juego.
- Daño: las mejoras nuevas que suben daño, crítico o velocidad ya cuentan.
- Sin cambios: las descripciones base de las habilidades. El árbol del Bárbaro ya coincidía.

## Novedades 0.83
- Mejoras del árbol de las 7 clases sin Bárbaro puestas al día con el juego 3.3.1: cambian cifras (p. ej. varias de forma del Druida pasan del 5 al 10 %) y se añaden las que faltaban, sobre todo de probabilidad de crítico.
- Las del Bárbaro ya coincidían.
- El texto en español de cada mejora en el árbol puede seguir mostrando la cifra antigua.

## Novedades 0.82
- Nodos legendarios de las 7 clases sin Bárbaro rehechos con las cifras del juego 3.3.1. Varios habían cambiado con el parche 3.3 y la app llevaba los de antes.
- Los que dependen de bloqueo, armadura, barrera, Fervor, Dominio o acumulaciones ya se calculan: escribe la cifra en Daño → «En combate».
- Revisa las casillas marcadas: algunas condiciones son nuevas.
- Las descripciones en español de esos nodos pueden seguir siendo las antiguas.

## Novedades 0.81
- Las mejoras del árbol que cambian el daño cuentan en el cálculo, en las 8 clases (antes solo dos de Torbellino). Cuentan las de la habilidad que estás calculando y las que te potencian desde otra habilidad de la barra.
- Las que piden una condición salen como casillas en Daño → «En combate». Las acumulaciones cuentan al máximo.
- Las que dependen de cuántos golpes, segundos, recursos o enemigos sin tope salen con ≡ y no se calculan.
- Se toma la opción que el árbol muestra elegida en cada grupo: revísala en las habilidades que uses.
- La tabla está en Herramientas/generar_mejoras_dano.py.

## Novedades 0.80
- Conjuntos de talismán de las ocho clases (Sources/ConjuntosTalisman.swift): 45 conjuntos en total, 5 por clase (Bárbaro, Druida, Nigromante, Pícaro, Hechicero, Espiritista, Paladín y Brujo) y 5 genéricos que sirven a todas (Matanza, Técnica practicada, Supervivencia, Pacto oscuro y Maestría). Textos de d4guides.gg en español (parche 3.3.0).
- Cada clase solo ve y cuenta sus 5 conjuntos y los 5 genéricos: los dijes de conjuntos de otra clase no suman ni salen como sueltos (aparecen aparte como «no cuentan»), y el desplegable «Conjunto» al editar un dije solo ofrece los de tu clase y los genéricos.
- Los bonos de los conjuntos de tu clase y de los genéricos se calculan en Daño → «En combate» (Sources/ConjuntosBonos.swift, archivo NUEVO): lo que se puede saber entra en el golpe (multiplicadores [x] según los textos en inglés de d4guides; lo que dice «% de daño» sin [x] va a «Todo el daño») y lo que depende de condiciones se marca con una casilla. Lo que depende de armadura, barrera, bloqueo, acumulaciones sin tope o daño en el tiempo sale como «≡» y no cambia las cifras.
- Crisol de vesania y Furia de Sescheron son solo del Bárbaro. En las demás clases la vesania sigue disponible con su 25%[x] base en la casilla «Tengo vesania activa en combate», pero sin el Crisol ni Sescheron.
- También se actualizan Comparar, «Qué aporta cada pieza» (Mejoras), el resumen del equipo y el detalle de «En combate» en Daño total para usar solo los conjuntos de tu clase.
- Sin compilar aquí: si Xcode o Codemagic da algún error, pégalo en el chat.

## Novedades 0.79
- La sección «En combate» de Daño (vesania, furia y conjuntos de talismán) cuenta para las ocho clases (Sources/CombateDano.swift). La vesania suma su 25%[x] base, ×1,5 con 2 piezas del Crisol de vesania y +200%[x] (+10%[x] a élites) con 5 piezas; Furia de Sescheron suma +80%[x] con 2 piezas y 100 o más de furia. Gritos, Cólera de berserker y Pericia con armas siguen siendo solo del Bárbaro.
- Los aspectos «cuando obtienes vesania…» solo cuentan en las clases sin Bárbaro si marcas «Tengo vesania activa en combate».
- Sin compilar aquí: si Xcode o Codemagic da algún error, pégalo en el chat.

## Novedades 0.78
- La mecánica de clase cuenta en el daño (Sources/MecanicaDano.swift, archivo NUEVO): favores del Druida, sacrificios del Nigromante, Vista interior, Jaguar, juramentos del Paladín y esquirlas/fragmentos del Brujo. Los encantamientos del Hechicero no se calculan.

## Novedades 0.77
- Los glifos de las otras siete clases cuentan en el daño (Sources/GlifosDanoClases.swift y Recursos/glifos_dano.json, NUEVOS; generados con Herramientas/generar_glifos_dano.py). Las condiciones que la app no puede saber se activan en Daño → «En combate»; las acumulaciones cuentan al máximo. No se calculan los de probabilidad de crítico del bono adicional ni los que dependen de acumulaciones sin tope.

## Novedades 0.76
- Los nodos legendarios de las otras siete clases cuentan en el daño (Sources/LegendariosClases.swift, archivo NUEVO). Los que piden una condición se activan en Daño → «En combate»; los que tienen acumulaciones cuentan al máximo; los que dependen de armadura, bloqueo, barrera o dominio no se calculan.

## Novedades 0.75
- Bonos por umbral de los nodos raros de las otras siete clases (Recursos/umbrales_clases.json, archivo NUEVO; se genera con Herramientas/extraer_umbrales.py a partir de d4data). Cuentan en los totales del tablero, «Qué aporta cada pieza» y Comparar → Paragon, igual que los del Bárbaro. En la ficha de cada nodo raro sale el requisito de su hueco.
- En 11 nodos (Hechicero, Pícaro y Paladín) los datos del juego dan dos requisitos para la misma clase: se usa el primero. Conviene comprobarlos en el juego.

## Novedades 0.74
- Un glifo no se puede repetir en dos tableros del mismo personaje o build: la lista solo ofrece los libres, y al añadirlo con foto se rechaza si ya está puesto. Si había alguno repetido, el tablero lo avisa en rojo.

## Novedades 0.73
- Cuentan las partes de los legendarios que faltaban: Hemorragia (+60%[x], con «Calcular daño en el tiempo» y enemigo vulnerable), Diezmador (+25%[x] con cargas de arrollamiento), Técnica intachable (+5 % de crítico) y Matanza (+15 % de velocidad de ataque con vesania; solo cambia el DPS). Los interruptores nuevos están en Daño → En combate.

## Novedades 0.72
- Se calculan los bonos por umbral de los nodos raros del Bárbaro (Sources/UmbralesRaros.swift, archivo NUEVO). Se comparan con la Fuerza, Destreza, Inteligencia y Voluntad de la hoja de cada personaje o build; el requisito depende del hueco (2.º a 5.º). Cuentan en «Qué aporta cada pieza», en Comparar → Paragon y en los totales del tablero: ✓ cumplido, ✗ no llegas, ? falta el dato en la hoja.
- Nodo legendario Quebrantahuesos: +80%[x] si la habilidad es una definitiva.

## Novedades 0.71
- Comparar → «Paragon»: el tablero y el glifo se colorean por separado (verde: misma posición · naranja: otra posición · rojo: no lo lleva). Fuera el dibujo del glifo y los puntos. Debajo sale todo lo que da cada tablero (atributos, daño, vida, armadura, resistencia, curación…).

## Novedades 0.70
- Comparar → «Paragon»: verde = mismo tablero y glifo en la misma posición; naranja = los mismos en otra posición; rojo = diferente. Cada tablero muestra la misma cifra que «Qué aporta cada pieza» (lo que pierdes si lo quitas; hace falta la hoja de daño de ese personaje o build).
- Mi personaje y builds: el tablero se abre solo con sus propios nodos, sin capa «Comparar» ni «Copiar marcas».
- Sources/MapaComparado.swift (de la 0.68) queda vacío y se puede borrar.
- Sin compilar aquí: si Codemagic da algún error, pégalo en el chat.

## Novedades 0.65
- Iconos desde la web (como las armas): Sources/Sprites.swift busca cada icono primero en Recursos (PNG), luego en la caché del dispositivo y, si no, lo descarga de wow.zamimg.com y lo guarda. Mientras llega, la pantalla lo dibuja vacío y se redibuja sola. Hoy se descargan los glifos (gl_*, todos los del Bárbaro y los de las 8 clases) y los iconos de habilidad (hab_*; el id de la textura va en el nombre). Las direcciones salen de Recursos/iconos_web.json (archivo NUEVO; generado con Herramientas/iconos_glifos.py a partir de d4data).
- Se pueden borrar de Recursos los PNG gl_* (23) y hab_* (24) cuando compruebes que se ven bien descargados (comprobado: la dirección de hab_3162284554, Acometida, existe). NO borres mej_* ni attr_*: no se descargan.
- Los iconos de glifo del juego son uno por tipo (atributo y principal/secundario), no uno por glifo; los PNG antiguos eran igual.
- Objeto: ahora se elige primero tu objeto («1. Elegir mi objeto», entre los que tienes guardados) y después se hace o elige la foto del otro; se compara con el elegido (tabla, veredicto por build y daño). También vale leer un objeto con foto y pulsar «Usar este como objeto con el que comparar» para fotografiar luego otro. Sin elegir nada, funciona como antes (contra lo guardado en esa ranura).
- Druida: ya tiene la lista de habilidades (Daño → «Mis habilidades»): las 26 del juego en 6 categorías (Básica, Principal, Defensiva, Compañero, Cólera, Definitiva), con puntos a mano, «En la barra», puntos del equipo («+2 a Tornado», «+1 a todas las habilidades [de compañero]») y «Calcular el daño con esta». Cada perfil guarda las suyas por clase.
- Los nombres en español son los de d4guides.gg (Sources/Habilidades.swift, `listaDruida`, con el nombre inglés al lado).
- Nigromante: también tiene ya su lista de habilidades (23, en 6 categorías: Básica, Principal, Cadáver, Macabra, Maldición, Definitiva), con los nombres de d4guides.gg.
- Hechicero: también tiene ya su lista de habilidades (25: Básica, Principal, Defensiva, Evocación, Maestría, Definitiva), con los nombres de d4guides.gg.
- Pícaro: también tiene ya su lista de habilidades (24: Básica, Principal, Agilidad, Subterfugio, Imbuición, Definitiva), con los nombres de d4guides.gg.
- Espiritista: también tiene ya su lista de habilidades (24: Básica, Principal, Focalización, Defensiva, Potencia, Definitiva), con los nombres de d4guides.gg.
- Paladín (24: Básica, Principal, Aura, Valor, Justicia, Definitiva) y Brujo (28: Básica, Principal, Defensiva, Archidemonio, Sigilo, Definitiva, Invocaciones innatas): también tienen ya su lista. Con esto, las 8 clases tienen la lista de habilidades.
- Aún NO hay para ninguna clase salvo el Bárbaro: árbol visual con variantes y modificadores, glifos, guía de nodos ni pericia (necesitan textos, cifras e iconos de cada habilidad que no están en el proyecto). Clase.tieneGuiaCompleta sigue siendo solo Bárbaro.
- Sin compilar aquí: si Codemagic da algún error, pégalo en el chat.

## Novedades 0.64
- Nuevo aspecto (Sources/AparienciaD4.swift y Sources/Fondo.swift): títulos centrados en letra de serif, cajas transparentes con borde dorado fino (tarjetas, enlaces grandes y píldoras), filas de lista sin fondo con separadores dorados, y barra de pestañas translúcida con la pestaña activa en ámbar. `RotuloD4(texto:)` dibuja un rótulo de sección centrado con líneas a los lados; úsalo donde quieras sustituir un `Section("…")`.
- `fondoD4()` ahora también pone `.listStyle(.plain)` y título en línea (centrado). Si una pantalla con Form se ve rara, quita esa línea en Fondo.swift.
- El fondo (Recursos/fondo_d4.jpg) no cambia.
- Sin compilar aquí: si Codemagic da algún error, pégalo en el chat.

## Novedades 0.63
- Fondo de la app: marco de piedra con runas (Recursos/fondo_d4.jpg). Se pone detrás de todas las pantallas con `.fondoD4()` (Sources/Fondo.swift); las listas son transparentes y el contenido queda separado del marco. Para cambiar la imagen, sustituye ese archivo (mismo nombre, JPG). El árbol de habilidades conserva su propio lienzo.

## Novedades 0.62
- Varias clases en un mismo perfil: arriba del menú de cada perfil (Yo y cada build) hay un selector con las 8 clases. Cada clase guarda su propio equipo, Paragon, sellos y dijes, hoja de daño (y, en una build, lo que pide en cada ranura); al cambiar de clase se intercambian y no se pierde nada (las clases con datos llevan un punto ●). Las builds antiguas y las nuevas sin clase son Bárbaro; una build importada de una web toma la clase si su nombre la dice. Todo entra en las copias de seguridad.
- Comparar: si entre lo elegido hay perfiles de clases distintas, solo se compara el daño (golpe y DPS de cada uno, con la diferencia frente a la ★); no salen equipo, Paragon, tablero superpuesto ni dijes.
- Paragon por clase: los tableros, el mapa, el tablero inicial, los puntos y la búsqueda de tableros leen los de la clase activa (los 10 tableros de cada una están en el proyecto).
- Habilidades, glifos, guía de nodos y pericia con armas siguen siendo solo del Bárbaro: con otra clase esas pantallas avisan de que aún no hay datos y el selector de glifos de la lista no se ofrece. Se irán activando una a una (basta añadir la clase en `Clase.tieneGuiaCompleta`). Empezar por el Druida.
- Engarces con «+x %»: el lector de fotos ya reconoce el efecto de una gema aunque sea un porcentaje que la app no conocía como afijo («+24% de daño físico»), y deja de contar como afijo de la pieza los efectos de gema que sí lo eran («+90 de fuerza»): la gema lleva delante su icono (cifra suelta) y es posterior a los 4 afijos.
- Runas: se reconocen por su nombre aunque el texto no diga «runa» («Ceh - …», «Ceh: …», «Runa de ritual: Ceh») y antes que por el efecto, que si no se confundía con una gema. Si la imagen de la web no carga, sale la runa genérica en vez de un rombo. Los iconos de gema y runa salen también en las listas de engarces (detalle de la pieza, engarces de la build y al editar).
- Sin probar en un iPhone ni compilado aquí: si Codemagic da algún error, pégalo en el chat.

## Novedades 0.61
- Engarces: la gema se reconoce ahora también por su afijo. Al leer una pieza con foto el juego solo pone el efecto («+90 fuerza», «+24% de daño físico»), no el nombre de la gema, y por eso salía un rombo amarillo. Valen los efectos de Lord of Hatred (arma: multiplicador de daño; armadura: atributo; joyería: resistencia) y los antiguos. Si el texto trae el nombre de la gema o «Runa X», sigue mandando el nombre.
- Palabras rúnicas («Bargar — 2 runas»): ocupan tantos huecos como runas y se dibujan con la runa genérica, porque el texto no dice qué runas lleva.
- Icono de la app: Assets.xcassets/AppIcon.appiconset/icono.png (1024×1024) y una línea en project.yml. Para cambiarlo, sustituye ese PNG.
- «Calavera» (nombre que usa op.gg) ahora encuentra el icono del Cráneo.
- Calidad: el número del afijo decide el icono (basta, fragmentada, normal, sin defectos, real, grandiosa, horádrica, horádrica sin defectos). Ej.: +90 fuerza → Rubí grandioso; +3500 resistencia → Rubí horádrico; +24% de daño físico → Cráneo grandioso. Si el número no coincide con ninguna calidad, sale el icono normal.

## Novedades 0.60
- Árbol de habilidades: el botón está ahora en el menú de cada perfil (Yo y cada build), junto a Equipo, Paragon, Sellos y dijes y Pericia con armas. Ya no está dentro de Daño.
- Árbol: cada nodo es su propia zona de toque (antes se calculaba el nodo más cercano al dedo). Icono principal: +1 punto y salen los controles − / +. Variante o modificador: lo elige (y si la habilidad no tenía puntos, pone el primero). Tocar un hueco vacío cierra los controles.
- Ficha de la habilidad: las variantes y los modificadores se pueden elegir siempre; antes los botones estaban desactivados mientras la habilidad tenía 0 puntos. Los puntos se ponen igual desde la ficha o desde el árbol (es el mismo dato).
- Imágenes: 161 iconos nuevos recortados de habilidades.zip (Recursos/mej_*). Las 24 habilidades tienen ya sus 7 mejoras (3 variantes y 4 modificadores) con su icono propio; no falta ninguno de los 192 iconos del árbol.
- Equipo: el título es «Equipo (nombre de la build o de tu personaje)». Se quita el botón «Copiar mi equipo a una build nueva» de Perfiles (era el que metía tus piezas en las builds). Los enlaces del menú de cada perfil pasan ahora los datos de esa build de forma explícita.

## Novedades 0.59
- Árbol de habilidades: se ponen y quitan puntos tocando el árbol, igual que en la ficha (los dos leen y escriben el mismo dato). Tocar el icono principal suma un punto; tocar una variante o un modificador lo elige y, si la habilidad no tenía puntos, le pone el primero. Sobre el nodo sale una barra con − / + (puntos a mano, máx. 15), el total con lo que da el equipo y «i» para abrir la ficha. Tocar un hueco vacío del lienzo la cierra.
- Si la app no encuentra alguno de los 24 iconos de habilidad (están todos en Recursos), el árbol avisa arriba con «Faltan N imágenes en la app»: significa que no se subieron todos los archivos de Recursos al repositorio (el navegador de GitHub sube como mucho 100 por tanda).
- Perfiles: «Crear perfil nuevo vacío» va el primero y abre el perfil al crearlo. El botón que copia lo que llevas puesto se llama ahora «Copiar mi equipo a una build nueva».
- Siguen sin existir en el proyecto los iconos propios de 57 variantes y modificadores; mientras tanto usan el icono de su habilidad.

## Novedades 0.58
- Daño → «Árbol de habilidades»: pantalla nueva con el árbol del Bárbaro al estilo del juego (según la maqueta aprobada): 6 bandas de categoría, 24 habilidades con su icono, rango x/15 bajo el nodo principal, 3 rombos de variante (el tercero marcado LoH) y 2 pares de modificadores redondos. Lo elegido se ilumina en oro y el camino recorrido en rojo. Arrastra para mover el lienzo, pellizca para el zoom (o los botones +, − y centrar) y toca un nodo: si la habilidad tiene puntos, el toque elige variante o modificador; si no, o si tocas el nodo principal, se abre su ficha inferior con etiquetas, coste, descripción, siguiente rango, requisito, tipo, puntos a mano (− / +), «Del equipo», total, «En la barra», «Calcular el daño con esta» y la lista de mejoras para elegir. Los textos y mejoras son los reales en español de las 24 habilidades; los iconos propios de mejoras solo están los de Torbellino y el resto usa el icono de su habilidad. La lista de «Mis habilidades» sigue disponible.
- Se guarda lo elegido en el árbol (variante, modificador A y B) junto a los puntos y el uso de cada habilidad; los datos guardados antes se siguen leyendo.

- Paragon: completados los iconos de los 1607 nodos de los 10 tableros del B�rbaro; los 73 nodos m�gicos y raros de armadura, vida, vulnerabilidad, sobrepoder y f�sico que antes no se ve�an ya tienen su icono.

## Novedades 0.57
- Builds como «Yo»: al abrir una build (Perfiles → la build) sale el mismo menú que en «Yo»: Equipo, Paragon, Sellos y dijes, Pericia con armas, Hoja de personaje y daño y Qué aporta cada pieza. Cada build guarda sus propios datos (piezas con foto, Paragon con nodos marcados, talismán, pericia y hoja de daño). En Equipo de la build, cada ranura tiene además «Lo que pide la build frente a mi pieza» (la pantalla de antes). Las builds que ya tenías conservan sus afijos, su Paragon y sus dijes; las piezas completas hay que leerlas una vez con foto.
- Sellos y dijes: arriba hay dos pestañas, «Equipados» y «Guardados». Guardados muestra nombre y afijos de cada sello y dije que has quitado, con «Poner» y papelera.
- El sello manda sobre los huecos: si lo quitas o lo cambias por otro con menos huecos, los huecos que sobran se cierran con candado y sus dijes pasan a Guardados; si el nuevo da más, se destapan. Sin sello todos los huecos están bloqueados. Si el texto del sello no dice cuántos huecos da, se ponen a mano con el selector bajo la lista de dijes.
- Panel del talismán: tocar el sello o un dije puesto lo quita (aparece «Deshacer»); tocar un sello o hueco vacío abre un desplegable con los guardados y «Añadir uno nuevo (foto)».

## Novedades 0.56
- Comparar → Equipo: las builds muestran sus números igual que tu personaje («✓ +149»), y entre paréntesis la diferencia con la ★. Los números de una build salen al añadir la pieza con foto (Perfiles → build → «Equipo de la build con fotos»), con «Copiar mi equipo a una build nueva», o escribiéndolos en Perfiles → build → ranura → «Números de la build». Una build importada de una web sigue sin números hasta que se los pongas. Las que ya tenías hechas con foto antes de esta versión hay que volver a leerlas una vez.
- Dijes: lo que quitas o cambias queda en «Guardados sin equipar» (desplegable bajo los dijes). Cada hueco vacío ofrece elegir un guardado o añadir uno con foto; el menú «···» de un dije permite cambiarlo por uno guardado. La papelera de esa lista lo borra del todo.
- Sello horádrico: ahora tiene su menú «···» (corregir, cambiar por otro con foto, cambiar por uno guardado, quitar). El sello quitado también se guarda. Entra en las copias de seguridad.

## Castellano
Las webs dan nombres en inglés. Al corregir un nombre (nodo, glifo, dije) queda marcada la opción
«Recordar»: se guarda la traducción y se aplica en las próximas importaciones.
No hay una lista oficial de nombres en español a mano, por eso se va construyendo con tu uso.

## Límites
- Sin compilar ni probar en un iPhone todavía.
- El daño es una estimación con fórmulas de guías (temporada 4 a 2026): sirve para comparar; calibra con un golpe real.
- No cuenta aspectos, únicos ni engarces en el daño, solo afijos con número y el DPS del arma.
- La lectura de un tablero de Paragon por foto es aproximada: se corrige a mano.
- El golpe maestro se detecta por el color naranja: con mucho reflejo puede fallar.
- Herramientas/contar_nodos.py (PC) cuenta nodos activos en capturas del Paragon; no está en la app.
