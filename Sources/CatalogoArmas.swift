import Foundation

/// Iconos de armas sacados del listado de Wowhead (nombre en español → imagen).
/// El archivo Recursos/catalogo_armas.json guarda la clave del nombre (sin tildes ni espacios) y la ruta del icono.
enum CatalogoArmas {
    private static let base = "https://wow.zamimg.com/"

    private static let tabla: [String: String] = {
        guard let ruta = Bundle.main.path(forResource: "catalogo_armas", ofType: "json"),
              let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: String].self, from: datos) else { return [:] }
        var todo = t
        // iconos_reales.json: iconos sacados de la ficha de cada arma (mandan sobre los del listado)
        if let r2 = Bundle.main.path(forResource: "iconos_reales", ofType: "json"),
           let d2 = try? Data(contentsOf: URL(fileURLWithPath: r2)),
           let extra = try? JSONDecoder().decode([String: String].self, from: d2) {
            for (k, v) in extra { todo[k] = v }
        }
        for (k, v) in corregidos { todo[k] = v }
        return todo
    }()

    /// Iconos reales sacados a mano de la ficha de cada objeto (el listado de Wowhead trae uno genérico).
    /// Clave = nombre sin tildes ni espacios; valor = ruta del icono en wow.zamimg.com.
    private static let corregidos: [String: String] = [
        "obramaestraderamaladni": "d4/d4/texture/hash/244/2397813492.webp"
    ]

    private static var memoria: [String: String?] = [:]

    private static func distancia(_ a: [Character], _ b: [Character], tope: Int) -> Int {
        if abs(a.count - b.count) > tope { return tope + 1 }
        var previa = Array(0...b.count)
        for i in 1...max(a.count, 1) where !a.isEmpty {
            var actual = [i] + Array(repeating: 0, count: b.count)
            var mejor = actual[0]
            for j in 1...max(b.count, 1) where !b.isEmpty {
                let coste = a[i - 1] == b[j - 1] ? 0 : 1
                actual[j] = min(previa[j] + 1, actual[j - 1] + 1, previa[j - 1] + coste)
                mejor = min(mejor, actual[j])
            }
            if mejor > tope { return tope + 1 }
            previa = actual
        }
        return previa[b.count]
    }

    /// Dirección del icono del arma. Orden: nombre exacto → nombre parecido (la lectura de la foto
    /// cambia letras: «@BRA» por «Obra») → primeras palabras («Porra bélica cargada de…» → «Porra»).
    static func icono(nombre: String) -> String? {
        let k = Comparador.clave(nombre)
        if k.isEmpty { return nil }
        if let hecho = memoria[k] { return hecho }
        let r = buscar(k, nombre)
        memoria[k] = .some(r)
        return r
    }

    private static func buscar(_ k: String, _ nombre: String) -> String? {
        if let ruta = tabla[k] { return base + ruta }
        // Parecido: hasta ~15 % de letras distintas (mínimo 1, máximo 4) y nombre de 8 letras o más.
        if k.count >= 8 {
            let tope = min(4, max(1, k.count / 7))
            let mio = Array(k)
            var mejor: (Int, String)?
            for (clave, ruta) in tabla {
                let d = distancia(mio, Array(clave), tope: tope)
                if d <= tope, mejor == nil || d < mejor!.0 { mejor = (d, ruta) }
            }
            if let m = mejor { return base + m.1 }
        }
        let palabras = Lector.normaliza(nombre)
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
        var n = palabras.count - 1
        while n >= 1 {
            let clave = palabras[0..<n].joined()
            if clave.count >= (n >= 2 ? 4 : 9), let ruta = tabla[clave] { return base + ruta }
            n -= 1
        }
        return nil
    }
}
