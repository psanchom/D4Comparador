import SwiftUI

/// Glifos legendarios del Paragon (textos de la base de datos, a nivel 100).
struct GlifoInfo: Identifiable {
    enum Base {
        /// «Por cada 5 de <atributo> adquirida al alcance, … X% …»: valor por cada 5 puntos y qué mejora.
        case porCinco(Double, String)
        /// «Otorga un bonus de X% a todos los nodos <tipo> al alcance».
        case nodos(TipoNodo, Double)
    }
    let id: String          // recurso gl_<id>.png: id corto con PNG local (Bárbaro) o id del juego (icono web)
    let nombre: String
    let attr: String        // Str, Dex, Int, Will
    let umbral: Int         // atributo necesario en el radio para el bonus adicional
    let base: Base
    let adicional: String
    let legendario: String
}

enum Glifos {
    /// Los 23 originales del Bárbaro, con sus PNG locales (el id es el nombre corto).
    static let originales: [GlifoInfo] = [
        GlifoInfo(id: "ambidiestro", nombre: "Ambidiestro", attr: "Str", umbral: 40, base: .nodos(.magico, 272.5),
                  adicional: "Infliges un 15%[x] más de daño al usar armas de una mano.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "atraccion_mortal", nombre: "Atracción mortal", attr: "Dex", umbral: 25, base: .porCinco(18.5, "más de daño en las habilidades que cambian a un arma diferente"),
                  adicional: "Cambiar de armas tiene un 18% de probabilidad de hacer que el daño de la habilidad aseste un golpe crítico.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "bebedor", nombre: "Bebedor", attr: "Will", umbral: 25, base: .porCinco(8.1, "más de daño en estado saludable"),
                  adicional: "Obtienes un 5%[x] más de daño y 5%[+] más de curación de pociones por cada una que te falte, hasta un máximo de 20%[x] por poción.", legendario: "Aumenta un 12,2%[x] el daño en estado saludable."),
        GlifoInfo(id: "colera", nombre: "Cólera", attr: "Dex", umbral: 25, base: .porCinco(12.5, "más de daño de golpe crítico"),
                  adicional: "Las habilidades que asesten golpes críticos generan 3 de furia.", legendario: "Aumenta un 14,2%[x] el daño de golpe crítico."),
        GlifoInfo(id: "contendiente", nombre: "Contendiente", attr: "Str", umbral: 40, base: .nodos(.normal, 100),
                  adicional: "Infliges un 18%[x] más de daño a los enemigos de élite.", legendario: "Aumenta un 14,2%[x] el daño contra enemigos de élite."),
        GlifoInfo(id: "desentranar", nombre: "Desentrañar", attr: "Will", umbral: 25, base: .porCinco(8.3, "más de daño de sangrado"),
                  adicional: "Infliges un 15%[x] más de daño en el tiempo.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "dominar", nombre: "Dominar", attr: "Will", umbral: 25, base: .porCinco(1.5, "más de daño por carga de arrollamiento"),
                  adicional: "Cada 12 s, obtienes una carga de arrollamiento.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "explotar", nombre: "Explotar", attr: "Dex", umbral: 25, base: .porCinco(6.5, "más de daño a objetivos vulnerables"),
                  adicional: "Cuando infliges daño a un enemigo, se vuelve vulnerable durante 3 s. Este efecto no puede ocurrir más de una vez cada 5 s por enemigo.", legendario: "Aumenta un 10,4%[x] el daño contra objetivos vulnerables."),
        GlifoInfo(id: "hirviente", nombre: "Hirviente", attr: "Str", umbral: 40, base: .porCinco(4.3, "más de daño al usar una espada"),
                  adicional: "Al usar una espada, obtienes 5 de furia al matar a un enemigo.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "impavido", nombre: "Impávido", attr: "Will", umbral: 25, base: .porCinco(6.5, "más de daño mientras tienes fortificación"),
                  adicional: "Obtienes hasta un 15% de reducción de daño cuanta más fortificación tengas.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "ira", nombre: "Ira", attr: "Str", umbral: 40, base: .porCinco(6.5, "más de daño mientras tienes vesania"),
                  adicional: "Mientras tienes vesania, sufres un 10% menos de daño de enemigos de élite.", legendario: "Infliges un 12,2%[x] más de daño a los enemigos cercanos."),
        GlifoInfo(id: "maestro_de_armas", nombre: "Maestro de armas", attr: "Dex", umbral: 25, base: .nodos(.raro, 272.5),
                  adicional: "Golpear con una habilidad de dominio de las armas reduce 2 s el tiempo de reutilización activo de otra habilidad de dominio de las armas al azar.", legendario: "Aumenta un 14,2%[x] el daño con habilidades de dominio de las armas."),
        GlifoInfo(id: "mariscal", nombre: "Mariscal", attr: "Str", umbral: 40, base: .nodos(.magico, 272.5),
                  adicional: "Tras lanzar una habilidad de grito, el tiempo de reutilización activo del resto de habilidades que no sean de grito se reduce 2,0 s. Si se usa Grito alentador, entonces se reduce un 20% el coste de furia de la siguiente habilidad principal.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "pelear", nombre: "Pelear", attr: "Will", umbral: 25, base: .nodos(.raro, 272.5),
                  adicional: "Las habilidades de refriega infligen un 25%[x] más de daño.", legendario: "Aumenta un 18,0%[x] el daño con habilidades de refriega."),
        GlifoInfo(id: "poderio", nombre: "Poderío", attr: "Str", umbral: 40, base: .nodos(.magico, 272.5),
                  adicional: "Infliges un 8%[x] más de daño al usar armas de dos manos.", legendario: "Infliges un 20,0%[x] más de daño a enemigos saludables y heridos."),
        GlifoInfo(id: "remolino", nombre: "Remolino", attr: "Str", umbral: 40, base: .porCinco(31.1, "más de daño de tus Tolvaneras"),
                  adicional: "Infliges un 13%[x] más de daño durante 4 s tras crear una Tolvanera.", legendario: "Aumenta un 30,1%[x] el daño de las tolvaneras."),
        GlifoInfo(id: "retumbo", nombre: "Retumbo", attr: "Str", umbral: 40, base: .porCinco(31.1, "más de daño de tus Terremotos"),
                  adicional: "Infliges un 3%[x] más de daño a jefes y enemigos afectados por control de masas por cada Terremoto activo, hasta un máximo de un 15%[x].", legendario: "Aumenta un 30,1%[x] el daño de los terremotos."),
        GlifoInfo(id: "tajador", nombre: "Tajador", attr: "Str", umbral: 40, base: .porCinco(5.56, "más de daño al usar un hacha"),
                  adicional: "Al usar un hacha, infliges un 12%[x] más de daño de golpe crítico.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "territorial", nombre: "Territorial", attr: "Dex", umbral: 25, base: .porCinco(8.3, "más de daño a objetivos cercanos"),
                  adicional: "Obtienes un 15% de reducción de daño contra enemigos cercanos.", legendario: "Aumenta un 10,4%[x] el daño contra objetivos vulnerables."),
        GlifoInfo(id: "triturador", nombre: "Triturador", attr: "Str", umbral: 40, base: .porCinco(4.3, "más de daño al usar una maza o un mangual"),
                  adicional: "Cuando empuñas una maza o un mangual, los ataques mientras tienes una carga de arrollamiento infligen un 15%[x] más de daño.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "venganza", nombre: "Venganza", attr: "Will", umbral: 25, base: .nodos(.raro, 218),
                  adicional: "Infligir daño de espinas a un enemigo aumenta un 1%[x] todo el daño que le infliges, hasta un máximo de un 15%[x], durante 10 s.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "verdugo", nombre: "Verdugo", attr: "Str", umbral: 40, base: .porCinco(5.6, "más de daño al usar un arma de asta"),
                  adicional: "Al usar un arma de asta, infliges un 15%[x] más de daño.", legendario: "Aumenta un 10,4%[x] el daño."),
        GlifoInfo(id: "zampasangre", nombre: "Zampasangre", attr: "Dex", umbral: 25, base: .porCinco(6.5, "más de daño a objetivos con sangrado"),
                  adicional: "Infliges un 10%[x] más de daño a enemigos afectados por daño en el tiempo.", legendario: "Aumenta un 10,4%[x] el daño."),
    ]

    /// Los de las siete clases restantes (Recursos/glifos_clases.json; id = archivo del juego, icono web).
    static let nuevos: [GlifoInfo] = cargarClases()

    /// Todos los glifos: los originales primero (si un nombre se repite entre clases, manda el del Bárbaro).
    static let todos: [GlifoInfo] = originales + nuevos

    /// ¿Pertenece el glifo a esa clase? Los cargados del JSON llevan el id de su archivo del juego; los
    /// originales tienen id corto y solo sirven en otra clase si es el mismo glifo del juego (compartido).
    static func pertenece(_ g: GlifoInfo, a clase: Clase) -> Bool {
        guard let e = ParagonES.glifos(de: clase).first(where: { Comparador.clave($0.es) == Comparador.clave(g.nombre) }) else { return false }
        if e.id == g.id { return true }
        return slugsOriginales.contains(g.id) && idsBarbaro.contains(e.id)
    }
    private static let idsBarbaro = Set(ParagonES.glifos(de: .barbaro).map(\.id))
    private static let slugsOriginales = Set(originales.map(\.id))

    /// Busca el glifo de esa clase por su nombre (con o sin «(Bárbaro)», en mayúsculas o minúsculas, con o sin tildes).
    static func buscar(_ nombre: String, clase: Clase) -> GlifoInfo? {
        for candidato in [nombre, Traductor.es(nombre)] {
            let k = Comparador.clave(candidato)
            if k.isEmpty { continue }
            if let g = todos.first(where: { Comparador.clave($0.nombre) == k && pertenece($0, a: clase) }) { return g }
            if let g = todos.first(where: { k.hasPrefix(Comparador.clave($0.nombre)) && pertenece($0, a: clase) }) { return g }
        }
        return nil
    }

    /// Carga Recursos/glifos_clases.json (cifras a nivel 100 y textos en español).
    private static func cargarClases() -> [GlifoInfo] {
        struct Crudo: Decodable {
            let id: String
            let nombre: String
            let attr: String
            let umbral: Int
            let base: [Dato]
            let adicional: String
            let legendario: String
            enum Dato: Decodable {
                case texto(String), numero(Double)
                init(from d: Decoder) throws {
                    let c = try d.singleValueContainer()
                    if let s = try? c.decode(String.self) { self = .texto(s) } else { self = .numero(try c.decode(Double.self)) }
                }
            }
        }
        guard let ruta = Bundle.main.path(forResource: "glifos_clases", ofType: "json"),
              let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let crudos = try? JSONDecoder().decode([Crudo].self, from: datos) else { return [] }
        var res: [GlifoInfo] = []
        for c in crudos {
            guard c.base.count >= 3, case .texto(let tipo) = c.base[0] else { continue }
            let base: GlifoInfo.Base
            switch tipo {
            case "porCinco":
                guard case .numero(let v) = c.base[1], case .texto(let que) = c.base[2] else { continue }
                base = .porCinco(v, que)
            case "nodos":
                guard case .texto(let t) = c.base[1], case .numero(let v) = c.base[2],
                      let tn = TipoNodo(rawValue: t) else { continue }
                base = .nodos(tn, v)
            default: continue
            }
            res.append(GlifoInfo(id: c.id, nombre: c.nombre, attr: c.attr, umbral: c.umbral,
                                 base: base, adicional: c.adicional, legendario: c.legendario))
        }
        return res
    }
}

/// Lo que da el glifo de un tablero con los nodos marcados.
struct GlifoResultado {
    let glifo: GlifoInfo
    let radio: Int
    let radioManual: Bool
    let nivel: Int?
    let nodosEnRadio: Int
    let puntos: Double              // atributo del glifo dentro del radio (con los nodos potenciados)
    let adicionalActivo: Bool
    let legendarioActivo: Bool?     // nil: no sabemos el nivel
    let baseTexto: String
    let baseDeFoto: Bool            // el número viene de tu foto/texto y no del nivel 100
    let extra: [String: Double]     // lo que suman de más los nodos potenciados (entra en el total del tablero)
    var valorBase: Double = 0       // número del bono base: por cada 5 puntos, o % a los nodos
}

enum GlifoCalculo {
    static let atributos = ["Str", "Dex", "Int", "Will"]

    /// Radio del glifo: el que escribiste o, si no, el del nivel (3 hasta el 24, 4 del 25 al 49, 5 desde el 50).
    static func radio(nivel: Int?, manual: Int?) -> Int {
        if let m = manual, m > 0 { return m }
        guard let n = nivel, n > 0 else { return 5 }
        return n >= 50 ? 5 : (n >= 25 ? 4 : 3)
    }

    static func glifo(de t: Tablero, clase: Clase) -> GlifoInfo? {
        for n in [t.glifoNombreFoto, t.glifo] {
            if let n, !n.isEmpty, let g = Glifos.buscar(n, clase: clase) { return g }
        }
        return nil
    }

    static func f(_ x: Double) -> String {
        var s = String(format: "%.2f", x)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s.replacingOccurrences(of: ".", with: ",")
    }

    static func evaluar(plano: PlanoTablero, activos: Set<Int>, tablero t: Tablero?) -> GlifoResultado? {
        // Cada clase se sirve de sus propios glifos: los nombres repetidos entre clases no se cruzan.
        guard let t, let clase = Planos.clase(del: plano.id), let g = glifo(de: t, clase: clase),
              let hueco = plano.nodos.first(where: { $0.tipo == .hueco }) else { return nil }
        let r = radio(nivel: t.glifoNivel, manual: t.glifoRadio)
        var bonus = 0.0
        var tipoBonus: TipoNodo?
        var baseDeFoto = false
        var valorBase = 0.0
        switch g.base {
        case .nodos(let tp, let pct):
            tipoBonus = tp
            if let v = t.glifoValor, v > 0 { bonus = v / 100; baseDeFoto = true } else { bonus = pct / 100 }
            valorBase = bonus * 100
        case .porCinco:
            break
        }
        var attrs: [String: Double] = [:]
        var extra: [String: Double] = [:]
        var dentro = 0
        var marcadosTipo = 0
        for i in activos {
            guard let n = plano.porIndice[i], n.tipo != .hueco,
                  abs(n.col - hueco.col) + abs(n.fila - hueco.fila) <= r else { continue }
            dentro += 1
            if tipoBonus == n.tipo { marcadosTipo += 1 }
            let potenciado = (tipoBonus == n.tipo) ? bonus : 0
            for (k, v) in ParagonCalculo.efectoNodo(n) {
                if atributos.contains(k) { attrs[k, default: 0] += v * (1 + potenciado) }
                if potenciado > 0 { extra[k, default: 0] += v * potenciado }
            }
        }
        let puntos = attrs[g.attr] ?? 0
        var texto = ""
        switch g.base {
        case .porCinco(let v100, let que):
            let v = (t.glifoValor ?? 0) > 0 ? (t.glifoValor ?? v100) : v100
            baseDeFoto = (t.glifoValor ?? 0) > 0
            valorBase = v
            let veces = (puntos / 5).rounded(.down)
            texto = "\(Int(veces)) × \(f(v))% = +\(f(veces * v))% \(que)"
        case .nodos(let tp, _):
            let plural = tp == .magico ? "mágicos" : (tp == .raro ? "raros" : (tp == .legendario ? "legendarios" : "normales"))
            texto = "+\(f(bonus * 100))% a los nodos \(plural) del radio (\(marcadosTipo) marcados)"
        }
        let leg: Bool? = t.glifoNivel.map { $0 >= 51 }
        var res = GlifoResultado(glifo: g, radio: r, radioManual: (t.glifoRadio ?? 0) > 0, nivel: t.glifoNivel,
                                 nodosEnRadio: dentro, puntos: puntos, adicionalActivo: puntos >= Double(g.umbral),
                                 legendarioActivo: leg, baseTexto: texto, baseDeFoto: baseDeFoto, extra: extra)
        res.valorBase = valorBase
        return res
    }
}

/// Resumen del glifo de un tablero para las pantallas.
struct ResumenGlifoVista: View {
    let r: GlifoResultado
    var body: some View {
        let attr = ParagonCalculo.nombres[r.glifo.attr] ?? r.glifo.attr
        VStack(alignment: .leading, spacing: 6) {
            Text("Glifo: \(r.glifo.nombre)").font(.subheadline.bold())
            Text("Radio \(r.radio)\(r.radioManual ? " (escrito a mano)" : (r.nivel != nil ? " (según el nivel)" : " (sin nivel: se supone 5)")) · \(r.nodosEnRadio) nodos marcados dentro")
                .font(.footnote)
            Text("\(attr) en el radio: \(Int(r.puntos)) · necesita \(r.glifo.umbral) \(r.puntos >= Double(r.glifo.umbral) ? "✓" : "✗")")
                .font(.footnote).foregroundStyle(r.adicionalActivo ? Color.green : Color.orange)
            Text("Bono base: " + r.baseTexto).font(.footnote)
            Text("Bonus adicional \(r.adicionalActivo ? "ACTIVO" : "sin cumplir"): \(r.glifo.adicional)")
                .font(.footnote).foregroundStyle(r.adicionalActivo ? Color.primary : Color.secondary)
            switch r.legendarioActivo {
            case .some(true):
                Text("Bonus legendario ACTIVO (nivel \(r.nivel ?? 0)): \(r.glifo.legendario)").font(.footnote)
            case .some(false):
                Text("Bonus legendario sin desbloquear (hace falta nivel 51; tienes \(r.nivel ?? 0)): \(r.glifo.legendario)")
                    .font(.footnote).foregroundStyle(.secondary)
            case .none:
                Text("Bonus legendario (se activa desde el nivel 51; pon el nivel del glifo): \(r.glifo.legendario)")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Text(r.baseDeFoto ? "El número base sale de tu foto o texto." : "Números del glifo a nivel 100. Si tu nivel es otro, añade tu glifo con foto para usar tus cifras.")
                .font(.caption2).foregroundStyle(.secondary)
        }
    }
}
