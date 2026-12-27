import Foundation

/// Un atributo que pide un nodo raro para dar su bono adicional.
struct RequisitoUmbral {
    let atributo: Campo
    let minimo: Int
    let tienes: Int?         // nil = la hoja de ese personaje o build no trae ese atributo
}

/// Bono adicional de un nodo raro activo: se consigue al llegar a uno o dos atributos.
/// El Bárbaro los lee de `GuiaNodos`; las demás clases, de `UmbralesClases`.
struct BonoUmbral {
    let nodo: String
    let clave: String        // la misma clave que usa `ParagonCalculo`
    let valor: Double
    let requisitos: [RequisitoUmbral]
    var activo: Bool { requisitos.allSatisfy { ($0.tienes ?? -1) >= $0.minimo } }

    var linea: String {
        let pct = ["recurso", "recursoMatar", "recursoMax", "espinas"].contains(clave) ? "" : " %"
        let que = "\(nodo): +\(formato(valor))\(pct) \(ParagonCalculo.nombres[clave] ?? clave)"
        let faltan = requisitos.filter { $0.tienes == nil }
        if !faltan.isEmpty {
            let pide = faltan.map { "\($0.atributo.rawValue) \($0.minimo)" }.joined(separator: " y ")
            return "? \(que) (falta en la hoja; pide \(pide))"
        }
        let detalle = requisitos.map { "\($0.atributo.rawValue) \($0.tienes ?? 0) de \($0.minimo)" }
        return "\(activo ? "✓" : "✗") \(que) (\(detalle.joined(separator: " y ")))"
    }
}

/// Bonos adicionales de los nodos raros de las clases que no son el Bárbaro
/// (Recursos/umbrales_clases.json, generado con Herramientas/extraer_umbrales.py a partir de d4data).
enum UmbralesClases {
    struct Nodo: Decodable {
        let es: String
        let bonos: [Bono]
        let req: [Requisito]
    }
    struct Bono: Decodable {
        let clave: String
        let valor: Double
        /// «+17,5 % Daño a…» (los recursos y las espinas no van en porcentaje).
        var texto: String {
            let pct = ["recursoMax", "espinas"].contains(clave) ? "" : " %"
            return "+\(formato(valor))\(pct) \(ParagonCalculo.nombres[clave] ?? clave)"
        }
    }
    struct Requisito: Decodable {
        let atributo: String
        let base: Int
        let paso: Int        // lo que sube por cada hueco de tablero
        init(from d: Decoder) throws {    // se guarda como ["Atributo", base, paso]
            var c = try d.unkeyedContainer()
            atributo = try c.decode(String.self)
            base = try c.decode(Int.self)
            paso = try c.decode(Int.self)
        }
        /// `posicion` es el hueco del tablero (0 = el 1).
        func minimo(posicion: Int) -> Int { base + paso * max(posicion, 0) }
    }

    private static let datos: [String: [String: Nodo]] = {
        guard let ruta = Bundle.main.path(forResource: "umbrales_clases", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: [String: Nodo]].self, from: d) else { return [:] }
        return t
    }()

    static func nodo(_ tablero: String, _ nombre: String) -> Nodo? { datos[tablero]?[nombre] }
}

enum Umbrales {
    /// Lee «+13% de daño por vulnerabilidad · requisito: 285 / 360 / 435 / 510 de Voluntad (…)».
    /// `posicion` es el hueco del tablero (0 = el 1): el requisito sube del 2.º al 5.º.
    static func leer(_ info: InfoNodo, posicion: Int) -> (clave: String, valor: Double, requisito: Int, atributo: Campo)? {
        guard let valor = Lector.numeros(#"^\+([0-9]+(?:,[0-9]+)?)"#, en: info.extra).first,
              let r = info.extra.range(of: "requisito: ") else { return nil }
        let partes = String(info.extra[r.upperBound...]).components(separatedBy: " de ")
        guard partes.count >= 2 else { return nil }
        let lista = partes[0].split(separator: "/").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        let nombre = partes[1].components(separatedBy: " ").first ?? ""
        guard !lista.isEmpty, let atributo = Campo(rawValue: nombre) else { return nil }
        let requisito = lista[min(max(posicion, 1), lista.count) - 1]
        let clave = info.extra.contains("furia al matar") ? "recursoMatar" : info.icono
        return (clave, valor, requisito, atributo)
    }
}

extension Datos {
    /// Bonos por umbral de los nodos raros marcados en mi tablero `i`, cumplidos o no.
    /// El atributo es el total escrito o leído en la hoja del personaje.
    func bonosUmbral(_ i: Int) -> [BonoUmbral] {
        guard let plano = planoActual(buildID: nil, indice: i) else { return [] }
        let activos = marcas(mios: true, buildID: nil, indice: i)
        func requisito(_ atributo: Campo, _ minimo: Int) -> RequisitoUmbral {
            let hoja = dano.valores[atributo] ?? 0
            return RequisitoUmbral(atributo: atributo, minimo: minimo, tienes: hoja > 0 ? Int(hoja) : nil)
        }
        return plano.nodos.flatMap { n -> [BonoUmbral] in
            guard n.tipo == .raro, activos.contains(n.id) else { return [] }
            if let info = GuiaNodos.raro(plano.id, n.nombre) {
                guard let u = Umbrales.leer(info, posicion: i) else { return [] }
                return [BonoUmbral(nodo: info.es, clave: u.clave, valor: u.valor,
                                   requisitos: [requisito(u.atributo, u.requisito)])]
            }
            guard let u = UmbralesClases.nodo(plano.id, n.nombre) else { return [] }
            let pide = u.req.compactMap { r in
                Campo(rawValue: r.atributo).map { requisito($0, r.minimo(posicion: i)) }
            }
            return u.bonos.map { BonoUmbral(nodo: u.es, clave: $0.clave, valor: $0.valor, requisitos: pide) }
        }
    }

    /// Todo lo que da mi tablero `i`: nodos, glifo y los bonos por umbral que se cumplen.
    func totalTablero(_ i: Int, plano: PlanoTablero) -> [String: Double] {
        var t = ParagonCalculo.total(plano: plano, activos: marcas(mios: true, buildID: nil, indice: i),
                                     tablero: miParagon.tableros[safe: i])
        for b in bonosUmbral(i) where b.activo { t[b.clave, default: 0] += b.valor }
        return t
    }

    /// Qué hace (y si cuenta) el nodo legendario de mi tablero `i`, si está marcado.
    func lineasLegendario(_ i: Int) -> [String] {
        guard let plano = planoActual(buildID: nil, indice: i) else { return [] }
        let activos = marcas(mios: true, buildID: nil, indice: i)
        guard plano.nodos.contains(where: { $0.tipo == .legendario && activos.contains($0.id) }) else { return [] }
        return DanoExtra.efectoLegendario(tablero: plano.id, d: danoParaEfectos).lineas.map {
            "\($0.simbolo) \($0.glifo): \($0.texto)" + ($0.simbolo == "✓" ? "" : " (\($0.motivo))")
        }
    }
}
