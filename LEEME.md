# D4 Comparador (versión 0.58)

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
- Daño → «Árbol de habilidades»: las 24 habilidades del Bárbaro en 6 bandas, con el nodo principal y su rango x/15, 3 rombos de variante (el tercero, de Lord of Hatred, marcado LoH) y 2 pares de modificadores redondos. Arrastra para mover, pellizca o usa + / − para el zoom; toca un nodo de una habilidad activa para elegir variante o modificador, y toca el nodo principal (o cualquier nodo de una habilidad sin puntos) para abrir su ficha con puntos, «En la barra», textos y mejoras.
- Daño → «Mis habilidades (lista)»: las 24 del Bárbaro por categoría (básica, principal, defensiva, refriega, dominio de las armas, definitiva). Pon a mano los puntos gastados y marca las que llevas. Se suman los puntos del equipo que se lean del texto de las piezas («+3 a Torbellino», «+1 a todas las habilidades [principales]»).
- Daño → «Glifos en el cálculo»: los bonos condicionales de los glifos entran en el daño según el arma que usa la habilidad (cortante 2M, contundente 2M o las dos de una mano) y la categoría de la habilidad elegida. ✓ cuenta, ✗ no se cumple la condición, ≡ ya va en tu hoja o no se calcula.
- Las puertas del Paragon ya suman +5 a las cuatro estadísticas al marcarlas.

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
- Comparar → Equipo: las builds muestran sus números igual que tu personaje («✓ +149»), y entre paréntesis la diferencia con la ★. Los números de una build salen al añadir la pieza con foto (Perfiles → build → «Equipo de la build con fotos»), con «Crear desde mi equipo», o escribiéndolos en Perfiles → build → ranura → «Números de la build». Una build importada de una web sigue sin números hasta que se los pongas. Las que ya tenías hechas con foto antes de esta versión hay que volver a leerlas una vez.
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
