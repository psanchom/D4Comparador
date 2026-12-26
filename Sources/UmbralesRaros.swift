import Foundation

/// Bono adicional de un nodo raro activo: se consigue al llegar a un atributo (ver `GuiaNodos`, solo Bárbaro).
struct BonoUmbral {
    let nodo: String
    let clave: String        // la misma clave que usa `ParagonCalculo`
    let valor: Double
    let requisito: Int
    let atributo: Campo
    let tienes: Int?         // nil = la hoja de ese personaje o build no trae ese atributo
    var activo: Bool { (tienes ?? -1) >= requisito }

    var linea: String {
        let pct = ["recurso", "recursoMatar"].contains(clave) ? "" : " %"
        let que = "\(nodo): +\(formato(valor))\(pct) \(ParagonCalculo.nombres[clave] ?? clave)"
        guard let t = tienes else { return "? \(que) (falta \(atributo.rawValue) en la hoja; pide \(requisito))" }
        return "\(activo ? "✓" : "✗") \(que) (\(atributo.rawValue) \(t) de \(requisito))"
    }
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
        return plano.nodos.compactMap { n -> BonoUmbral? in
            guard n.tipo == .raro, activos.contains(n.id), let info = GuiaNodos.raro(plano.id, n.nombre),
                  let u = Umbrales.leer(info, posicion: i) else { return nil }
            let hoja = dano.valores[u.atributo] ?? 0
            return BonoUmbral(nodo: info.es, clave: u.clave, valor: u.valor, requisito: u.requisito,
                              atributo: u.atributo, tienes: hoja > 0 ? Int(hoja) : nil)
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
