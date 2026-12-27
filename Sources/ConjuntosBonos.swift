import Foundation

/// Bono de un tramo de conjunto de talismán: lo que se suma al daño o el aviso de que no se calcula.
/// Los [x] y [+] salen de los textos en inglés de d4guides.gg (que sí los marcan): con [x] es
/// multiplicador; sin [x], lo que dice «% de daño» se suma como aditivo (va a «Todo el daño»).
struct BonoConjunto {
    enum Tipo { case mult, suma, critico, probCritico, velAtaque, info }
    enum Cond {
        case siempre
        case vesania
        case furia              // 100 o más de furia (casilla «Tengo 100 o más de furia»)
        case elite              // «Daño contra élites» activado en «Qué bonus cuentan»
        case vesaniaElite
        case manual(String)     // lo marcas tú en «En combate»
        case info(String)       // no se calcula: motivo
    }

    let piezas: Int             // se aplica desde este número de piezas…
    var hasta: Int? = nil       // …y deja de aplicarse al llegar a este número (lo sustituye el tramo de 5)
    var tipo: Tipo = .mult
    var valor: Double = 0
    var texto: String = ""
    var cond: Cond = .siempre
    var nota: String? = nil     // se añade al motivo cuando la línea cuenta (✓)

    static func mult(_ piezas: Int, _ valor: Double, _ texto: String, _ cond: Cond = .siempre,
                     hasta: Int? = nil, nota: String? = nil) -> BonoConjunto {
        BonoConjunto(piezas: piezas, hasta: hasta, tipo: .mult, valor: valor, texto: texto, cond: cond, nota: nota)
    }

    static func suma(_ piezas: Int, _ valor: Double, _ texto: String, _ cond: Cond = .siempre,
                     hasta: Int? = nil, nota: String? = nil) -> BonoConjunto {
        BonoConjunto(piezas: piezas, hasta: hasta, tipo: .suma, valor: valor, texto: texto, cond: cond, nota: nota)
    }

    static func critico(_ piezas: Int, _ valor: Double, _ texto: String, _ cond: Cond = .siempre,
                        hasta: Int? = nil, nota: String? = nil) -> BonoConjunto {
        BonoConjunto(piezas: piezas, hasta: hasta, tipo: .critico, valor: valor, texto: texto, cond: cond, nota: nota)
    }

    static func probCritico(_ piezas: Int, _ valor: Double, _ texto: String, _ cond: Cond = .siempre,
                            hasta: Int? = nil, nota: String? = nil) -> BonoConjunto {
        BonoConjunto(piezas: piezas, hasta: hasta, tipo: .probCritico, valor: valor, texto: texto, cond: cond, nota: nota)
    }

    static func info(_ piezas: Int, _ texto: String, _ motivo: String) -> BonoConjunto {
        BonoConjunto(piezas: piezas, tipo: .info, texto: texto, cond: .info(motivo))
    }
}

/// Bonos de los 45 conjuntos de talismán (5 por clase y 5 genéricos) que la app sabe contar en «En combate».
/// Las claves son el nombre inglés normalizado (`ConjuntoTalisman.clave`). Lo que depende de algo que la
/// app no puede saber (armadura, barrera, bloqueo, acumulaciones…) va como casilla manual o como línea «≡».
enum ConjuntosBonos {
    typealias B = BonoConjunto

    /// Clave de la casilla manual de un bono (se guarda en `DatosDano.legendariosCumplidos`).
    static func clave(_ conjunto: ConjuntoTalisman, _ condicion: String) -> String {
        "set:" + ConjuntosTalisman.canonica(conjunto.nombreEn) + ":" + ConjuntosTalisman.canonica(condicion)
    }

    /// Bonos de un conjunto (vacío si no tiene ninguno).
    static func bonos(_ conjunto: ConjuntoTalisman) -> [BonoConjunto] { tabla[conjunto.clave] ?? [] }

    private static let tabla: [String: [B]] = [
        // MARK: Bárbaro
        "sescheron's fury": [
            .mult(2, 80, "+80%[x] a Colosal (con 100 o más de furia)", .furia, hasta: 5,
                  nota: "pierdes un 25% de velocidad de lanzamiento y ganas un 20% de tamaño"),
            .info(3, "+10 de furia al recibir golpes y +40% de vida máxima", "defensa y furia: no cambia el daño"),
            .mult(5, 500, "+500%[x] a Colosal (con 100 o más de furia)", .furia),
        ],
        "berserker's crucible": [
            .info(2, "+50% al bonus de daño de vesania y +20% de velocidad de lanzamiento",
                  "el +50% al bonus de daño de vesania ya va en la línea de Vesania (cuando está activa); la velocidad de lanzamiento no entra en el daño"),
            .info(3, "30% de reducción de daño en vesania", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] de daño (tras 5 s en vesania)", .vesania,
                  nota: "a los 10 s: +10 de furia por segundo y 10% de reducción de tiempo de reutilización; a los 20 s: un grito aleatorio cada 5 s (no se calcula)"),
            .mult(5, 10, "+10%[x] a élites (tras 60 s en vesania)", .vesaniaElite),
        ],
        "arms of arreat": [
            .mult(2, 100, "+100%[x] con habilidades que cambian de arma", .manual("la habilidad cambia de arma"),
                  nota: "-5 s a los tiempos de reutilización de dominio de las armas"),
            .info(3, "2 de Resolución y barrera del 10% al cambiar de arma", "defensa: no cambia el daño"),
            .mult(5, 150, "+150%[x] al cambiar de arma (3 × 50%, 6 s)",
                  .manual("has cambiado de arma hasta 3 veces (150%[x], 6 s)"),
                  nota: "también activa una habilidad no definitiva de dominio de las armas"),
        ],
        "bloodletter's flow": [
            .info(2, "Tus sangrados duran 80% más y vuelven vulnerables a los enemigos",
                  "si te lo asegura el sangrado, marca «El enemigo está vulnerable» en Daño"),
            .info(3, "+30% de vida máxima y 500 de vida por golpe", "defensa: no cambia el daño"),
            .info(5, "Sangrado: 10% de probabilidad de Ruptura (+200%[x] de daño) y +200%[x] de daño de sangrado",
                  "daño en el tiempo: no se calcula"),
        ],
        "bul-kathos' pride": [
            .suma(2, 50, "+50% de daño a habilidades ancestrales (aditivo)", .manual("tu habilidad es ancestral"), hasta: 5,
                  nota: "además -50% de coste de furia y +50% de reducción de tiempo de reutilización"),
            .info(3, "5% de reducción de daño al invocar un Ancestro (hasta 30%)", "defensa: no cambia el daño"),
            .suma(5, 200, "+200% de daño a habilidades ancestrales (aditivo)", .manual("tu habilidad es ancestral")),
            .info(5, "Invocas a 1 Ancestro más", "más invocaciones: su daño no se calcula"),
        ],

        // MARK: Druida
        "storm shepherd's call": [
            .mult(2, 60, "+60%[x] a habilidades de tormenta", .manual("tu habilidad es de tormenta"),
                  nota: "el 20% de doble lanzamiento y el 5% de triple no se calculan"),
            .info(3, "Armadura de ciclón gratis y un 30% de reducción de daño", "defensa: no cambia el daño"),
            .mult(5, 500, "+500%[x] a habilidades de tormenta (2,5%[x] por espíritu)",
                  .manual("lanzas habilidades de tormenta con 200 de espíritu o más")),
        ],
        "song of the old mountain": [
            .mult(2, 20, "+20%[x] a enemigos fosilizados (4 s)", .manual("el enemigo está fosilizado"),
                  nota: "los fosilizan tus habilidades de tierra"),
            .critico(2, 100, "+100%[x] de daño crítico contra petrificados", .manual("el enemigo está petrificado")),
            .info(3, "30% de reducción de daño al fosilizar enemigos", "defensa: no cambia el daño"),
            .info(5, "Los petrificados explotan al 300% del daño absorbido", "explosión: no se calcula"),
        ],
        "might of the den mother": [
            .suma(2, 80, "+80% de daño en hombre oso (aditivo, 20 × 4%)",
                  .manual("en forma de hombre oso, con 20 acumulaciones de estoicismo (Desenfreno feral)"),
                  nota: "con vesania se acumula de 2 en 2"),
            .info(3, "25% de reducción de daño en hombre oso (+10% en vesania)", "defensa: no cambia el daño"),
            .mult(5, 225, "+225%[x] a habilidades de hombre oso en Desenfreno feral",
                  .manual("en forma de hombre oso, con 20 acumulaciones de estoicismo (Desenfreno feral)")),
        ],
        "rush of the red wolf moon": [
            .mult(2, 60, "+60%[x] a habilidades de hombre lobo", .manual("tu habilidad es de hombre lobo"),
                  nota: "el +20% de velocidades de Cacería sangrienta al atacar marcados no se calcula"),
            .info(3, "20% de reducción de daño en hombre lobo y curación del 70%", "defensa: no cambia el daño"),
            .mult(5, 250, "+250%[x] a habilidades de hombre lobo en Ira feral",
                  .manual("en Ira feral (más de 20 s de Cacería sangrienta), habilidad de hombre lobo"),
                  nota: "el +25% de velocidades de Ira feral tampoco se calcula"),
        ],
        "nafain's bestiary": [
            .mult(2, 90, "+90%[x] a compañeros (Rugido de batalla del oso, 10 s)",
                  .manual("daño de compañeros (el oso lanza Rugido de batalla)"),
                  nota: "el oso ataca por 4.974 de daño y el rugido tiene 5 s de reutilización"),
            .info(3, "30% del daño recibido se reparte con el oso; Rugido debilitante al estar heridos",
                  "defensa: no cambia el daño"),
            .mult(5, 250, "+250%[x] a compañeros", .manual("daño de compañeros"),
                  nota: "ganas 1 oso más y todas las mejoras de compañeros"),
        ],

        // MARK: Nigromante
        "radament's desecration": [
            .mult(2, 70, "+70%[x] a habilidades profanas y macabras (6 s)",
                  .manual("tu habilidad es profana o macabra y acabas de formar o consumir un cadáver")),
            .info(3, "30% de reducción de daño al formar o consumir un cadáver", "defensa: no cambia el daño"),
            .suma(5, 250, "+250% de daño a habilidades profanas y macabras (aditivo)",
                  .manual("tu habilidad es profana, macabra o definitiva"),
                  nota: "con 5 piezas las definitivas también son profanas o macabras"),
        ],
        "art of the bone weaver": [
            .probCritico(2, 10, "+10% de probabilidad de crítico (Quintaesencia)",
                         .manual("tienes Quintaesencia (100 de esencia gastada en habilidades de hueso)")),
            .critico(2, 50, "+50%[x] de daño crítico (Quintaesencia)",
                     .manual("tienes Quintaesencia (100 de esencia gastada en habilidades de hueso)")),
            .info(3, "30% de reducción de daño en Quintaesencia", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a habilidades de hueso",
                  .manual("el enemigo fue golpeado por tus fragmentos de hueso (Quintaesencia), habilidad de hueso"),
                  nota: "12 fragmentos de 27.636 de daño cada uno y 3 de esencia por enemigo golpeado"),
        ],
        "word of the blood binder": [
            .suma(2, 60, "+60% de daño a habilidades de sangre (aditivo)",
                  .manual("tu habilidad es de sangre y la fortificación te está curando")),
            .info(3, "La fortificación aumenta tu vida máxima (hasta 50%)", "defensa: no cambia el daño"),
            .mult(5, 100, "+100%[x] a habilidades de sangre", .manual("tu habilidad es de sangre")),
            .mult(5, 100, "+100%[x] por lanzarse dos veces",
                  .manual("tu habilidad de sangre es básica, principal o definitiva (drena 3% de vida y se lanza dos veces)")),
        ],
        "peace of the black shroud": [
            .mult(2, 90, "90% de su daño directo como corrupción o hipotermia adicional durante 10 s",
                  .manual("tu habilidad es de oscuridad y el enemigo recibe toda la corrupción o hipotermia"),
                  nota: "es daño en el tiempo: solo cuenta si el enemigo recibe toda la corrupción o hipotermia"),
            .info(3, "30% de reducción de daño tras infligir daño en el tiempo", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a daño de sombra y de frío", .manual("tu habilidad inflige daño de sombra o de frío")),
            .mult(5, 50, "+50%[x] a enemigos con más corrupción o hipotermia que vida",
                  .manual("el enemigo tiene más corrupción o hipotermia que vida restante")),
        ],
        "rathma's waking touch": [
            .mult(2, 60, "+60%[x] a daño de invocaciones", .manual("daño de invocaciones (esbirros)"), hasta: 5,
                  nota: "los esbirros reducen 0,25 s la reutilización de Ejército de muertos al golpear"),
            .info(3, "35% del daño recibido se redirige a los esbirros", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a daño de invocaciones", .manual("daño de invocaciones (esbirros)"),
                  nota: "con Ejército de muertos activo: esbirros +100% de vida y +25% de velocidad de ataque (no se calcula)"),
        ],

        // MARK: Paladín
        "cathan's righteous will": [
            .info(2, "Amedrenta e inmoviliza 0,5 s al verte o al bloquear", "control: no cambia el daño"),
            .info(3, "Refleja aturdimiento y repulsión; +2 de Resolución mínima y máxima; 10% de reducción de daño por Resolución mínima",
                  "defensa: no cambia el daño"),
            .mult(5, 500, "+500%[x] durante 20 s al intentar controlar a un jefe inmune",
                  .manual("intentas aplicar control de masas a un jefe inmune")),
        ],
        "cathan's dauntless faith": [
            .critico(2, 75, "+75%[x] de daño crítico (25 × 3%[x] de Todo o nada)",
                     .manual("habilidad de zelote, con 25 acumulaciones de Todo o nada"),
                     nota: "el +0,4% de velocidad de lanzamiento por acumulación no se cuenta"),
            .info(3, "Reunir automático cada 6 s (30% más de reducción de daño)", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a habilidades de zelote", .manual("tu habilidad es de zelote"),
                  nota: "las imágenes residuales no se calculan"),
        ],
        "heaven's radiant fire": [
            .mult(2, 62.5, "+62,5%[x] con Día del juicio al máximo (5 × 12,5%)",
                  .manual("el enemigo tiene Día del juicio al máximo"), hasta: 5),
            .info(3, "30% de reducción de daño y curación del 3% en Día del juicio", "defensa: no cambia el daño"),
            .mult(5, 500, "+500%[x] con Día del juicio al máximo (20 × 25%)",
                  .manual("el enemigo tiene Día del juicio al máximo")),
        ],
        "light's epiphany": [
            .info(2, "Las habilidades de discípulo reducen la reutilización de Árbitro justiciero", "utilidad: no cambia el daño"),
            .info(3, "En forma de Árbitro: +45% de vida máxima y +10%[x] de velocidad de movimiento", "defensa: no cambia el daño"),
            .suma(5, 500, "+500% de daño con habilidades de discípulo (aditivo)",
                  .manual("en forma de Árbitro justiciero (Cénit), habilidad de discípulo"),
                  nota: "Árbitro justiciero pasa a Cénit 10 s y las definitivas también son de discípulo"),
        ],
        "cathan's iron conviction": [
            .info(2, "+40% de potencia del aura", "las auras no entran en el golpe calculado"),
            .info(3, "30% de reducción de daño; las auras obtienen todas sus mejoras y no gastan fe", "defensa: no cambia el daño"),
            .mult(5, 80, "+80%[x] de daño"),
            .info(5, "Aura de convicción: los enemigos cercanos reciben +0,5%[x] por rango en tus auras",
                  "depende de tus rangos de aura: no se calcula"),
        ],

        // MARK: Pícaro
        "nilfur's narrow eye": [
            .mult(2, 75, "+75%[x] a habilidades de tirador (5 × 15% de venganza)",
                  .manual("tienes 5 acumulaciones de venganza")),
            .info(3, "Sombras de Embozo oscuro y 30% de reducción de daño con venganza", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a habilidades de tirador con venganza",
                  .manual("tienes venganza y lanzas una habilidad de tirador"),
                  nota: "repite 3 veces la última básica de tirador (no se calcula)"),
        ],
        "way of the blurring blade": [
            .mult(2, 60, "+60%[x] a habilidades de degollador", .manual("tu habilidad es de degollador")),
            .critico(2, 10, "+10%[x] de daño crítico por puñalada por la espalda",
                     .manual("apuñalas por la espalda con una habilidad de degollador")),
            .info(3, "30% de reducción de daño tras usar una habilidad de agilidad", "defensa: no cambia el daño"),
            .mult(5, 250, "+250%[x] a habilidades de degollador",
                  .manual("tras puñalada por la espalda o golpe crítico (4 s), habilidad de degollador"),
                  nota: "el +40%[x] de velocidad de lanzamiento no se calcula"),
        ],
        "applied alchemy": [
            .mult(2, 60, "+60%[x] a habilidades de granada y de trampa", .manual("tu habilidad es de granada o de trampa")),
            .info(3, "5% de reducción de daño por granada o trampa lanzada (hasta 30%)", "defensa: no cambia el daño"),
            .mult(5, 250, "+250%[x] a granadas y trampas (6 s)",
                  .manual("la habilidad es de granada o trampa y el enemigo fue golpeado por las granadas aturdidoras"),
                  nota: "una sombra también lanza la habilidad y la explosión de granadas (9.041 de daño) no se calcula"),
        ],
        "spellbound steel": [
            .mult(2, 60, "+60%[x] a habilidades imbuidas", .manual("tu habilidad está imbuida"),
                  nota: "el 50% de golpe de suerte para Vista interior no se calcula"),
            .info(3, "+40% de vida máxima y curación del 10% cada segundo", "defensa: no cambia el daño"),
            .info(5, "Imbuiciones: +200%[x] de potencia, todas las mejoras y golpe de suerte", "depende de tus imbuiciones: no se calcula"),
        ],
        "legacy of the sightless": [
            .suma(2, 60, "+60% de daño al salir de sigilo (aditivo, 6 s)", .manual("sales de sigilo")),
            .info(3, "Ocultación se reinicia con la definitiva y da 60% de reducción de daño", "defensa: no cambia el daño"),
            .mult(5, 250, "+250%[x] de daño adicional al salir de sigilo", .manual("sales de sigilo"),
                  nota: "el Clon tenebroso permanente (Trampa mortal y Lluvia de flechas) no se calcula"),
        ],

        // MARK: Hechicero
        "habacalva's cauldron": [
            .mult(2, 105, "+105%[x] a piromancia con calor al máximo (15 × 7%)",
                  .manual("habilidad de piromancia con 15 acumulaciones de calor")),
            .info(3, "El calor da 100 de vida por golpe y 2% de reducción de daño en estado saludable", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a piromancia al enardecerte (calor al máximo)",
                  .manual("te enardeces (calor al máximo), habilidad de piromancia"),
                  nota: "50 de regeneración de maná y 20% de probabilidad de daño de área no se calculan"),
        ],
        "breath of the frozen sea": [
            .mult(2, 70, "70% de su daño directo como hipotermia adicional durante 12 s",
                  .manual("tu habilidad es de escarcha y el enemigo recibe toda la hipotermia"),
                  nota: "es daño en el tiempo: solo cuenta si el enemigo recibe toda la hipotermia"),
            .info(3, "No puedes helarte ni congelarte; +30% de vida máxima y de barrera", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] a daño de escarcha", .manual("tu habilidad es de escarcha"),
                  nota: "-30% de coste de maná y explosión de hipotermia al congelar: no se calculan"),
        ],
        "cain's wild lightning": [
            .mult(2, 125, "+125%[x] a electrocución con Golpes salvajes al máximo",
                  .manual("tu habilidad es de electrocución (Golpes salvajes al máximo)"),
                  nota: "el bono de 2 piezas es aleatorio entre 1% y 125% y se cuenta el máximo; d4guides no le pone [x] en el 2p, pero sí al mismo bonus en el 5p, así que se cuenta como multiplicador"),
            .info(3, "Al máximo de Golpes salvajes se activa un Rayo que repite el daño y aturde", "el daño del Rayo no se calcula"),
            .mult(5, 750, "+750%[x] a electrocución con Golpes salvajes al máximo",
                  .manual("tu habilidad es de electrocución (Golpes salvajes al máximo)"),
                  nota: "el bono se tira dos veces y cuenta el mayor; 2 relámpagos si sale el máximo"),
        ],
        "tal rasha's threefold way": [
            .info(2, "Cada lanzamiento activa una habilidad de dominio según el elemento",
                  "el daño de la habilidad activada no se calcula"),
            .info(3, "30% a todas las resistencias por elemento durante 12 s", "defensa: no cambia el daño"),
            .suma(5, 200, "+200% de daño a un elemento distinto (aditivo, 2 × 100%, 12 s)",
                  .manual("has activado Tal Rasha con 2 elementos distintos al de tu habilidad"),
                  nota: "el poder desencadena todas las habilidades de dominio"),
        ],
        "tiraj's uncanny insight": [
            .mult(2, 60, "+60%[x] a habilidades de evocación", .manual("tu habilidad es de evocación"),
                  nota: "todas las mejoras gratis y debilitan 3 s"),
            .info(3, "5% de reducción de daño por evocación lanzada (hasta 30%)", "defensa: no cambia el daño"),
            .suma(5, 200, "+200% de daño a habilidades de evocación (aditivo)", .manual("tu habilidad es de evocación"),
                  nota: "más el efecto de encantamiento de cada evocación equipada"),
        ],

        // MARK: Espiritista
        "balazan's bite": [
            .info(2, "Tus venenos duran 80% más y debilitan a los enemigos", "el veneno y el debilitamiento no se calculan"),
            .info(3, "+40% de vida máxima; 10% de probabilidad de curarte un 5% con veneno", "defensa: no cambia el daño"),
            .suma(5, 250, "+250% de daño de veneno (aditivo, 10 s tras Azote)",
                  .manual("el enemigo tiene más veneno que vida restante y salta Azote"),
                  nota: "cada 6 s un enemigo no jefe con más veneno que vida muere al instante (no se calcula)"),
        ],
        "wumba's embrace": [
            .info(2, "+10.000 de espinas, +60%[x] de espinas y pulso de espinas al bloquear", "las espinas no entran en el cálculo"),
            .info(3, "+30% de probabilidad de bloqueo y 25% de reducción de daño", "defensa: no cambia el daño"),
            .mult(5, 150, "+150%[x] a habilidades de gorila", .manual("tu habilidad es de gorila"),
                  nota: "el bonus primario de la sala de los espíritus de gorila (potencia 250%) no se calcula"),
        ],
        "rezoka's rage": [
            .critico(2, 50, "+50%[x] de daño crítico de jaguar (5 × 10%)",
                     .manual("habilidad de jaguar con 5 acumulaciones de Pericia"),
                     nota: "el +5% de velocidad de lanzamiento por acumulación no se cuenta"),
            .info(3, "5% de esquiva y 5% de reducción de daño por acumulación de Pericia", "defensa: no cambia el daño"),
            .info(5, "Ferocidad sobrecargada 2: +25%[x] a habilidades de jaguar por acumulación de Ferocidad",
                  "depende de las acumulaciones de Ferocidad: no se calcula"),
        ],
        "kwatli's grace": [
            .mult(2, 50, "+50%[x] a habilidades de águila (8 s tras moverte 15 m)",
                  .manual("te has movido 15 m (habilidad de águila)")),
            .info(3, "30% de reducción de daño en movimiento", "defensa: no cambia el daño"),
            .mult(5, 225, "+225%[x] a habilidades de águila en movimiento", .manual("te mueves (habilidad de águila)"),
                  nota: "el +35% de velocidad de movimiento no se calcula"),
        ],
        "bliss of the multitude": [
            .mult(2, 30, "+30%[x] a tus habilidades (2 tipos de espíritu × 15%)",
                  .manual("tu habilidad tiene 2 tipos de espíritu (p. ej. con una definitiva activa)"),
                  nota: "suma 15%[x] por cada tipo de espíritu extra que tenga"),
            .info(3, "70% de resistencia al daño del espíritu y efecto pasivo de encarnación", "defensa: no cambia el daño"),
            .mult(5, 40, "+40%[x] a daño de ese espíritu (10 s)", .manual("tu habilidad es del espíritu que invocas"),
                  nota: "5% de probabilidad de invocar al espíritu definitivo: no se calcula"),
        ],

        // MARK: Brujo
        "fulcrum of mefis": [
            .suma(2, 200, "+200% de daño a enemigos (aditivo, al máximo)",
                  .manual("tus demonios han recibido daño (hasta +200% a esos enemigos)")),
            .info(3, "Crueldad envía un 2% del daño que recibes a cada demonio", "defensa: no cambia el daño"),
            .info(5, "Crueldad: +2%[x] de daño de demonología por acumulación y 25% de convertir enemigos en demonios menores",
                  "depende de las acumulaciones de Crueldad: no se calcula"),
        ],
        "flesh of abaddon": [
            .info(2, "Fuerza demoníaca: +2%[x] de daño por acumulación durante 20 s",
                  "depende de las acumulaciones de Fuerza demoníaca: no se calcula"),
            .info(3, "Forma demoníaca +20% de vida máxima; +0,55% de vida por acumulación de Fuerza demoníaca",
                  "defensa: no cambia el daño"),
            .mult(5, 66, "+66%[x] a fuego infernal con volatilidad", .manual("tienes volatilidad, habilidad de fuego infernal"),
                  nota: "+150% a los bonus de Fuerza demoníaca y se mantienen al salir de forma demoníaca"),
        ],
        "shadow of harash": [
            .info(2, "Los enemigos en tus zonas de forma de sombra quedan dominados", "control: no cambia el daño"),
            .info(3, "Forma de sombra: 25% de reducción de daño y rastros de Sigilo desestabilizador", "defensa: no cambia el daño"),
            .mult(5, 350, "+350%[x] a habilidades de abismo en forma de sombra", .manual("en forma de sombra, habilidad de abismo"),
                  nota: "cada lanzamiento consume 1 acumulación"),
            .mult(5, 100, "+100%[x] a enemigos dominados y jefes desequilibrados",
                  .manual("el enemigo está dominado o el jefe desequilibrado")),
        ],
        "rite of the nameless": [
            .mult(2, 200, "+200%[x] de daño (ritual de 60 s al máximo)",
                  .manual("has lanzado una habilidad de sigilo (ritual al máximo, 60 s)"),
                  nota: "empieza en +100%[x] y sube hasta +200%[x]"),
            .info(3, "El ritual da 20%–40% de reducción de daño", "defensa: no cambia el daño"),
            .suma(5, 200, "+200% de daño a enemigos en tus habilidades base de sigilo (aditivo)",
                  .manual("el enemigo está en tus habilidades base de sigilo"),
                  nota: "se duplica (400%) al desatar el Poder interior"),
        ],
        "chains of horazon": [
            .info(2, "Bonus por demonio de esquirla de alma activo (Ae'grom: +10%[x] por invocación superior; Abodian: +25% de velocidades; Laalish: ejecuta; Valloch: +50% de generación de dominio)",
                  "depende de los demonios activos: no se calcula"),
            .info(3, "8,5% de reducción de daño por cada demonio de esquirla de alma", "defensa: no cambia el daño"),
            .mult(5, 200, "+200%[x] de daño durante 20 s tras lanzar una esquirla de alma",
                  .manual("has lanzado una habilidad de esquirla de alma (20 s)"),
                  nota: "obtienes todos los demonios de esquirla de alma y -35% a su coste"),
        ],

        // MARK: Genéricos (sirven a todas las clases)
        "slaughter": [
            .mult(2, 10, "+10%[x] de daño"),
            .info(2, "+5% de reducción de daño", "defensa: no cambia el daño"),
            .mult(3, 15, "+15%[x] a élites", .elite),
            .info(3, "+10% de reducción de daño de élites", "defensa: no cambia el daño"),
        ],
        "practiced technique": [
            .info(2, "+0% de velocidad de ataque / +0% de velocidad de movimiento",
                  "depende del nivel: d4guides lo da a 0% y no se calcula"),
            .info(3, "+0% de hallazgo de oro / +1% de experiencia adicional por muerte (1% al nivel 70)",
                  "depende del nivel: oro y experiencia no cambian el daño"),
        ],
        "survival": [
            .info(2, "+1.000 de armadura y +100 a todas las resistencias", "defensa: no cambia el daño"),
            .info(3, "+200 a todas las estadísticas", "no se suma solo: si no va en tu hoja, súmalo en «Daño»"),
        ],
        "dark pact": [
            .info(2, "Golpe de suerte: hasta 40% de infligir 1.500 de daño de frío, fuego o rayos", "daño de Golpe de suerte: no se calcula"),
        ],
        "mastery": [
            .info(2, "+2 a todas las habilidades", "ya cuenta en el rango de tu habilidad (Maestría, 2 piezas: +2 a todas)"),
        ],
    ]
}
