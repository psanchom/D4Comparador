import Foundation

enum Ranura: String, CaseIterable, Codable, Identifiable {
    case yelmo = "Yelmo", peto = "Peto", guantes = "Guantes", pantalones = "Pantalones", botas = "Botas"
    case amuleto = "Amuleto", anillo1 = "Anillo 1", anillo2 = "Anillo 2"
    case contundente2M = "Contundente 2 manos", cortante2M = "Cortante 2 manos"
    case manoDerecha = "Mano derecha", manoIzquierda = "Mano izquierda"
    case distancia = "Arma a distancia"
    var id: String { rawValue }

    /// Las ranuras que tiene cada clase: el Bárbaro lleva cuatro armas; el Pícaro, dos y un arco o ballesta;
    /// las demás, mano derecha (también las armas a dos manos) e izquierda.
    static func de(_ clase: Clase) -> [Ranura] {
        let cuerpo: [Ranura] = [.yelmo, .peto, .guantes, .pantalones, .botas, .amuleto, .anillo1, .anillo2]
        switch clase {
        case .barbaro: return cuerpo + [.contundente2M, .cortante2M, .manoDerecha, .manoIzquierda]
        case .picaro: return cuerpo + [.manoDerecha, .manoIzquierda, .distancia]
        default: return cuerpo + [.manoDerecha, .manoIzquierda]
        }
    }

    /// Las de la clase, más las que ya tengan algo guardado (para que nada desaparezca de la vista).
    static func visibles(_ clase: Clase, ocupadas: [Ranura] = []) -> [Ranura] {
        let propias = de(clase)
        return allCases.filter { propias.contains($0) || ocupadas.contains($0) }
    }

    /// Un arma a dos manos solo tiene ranura propia en el Bárbaro.
    func adaptada(a clase: Clase) -> Ranura {
        clase != .barbaro && (self == .contundente2M || self == .cortante2M) ? .manoDerecha : self
    }
}

enum Stat: String, CaseIterable, Codable, Identifiable {
    case fuerza = "Fuerza"
    case inteligencia = "Inteligencia"
    case destreza = "Destreza"
    case voluntad = "Voluntad"
    case vida = "Vida máxima"
    case probCritico = "Prob. de golpe crítico"
    case danoCritico = "Daño de golpe crítico"
    case multCritico = "Multiplicador crítico"
    case multVulnerable = "Multiplicador vulnerable"
    case multTodo = "Multiplicador a todo el daño"
    case multFisico = "Multiplicador físico"
    case multFuego = "Multiplicador de fuego"
    case danoArma = "Daño de arma"
    case torbellino = "Rangos de Torbellino"
    case velAtaque = "Velocidad de ataque"
    case velMovimiento = "Velocidad de movimiento"
    case reutilizacion = "Reducción de reutilización"
    case costeRecursos = "Reducción de coste"
    case genRecursos = "Generación de recursos"
    case regenFuria = "Regeneración de furia"
    case armadura = "Armadura (afijo)"
    case resFisico = "Resist. a físico"
    case resFuego = "Resist. a fuego"
    case resFrio = "Resist. a frío"
    case resRayos = "Resist. a rayos"
    case resVeneno = "Resist. a veneno"
    case resSombra = "Resist. a sombra"
    case barrera = "Generación de barrera"
    case fortificacion = "Generación de fortificación"
    case recursoMaximo = "Furia máxima"
    case todasEstadisticas = "Todas las estadísticas"
    case resTodos = "Resist. a todos los elementos"
    case danoTodo = "Daño (%)"
    case danoVulnerable = "Daño a vulnerables (%)"
    case pericia = "Pericia"
    var id: String { rawValue }

    /// Se aplica sobre texto en minúsculas y sin tildes. El grupo 1 es el número.
    var patron: String {
        let n = #"([0-9][0-9.,]*)"#
        switch self {
        case .fuerza: return n + " de fuerza"
        case .inteligencia: return n + " de inteligencia"
        case .destreza: return n + " de destreza"
        case .voluntad: return n + " de voluntad"
        case .vida: return n + " de vida maxima"
        case .probCritico: return n + " ?% de probabilidad de golpe critico"
        case .danoCritico: return n + " ?% de dano de golpe critico"
        case .multCritico: return "multiplicador de dano de golpe critico x ?" + n
        case .multVulnerable: return "multiplicador de dano por vulnerabilidad x ?" + n
        case .multTodo: return "multiplicador de todo el dano x ?" + n
        case .multFisico: return "multiplicador de dano (?:de )?fisico x ?" + n   // el juego dice «daño físico» y «daño de físico»
        case .multFuego: return "multiplicador de dano de fuego x ?" + n
        case .danoArma: return n + " de dano de arma"
        case .torbellino: return n + " a torbellino"
        case .velAtaque: return n + " ?% de velocidad de ataque"
        case .velMovimiento: return n + " ?% de velocidad de movimiento"
        case .reutilizacion: return n + " ?% de reduccion de tiempo de reutilizacion"
        case .costeRecursos: return n + " ?% de reduccion de coste"
        case .genRecursos: return n + " ?% de generacion de recursos"
        case .regenFuria: return n + " de regeneracion de furia"
        case .armadura: return #"\+ ?"# + n + " de armadura"
        case .resFisico: return n + " de resistencia a fisico"
        case .resFuego: return n + " de resistencia a fuego"
        case .resFrio: return n + " de resistencia a frio"
        case .resRayos: return n + " de resistencia a rayos"
        case .resVeneno: return n + " de resistencia a veneno"
        case .resSombra: return n + " de resistencia a sombra"
        case .barrera: return n + " ?% de generacion de barrera"
        case .fortificacion: return n + " ?% de generacion de fortificacion"
        case .recursoMaximo: return n + " de (?:furia maxima|recursos? maximos?)"
        case .todasEstadisticas: return n + " de todas las estadisticas"
        case .resTodos: return n + " de resistencia a todos los elementos"
        case .danoTodo: return n + " ?% de dano(?! de| a | con| contra| fisico| por| mientras)"
        case .danoVulnerable: return n + " ?% de dano a enemigos vulnerables"
        case .pericia: return n + " ?%? (?:de |a la )?pericia"
        }
    }
}

/// Cómo salió cada afijo: normal, con golpe maestro (naranja), añadido por el herrero (amarillo) o los dos.
enum TipoAfijo: String, Codable, CaseIterable, Identifiable {
    case normal = "Normal"
    case maestria = "Golpe maestro"
    case herrero = "Del herrero"
    case herreroMaestria = "Herrero + maestro"
    var id: String { rawValue }
    var esMaestro: Bool { self == .maestria || self == .herreroMaestria }
    var esHerrero: Bool { self == .herrero || self == .herreroMaestria }
}

/// Una línea de afijo tal como sale en el objeto. Si un afijo se repite, salen las dos líneas.
struct LineaAfijo: Codable, Identifiable {
    var id = UUID()
    var stat: Stat
    var valor: Double
    var tipo = TipoAfijo.normal
    var simbolo: String?        // el dibujo que lleva al lado si lo puso el herrero
    /// Afijo traído de una web: su nombre tal cual lo pone la fuente (si existe, la línea es «libre»:
    /// no entra en `stats` ni en el conteo del herrero, porque la web no da siempre números).
    var nombre: String? = nil
    /// Valor que dio la web, ya formateado («16,0 %», «+1812,5»…); `nil` si la fuente no lo trae → se pinta «—».
    var valorTexto: String? = nil

    /// ¿Es una línea de la web (con nombre propio) en vez de un afijo medido de la app?
    var esLibre: Bool { nombre != nil }

    static func simboloPorDefecto(_ s: Stat) -> String {
        switch s {
        case .vida, .armadura, .resTodos, .barrera, .fortificacion: return "🛡️"
        case .velMovimiento, .reutilizacion, .costeRecursos, .genRecursos, .regenFuria, .recursoMaximo: return "⚔️"
        default: return "🪓"
        }
    }
}

struct Objeto: Codable {
    var nombre: String
    var tipo: String
    var poder: Int
    var stats: [Stat: Double]
    var maestro: [Stat] = []      // afijos en naranja (golpe maestro)
    var lineas: [LineaAfijo]?     // los afijos línea a línea (permite repetidos); `stats` es su suma
    var aspecto = ""              // texto "Imprimido:"
    var poderUnico = ""
    var engarces: [String] = []   // gemas y runas
    var conjuntos: [String] = []  // piezas que suma a cada conjunto
    var conjuntoPrincipal: String? // el conjunto al que pertenece la pieza (el de su bonus)
    var bonusConjunto = ""
    var dps: Double?              // DPS del arma, si la foto lo muestra
    var velocidadArma: Double?    // ataques por segundo del arma, si la foto lo muestra
    var armaduraBase: Double?     // «3.506 de armadura» (la base de la pieza)
    var base: [String]?           // «Calidad 25», «196 a todas las resistencias»…
    var multPoder: Double?        // [x]% de daño de su aspecto/poder único, siempre activo (lo confirma el usuario)
    var rarezaManual: String?     // rareza elegida a mano en «Editar» (manda sobre todo lo demás)
    var rarezaFoto: String?       // rareza según el color del nombre en la foto (respaldo si el texto no la dice)
    var texto: String
    var esUnico: Bool { Lector.normaliza(tipo).contains("unic") }

    /// Misma pieza con los mismos números (para saber si se ha cambiado algo al editarla).
    func mismaPieza(_ o: Objeto) -> Bool {
        nombre == o.nombre && tipo == o.tipo && poder == o.poder && stats == o.stats && aspecto == o.aspecto
            && poderUnico == o.poderUnico && engarces == o.engarces && texto == o.texto
    }

    /// Afijos en orden. Si el objeto se guardó antes de existir `lineas`, se sacan de `stats`.
    var afijos: [LineaAfijo] {
        if let l = lineas { return l }
        return Stat.allCases.compactMap { s in
            stats[s].map { LineaAfijo(stat: s, valor: $0, tipo: maestro.contains(s) ? .maestria : .normal) }
        }
    }

    /// Tras cambiar `lineas`, vuelve a calcular `stats` (suma) y `maestro`.
    /// Solo entran las líneas de la app (sin `nombre`): las de la web no dan número que sumar.
    mutating func recalcular() {
        guard let l = lineas else { return }
        var s: [Stat: Double] = [:]
        var m: [Stat] = []
        for x in l where !x.esLibre {
            s[x.stat, default: 0] += x.valor
            if x.tipo.esMaestro && !m.contains(x.stat) { m.append(x.stat) }
        }
        stats = s
        maestro = m
    }

    /// Normalmente hay 4 afijos; si hay 5 o más, los de más los añadió el herrero.
    /// Las líneas de la web (con `nombre`) no se tocan: su número de orden no es el del juego.
    mutating func marcarHerrero() {
        guard var l = lineas else { return }
        let mias = l.indices.filter { !l[$0].esLibre }
        guard mias.count >= 5 else { return }
        for k in 4..<mias.count {
            let i = mias[k]
            l[i].tipo = l[i].tipo.esMaestro ? .herreroMaestria : .herrero
            if l[i].simbolo == nil { l[i].simbolo = LineaAfijo.simboloPorDefecto(l[i].stat) }
        }
        lineas = l
    }
}

/// Lo que una build quiere en una ranura.
struct Meta: Codable {
    var prioridades: [Stat] = []
    var poder = ""                // aspecto o único deseado
    var engarces: [String] = []
    var poderIngles: String?       // nombre en la web de la build
    var iconoURL: String?          // dibujo del objeto (se carga desde la web)
    var valores: [Stat: Double]?   // números de cada afijo (de una foto o escritos a mano); la web no los da
    var nombre: String?            // nombre de la pieza, si se leyó de una foto
    var poderTexto: String?        // lo que dice el aspecto o poder único (si se leyó de una foto)
    var tipo: String?              // «Legendario», «Único»…, para dibujar la rareza igual que en tu equipo
    var afijosLibres: [LineaAfijo]? // afijos que trae la web, con su nombre y su valor (o «—»); solo lectura
}

struct Build: Codable, Identifiable {
    var id = UUID()
    var nombre: String
    var metas: [Ranura: Meta] = [:]
    var avisos: [String]?        // notas de la build (mezcla o importación)
    var paragon: Paragon?
    var dijes: [Nodo]?            // sello y dijes que pide la build (con su hueco, como los míos)
    var dijesGuardados: [Nodo]?   // sellos y dijes de la build quitados del talismán, para volver a ponerlos
    var equipo: [Ranura: Objeto]? // piezas completas de la build (leídas con foto o escritas a mano)
    var dano: DatosDano?          // hoja de personaje y daño de la build
    var clase: Clase?             // clase activa de la build (nil = Bárbaro, como antes de existir el selector)
    var otrasClases: [Clase: DatosClase]?        // lo que tiene la build en las clases que no están activas
    var metasOtras: [Clase: [Ranura: Meta]]?     // lo que pide la build en las clases que no están activas
}

/// Todo lo que es propio de una clase dentro de un perfil: equipo, Paragon, sellos y dijes, y hoja de daño.
struct DatosClase: Codable {
    var equipo: [Ranura: Objeto] = [:]
    var paragon = Paragon()
    var dijes: [Nodo] = []
    var dijesGuardados: [Nodo] = []
    var dano = DatosDano()
}

// MARK: Paragon

enum GlifoPuesto: String, Codable, CaseIterable, Identifiable {
    case sinIndicar = "Sin indicar"
    case igual = "El de la build"
    case otro = "Otro"
    case ninguno = "Ninguno"
    var id: String { rawValue }
}

struct Atributo: Identifiable {
    let id: String
    let ruta: WritableKeyPath<Tablero, Int?>
    var nombre: String { id }
}

struct Nodo: Codable, Identifiable {
    var id = UUID()
    var nombre = ""
    var texto = ""
    var sello: Bool?        // solo dijes: true si es el sello
    var conjunto: String?   // solo dijes: conjunto elegido a mano (si no, se detecta por el texto)
    var hueco: Int?         // solo tus dijes: hueco del talismán (0…5); así un hueco vacío no mueve a los demás
    var huecosManual: Int?  // solo el sello: huecos de dije que da, si su texto no lo dice
}

struct Tablero: Codable, Identifiable {
    var id = UUID()
    var nombre = ""
    var glifo = ""
    var glifoPuesto = GlifoPuesto.sinIndicar   // solo se usa en tus tableros
    var puntos: Int?                           // gastados en este tablero (solo los tuyos)
    var fuerza: Int?
    var destreza: Int?
    var inteligencia: Int?
    var voluntad: Int?
    var glifoNombreFoto: String?   // nombre del glifo leído de una foto
    var glifoTextoFoto: String?
    var glifoNivel: Int?
    var glifoRadio: Int?           // radio del glifo (casillas), por defecto 5
    var giro: Int?                 // cuartos de vuelta a la derecha (0 a 3), solo se ve girado
    var mapaX: Int?                // posición en el mapa de tableros (columna)
    var mapaY: Int?                // posición en el mapa de tableros (fila)
    var glifoBonus: String?        // bonificación del glifo (texto), la escribes o sale de la foto
    var glifoValor: Double?        // su número principal, por si lo quieres sumar o comparar
    var glifoExtra: String?        // bono adicional (el que se activa al cumplir el requisito)
    /// Puntos de este tablero: los nodos marcados si los hay; si no, lo que escribiste.
    /// Las puertas no cuentan una a una: la unión entre dos tableros cuesta 1 punto en total.
    var puntosEfectivos: Int? {
        guard let a = activosLista, !a.isEmpty else { return puntos }
        guard let pl = planoID.flatMap({ Planos.porID($0) }) ?? Planos.buscar(nombre) else { return a.count }
        let sinPuertas = a.filter { pl.porIndice[$0]?.tipo != .puerta }.count
        let inicial = pl.esInicial
        let unida = mapaX != nil || a.contains { pl.porIndice[$0]?.tipo == .puerta }
        return sinPuertas + (!inicial && unida ? 1 : 0)
    }
    var planoID: String?        // plano del juego al que corresponde (p. ej. Paragon_Barb_04)
    var activosLista: [Int]?    // casillas marcadas como activas en ese plano
    var activos: Set<Int> {
        get { Set(activosLista ?? []) }
        set { activosLista = newValue.sorted() }
    }
    var nodosLista: [Nodo]?   // opcional para que lo guardado antes se siga leyendo
    var nodos: [Nodo] {
        get { nodosLista ?? [] }
        set { nodosLista = newValue }
    }

    /// Guarda el glifo leído de una foto: nombre, texto y nivel (si el texto lo trae).
    mutating func aplicarGlifo(_ n: Nodo) {
        glifoNombreFoto = n.nombre
        glifoTextoFoto = n.texto
        // Bonificación: el texto de la foto; el bono adicional, lo que sigue a «adicional».
        let t = n.texto.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty {
            if let r = t.range(of: "adicional", options: [.caseInsensitive, .diacriticInsensitive]) {
                glifoBonus = String(t[..<r.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                glifoExtra = String(t[r.lowerBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                glifoBonus = t
            }
            let base = glifoBonus ?? t
            glifoValor = Lector.numeros(#"([0-9][0-9.,]*) ?%"#, en: base).first
        }
        let patron = #"nivel[^0-9]{0,20}([0-9]+)"#
        if let v = Lector.numeros(patron, en: Lector.normaliza(n.nombre + " " + n.texto)).first {
            glifoNivel = Int(v)
        }
    }

    static let atributos: [Atributo] = [
        Atributo(id: "Fuerza", ruta: \Tablero.fuerza),
        Atributo(id: "Destreza", ruta: \Tablero.destreza),
        Atributo(id: "Inteligencia", ruta: \Tablero.inteligencia),
        Atributo(id: "Voluntad", ruta: \Tablero.voluntad),
    ]
}

struct Paragon: Codable {
    var gastados = 0
    var restantes = 0
    var tableros: [Tablero] = []
}

extension Build {
    /// Pone en castellano los rasgos y únicos que la build guardó con el nombre inglés de la web.
    /// Lo que ya esté en castellano o hayas escrito tú no se toca.
    func enCastellano() -> Build {
        var b = self
        b.nombre = NombreBuild.es(nombre)
        for (ranura, meta) in metas {
            guard let ingles = meta.poderIngles, let es = NombresOficiales.es(ingles) else { continue }
            var m = meta
            if m.poder.isEmpty || m.poder == ingles { m.poder = es }
            if m.nombre == ingles { m.nombre = es }
            b.metas[ranura] = m
            if b.equipo?[ranura]?.nombre == ingles { b.equipo?[ranura]?.nombre = es }
        }
        return b
    }
}
