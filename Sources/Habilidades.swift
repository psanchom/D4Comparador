import SwiftUI

/// Habilidades del Bárbaro por categoría (lista de op.gg, temporada 16).
struct HabilidadInfo: Identifiable {
    let nombre: String
    let categoria: String
    var id: String { nombre }
}

/// Lo que guardas de cada habilidad: puntos puestos a mano, si la llevas en la barra y
/// lo elegido en su árbol (variante y un modificador de cada par).
struct EstadoHabilidad: Codable, Equatable {
    var puntos = 0
    var usa = false
    var variante = 0
    var modA = 0
    var modB = 0
    var modC: Int?          // tercer grupo de mejoras (formas del Druida)

    init(puntos: Int = 0, usa: Bool = false, variante: Int = 0, modA: Int = 0, modB: Int = 0) {
        self.puntos = puntos
        self.usa = usa
        self.variante = variante
        self.modA = modA
        self.modB = modB
    }

    /// Los datos guardados antes de existir el árbol no traen variante ni modificadores.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        puntos = try c.decodeIfPresent(Int.self, forKey: .puntos) ?? 0
        usa = try c.decodeIfPresent(Bool.self, forKey: .usa) ?? false
        variante = try c.decodeIfPresent(Int.self, forKey: .variante) ?? 0
        modA = try c.decodeIfPresent(Int.self, forKey: .modA) ?? 0
        modB = try c.decodeIfPresent(Int.self, forKey: .modB) ?? 0
        modC = try c.decodeIfPresent(Int.self, forKey: .modC)
    }
}

/// Una mejora del árbol de una habilidad (variante o modificador).
struct MejoraHabilidad: Identifiable {
    let nombre: String
    let descripcion: String
    let icono: String
    var loh: Bool = false
    var id: String { nombre }
}

/// Habilidad del árbol con su texto en español y sus 3 variantes + 2 pares de modificadores.
struct HabilidadArbol: Identifiable {
    let slug: String
    let nombre: String
    let categoria: String
    let icono: String
    let etiquetas: [String]
    let coste: [String]
    let descripcion: String
    let siguiente: String
    let requisito: String
    let tipo: String
    let variantes: [MejoraHabilidad]
    let modsA: [MejoraHabilidad]
    let modsB: [MejoraHabilidad]
    var modsC: [MejoraHabilidad] = []
    var id: String { slug }
}

enum ArbolHabilidades {
    static let categorias: [String] = CatalogoHabilidades.categorias

    static func de(_ categoria: String) -> [HabilidadArbol] {
        todas.filter { $0.categoria == categoria }
    }

    static func buscar(_ nombre: String) -> HabilidadArbol? {
        let k = Comparador.clave(nombre)
        if k.isEmpty { return nil }
        if let a = todas.first(where: { Comparador.clave($0.nombre) == k }) { return a }
        return todas.first { Comparador.clave($0.slug) == k.replacingOccurrences(of: " ", with: "-") }
    }
}

enum CatalogoHabilidades {
    /// Categorías del Bárbaro (las que usa el árbol de habilidades).
    static let categorias = ["Básica", "Principal", "Defensiva", "Refriega", "Dominio de las armas", "Definitiva"]

    static func categorias(de clase: Clase) -> [String] {
        switch clase {
        case .druida: return ["Básica", "Principal", "Defensiva", "Compañero", "Cólera", "Definitiva"]
        case .paladin: return ["Básica", "Principal", "Aura", "Valor", "Justicia", "Definitiva"]
        case .brujo: return ["Básica", "Principal", "Defensiva", "Archidemonio", "Sigilo", "Definitiva", "Invocaciones innatas"]
        case .espiritista: return ["Básica", "Principal", "Focalización", "Defensiva", "Potencia", "Definitiva"]
        case .picaro: return ["Básica", "Principal", "Agilidad", "Subterfugio", "Imbuición", "Definitiva"]
        case .hechicero: return ["Básica", "Principal", "Defensiva", "Evocación", "Maestría", "Definitiva"]
        case .nigromante: return ["Básica", "Principal", "Cadáver", "Macabra", "Maldición", "Definitiva"]
        default: return ["Básica", "Principal", "Defensiva", "Refriega", "Dominio de las armas", "Definitiva"]
        }
    }

    private static let listaBarbaro: [(String, String)] = [
        ("Acometida", "Básica"), ("Desollar", "Básica"), ("Frenesí", "Básica"), ("Porrazo", "Básica"),
        ("Ataque doble", "Principal"), ("Ataque tectónico", "Principal"), ("Hender", "Principal"),
        ("Martillo de los Ancestros", "Principal"), ("Torbellino", "Principal"),
        ("Grito alentador", "Defensiva"), ("Grito desafiante", "Defensiva"), ("Piel férrea", "Defensiva"),
        ("Pisotón", "Defensiva"),
        ("Carga", "Refriega"), ("Grito de guerra", "Refriega"), ("Patada", "Refriega"), ("Salto ofensivo", "Refriega"),
        ("Golpe mortal", "Dominio de las armas"), ("Lanzamiento poderoso", "Dominio de las armas"),
        ("Ruptura", "Dominio de las armas"), ("Tenaza de acero", "Dominio de las armas"),
        ("Cólera de berserker", "Definitiva"), ("Llamada a los Ancestros", "Definitiva"),
        ("Vorágine de hierro", "Definitiva"),
    ]

    /// Druida: 26 habilidades, con los nombres en español de d4guides.gg (temporada 16).
    /// Entre comentarios, el nombre en inglés.
    private static let listaDruida: [(String, String)] = [
        ("Aguja de tierra", "Básica"),          // Earth Spike
        ("Desgarrar", "Básica"),                // Claw
        ("Golpe de tormenta", "Básica"),        // Storm Strike
        ("Vapulear", "Básica"),                 // Maul
        ("Cortante de viento", "Básica"),       // Wind Shear
        ("Pulverizar", "Principal"),            // Pulverize
        ("Alud", "Principal"),                  // Landslide
        ("Tornado", "Principal"),               // Tornado
        ("Tormenta de rayos", "Principal"),     // Lightning Storm
        ("Despedazar", "Principal"),            // Shred
        ("Estallido de piedras", "Principal"),  // Stone Burst
        ("Armadura de ciclón", "Defensiva"),    // Cyclone Armor
        ("Baluarte de tierra", "Defensiva"),    // Earthen Bulwark
        ("Rugido debilitante", "Defensiva"),    // Debilitating Roar
        ("Aullido de sangre", "Defensiva"),     // Blood Howl
        ("Enredadera venenosa", "Compañero"),   // Poison Creeper
        ("Lobos", "Compañero"),                 // Wolves
        ("Cuervos", "Compañero"),               // Ravens
        ("Huracán", "Cólera"),                  // Hurricane
        ("Atropellar", "Cólera"),               // Trample
        ("Peñasco", "Cólera"),                  // Boulder
        ("Rabia", "Cólera"),                    // Rabies
        ("Cataclismo", "Definitiva"),           // Cataclysm
        ("Petrificar", "Definitiva"),           // Petrify
        ("Ira de oso pardo", "Definitiva"),     // Grizzly Rage
        ("Lacerar", "Definitiva"),              // Lacerate
    ]

    /// Nigromante: 23 habilidades, con los nombres en español de d4guides.gg (temporada 15-16).
    private static let listaNigromante: [(String, String)] = [
        ("Astillas de hueso", "Básica"),        // Bone Splinters
        ("Cosechar", "Básica"),                 // Reap
        ("Descomponer", "Básica"),              // Decompose
        ("Hemorragia", "Básica"),               // Hemorrhage
        ("Lanza de hueso", "Principal"),        // Bone Spear
        ("Peste", "Principal"),                 // Blight
        ("Cercenar", "Principal"),              // Sever
        ("Andanada de sangre", "Principal"),    // Blood Surge
        ("Lanza de sangre", "Principal"),       // Blood Lance
        ("Mago esqueleto", "Principal"),        // Skeletal Mage
        ("Explosión de cadáveres", "Cadáver"),  // Corpse Explosion
        ("Zarcillos cadavéricos", "Cadáver"),   // Corpse Tendrils
        ("Guerrero esqueleto", "Cadáver"),      // Skeletal Warrior
        ("Bruma de sangre", "Macabra"),         // Blood Mist
        ("Espíritu de hueso", "Macabra"),       // Bone Spirit
        ("Prisión de huesos", "Macabra"),       // Bone Prison
        ("Gólem", "Macabra"),                   // Golem
        ("Doncella de hierro", "Maldición"),    // Iron Maiden
        ("Decrepitud", "Maldición"),            // Decrepify
        ("Ejército de muertos", "Definitiva"),  // Army of the Dead
        ("Tormenta de hueso", "Definitiva"),    // Bone Storm
        ("Ola de sangre", "Definitiva"),        // Blood Wave
        ("Escisión de alma", "Definitiva"),     // Soulrift
    ]

    /// Hechicero: 25 habilidades, con los nombres en español de d4guides.gg (temporada 16).
    private static let listaHechicero: [(String, String)] = [
        ("Chispa", "Básica"),                   // Spark
        ("Descarga de fuego", "Básica"),        // Fire Bolt
        ("Arco eléctrico", "Básica"),           // Arc Lash
        ("Descarga de escarcha", "Básica"),     // Frost Bolt
        ("Descarga de energía", "Principal"),   // Charged Bolts
        ("Orbe congelado", "Principal"),        // Frozen Orb
        ("Incinerar", "Principal"),             // Incinerate
        ("Bola de fuego", "Principal"),         // Fireball
        ("Cadena de rayos", "Principal"),       // Chain Lightning
        ("Esquirlas de hielo", "Principal"),    // Ice Shards
        ("Escudo de llamas", "Defensiva"),      // Flame Shield
        ("Nova de escarcha", "Defensiva"),      // Frost Nova
        ("Armadura de hielo", "Defensiva"),     // Ice Armor
        ("Teletransporte", "Defensiva"),        // Teleport
        ("Hidra", "Evocación"),                 // Hydra
        ("Hojas de hielo", "Evocación"),        // Ice Blades
        ("Lanza de rayos", "Evocación"),        // Lightning Spear
        ("Familiar", "Evocación"),              // Familiar
        ("Meteorito", "Maestría"),              // Meteor
        ("Ventisca", "Maestría"),               // Blizzard
        ("Bola de rayos", "Maestría"),          // Ball Lightning
        ("Muro de fuego", "Maestría"),          // Firewall
        ("Averno", "Definitiva"),               // Inferno
        ("Corrientes inestables", "Definitiva"),// Unstable Currents
        ("Congelación total", "Definitiva"),    // Deep Freeze
    ]

    /// Pícaro: 24 habilidades, con los nombres en español de d4guides.gg (temporada 16).
    private static let listaPicaro: [(String, String)] = [
        ("Buscacorazones", "Básica"),            // Heartseeker
        ("Traslación eviscerante", "Básica"),    // Blade Shift
        ("Golpe vigorizador", "Básica"),         // Invigorating Strike
        ("Pinchar", "Básica"),                   // Puncture
        ("Flecha impetuosa", "Básica"),          // Forceful Arrow
        ("Aluvión", "Principal"),                // Flurry
        ("Ráfaga", "Principal"),                 // Barrage
        ("Disparo penetrante", "Principal"),     // Penetrating Shot
        ("Hojas retorcidas", "Principal"),       // Twisting Blades
        ("Fuego rápido", "Principal"),           // Rapid Fire
        ("Danza de cuchillos", "Principal"),     // Dance of Knives
        ("Abrojos", "Agilidad"),                 // Caltrops
        ("Paso de las sombras", "Agilidad"),     // Shadow Step
        ("Carrera", "Agilidad"),                 // Dash
        ("Granada de humo", "Subterfugio"),      // Smoke Grenade
        ("Embozo oscuro", "Subterfugio"),        // Dark Shroud
        ("Trampa de veneno", "Subterfugio"),     // Poison Trap
        ("Ocultación", "Subterfugio"),           // Concealment
        ("Imbuición de frío", "Imbuición"),      // Cold Imbuement
        ("Imbuición de veneno", "Imbuición"),    // Poison Imbuement
        ("Imbuición de sombra", "Imbuición"),    // Shadow Imbuement
        ("Lluvia de flechas", "Definitiva"),     // Rain of Arrows
        ("Clon tenebroso", "Definitiva"),        // Shadow Clone
        ("Trampa mortal", "Definitiva"),         // Death Trap
    ]

    /// Espiritista (en d4guides.gg, «Espiritualista»): 24 habilidades, 4 por categoría, con los nombres de d4guides.gg.
    private static let listaEspiritista: [(String, String)] = [
        ("Puño marchitador", "Básica"), ("Trizar", "Básica"), ("Parterrocas", "Básica"), ("Perforatrueno", "Básica"),
        ("Mano aplastante", "Principal"), ("Arpar", "Principal"), ("Salva de cálamos", "Principal"), ("Aguijón", "Principal"),
        ("Vórtice", "Focalización"), ("Piel tóxica", "Focalización"), ("Ascender", "Focalización"), ("Estragador", "Focalización"),
        ("Azote", "Defensiva"), ("Piel blindada", "Defensiva"), ("Pisotón conmocionante", "Defensiva"), ("Contraataque", "Defensiva"),
        ("Resarcimiento", "Potencia"), ("Garra rauda", "Potencia"), ("Toque de la muerte", "Potencia"), ("Alas afiladas", "Potencia"),
        ("El Devorador", "Definitiva"), ("El Buscador", "Definitiva"), ("El Cazador", "Definitiva"), ("El Protector", "Definitiva"),
    ]

    /// Paladín: 24 habilidades, con los nombres en español de d4guides.gg (temporada 16).
    private static let listaPaladin: [(String, String)] = [
        ("Enfrentamiento", "Básica"), ("Saeta sagrada", "Básica"), ("Blandir", "Básica"), ("Avanzar", "Básica"),
        ("Martillo bendito", "Principal"), ("Ahínco", "Principal"), ("Escudo bendito", "Principal"),
        ("Golpe de escudo", "Principal"), ("Lanza divina", "Principal"),
        ("Aura desafiante", "Aura"), ("Aura de Luz sagrada", "Aura"), ("Aura de fanatismo", "Aura"),
        ("Estrella caída", "Valor"), ("Carga con escudo", "Valor"), ("Reunir", "Valor"), ("Égida", "Valor"),
        ("Consagración", "Justicia"), ("Punición", "Justicia"), ("Lanza de los cielos", "Justicia"), ("Purificar", "Justicia"),
        ("Furia celeste", "Definitiva"), ("Cénit", "Definitiva"), ("Fortaleza", "Definitiva"), ("Árbitro justiciero", "Definitiva"),
    ]

    /// Brujo: 28 habilidades, con los nombres en español de d4guides.gg (temporada 16).
    /// «Invocaciones innatas» sale en inglés en la web («Innate Summons»); el nombre es nuestro.
    private static let listaBrujo: [(String, String)] = [
        ("Bomba fundida", "Básica"), ("Comandar a los caídos", "Básica"), ("Fatalidad", "Básica"), ("Aguijón daemónico", "Básica"),
        ("Grito llameante", "Principal"), ("Bombardeo", "Principal"), ("Cadenas umbrías", "Principal"),
        ("Garras pavorosas", "Principal"), ("Fractura infernal", "Principal"),
        ("Paso abisal", "Defensiva"), ("Prisión oscura", "Defensiva"), ("Muro de agonía", "Defensiva"), ("Despojo torturado", "Defensiva"),
        ("Aliento infernal", "Archidemonio"), ("Centinela profano", "Archidemonio"),
        ("Desenfreno", "Archidemonio"), ("Agarre de tirano", "Archidemonio"),
        ("Sigilo de caos", "Sigilo"), ("Sigilo de invocación", "Sigilo"), ("Sigilo desestabilizador", "Sigilo"),
        ("Maligno de Abadón", "Definitiva"), ("Enjambre terrorífico", "Definitiva"),
        ("Apocalipsis", "Definitiva"), ("Metamorfosis", "Definitiva"),
        ("Invocar a Valloch", "Invocaciones innatas"), ("Invocar a Laalish", "Invocaciones innatas"),
        ("Invocar a Abodian", "Invocaciones innatas"), ("Invocar a Ae'grom", "Invocaciones innatas"),
    ]

    private static func lista(de clase: Clase) -> [(String, String)] {
        switch clase {
        case .barbaro: return listaBarbaro
        case .druida: return listaDruida
        case .nigromante: return listaNigromante
        case .hechicero: return listaHechicero
        case .picaro: return listaPicaro
        case .espiritista: return listaEspiritista
        case .paladin: return listaPaladin
        case .brujo: return listaBrujo
        }
    }

    /// Habilidades del Bárbaro (las usa el árbol de habilidades).
    static let todas: [HabilidadInfo] = lista(de: .barbaro).map { HabilidadInfo(nombre: $0.0, categoria: $0.1) }

    static func todas(de clase: Clase) -> [HabilidadInfo] {
        lista(de: clase).map { HabilidadInfo(nombre: $0.0, categoria: $0.1) }
    }

    static func de(_ categoria: String) -> [HabilidadInfo] { todas.filter { $0.categoria == categoria } }

    static func de(_ categoria: String, clase: Clase) -> [HabilidadInfo] {
        todas(de: clase).filter { $0.categoria == categoria }
    }

    /// Busca por nombre en las clases con habilidades (primero el Bárbaro).
    static func buscar(_ nombre: String) -> HabilidadInfo? {
        let k = Comparador.clave(nombre)
        if k.isEmpty { return nil }
        for c in Clase.allCases {
            if let h = todas(de: c).first(where: { Comparador.clave($0.nombre) == k }) { return h }
        }
        return nil
    }
}

/// Puntos de habilidad que dan las piezas equipadas: «+3 a Torbellino» o «+1 a todas las habilidades [principales]».
enum RangosEquipo {
    private static let raices: [String: String] = [
        "Básica": "basic", "Principal": "principal", "Defensiva": "defensiv",
        "Refriega": "refriega", "Dominio de las armas": "dominio", "Definitiva": "definitiv",
        "Compañero": "compan", "Cólera": "colera",
        "Aura": "aura", "Valor": "valor", "Justicia": "justicia",
        "Archidemonio": "archidemonio", "Sigilo": "sigilo", "Invocaciones innatas": "invocaciones",
        "Focalización": "focalizacion", "Potencia": "potencia",
        "Agilidad": "agilidad", "Subterfugio": "subterfugio", "Imbuición": "imbuicion",
        "Evocación": "evocacion", "Maestría": "maestria",
        "Cadáver": "cadaver", "Macabra": "macabr", "Maldición": "maldicion",
    ]

    private static func coincidencias(_ patron: String, en texto: String) -> [[String]] {
        guard let re = try? NSRegularExpression(pattern: patron) else { return [] }
        let ns = texto as NSString
        return re.matches(in: texto, range: NSRange(location: 0, length: ns.length)).map { m in
            (1..<m.numberOfRanges).map { i in
                let r = m.range(at: i)
                return r.location == NSNotFound ? "" : ns.substring(with: r)
            }
        }
    }

    static func de(_ o: Objeto, _ h: HabilidadInfo) -> Int {
        var n = de(texto: o.texto, h)
        if n == 0, h.nombre == "Torbellino" { n = Int(o.stats[.torbellino] ?? 0) }
        return n
    }

    static func de(texto: String, _ h: HabilidadInfo) -> Int {
        let t = Lector.normaliza(texto)
        var n = 0
        let nombre = NSRegularExpression.escapedPattern(for: Lector.normaliza(h.nombre))
        let propia = #"([0-9]+)\s*(?:rangos?\s*)?(?:de|a|en)\s+(?:la\s+habilidad\s+)?"# + nombre + #"(?![a-z])"#
        for g in coincidencias(propia, en: t) { n += Int(g[0]) ?? 0 }
        let todas = #"([0-9]+)\s*(?:rangos?\s*)?(?:de|a)\s+todas\s+las\s+habilidades([^\n.,;0-9]{0,30})"#
        for g in coincidencias(todas, en: t) {
            let resto = g[1]
            let concreta = raices.values.contains { resto.contains($0) }
            if !concreta || resto.contains(raices[h.categoria] ?? "§") { n += Int(g[0]) ?? 0 }
        }
        // «+2 a las habilidades principales» (sin la palabra «todas»).
        if let raiz = raices[h.categoria] {
            let grupo = #"\+\s*([0-9]+)\s*(?:rangos?\s*)?(?:de|a)\s+(?:las\s+)?habilidades\s+(?:de\s+)?"# + raiz
            for g in coincidencias(grupo, en: t) { n += Int(g[0]) ?? 0 }
        }
        return n
    }
}

extension Datos {
    func estadoHabilidad(_ h: HabilidadInfo) -> EstadoHabilidad {
        dano.misHabilidades?[h.nombre] ?? EstadoHabilidad()
    }

    func rangosEquipo(_ h: HabilidadInfo, equipo otro: [Ranura: Objeto]? = nil) -> Int {
        fuentesRango(h, equipo: otro).reduce(0) { $0 + $1.rangos }
    }

    func rangoTotal(_ h: HabilidadInfo, equipo otro: [Ranura: Objeto]? = nil) -> Int {
        estadoHabilidad(h).puntos + rangosEquipo(h, equipo: otro)
    }

    /// Cambia lo guardado de una habilidad (puntos, uso o elección del árbol) y lo persiste.
    func modificarHabilidad(_ h: HabilidadInfo, _ cambio: (inout EstadoHabilidad) -> Void) {
        var d = dano.misHabilidades ?? [:]
        var e = d[h.nombre] ?? EstadoHabilidad()
        cambio(&e)
        e.puntos = max(0, e.puntos)
        d[h.nombre] = e
        dano.misHabilidades = d
    }
}

/// Icono de cada habilidad en las 8 clases (Recursos/iconos_habilidades.json: "clase:nombre" → dirección).
enum IconosHabilidad {
    private static let tabla: [String: String] = {
        guard let ruta = Bundle.main.path(forResource: "iconos_habilidades", ofType: "json"),
              let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: String].self, from: datos) else { return [:] }
        return t
    }()

    static func url(_ nombre: String, clase: Clase) -> URL? {
        tabla[String(describing: clase) + ":" + nombre].flatMap { URL(string: $0) }
    }
}

struct HabilidadesVista: View {
    @EnvironmentObject var datos: Datos

    private func estado(_ h: HabilidadInfo) -> Binding<EstadoHabilidad> {
        Binding(
            get: { datos.estadoHabilidad(h) },
            set: {
                var d = datos.dano.misHabilidades ?? [:]
                d[h.nombre] = $0
                datos.dano.misHabilidades = d
            })
    }

    private var usadas: Int {
        CatalogoHabilidades.todas(de: datos.clase).filter { datos.estadoHabilidad($0).usa }.count
    }

    var body: some View {
        List {
            Section {
                Text("Llevas \(usadas) habilidades marcadas (en el juego caben 6 en la barra).").font(.footnote)
            } footer: {
                Text("Pon a mano los puntos que gastaste en cada una. Los puntos que dan las piezas («+3 a Torbellino», «+1 a todas las habilidades») se leen del texto de tu equipo y se suman solos.")
            }.listRowBackground(Color.clear)
            ForEach(CatalogoHabilidades.categorias(de: datos.clase), id: \.self) { cat in
                Section(cat) {
                    ForEach(CatalogoHabilidades.de(cat, clase: datos.clase)) { h in fila(h) }
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle("Habilidades")
    }

    @ViewBuilder private func fila(_ h: HabilidadInfo) -> some View {
        let e = estado(h)
        let eq = datos.rangosEquipo(h)
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: e.usa) {
                HStack(spacing: 10) {
                    AsyncImage(url: IconosHabilidad.url(h.nombre, clase: datos.clase)) { img in
                        img.resizable().scaledToFit()
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.08))
                    }
                    .frame(width: 40, height: 40)
                    Text(h.nombre).font(.subheadline.bold())
                }
            }
            LabeledContent("Puntos puestos") {
                TextField("0", value: e.puntos, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Equipo y dijes", value: "+\(eq)")
            LabeledContent("Total", value: "\(e.wrappedValue.puntos + eq)")
            if e.wrappedValue.usa {
                Button("Calcular el daño con esta") {
                    datos.dano.habilidad.nombre = h.nombre
                }
                .font(.footnote)
            }
        }
    }
}
