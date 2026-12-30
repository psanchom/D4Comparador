// Datos de las 24 habilidades del Bárbaro y sus mejoras (textos en español de d4guides.gg,
// con los valores de Lord of Hatred). Generado automáticamente; no editar a mano.

extension ArbolHabilidades {
    static let todas: [HabilidadArbol] = [
        HabilidadArbol(
            slug: "acometida",
            nombre: "Acometida",
            categoria: "Básica",
            icono: "hab_3162284554",
            etiquetas: ["Básica", "Movilidad", "Marcial", "Acometida"],
            coste: ["Generación de furia: 12", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Lanzas una acometida hacia delante y golpeas a un enemigo, lo que inflige **4.477 [90%]** de daño.",
            siguiente: "Daño **4.924 [99,0%]**",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Arremolinar", descripcion: "Acometida crea una tolvanera que inflige **1.119 de daño**.", icono: "mej_acometida_1"),
                MejoraHabilidad(nombre: "Empalamiento", descripcion: "Acometida tiene un mayor alcance, inflige daño a todos los enemigos a su paso y arremete sin un objetivo.\n\nAcometida ahora tiene un tiempo de reutilización de **2 s**.", icono: "mej_acometida_2"),
                MejoraHabilidad(nombre: "Vesania", descripcion: "Acometida otorga vesania durante **3 s** al asestar golpes críticos.\n\nAcometida gana un **5%** más de probabilidad de golpe crítico.", icono: "mej_acometida_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Ensarte", descripcion: "Acometida inflige un **75%** de daño adicional y un **5%** más de daño adicional por cada objetivo contra el que arremetas, hasta un máximo de **100%**.", icono: "mej_acometida_3"),
                MejoraHabilidad(nombre: "Alcance", descripcion: "El rango de Acometida aumenta en **2.**", icono: "mej_acometida_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Acometida genera **1 de furia** por cada enemigo contra el que acometes.", icono: "mej_acometida_5"),
                MejoraHabilidad(nombre: "Curación", descripcion: "Acometida te cura un **2%** de la vida máxima la primera vez que golpea a un enemigo.", icono: "mej_acometida_6")
            ]
        ),
        HabilidadArbol(
            slug: "desollar",
            nombre: "Desollar",
            categoria: "Básica",
            icono: "hab_288496840",
            etiquetas: ["Básica", "Cortante", "Marcial"],
            coste: ["Generación de furia: 15", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Le arrancas la piel al enemigo, lo que inflige **274 [5,5%]** de daño y aplica **5.720 [115%]** de daño de sangrado durante **5** s.",
            siguiente: "Daño de impacto **301 [6,1%]** Daño de sangrado **6.292 [127%]**",
            requisito: "Requiere un arma cortante",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Anemia", descripcion: "La duración del sangrado de Desollar se reduce en **2 s** y hace que los enemigos se vuelvan vulnerables.", icono: "mej_desollar_1"),
                MejoraHabilidad(nombre: "Hemorragia", descripcion: "El sangrado de Desollar se prolonga **2 s** cada vez que el enemigo se aleja mucho de ti.", icono: "mej_desollar_2"),
                MejoraHabilidad(nombre: "Curación", descripcion: "Cada enemigo cercano que sufra sangrado por Desollar te cura un **1%** de vida máxima por segundo, hasta un **5%**.", icono: "mej_desollar_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Desollamiento", descripcion: "Si Desollar golpea a un enemigo con sangrado, provoca una explosión de sangre que inflige **1.430 de daño** de sangrado durante **5 s**.", icono: "mej_desollar_3"),
                MejoraHabilidad(nombre: "Ralentizar", descripcion: "Desollar ralentiza a los enemigos un **20%**.", icono: "mej_desollar_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de duración", descripcion: "La duración de sangrado de Desollar aumenta **5 s**.", icono: "mej_desollar_5"),
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Desollar debilita a los enemigos.", icono: "mej_desollar_6")
            ]
        ),
        HabilidadArbol(
            slug: "frenesi",
            nombre: "Frenesí",
            categoria: "Básica",
            icono: "hab_2005714594",
            etiquetas: ["Básica", "Doble empuñadura", "Marcial"],
            coste: ["Generación de furia: 7", "Probabilidad de golpe de suerte: 30%"],
            descripcion: "Desatas un rápido aluvión de impactos que inflige **3.482 [70%]** de daño por cada par de golpes.\nSi Frenesí golpea a un enemigo, aumenta su velocidad de lanzamiento un **10% [+]** durante **3** s, hasta un máximo de un **50% [+]**.",
            siguiente: "Daño **3.830 [77,0%]**",
            requisito: "Requiere armas de doble empuñadura",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Lanzamiento", descripcion: "Frenesí se vuelve un ataque a distancia que atraviesa a los enemigos e inflige **6.093 de daño**.\n\nCon el máximo de acumulaciones, Frenesí tiene un **50%** de probabilidad de que la metralla de hierro rebote para infligir **2.960 de daño** y **1.741 de daño** de sangrado durante **5 s**.", icono: "mej_frenesi_1"),
                MejoraHabilidad(nombre: "Ráfaga", descripcion: "Frenesí se acumula **5** veces más y obtienes vesania durante **5 s** mientras tengas el máximo de acumulaciones.", icono: "mej_frenesi_2"),
                MejoraHabilidad(nombre: "Incontenible", descripcion: "Mientras tengas el máximo de acumulaciones de Frenesí eres incontenible.", icono: "mej_frenesi_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Iracundo", descripcion: "Ahora Frenesí inflige daño de fuego.\n\nGolpe de suerte: Frenesí tiene hasta un **100%** de probabilidad de provocar una explosión ígnea que inflige **8.705 de daño** de quemadura durante **5 s**.", icono: "mej_frenesi_3"),
                MejoraHabilidad(nombre: "Acumulaciones de Frenesí", descripcion: "Frenesí se acumula **2** veces más.", icono: "mej_frenesi_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Frenesí genera **2 de furia** adicional.", icono: "mej_frenesi_5"),
                MejoraHabilidad(nombre: "Ferocidad", descripcion: "Cada acumulación de Frenesí obtenida también otorga una acumulación de Ferocidad.", icono: "mej_frenesi_6")
            ]
        ),
        HabilidadArbol(
            slug: "porrazo",
            nombre: "Porrazo",
            categoria: "Básica",
            icono: "hab_3273897890",
            etiquetas: ["Básica", "Contundente", "Marcial"],
            coste: ["Generación de furia: 15", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Aporreas al enemigo con tu arma e infliges **4.477 [90%]** de daño.\nDespués de aporrear a los enemigos [**2** veces, tu próximo Porrazo machacará y aturdirá a los enemigos durante **1,5** s.",
            siguiente: "Daño 4.924 [99,0%]",
            requisito: "Requiere un arma contundente",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Golpes violentos", descripcion: "Cada Porrazo tiene un **25%** independiente de probabilidad de apalear.", icono: "mej_porrazo_1"),
                MejoraHabilidad(nombre: "Explosión atómica", descripcion: "Apalear a un enemigo con Porrazo provoca una explosión ardiente que inflige **5.596 de daño** de fuego.", icono: "mej_porrazo_2"),
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Apalear con Porrazo genera **10 de furia** adicional.", icono: "mej_porrazo_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Pugilista", descripcion: "Apalear a un enemigo con Porrazo tiene un **100%** de probabilidad de ejecutar un golpe crítico, y los enemigos apaleados se vuelven vulnerables durante **4 s**.", icono: "mej_porrazo_3"),
                MejoraHabilidad(nombre: "Resolución", descripcion: "Golpear con Porrazo otorga **1** acumulación de Resolución.", icono: "mej_porrazo_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Apalear", descripcion: "Reduce el umbral de Apalear de Porrazo en **2.**", icono: "mej_porrazo_5"),
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Golpear con Porrazo otorga **1** acumulación de arrollamiento.", icono: "mej_porrazo_6")
            ]
        ),
        HabilidadArbol(
            slug: "ataque-doble",
            nombre: "Ataque doble",
            categoria: "Principal",
            icono: "hab_2619464679",
            etiquetas: ["Principal", "Doble empuñadura", "Marcial", "Ataque doble"],
            coste: ["Coste de furia: 20", "Probabilidad de golpe de suerte: 30%"],
            descripcion: "Atacas con tus armas desde direcciones opuestas, lo que inflige **7.461 [150%]** de daño con cada arma. Los enemigos situados en el centro sufren daño de ambas.",
            siguiente: "Daño **8.207 [165%]**",
            requisito: "Requiere armas de doble empuñadura",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Remolino", descripcion: "El barrido inicial también genera **1** Tolvanera que inflige **5.596 de daño**. El barrido posterior genera **2.**", icono: "mej_ataque_doble_1"),
                MejoraHabilidad(nombre: "Aluvión", descripcion: "Cada ataque también golpea **1** vez más para infligir **5.596 de daño**, y **2** veces adicionales mientras tengas vesania.", icono: "mej_ataque_doble_2"),
                MejoraHabilidad(nombre: "Aumento de daño", descripcion: "Aumenta el daño de esta habilidad un **2%** por enemigo golpeado durante **2 s**, todas las acumulaciones expiran a la vez y la duración no se puede reiniciar.", icono: "mej_ataque_doble_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Picadillo", descripcion: "El tamaño del barrido aumenta un **100%**. Los enemigos atrapados en el borde exterior de tus barridos sufren un golpe adicional de **8.953 de daño**.\n\nEstos golpes adicionales otorgan a esta habilidad un **5%** más de velocidad de lanzamiento durante **4 s**, que se puede acumular hasta **8** veces.", icono: "mej_ataque_doble_3"),
                MejoraHabilidad(nombre: "Fortificación", descripcion: "Fortifica un **1%** de tu vida máxima por cada enemigo golpeado con ambas armas.", icono: "mej_ataque_doble_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Probabilidad de golpear dos veces", descripcion: "Obtiene un **20%** de probabilidad de golpear dos veces.", icono: "mej_ataque_doble_5"),
                MejoraHabilidad(nombre: "Reducción de coste de furia", descripcion: "Reduce el coste de furia de tu siguiente Ataque doble en **2** por golpe y una vez por arma.", icono: "mej_ataque_doble_6")
            ]
        ),
        HabilidadArbol(
            slug: "ataque-tectonico",
            nombre: "Ataque tectónico",
            categoria: "Principal",
            icono: "hab_3659035354",
            etiquetas: ["Principal", "Marcial", "Ataque tectónico"],
            coste: ["Coste de furia: 35", "Probabilidad de golpe de suerte: 30%"],
            descripcion: "Desgarras el suelo con tu arma y lanzas escombros hacia adelante, lo que inflige **9.948 [200%]** de daño.",
            siguiente: "Daño **10.943 [220%]**",
            requisito: "Requiere un arma de dos manos",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Supresión", descripcion: "Ataque tectónico inflige un **75%** más de daño. Esta área aumenta en función del alcance de lanzamiento, pero el bonus de daño se reduce.", icono: "mej_ataque_tectonico_1"),
                MejoraHabilidad(nombre: "Estallido férreo", descripcion: "Ataque tectónico lanza metralla de hierro para infligir **1.865 de daño** y **7.461 de daño** de sangrado durante **5 s**.", icono: "mej_ataque_tectonico_2"),
                MejoraHabilidad(nombre: "Lanzamiento sin coste", descripcion: "Por cada **100 de furia** que gastes, lanzar tu siguiente Ataque tectónico no cuesta nada. Se acumula hasta **300 de furia** total.", icono: "mej_ataque_tectonico_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Descubrimiento", descripcion: "Ataque tectónico prende el suelo, lo que quema a los enemigos y les inflige **7.461** más de daño durante **4 s**.\n\nAtaque tectónico ahora inflige daño de fuego.", icono: "mej_ataque_tectonico_3"),
                MejoraHabilidad(nombre: "Aumento de daño", descripcion: "Ataque tectónico inflige un **30%** más de daño a los **5** primeros enemigos golpeados.", icono: "mej_ataque_tectonico_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Reducción de coste de furia", descripcion: "El coste de furia de Ataque tectónico se reduce a **28 de furia**.", icono: "mej_ataque_tectonico_5"),
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Ataque tectónico consume **1** acumulación de arrollamiento para aumentar su tamaño un **20%** y su daño un **20%**.", icono: "mej_ataque_tectonico_6")
            ]
        ),
        HabilidadArbol(
            slug: "hender",
            nombre: "Hender",
            categoria: "Principal",
            icono: "hab_2613017133",
            etiquetas: ["Principal", "Cortante", "Marcial"],
            coste: ["Coste de furia: 30", "Probabilidad de golpe de suerte: 33%"],
            descripcion: "Asestas un tajo a los enemigos frente a ti para infligir **1.244 [25%]** de daño y aplicar **6.715 [135%]** de daño de sangrado durante **5** s.",
            siguiente: "Daño del impacto **1.368 [27,5%]** · Daño de sangrado **7.388 [151%]**",
            requisito: "Requiere un arma cortante",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Calcinante", descripcion: "Hender ahora inflige daño de fuego.\n\nCada tajo genera una ola ígnea que inflige **2.176 de daño** y **9.401 de daño** de quemadura adicional durante **5 s**.", icono: "mej_hender_1"),
                MejoraHabilidad(nombre: "Juramento de sangre", descripcion: "Los enemigos que mueran por sangrado a causa de Hender aplican **2 acumulaciones** de Hender a los enemigos cercanos.", icono: "mej_hender_2"),
                MejoraHabilidad(nombre: "Bonus de daño por vulnerabilidad", descripcion: "Hender inflige un **20%** más de daño a enemigos vulnerables.", icono: "mej_hender_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Sacudida", descripcion: "El tamaño de Hender aumenta un **40%** y obtiene un **40%** de daño aumentado. Los tajos consecutivos de Hender aumentan su tamaño un **20%** más, hasta un máximo del **60%**, mientras no dejes de atacar.", icono: "mej_hender_3"),
                MejoraHabilidad(nombre: "Velocidad de lanzamiento", descripcion: "Hender obtiene un **20%** más de velocidad de lanzamiento.", icono: "mej_hender_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Curación", descripcion: "Te curas un **1%** de tu vida máxima por segundo por cada enemigo que sufra el sangrado de Hender.", icono: "mej_hender_5"),
                MejoraHabilidad(nombre: "Bonus de daño a enemigos en movimiento", descripcion: "Hender inflige un **25%** más de daño a los enemigos en movimiento.", icono: "mej_hender_6")
            ]
        ),
        HabilidadArbol(
            slug: "martillo-de-los-ancestros",
            nombre: "Martillo de los Ancestros",
            categoria: "Principal",
            icono: "hab_1247211689",
            etiquetas: ["Principal", "Contundente", "Marcial"],
            coste: ["Coste de furia: 30", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Tu martillo golpea con la furia de los Ancestros e inflige **8.705 [175%]** de daño en una zona concentrada.",
            siguiente: "Daño **9.575 [193%]**",
            requisito: "Requiere un arma contundente de dos manos",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Explosión", descripcion: "Martillo de los Ancestros provoca una sacudida expansiva e inflige **13.927 de daño**.", icono: "mej_martillo_de_los_ancestros_1"),
                MejoraHabilidad(nombre: "Fisura", descripcion: "Martillo de los Ancestros forma una línea sísmica que inflige **13.927** y ralentiza un **80%** a los enemigos golpeados durante **4 s**.", icono: "mej_martillo_de_los_ancestros_2"),
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Martillo de los Ancestros inflige un **20%** más de daño si tienes arrollamiento.", icono: "mej_martillo_de_los_ancestros_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Ancestral", descripcion: "Ahora Martillo de los Ancestros inflige daño de fuego.\n\nLanzar Martillo de los Ancestros invoca **2** Ancestros que martillean la misma zona para infligir **3.308 de daño** cada uno. Si golpea a enemigos que estén quemándose, Martillo de los Ancestros explota e inflige **870 de daño**.", icono: "mej_martillo_de_los_ancestros_3"),
                MejoraHabilidad(nombre: "Golpe crítico", descripcion: "Martillo de los Ancestros obtiene un **2%** más de probabilidad de golpe crítico por cada **20 de furia** máxima que tengas, hasta un **20%** de probabilidad de golpe crítico con **200 de furia** máxima.\n\nBonus actual: **0%** más de probabilidad de golpe crítico.", icono: "mej_martillo_de_los_ancestros_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de tamaño y daño", descripcion: "Martillo de los Ancestros obtiene un **25%** más de tamaño y un **20%** más de daño.", icono: "mej_martillo_de_los_ancestros_5"),
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Obtienes un **3%** más de generación de furia durante **5 s** por cada enemigo al que inflijas daño con Martillo de los Ancestros, hasta un **30%**.", icono: "mej_martillo_de_los_ancestros_6")
            ]
        ),
        HabilidadArbol(
            slug: "torbellino",
            nombre: "Torbellino",
            categoria: "Principal",
            icono: "hab_3374508764",
            etiquetas: ["Principal", "Canalizada", "Torbellino", "Marcial"],
            coste: ["Coste de furia: 6,5 por segundo", "Probabilidad de golpe de suerte: 20%"],
            descripcion: "Atacas rápidamente a los enemigos cercanos y les infliges **3.556 [71,5%]** de daño.",
            siguiente: "Daño **3.912 [78,7%]**",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Pulverización", descripcion: "Torbellino también explota para infligir **889 de daño** de fuego y **2.487 de daño** de quemadura durante **5 s**.\n\nTorbellino ahora inflige daño de fuego.", icono: "mejora_torb_1"),
                MejoraHabilidad(nombre: "Tornado", descripcion: "Torbellino también crea **2** tolvaneras, cada una de las cuales inflige **3.078 de daño**.", icono: "mejora_torb_2"),
                MejoraHabilidad(nombre: "Enrollamiento", descripcion: "Atacar con otra habilidad otorga **4 acumulaciones** de carga, hasta un máximo de **20,** pero decae con el tiempo. Tu Torbellino inflige un **1%** más de daño y obtiene un **1%** de velocidad de movimiento por acumulación.\n\nMientras Torbellino tenga cargas, lanza metralla de hierro a los enemigos cercanos para infligir **821 de daño** y **684 de daño** de sangrado durante **5 s**.", icono: "mejora_torb_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Los golpes críticos de Torbellino debilitan a los enemigos durante **4 s**.", icono: "mejora_torb_3"),
                MejoraHabilidad(nombre: "Bonus de daño de canalización", descripcion: "Canalizar Torbellino hace que inflija un **1%** más de daño cada vez que golpea a un enemigo. Se acumula hasta **25** veces.", icono: "mejora_torb_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de daño de coste", descripcion: "Torbellino inflige un **40%** más de daño y cuesta **10** más de furia.", icono: "mejora_torb_5"),
                MejoraHabilidad(nombre: "Velocidad de movimiento", descripcion: "Obtienes un **12%** más de velocidad de movimiento mientras usas Torbellino.", icono: "mejora_torb_6")
            ]
        ),
        HabilidadArbol(
            slug: "grito-alentador",
            nombre: "Grito alentador",
            categoria: "Defensiva",
            icono: "hab_3371846932",
            etiquetas: ["Defensiva", "Grito", "Combate"],
            coste: ["Coste de furia: 35"],
            descripcion: "Profieres un grito alentador que aumenta tu velocidad de movimiento un **20% [x]** durante **4,0** s.\nLos aliados cercanos obtienen la mitad de los efectos de Grito alentador.",
            siguiente: "Bonus de velocidad de movimiento **21% [x]**",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Atronador", descripcion: "Grito alentador aumenta la generación de recursos un **40%** y la velocidad de movimiento en un **10%** adicional.", icono: "mej_grito_alentador_1"),
                MejoraHabilidad(nombre: "Madawc", descripcion: "El coste de furia de Grito alentador se reduce en **10** y ahora invoca Madawc para levantar el suelo e infligir **4.974 de daño**.", icono: "mej_grito_alentador_2"),
                MejoraHabilidad(nombre: "Potencia", descripcion: "La eficacia de Grito alentador aumenta un **20%** y un **5%** más por cada aliado afectado, hasta un máximo de un **20%**.", icono: "mej_grito_alentador_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "El mundo", descripcion: "Grito alentador atonta y ralentiza un **61%** a todos los enemigos y sus proyectiles durante **4 s**.\n\nGrito alentador también otorga velocidad de ataque en vez de velocidad de movimiento, y su coste de furia se sustituye por un tiempo de reutilización de **25 s**.", icono: "mej_grito_alentador_3"),
                MejoraHabilidad(nombre: "Bonus de duración", descripcion: "La duración de Grito alentador aumenta en **7 s**.", icono: "mej_grito_alentador_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Fortificación", descripcion: "Grito alentador fortifica un **15%** de tu vida máxima al lanzarlo.", icono: "mej_grito_alentador_5"),
                MejoraHabilidad(nombre: "Obtención de furia", descripcion: "Por cada **3** metro recorrido mientras Grito alentador está activo, recuperas **2** del recurso primario para ti y la mitad para los aliados cercanos.", icono: "mej_grito_alentador_6")
            ]
        ),
        HabilidadArbol(
            slug: "grito-desafiante",
            nombre: "Grito desafiante",
            categoria: "Defensiva",
            icono: "hab_342940147",
            etiquetas: ["Defensiva", "Grito", "Combate"],
            coste: ["Tiempo de reutilización: 25 s"],
            descripcion: "Provocas a los enemigos cercanos y obtienes un **20,0%** de reducción de daño durante **8,0** s.",
            siguiente: "",
            requisito: "",
            tipo: "",
            variantes: [
                MejoraHabilidad(nombre: "Talic", descripcion: "Grito desafiante invoca a Talic para girar formando un torbellino que ataca rápidamente a los enemigos y les inflige **3.979 de daño**.", icono: "mej_grito_desafiante_1"),
                MejoraHabilidad(nombre: "Berreo", descripcion: "Grito desafiante otorga un **20%** de reducción de daño adicional que se reduce mientras dura.", icono: "mej_grito_desafiante_2"),
                MejoraHabilidad(nombre: "Bonus de duración", descripcion: "La duración de Grito desafiante aumenta **2 s**.", icono: "mej_grito_desafiante_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Iracundo", descripcion: "Grito desafiante hace arder de rabia a los enemigos, lo que les inflige **7.461 de daño** de quemadura durante **2 s**.\n\nGrito desafiante ya no te proporciona reducción de daño. En su lugar, obtienes un **20%** más de daño contra enemigos que estén quemándose.", icono: "mej_grito_desafiante_3"),
                MejoraHabilidad(nombre: "Bonus de daño", descripcion: "Los primeros **5** enemigos provocados por Grito desafiante sufren un **20%** más de tu daño.", icono: "mej_grito_desafiante_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Sufrir daño con Grito desafiante activo genera **3** furia.", icono: "mej_grito_desafiante_5"),
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Grito desafiante debilita a los enemigos.", icono: "mej_grito_desafiante_6")
            ]
        ),
        HabilidadArbol(
            slug: "piel-ferrea",
            nombre: "Piel férrea",
            categoria: "Defensiva",
            icono: "hab_3502666833",
            etiquetas: ["Defensiva", "Barrera", "Combate", "Piel férrea"],
            coste: ["Tiempo de reutilización: 14 s"],
            descripcion: "Te fortaleces durante **3** s, lo que aumenta tu vida máxima un **10%** y obtienes una barrera que absorbe un daño equivalente al **60,0%** de tu vida máxima.",
            siguiente: "Potencia de barrera **62,4%**",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Aguante", descripcion: "Piel férrea ya no proporciona una barrera, pero tu vida no puede bajar de **1** mientras dure y te curas un **15,0%** de vida cuando el efecto de Piel férrea termina.", icono: "mej_piel_ferrea_1"),
                MejoraHabilidad(nombre: "Juggernaut", descripcion: "Piel férrea también te vuelve imparable y repeles a los enemigos a los que golpeas.", icono: "mej_piel_ferrea_2"),
                MejoraHabilidad(nombre: "Vida máxima", descripcion: "La vida máxima que se obtiene por Piel férrea aumenta a un **15%**.", icono: "mej_piel_ferrea_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Represalia", descripcion: "Piel férrea ya no proporciona una barrera. En su lugar, reflejas metralla de hierro cuando te atacan para infligir **249 de daño** y **2.487 de daño** de sangrado durante **5 s**.\n\nLa duración de Piel férrea se triplica.", icono: "mej_piel_ferrea_3"),
                MejoraHabilidad(nombre: "Velocidad de movimiento", descripcion: "Piel férrea aumenta un **15%** tu velocidad de movimiento.", icono: "mej_piel_ferrea_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Los enemigos que te ataquen mientras Piel férrea esté activa se debilitan durante **3 s**.", icono: "mej_piel_ferrea_5"),
                MejoraHabilidad(nombre: "Resolución", descripcion: "Piel férrea otorga **2 acumulaciones** de Resolución al lanzarla.", icono: "mej_piel_ferrea_6")
            ]
        ),
        HabilidadArbol(
            slug: "pisoton",
            nombre: "Pisotón",
            categoria: "Defensiva",
            icono: "hab_3066605190",
            etiquetas: ["Defensiva", "Combate", "Pisotón"],
            coste: ["Generación de furia: 20", "Tiempo de reutilización: 16 s", "Probabilidad de golpe de suerte: 33%"],
            descripcion: "Golpeas el suelo para infligir **2.487 [50%]** de daño y aturdir a los enemigos cercanos durante **3** s.",
            siguiente: "Daño **3.109 [62,5%]**",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Sísmico", descripcion: "Pisotón ya no aturde. En su lugar, crea un Terremoto que inflige **7.461 de daño** y ralentiza a los enemigos un **75%**.", icono: "mej_pisoton_1"),
                MejoraHabilidad(nombre: "Terreno aplastador", descripcion: "Lanzar Pisotón también provoca que tus pasos dejen ecos de Pisotones adicionales que infligen **622 de daño** mientras te desplazas durante **3 s**.", icono: "mej_pisoton_2"),
                MejoraHabilidad(nombre: "Bonus de daño", descripcion: "Pisotón inflige un **20%** más de daño.", icono: "mej_pisoton_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Brecha", descripcion: "Pisotón se convierte en una habilidad de refriega que inflige daño de fuego.\n\nPisotón ya no aturde ni golpea el suelo de alrededor. En lugar de eso, fractura el suelo frente a ti, lo que inflige **7.461 de daño**. Los enemigos en llamas sufren un **20%** más de daño.", icono: "mej_pisoton_3"),
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Aumenta la furia generada por Pisotón a **30.**", icono: "mej_pisoton_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Cargas adicionales", descripcion: "Pisotón obtiene **2** cargas adicionales.", icono: "mej_pisoton_5"),
                MejoraHabilidad(nombre: "Bonus de tamaño", descripcion: "Pisotón aumenta su tamaño un **20%**.", icono: "mej_pisoton_6")
            ]
        ),
        HabilidadArbol(
            slug: "carga",
            nombre: "Carga",
            categoria: "Refriega",
            icono: "hab_3012430126",
            etiquetas: ["Refriega", "Movilidad", "Marcial"],
            coste: ["Generación de furia: 5 por enemigo golpeado", "Tiempo de reutilización: 17 s", "Probabilidad de golpe de suerte: 100%"],
            descripcion: "Corres hacia delante para empujar a los enemigos y atacar. Inflige **8.953 [180%]** de daño y repele a los enemigos.",
            siguiente: "Daño 9.849 [198%]",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Falange", descripcion: "Carga invoca **2** Ancestros que cargarán contigo y atacarán para infligir **3.357 de daño**.", icono: "mej_carga_1"),
                MejoraHabilidad(nombre: "Asalto inclemente", descripcion: "Carga obtiene **3** cargas, que se recuperan transcurrido el tiempo de reutilización.", icono: "mej_carga_2"),
                MejoraHabilidad(nombre: "Bonus de daño de enemigo", descripcion: "Carga inflige un **5%** más de daño por enemigo empujado, hasta un **20%**.", icono: "mej_carga_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Ariete", descripcion: "Carga ahora inflige daño de fuego.\n\nEn vez de golpear con el arma, chocar con los enemigos inflige **3.134 de daño** de fuego y los aturde durante **3 s**. Además, dejas un rastro de llamas que inflige **6.267 de daño** de quemadura durante **3 s**.", icono: "mej_carga_3"),
                MejoraHabilidad(nombre: "Imparable", descripcion: "Eres imparable durante la carga.", icono: "mej_carga_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de daño a distancia", descripcion: "Carga inflige hasta un **22%** más de daño según la distancia recorrida.", icono: "mej_carga_5"),
                MejoraHabilidad(nombre: "Reducción de tiempo de reutilización", descripcion: "El tiempo de reutilización de Carga se reduce **1 s** por cada enemigo golpeado, hasta **3.**", icono: "mej_carga_6")
            ]
        ),
        HabilidadArbol(
            slug: "grito-de-guerra",
            nombre: "Grito de guerra",
            categoria: "Refriega",
            icono: "hab_122135420",
            etiquetas: ["Refriega", "Grito", "Combate"],
            coste: ["Tiempo de reutilización: 25 s"],
            descripcion: "Profieres un poderoso grito de guerra que aumenta el daño que infliges un **7,5% [x]** durante **4,0** s.\nLos aliados cercanos obtienen la mitad de los efectos de Grito de guerra.",
            siguiente: "",
            requisito: "",
            tipo: "",
            variantes: [
                MejoraHabilidad(nombre: "Rugido poderoso", descripcion: "El bonus de daño de Grito de guerra aumenta un **20%** y los aliados reciben todo su efecto. También obtienes vesania durante **4 s**.", icono: "mej_grito_de_guerra_1"),
                MejoraHabilidad(nombre: "Korlic", descripcion: "Grito de guerra invoca Korlic para saltar sobre los enemigos e infligir **5.471 de daño**.", icono: "mej_grito_de_guerra_2"),
                MejoraHabilidad(nombre: "Vulnerabilidad", descripcion: "Grito de guerra vuelve vulnerables a los enemigos durante **4 s**.", icono: "mej_grito_de_guerra_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "El grito", descripcion: "Grito de guerra aterroriza a los enemigos y los hace temblar de miedo. Obtienes un **0,300%** más de daño por cada enemigo amedrentado, hasta un máximo de un **3,000%**", icono: "mej_grito_de_guerra_3"),
                MejoraHabilidad(nombre: "Ferocidad", descripcion: "Grito de guerra otorga **2 acumulaciones** de Ferocidad.", icono: "mej_grito_de_guerra_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Ralentización", descripcion: "Grito de guerra ralentiza un **20%** a los enemigos cercanos durante **4 s**.", icono: "mej_grito_de_guerra_5"),
                MejoraHabilidad(nombre: "Aumento de duración", descripcion: "La duración de Grito de guerra aumenta en **6 s**.", icono: "mej_grito_de_guerra_6")
            ]
        ),
        HabilidadArbol(
            slug: "patada",
            nombre: "Patada",
            categoria: "Refriega",
            icono: "hab_2306423942",
            etiquetas: ["Refriega", "Combate"],
            coste: [],
            descripcion: "Cargas: 2\nTiempo de reutilización de las cargas: 9 s\nProbabilidad de golpe de suerte:40%\nDas una potente patada que inflige **4.974 [100%]** de daño y repele a los enemigos frente a ti. Los enemigos repelidos contra el terreno sufren **2.487 [50%]** de daño más y quedan aturdidos durante **3** s.",
            siguiente: "Daño **5.471 [110%]**",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Carmesí", descripcion: "Patada ahora inflige **1.244 de daño** de fuego y **1.244 de daño** de quemadura durante **4 s**. Los enemigos que están quemándose explotan al morir o al chocar contra un muro e infligen **3.731 de daño**.", icono: "mej_patada_1"),
                MejoraHabilidad(nombre: "Poder", descripcion: "En lugar de repeler a los enemigos, Patada se convierte en una habilidad principal que cuesta **30 de furia** e inflige **4.974 de daño**, que aumenta un **0,5%** en función de tu furia máxima, hasta un máximo de **150 de furia**.", icono: "mej_patada_2"),
                MejoraHabilidad(nombre: "Reducción de tiempo de reutilización", descripcion: "Patear a un enemigo reduce el tiempo de reutilización de tus habilidades de movilidad en **2 s**.", icono: "mej_patada_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Locura", descripcion: "Corres hacia el enemigo y le propinas una potente patada que inflige **8.705** y derriba a los enemigos durante **4 s**.\n\nPatada también es una habilidad de movilidad.", icono: "mej_patada_3"),
                MejoraHabilidad(nombre: "Aumento de daño", descripcion: "Moverse aumenta el daño de Patada hasta un **20%**.", icono: "mej_patada_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Vulnerable", descripcion: "Patada vuelve vulnerables a los enemigos durante **4 s**.", icono: "mej_patada_5"),
                MejoraHabilidad(nombre: "Colisión", descripcion: "Los enemigos golpeados con Patada infligen **995de daño** a los enemigos con los que chocan. Además, Patada destruye ciertos objetos de los afijos de enemigos de élite.", icono: "mej_patada_6")
            ]
        ),
        HabilidadArbol(
            slug: "salto-ofensivo",
            nombre: "Salto ofensivo",
            categoria: "Refriega",
            icono: "hab_3439158182",
            etiquetas: ["Refriega", "Movilidad", "Marcial", "Salto ofensivo"],
            coste: ["Generación de furia: 15", "Tiempo de reutilización: 17 s", "Probabilidad de golpe de suerte: 66%"],
            descripcion: "Saltas hacia delante y golpeas el suelo, lo que inflige **2.736 [55%]** de daño y ralentiza un **70%** a los enemigos durante **3** s.",
            siguiente: "Daño 3.009 [60,5%]",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Muerte desde el cielo", descripcion: "El tamaño y el daño de Salto ofensivo aumentan cuanto más lejos saltes, hasta un máximo de un **30%** de tamaño adicional y **4.787 de daño**.", icono: "mej_salto_ofensivo_1"),
                MejoraHabilidad(nombre: "Sacudetierra", descripcion: "Salto ofensivo inflige **957 de daño** y puede volver a lanzarse **2 s** antes de que empiece el tiempo de reutilización.\n\nAl caer, crea un terremoto que inflige **3.830 de daño** físico durante **4 s**.", icono: "mej_salto_ofensivo_2"),
                MejoraHabilidad(nombre: "Bonus de daño y control de masas", descripcion: "Salto ofensivo inflige un **20%** más de daño y derriba a los enemigos durante **1 s**.", icono: "mej_salto_ofensivo_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Pogo", descripcion: "Salto ofensivo invoca **3** Ancestros que saltan hacia un enemigo aleatorio e infligen **684 de daño**.", icono: "mej_salto_ofensivo_3"),
                MejoraHabilidad(nombre: "Bonus de arsenal", descripcion: "Salto ofensivo otorga un bonus en función de la selección del arsenal\nDoble empuñadura: **2 s** de vesania\nArmas contundentes: **1** acumulación de arrollamiento\nArmas cortantes: **1** acumulación de Ferocidad", icono: "mej_salto_ofensivo_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Salto ofensivo ahora genera **20 de furia**.", icono: "mej_salto_ofensivo_5"),
                MejoraHabilidad(nombre: "Atraer", descripcion: "Salto ofensivo ahora atrae a los enemigos al aterrizar.", icono: "mej_salto_ofensivo_6")
            ]
        ),
        HabilidadArbol(
            slug: "golpe-mortal",
            nombre: "Golpe mortal",
            categoria: "Dominio de las armas",
            icono: "hab_875227900",
            etiquetas: ["Dominio de las armas", "Marcial"],
            coste: ["Tiempo de reutilización: 15 s", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Intentas asestar un golpe letal que inflige **14.922 [300%]** de daño a los enemigos frente a ti.\nSi matas a un enemigo, se reinicia su tiempo de reutilización.",
            siguiente: "Daño 16.414 [330%]",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Secuencial", descripcion: "El tiempo de reutilización de Golpe mortal se reduce a **3 s**.\n\nGolpear a los enemigos con Golpe mortal aumenta el daño de los lanzamientos posteriores un **25%** por cada enemigo golpeado hasta un máximo del **75%**. Las muertes reinician este bonus.", icono: "mej_golpe_mortal_1"),
                MejoraHabilidad(nombre: "Estallido sónico", descripcion: "Golpe mortal crea una onda de choque que inflige **26.114 de daño**.", icono: "mej_golpe_mortal_2"),
                MejoraHabilidad(nombre: "Cargas", descripcion: "Golpe mortal tiene **2** cargas.", icono: "mej_golpe_mortal_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Explosión", descripcion: "Ahora, Golpe mortal inflige daño de fuego y **11.192 de daño** de quemadura adicional durante **5 s**.\n\nLos enemigos que mueren por Golpe mortal mientras están ardiendo o por la quemadura de Golpe mortal activan una explosión flamígera que inflige **1.492 de daño** a los enemigos cercanos.", icono: "mej_golpe_mortal_3"),
                MejoraHabilidad(nombre: "Ejecución", descripcion: "Los enemigos a los que infliges Golpe mortal pueden ser ejecutados por cualquiera de tus ataques durante los próximos **2 s**, lo que reinicia el tiempo de reutilización de Golpe mortal si la Ejecución se consuma.", icono: "mej_golpe_mortal_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Golpe mortal otorga **1** acumulación de arrollamiento al matar a un enemigo.", icono: "mej_golpe_mortal_5"),
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Matar a un enemigo con Golpe mortal restaura un **100%** de tu furia.", icono: "mej_golpe_mortal_6")
            ]
        ),
        HabilidadArbol(
            slug: "lanzamiento-poderoso",
            nombre: "Lanzamiento poderoso",
            categoria: "Dominio de las armas",
            icono: "hab_828581405",
            etiquetas: ["Dominio de las armas", "Marcial"],
            coste: ["Tiempo de reutilización: 12 s", "Probabilidad de golpe de suerte: 15%"],
            descripcion: "Arrojas tu arma, que inflige **10.445 [210%]** de daño al impactar y se clava en el suelo. Mientras está en el suelo, el arma emite pulsos que infligen **4.974 [100%]** de daño cada segundo durante **4,0** s.",
            siguiente: "Daño del impacto **11.490 [231%]** Daño de los pulsos **5.471 [110%]**",
            requisito: "Requiere cualquier arma del arsenal completa",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Repuestos", descripcion: "Lanzamiento poderoso lanza otras **2** armas, inflige **6.790 de daño** al impactar y causa **3.233 de daño** por palpitación.", icono: "mej_lanzamiento_poderoso_1"),
                MejoraHabilidad(nombre: "Velocidad punta", descripcion: "Cambiar de arma cerca de las armas lanzadas de Lanzamiento poderoso crea un pulso adicional que inflige **2.487 de daño**.", icono: "mej_lanzamiento_poderoso_2"),
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Lanzamiento poderoso ahora consume una de tus acumulaciones de arrollamiento para infligir un **20%** más de daño.", icono: "mej_lanzamiento_poderoso_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Poderío máximo", descripcion: "Lanzamiento poderoso ahora es una habilidad definitiva que arroja un arma gigantesca para infligir **26.984 de daño** con un tiempo de reutilización de **6 s**.\n\nEste tiempo de reutilización no se puede reducir mediante reducción de tiempo de reutilización.", icono: "mej_lanzamiento_poderoso_3"),
                MejoraHabilidad(nombre: "Barrera", descripcion: "Lanzamiento poderoso genera una barrera equivalente hasta un **15%** de tu vida máxima durante **6 s**.", icono: "mej_lanzamiento_poderoso_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de tamaño", descripcion: "El radio de daño de Lanzamiento poderoso aumenta un **20%**.", icono: "mej_lanzamiento_poderoso_5"),
                MejoraHabilidad(nombre: "Ferocidad", descripcion: "Otorga **3 acumulaciones** de Ferocidad cada vez que usas Lanzamiento poderoso.", icono: "mej_lanzamiento_poderoso_6")
            ]
        ),
        HabilidadArbol(
            slug: "ruptura",
            nombre: "Ruptura",
            categoria: "Dominio de las armas",
            icono: "hab_3752216763",
            etiquetas: ["Dominio de las armas", "Cortante", "Marcial"],
            coste: ["Tiempo de reutilización: 10 s", "Probabilidad de golpe de suerte: 50%"],
            descripcion: "Ensartas a los enemigos frente a ti y les infliges **995 [20%]** de daño. Después, arrancas tu arma, lo que inflige **8.953 [180%]** de daño de sangrado durante **5** s.",
            siguiente: "Daño **1.094 [22%]** Daño de sangrado **9.849 [198%]**",
            requisito: "Requiere un arma cortante",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Charco de sangre", descripcion: "Ahora Ruptura crea un charco de sangre cuando arrancas tu arma que inflige **2.488 de daño** de sangrado durante **5 s**. Tus aliados y tú obtenéis un **15%** más de velocidad de ataque mientras estéis sobre el charco.", icono: "mej_ruptura_1"),
                MejoraHabilidad(nombre: "Crúor", descripcion: "Ruptura ahora crea una explosión cuando arrancas tu arma, lo que inflige **2.487 de daño** de sangrado durante **5 s**.", icono: "mej_ruptura_2"),
                MejoraHabilidad(nombre: "Curación", descripcion: "Cura un **22%** de tu vida máxima al impactar.", icono: "mej_ruptura_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Todos para uno", descripcion: "Lanzar Ruptura invoca **2** Ancestros que ensartan al objetivo y le infligen **995 de daño**. Luego lanzan un ataque desgarrador que inflige **7.034 de daño** directo en lugar de sangrado.", icono: "mej_ruptura_3"),
                MejoraHabilidad(nombre: "Bonus de tamaño", descripcion: "Aumenta el tamaño de Ruptura un **25%**.", icono: "mej_ruptura_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de daño", descripcion: "Ruptura inflige un **25%** más de daño. Cada enemigo adicional golpeado reduce este bonus un **5%**.", icono: "mej_ruptura_5"),
                MejoraHabilidad(nombre: "Reducción de tiempo de reutilización", descripcion: "Arrancar el arma de los enemigos reduce el tiempo de reutilización de Ruptura en **1 s**.", icono: "mej_ruptura_6")
            ]
        ),
        HabilidadArbol(
            slug: "tenaza-de-acero",
            nombre: "Tenaza de acero",
            categoria: "Dominio de las armas",
            icono: "hab_4239023902",
            etiquetas: ["Dominio de las armas", "Combate", "Tenaza de acero"],
            coste: [],
            descripcion: "Cargas: 2\nTiempo de reutilización de las cargas: 11 s\nProbabilidad de golpe de suerte:25%\nLanzas tres cadenas que infligen **4.974 [100%]** de daño y atraen a los enemigos.",
            siguiente: "Daño 5.471 [110%]",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Látigo de cadena", descripcion: "Tenaza de acero también es una habilidad de refriega que lanza **2** cadenas adicionales que infligen **3.233 de daño**.", icono: "mej_tenaza_de_acero_1"),
                MejoraHabilidad(nombre: "Cadena demoníaca", descripcion: "Tenaza de acero obtiene **2** cargas adicionales y forma **3** tolvaneras que infligen **1.244 de daño**.", icono: "mej_tenaza_de_acero_2"),
                MejoraHabilidad(nombre: "Vulnerable", descripcion: "Tenaza de acero vuelve vulnerables a los enemigos durante **4 s**.", icono: "mej_tenaza_de_acero_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Cadena única", descripcion: "Tenaza de acero se convierte en una habilidad básica sin tiempo de reutilización que genera hasta **15 de furia** en función de las cargas, pero solo lanza una cadena.", icono: "mej_tenaza_de_acero_3"),
                MejoraHabilidad(nombre: "Vesania", descripcion: "Tenaza de acero otorga vesania durante **2 s** al impactar.", icono: "mej_tenaza_de_acero_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Cargas adicionales", descripcion: "Tenaza de acero obtiene **2** cargas.", icono: "mej_tenaza_de_acero_5"),
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Tenaza de acero debilita a los enemigos durante **4 s**.", icono: "mej_tenaza_de_acero_6")
            ]
        ),
        HabilidadArbol(
            slug: "colera-de-berserker",
            nombre: "Cólera de berserker",
            categoria: "Definitiva",
            icono: "hab_185366533",
            etiquetas: ["Definitiva", "Imparable", "Vesania", "Combate"],
            coste: ["Tiempo de reutilización: 90 s"],
            descripcion: "Explotas de rabia, lo que hace que repelas a los enemigos cercanos y obtengas un **30% [x]** más de daño, vesania e imparable durante **10,0** s.",
            siguiente: "",
            requisito: "",
            tipo: "",
            variantes: [
                MejoraHabilidad(nombre: "Matanza máxima", descripcion: "Mientras dura Cólera de berserker, cada **200 de furia** que gastes aumenta su duración **1 s** más, hasta un máximo de **5 s**.", icono: "mej_colera_de_berserker_1"),
                MejoraHabilidad(nombre: "Impacto profundo", descripcion: "Mientras Cólera de berserker esté activa, todos los ataques provocan una explosión ardiente que inflige **3.731 de daño**.", icono: "mej_colera_de_berserker_2"),
                MejoraHabilidad(nombre: "Generación de furia", descripcion: "Mientras dure Cólera de berserker, obtienes un **20%** de velocidad de ataque y tu generación de furia aumenta un **30%**.", icono: "mej_colera_de_berserker_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Pleno rendimiento", descripcion: "Mientras dure Cólera de berserker, obtienes un aura de fuego que inflige **4.974 de daño** y quema para infligir **497 de daño** durante **5 s**. Obtienes un **50%** de todas las resistencias.", icono: "mej_colera_de_berserker_3"),
                MejoraHabilidad(nombre: "Arrollamiento", descripcion: "Cólera de berserker otorga **1** acumulación de arrollamiento por segundo.", icono: "mej_colera_de_berserker_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Bonus de duración", descripcion: "La duración de Cólera de berserker aumenta a **12,0 s**.", icono: "mej_colera_de_berserker_5"),
                MejoraHabilidad(nombre: "Vesania", descripcion: "Mientras dure Cólera de berserker, tu bonus de daño base por vesania se duplica.", icono: "mej_colera_de_berserker_6")
            ]
        ),
        HabilidadArbol(
            slug: "llamada-a-los-ancestros",
            nombre: "Llamada a los Ancestros",
            categoria: "Definitiva",
            icono: "hab_2339910827",
            etiquetas: ["Definitiva", "Ancestral", "Combate", "Llamada a los Ancestros", "Invocación"],
            coste: ["Tiempo de reutilización: 50 s"],
            descripcion: "Invocas a **3** Ancestros para que te ayuden en combate durante **10** s.\nKorlic salta sobre los enemigos, les inflige **6.566 [132%]** de daño y blande frenéticamente sus armas para infligir **2.388 [48%]** de daño por golpe.\nTalic gira como un torbellino y ataca rápidamente para infligir **4.775 [96%]** de daño a los enemigos.\nMadawc levanta el suelo e inflige **5.969 [120%]** de daño.",
            siguiente: "Daño de Salto ofensivo de Korlic **7.222 [145%]** Daño de Frenesí de Korlic **2.626 [52,8%]** Daño de Torbellino de Talic **5.253 [106%]** Daño de Ataque tectónico de Madawc **6.566 [132%]** Tiempo de reutilización **50** s",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "El Elegido", descripcion: "En función de la última arma que usaste, invocas **1** Ancestro de gran poder durante el doble de tiempo.\n\nTu Ancestro obtiene un poder adicional:\nKorlic: Obtienes **10 de furia** cada vez que Korlic inflige daño a un enemigo con su Frenesí.\nTalic: Los enemigos quedan ralentizados un **50%** durante **1 s** cuando les inflige daño con su Torbellino.\nMadawc: **30%** de probabilidad de aturdir a los enemigos durante **3 s** cuando usa Ataque tectónico.", icono: "mej_llamada_a_los_ancestros_1"),
                MejoraHabilidad(nombre: "Potenciados", descripcion: "Los Ancestros están potenciados:\nKorlic crea un terremoto que inflige **4.924 de daño** físico durante **4 s** cuando salta.\nTalic deja tras de sí unas tolvaneras que infligen **3.581 de daño** mientras gira como un torbellino.\nMadawc prende el suelo para quemar a los enemigos e infligirles **1.119** más de daño durante **4 s** cuando lo levanta.", icono: "mej_llamada_a_los_ancestros_2"),
                MejoraHabilidad(nombre: "Bonus de daño y velocidad de ataque", descripcion: "Cuando lanzas Llamada a los Ancestros, obtienes un **5%** de velocidad de ataque y un **5%** más de daño por cada Ancestro invocado durante **6 s**.", icono: "mej_llamada_a_los_ancestros_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Habitante de las tierras altas", descripcion: "Invoca un solo Ancestro permanente. Volver a usar esta habilidad lo sustituye por el siguiente Ancestro.", icono: "mej_llamada_a_los_ancestros_3"),
                MejoraHabilidad(nombre: "Bonus de daño", descripcion: "Los Ancestros invocados por esta habilidad y tú os aumentáis un **7%** el daño mutuamente.", icono: "mej_llamada_a_los_ancestros_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Reducción de daño", descripcion: "Cuando lanzas Llamada a los Ancestros, obtienes un **5%** de reducción de daño por cada Ancestro invocado mientras duren.", icono: "mej_llamada_a_los_ancestros_5"),
                MejoraHabilidad(nombre: "Velocidad de ataque ancestral", descripcion: "Tus Ancestros atacan un **25%** más rápido.", icono: "mej_llamada_a_los_ancestros_6")
            ]
        ),
        HabilidadArbol(
            slug: "voragine-de-hierro",
            nombre: "Vorágine de hierro",
            categoria: "Definitiva",
            icono: "hab_261928592",
            etiquetas: ["Definitiva", "Contundente", "Doble empuñadura", "Marcial", "Vorágine de hierro"],
            coste: ["Tiempo de reutilización: 30 s", "Probabilidad de golpe de suerte: 24%"],
            descripcion: "Activa la habilidad tres veces para acoplar cadenas a cada una de tus armas y ejecutar un ataque:\nPrimero, tu arma contundente de dos manos golpea el suelo para infligir **8.953 [180%]** de daño y aturdir a los enemigos durante **2** s.\nDespués, tu arma cortante de dos manos da un tajo frente a ti para infligir **2.388 [48%]** de daño y **14.326 [288%]** de daño de sangrado durante **5** s.\nPor último, atacas a tu alrededor con tus armas de doble empuñadura para infligir **5.133 [103,2%]** de daño por golpe.",
            siguiente: "Daño con arma contundente **9.849 [198%]** Daño con arma cortante **2.626 [52,8%]** Daño de sangrado con arma cortante **15.758 [316,8%]** Daño con doble empuñadura **5.646 [113,5%]**",
            requisito: "",
            tipo: "Daño físico",
            variantes: [
                MejoraHabilidad(nombre: "Arma dominada", descripcion: "En función de la última arma que hayas usado, ahora Vorágine de hierro también es una habilidad de dominio de una sola arma, y su tiempo de reutilización se reduce a **11 s**.", icono: "mej_voragine_de_hierro_1"),
                MejoraHabilidad(nombre: "Técnica oculta", descripcion: "Ahora Vorágine de hierro tiene **3** cargas y siempre usa el mismo ataque que coincida con la última arma utilizada con un **75%** más de daño.", icono: "mej_voragine_de_hierro_2"),
                MejoraHabilidad(nombre: "Efecto adicional", descripcion: "Cada ataque tiene un efecto adicional:\nLos de armas contundentes de dos manos infligen un **25%** más de daño de golpe crítico.\nLos de armas cortantes de dos manos infligen un **20%** más de daño a enemigos vulnerables.\nLos de doble empuñadura obtienen un **20%** de velocidad de lanzamiento.", icono: "mej_voragine_de_hierro_7", loh: true)
            ],
            modsA: [
                MejoraHabilidad(nombre: "Armagedón", descripcion: "Cada ataque tiene un efecto adicional:\nLas armas contundentes de dos manos crean un terremoto que inflige **3.731 de daño** físico durante **4 s**.\nLas armas cortantes de dos manos disparan metralla de hierro que inflige **373 de daño** y **3.731 de daño** de sangrado durante **5 s**.\nLa doble empuñadura crea tolvaneras que infligen **622 de daño** cada una.", icono: "mej_voragine_de_hierro_3"),
                MejoraHabilidad(nombre: "Reducción de tiempo de reutilización", descripcion: "Los cambios de arma reducen **2 s** el tiempo de reutilización de Vorágine de hierro.", icono: "mej_voragine_de_hierro_4")
            ],
            modsB: [
                MejoraHabilidad(nombre: "Reducción de tiempo de reutilización general", descripcion: "Activar Vorágine de hierro reduce **2 s** todos los demás tiempos de reutilización activos.", icono: "mej_voragine_de_hierro_5"),
                MejoraHabilidad(nombre: "Debilitar", descripcion: "Los enemigos dañados por Vorágine de hierro quedan debilitados durante **4 s**.", icono: "mej_voragine_de_hierro_6")
            ]
        )
    ]
}
