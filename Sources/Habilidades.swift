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
    var id: String { slug }
}

enum ArbolHabilidades {
    static let categorias = CatalogoHabilidades.categorias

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
    static let categorias = ["Básica", "Principal", "Defensiva", "Refriega", "Dominio de las armas", "Definitiva"]

    private static let lista: [(String, String)] = [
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

    static let todas: [HabilidadInfo] = lista.map { HabilidadInfo(nombre: $0.0, categoria: $0.1) }

    static func de(_ categoria: String) -> [HabilidadInfo] { todas.filter { $0.categoria == categoria } }

    static func buscar(_ nombre: String) -> HabilidadInfo? {
        let k = Comparador.clave(nombre)
        if k.isEmpty { return nil }
        return todas.first { Comparador.clave($0.nombre) == k }
    }
}

/// Puntos de habilidad que dan las piezas equipadas: «+3 a Torbellino» o «+1 a todas las habilidades [principales]».
enum RangosEquipo {
    private static let raices: [String: String] = [
        "Básica": "basic", "Principal": "principal", "Defensiva": "defensiv",
        "Refriega": "refriega", "Dominio de las armas": "dominio", "Definitiva": "definitiv",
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
        let t = Lector.normaliza(o.texto)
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
        if n == 0, h.nombre == "Torbellino" { n = Int(o.stats[.torbellino] ?? 0) }
        return n
    }
}

extension Datos {
    func estadoHabilidad(_ h: HabilidadInfo) -> EstadoHabilidad {
        dano.misHabilidades?[h.nombre] ?? EstadoHabilidad()
    }

    func rangosEquipo(_ h: HabilidadInfo) -> Int {
        equipo.values.reduce(0) { $0 + RangosEquipo.de($1, h) }
    }

    func rangoTotal(_ h: HabilidadInfo) -> Int { estadoHabilidad(h).puntos + rangosEquipo(h) }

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
        CatalogoHabilidades.todas.filter { datos.estadoHabilidad($0).usa }.count
    }

    var body: some View {
        List {
            Section {
                Text("Llevas \(usadas) habilidades marcadas (en el juego caben 6 en la barra).").font(.footnote)
            } footer: {
                Text("Pon a mano los puntos que gastaste en cada una. Los puntos que dan las piezas («+3 a Torbellino», «+1 a todas las habilidades») se leen del texto de tu equipo y se suman solos.")
            }
            ForEach(CatalogoHabilidades.categorias, id: \.self) { cat in
                Section(cat) {
                    ForEach(CatalogoHabilidades.de(cat)) { h in fila(h) }
                }
            }
        }
        .navigationTitle("Habilidades")
    }

    @ViewBuilder private func fila(_ h: HabilidadInfo) -> some View {
        let e = estado(h)
        let eq = datos.rangosEquipo(h)
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: e.usa) { Text(h.nombre).font(.subheadline.bold()) }
            LabeledContent("Puntos puestos") {
                TextField("0", value: e.puntos, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Del equipo", value: "+\(eq)")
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
