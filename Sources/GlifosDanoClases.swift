import Foundation

/// Qué suma al daño cada glifo de las clases que no son el Bárbaro
/// (Recursos/glifos_dano.json, generado con Herramientas/generar_glifos_dano.py).
/// El Bárbaro y los glifos compartidos con él siguen en `GlifoDano.reglas`.
enum GlifosDanoClases {
    private struct Regla: Decodable {
        let v: Double
        let c: String           // vacío = siempre
        let critico: Bool?
    }
    private struct Glifo: Decodable {
        let legendario: Regla
        let adicional: Regla?
        let base: String?       // «hoja», «siempre», «no» o la condición que marcas tú
    }

    private static let datos: [String: Glifo] = {
        guard let ruta = Bundle.main.path(forResource: "glifos_dano", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: Glifo].self, from: d) else { return [:] }
        return t
    }()

    static func base(_ id: String) -> String? { datos[id]?.base }

    static func reglas(_ id: String) -> [ReglaGlifo] {
        guard let g = datos[id] else { return [] }
        var res: [ReglaGlifo] = []
        if let a = g.adicional { res.append(regla(a, .adicional, clave: "gl:\(id):adicional")) }
        res.append(regla(g.legendario, .legendario, clave: "gl:\(id):legendario"))
        return res
    }

    private static func regla(_ r: Regla, _ origen: ReglaGlifo.Origen, clave: String) -> ReglaGlifo {
        let cond: ReglaGlifo.Cond
        switch r.c {
        case "": cond = .siempre
        case "vulnerable": cond = .situacion(.vulnerable)
        case "elite": cond = .situacion(.elite)
        case "cercanos": cond = .situacion(.cercanos)
        case "saludable": cond = .situacion(.estadoSaludable)
        case "saludablesOHeridos": cond = .cualquiera([.saludables, .heridos])
        default: cond = .manual(clave: clave, texto: r.c)
        }
        return ReglaGlifo(origen: origen, valor: r.v, tipo: r.critico == true ? .multCritico : .mult, cond: cond)
    }
}

extension Datos {
    /// Condiciones de mis glifos que hay que marcar a mano (solo las de bonos ya desbloqueados).
    var glifosConCondicion: [(clave: String, titulo: String)] {
        var res: [(clave: String, titulo: String)] = []
        for (_, r) in glifosMios() {
            let g = r.glifo
            func anadir(_ clave: String, _ texto: String) {
                if !res.contains(where: { $0.clave == clave }) { res.append((clave, "\(g.nombre): \(texto)")) }
            }
            if let b = GlifosDanoClases.base(g.id), !["hoja", "no", "siempre"].contains(b) {
                anadir("gl:\(g.id):base", b)
            }
            for regla in GlifoDano.reglas(g.id) {
                let activo = regla.origen == .adicional ? r.adicionalActivo : (r.legendarioActivo == true)
                if activo, case .manual(let clave, let texto) = regla.cond { anadir(clave, texto) }
            }
        }
        return res
    }
}
