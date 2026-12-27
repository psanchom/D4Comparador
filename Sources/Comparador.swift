import Foundation

struct Veredicto {
    let titulo: String
    var ganas: [String] = []
    var pierdes: [String] = []
    var notas: [String] = []
}

enum Comparador {
    static func clave(_ s: String) -> String { Lector.normaliza(s).filter { $0.isLetter } }

    static func contarConjuntos(_ equipo: [Ranura: Objeto], clase: Clase? = nil) -> [String: Int] {
        var r: [String: Int] = [:]
        for c in ConjuntosTalisman.cuentas(dijes: [], equipo: equipo, clase: clase) {
            r[c.nombre] = c.total
        }
        return r
    }

    static func tienePoder(_ o: Objeto, _ buscado: String) -> Bool {
        // El objeto se llama «Casco de desobediencia», no «Rasgo de desobediencia»: se busca sin la primera palabra.
        var texto = buscado
        for prefijo in ["Rasgo ", "Aspecto "] where texto.hasPrefix(prefijo) { texto = String(texto.dropFirst(prefijo.count)) }
        let b = clave(texto)
        return !b.isEmpty && clave(o.nombre + o.aspecto + o.poderUnico).contains(b)
    }

    static func comparar(nuevo: Objeto, ranura: Ranura, equipo: [Ranura: Objeto], meta: Meta, clase: Clase? = nil) -> Veredicto? {
        guard let actual = equipo[ranura] else { return nil }
        var ganas: [String] = [], pierdes: [String] = [], notas: [String] = []

        for s in Stat.allCases {
            let a = actual.stats[s] ?? 0, b = nuevo.stats[s] ?? 0
            if a == b { continue }
            let marca = meta.prioridades.contains(s) ? "★ " : ""
            let linea = "\(marca)\(s.rawValue): \(formato(a)) → \(formato(b))"
            if b > a { ganas.append(linea) } else { pierdes.append(linea) }
        }

        if let a = actual.dps, let b = nuevo.dps, a != b {
            let linea = "DPS del arma: \(formato(a)) → \(formato(b))"
            if b > a { ganas.append(linea) } else { pierdes.append(linea) }
        }

        func cambio(_ titulo: String, _ a: String, _ b: String) {
            if clave(a) == clave(b) {
                if a != b { notas.append("\(titulo): mismo efecto con otros números.\nTuyo: \(a)\nNuevo: \(b)") }
                return
            }
            if !a.isEmpty { pierdes.append("\(titulo): \(a)") }
            if !b.isEmpty { ganas.append("\(titulo): \(b)") }
        }
        cambio("Aspecto imprimido", actual.aspecto, nuevo.aspecto)
        cambio("Poder", actual.poderUnico, nuevo.poderUnico)

        var restantes = actual.engarces
        for g in nuevo.engarces {
            if let i = restantes.firstIndex(of: g) { restantes.remove(at: i) } else { ganas.append("Engarce: \(g)") }
        }
        pierdes += restantes.map { "Engarce: \($0)" }
        if !restantes.isEmpty { notas.append("Los engarces pueden moverse: comprueba si el nuevo admite los tuyos.") }

        var despues = equipo
        despues[ranura] = nuevo
        let antes = contarConjuntos(equipo, clase: clase), ahora = contarConjuntos(despues, clase: clase)
        for c in Set(antes.keys).union(ahora.keys).sorted() {
            let a = antes[c] ?? 0, b = ahora[c] ?? 0
            if a == b { continue }
            let linea = "Conjunto \(c): \(a) → \(b) piezas"
            if b > a { ganas.append(linea) } else { pierdes.append(linea + " (puedes perder un bonus)") }
        }
        let ma = actual.maestro.map(\.rawValue).joined(separator: ", ")
        let mn = nuevo.maestro.map(\.rawValue).joined(separator: ", ")
        notas.append("Golpe maestro. Tuyo: \(ma.isEmpty ? "ninguno" : ma). Nuevo: \(mn.isEmpty ? "ninguno" : mn).")
        if let s = nuevo.maestro.first, !meta.prioridades.contains(s) {
            notas.append("El golpe maestro del nuevo cayó en algo que la build no prioriza.")
        }

        // Puntuación según las prioridades de la build.
        var puntos = 0.0, total = 0.0
        for (i, s) in meta.prioridades.enumerated() {
            let peso = Double(meta.prioridades.count - i)
            let a = actual.stats[s] ?? 0, b = nuevo.stats[s] ?? 0
            guard max(a, b) > 0 else { continue }
            puntos += peso * (b - a) / max(a, b)
            total += peso
        }
        let nota = total > 0 ? puntos / total : 0
        var titulo = nota > 0.1 ? "CÁMBIALO" : (nota < -0.1 ? "QUÉDATE EL TUYO" : "DUDOSO")

        if !meta.poder.isEmpty {
            let a = tienePoder(actual, meta.poder), b = tienePoder(nuevo, meta.poder)
            if a && !b { titulo = "DUDOSO"; notas.append("La build pide «\(meta.poder)» y el nuevo no lo tiene.") }
            if b && !a { titulo = "CÁMBIALO"; notas.append("El nuevo tiene «\(meta.poder)», que pide la build.") }
        } else if actual.esUnico && clave(actual.nombre) != clave(nuevo.nombre) {
            titulo = "DUDOSO"
            notas.append("Llevas un único: al cambiarlo pierdes su poder.")
        }
        if meta.poder.isEmpty, let ingles = meta.poderIngles {
            notas.append("La build pide «\(ingles)» (en inglés): comprueba si lo tienes.")
        }
        let utiles = meta.prioridades.filter { nuevo.stats[$0] != nil }.count
        notas.append(utiles >= 3
            ? "Subirlo: merece si te lo quedas (\(utiles) estadísticas de la build)."
            : "Subirlo: no gastes materiales (solo \(utiles) de la build).")
        return Veredicto(titulo: titulo, ganas: ganas, pierdes: pierdes, notas: notas)
    }
}
