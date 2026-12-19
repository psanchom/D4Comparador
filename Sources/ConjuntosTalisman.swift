import Foundation

/// Conjuntos de talismán (dijes). Se activan por tramos según cuántos dijes del conjunto llevas,
/// contando los «+1 contador del conjunto» del equipo, de los dijes y del sello.
/// Datos tomados de webs de la comunidad (parche 3.3.0): pueden cambiar con los parches,
/// y el texto de cada tramo es un resumen, no el del juego.
struct ConjuntoTalisman {
    struct Tramo { let piezas: Int; let texto: String }

    let nombreEs: String
    let nombreEn: String
    let alias: [String]      // normalizados (minúsculas, sin tildes)
    let tramos: [Tramo]

    var clave: String { Lector.normaliza(nombreEn) }
}

/// Cuenta de piezas de un conjunto: dijes del conjunto, «+N contador del conjunto» de dijes/sello y piezas del equipo.
struct CuentaConjunto: Identifiable {
    let id: String
    let nombre: String
    let info: ConjuntoTalisman?
    var dijes = 0
    var contadores = 0
    var equipo = 0
    var total: Int { dijes + contadores + equipo }
}

/// Un «+N contador del conjunto [nombre]» encontrado en un texto.
struct ContadorConjunto {
    let conjunto: ConjuntoTalisman?
    let nombre: String
    let cantidad: Int
}

enum ConjuntosTalisman {
    static let todos: [ConjuntoTalisman] = [
        ConjuntoTalisman(
            nombreEs: "Furia de Sescheron", nombreEn: "Sescheron's Fury",
            alias: ["furia de sescheron", "sescheron's fury", "of sescheron", "sescheron"],
            tramos: [
                .init(piezas: 2, texto: "Con 100 o más de furia te vuelves Colosal: pierdes 25% de velocidad de lanzamiento y ganas 20% de tamaño del personaje y las habilidades y 80% más de daño."),
                .init(piezas: 3, texto: "Ganas 10 de furia adicional al recibir un golpe y 40% de vida máxima."),
                .init(piezas: 5, texto: "Furia máxima +50. Colosal sube el tamaño de las habilidades a 50% y el daño a 500%."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Crisol de vesania", nombreEn: "Berserker's Crucible",
            alias: ["crisol de vesania", "crisol de la vesania", "crisol del berserker", "berserker's crucible", "of the crucible", "crucible", "crisol"],
            tramos: [
                .init(piezas: 2, texto: "Aumenta el bonus de daño de la Vesania y da velocidad de lanzamiento."),
                .init(piezas: 3, texto: "Reducción de daño mientras tienes vesania."),
                .init(piezas: 5, texto: "Los bonus crecen cuanto más tiempo sigues en vesania (5, 10, 20 y 60 s): más daño, menos coste de furia, regeneración de furia, reducción de reutilización, gritos aleatorios periódicos y daño extra contra élites."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Armas de Arreat", nombreEn: "Arms of Arreat",
            alias: ["armas de arreat", "brazos de arreat", "arms of arreat", "of arreat", "arreat"],
            tramos: []),
        ConjuntoTalisman(
            nombreEs: "Flujo del Desangrador", nombreEn: "Bloodletter's Flow",
            alias: ["flujo del desangrador", "corriente del desangrador", "bloodletter's flow", "of the bloodletter", "bloodletter", "desangrador", "sangrador"],
            tramos: []),
        ConjuntoTalisman(
            nombreEs: "Orgullo de Bul-Kathos", nombreEn: "Bul-Kathos' Pride",
            alias: ["orgullo de bul-kathos", "orgullo de bulkathos", "bul-kathos' pride", "of bul-kathos' pride", "bul-kathos", "bul kathos", "bulkathos", "kathos"],
            tramos: []),
    ]

    /// Texto en minúsculas, sin tildes y solo con letras o números (para comparar sin apostrofes ni guiones).
    static func canonica(_ s: String) -> String {
        Lector.normaliza(s).replacingOccurrences(of: "’", with: "'").filter { $0.isLetter || $0.isNumber }
    }

    /// Conjunto al que pertenece un dije, según su nombre o su texto.
    static func detectar(en texto: String) -> ConjuntoTalisman? { buscar(texto) }

    /// Conjunto de un dije: el elegido a mano o, si no, el que se detecta por su nombre y texto.
    static func de(_ d: Nodo) -> ConjuntoTalisman? {
        if let m = d.conjunto, !m.isEmpty, let c = buscar(m) { return c }
        if let c = buscar(d.nombre) { return c }
        return buscar(d.texto)
    }

    /// Conjunto a partir de un nombre o una frase (por ejemplo, el de un «+1 contador del conjunto»).
    /// Gana el alias más largo que aparezca; también admite un nombre recortado por el OCR.
    static func buscar(_ texto: String) -> ConjuntoTalisman? {
        let t = canonica(texto)
        guard t.count >= 4 else { return nil }
        var mejor: (ConjuntoTalisman, Int)?
        for c in todos {
            for a in c.alias {
                let k = canonica(a)
                guard k.count >= 4 else { continue }
                if t.contains(k), mejor == nil || k.count > mejor!.1 { mejor = (c, k.count) }
            }
        }
        if let m = mejor { return m.0 }
        // OCR que se come el final o el principio de un nombre (solo fragmentos cortos, no una ficha entera).
        guard t.count >= 5, t.count <= 32 else { return nil }
        for c in todos {
            for a in c.alias {
                let k = canonica(a)
                guard k.count >= 6 else { continue }
                if k.hasPrefix(t) || (t.count >= 6 && k.contains(t)) || (t.count >= 8 && t.hasPrefix(k)) { return c }
            }
        }
        return nil
    }

    /// Busca todos los «+N contador del conjunto [nombre]» de un texto (de un dije, un sello o un objeto).
    /// El nombre puede seguir en la línea de abajo si el texto del juego se parte.
    static func contadores(en texto: String) -> [ContadorConjunto] {
        let lineas = texto.components(separatedBy: .newlines)
        let opciones: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        var res: [ContadorConjunto] = []
        var i = 0
        while i < lineas.count {
            let linea = lineas[i]
            guard let r = linea.range(of: "contador del conjunto", options: opciones) else {
                i += 1
                continue
            }
            let antes = Lector.normaliza(String(linea[..<r.lowerBound]))
            let ultimo = Lector.numeros(#"(\+?[0-9]+)[^0-9]*$"#, en: antes).last ?? 1
            let cantidad = max(1, Int(ultimo))
            var nombre = limpiarNombreContador(String(linea[r.upperBound...]))
            var j = i
            // Si el nombre no identifica ya un conjunto y la línea siguiente no es otro afijo, es que se partió.
            while buscar(nombre) == nil, j + 1 < lineas.count, j - i < 3 {
                let sig = lineas[j + 1].trimmingCharacters(in: .whitespacesAndNewlines)
                let n = Lector.normaliza(sig)
                if sig.isEmpty || n.hasPrefix("+") || n.hasPrefix("◆") || n.hasPrefix("-") { break }
                j += 1
                let unido = (nombre + " " + sig).trimmingCharacters(in: .whitespaces)
                nombre = limpiarNombreContador(unido)
                if nombre.contains(".") { break }
            }
            i = j
            if !nombre.isEmpty {
                res.append(ContadorConjunto(conjunto: buscar(nombre), nombre: nombre, cantidad: cantidad))
            }
            i += 1
        }
        return res
    }

    private static func limpiarNombreContador(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        t = t.trimmingCharacters(in: CharacterSet(charactersIn: " :;.,-–—•◆").union(.whitespaces))
        if let p = t.firstIndex(of: ".") { t = String(t[..<p]) }
        return t.trimmingCharacters(in: CharacterSet(charactersIn: " :;.,-–—").union(.whitespaces))
    }

    /// Cuenta los conjuntos activos con los dijes (y el sello) y el equipo que llevas guardado.
    static func cuentas(dijes: [Nodo], equipo: [Ranura: Objeto]) -> [CuentaConjunto] {
        var mapa: [String: CuentaConjunto] = [:]

        func sumar(_ c: ConjuntoTalisman?, _ nombre: String, campo: WritableKeyPath<CuentaConjunto, Int>, cantidad: Int) {
            let clave = c?.clave ?? canonica(nombre)
            guard !clave.isEmpty else { return }
            var v = mapa[clave] ?? CuentaConjunto(id: clave, nombre: c?.nombreEs ?? nombre, info: c)
            v[keyPath: campo] += cantidad
            mapa[clave] = v
        }

        for d in dijes {
            let conts = contadores(en: d.texto)
            if !d.esSello, let c = de(d) {
                sumar(c, c.nombreEs, campo: \.dijes, cantidad: 1)
                // La línea «+1 contador del conjunto» que nombra al propio conjunto solo describe la pieza:
                // no se cuenta dos veces. Si nombra a otro conjunto, sí suma para ese otro.
                for ctr in conts {
                    if let otra = ctr.conjunto, otra.clave == c.clave { continue }
                    sumar(ctr.conjunto, ctr.nombre, campo: \.contadores, cantidad: ctr.cantidad)
                }
            } else {
                // Sellos (y dijes sin conjunto detectado por su nombre): suman sus «+N contador del conjunto».
                for ctr in conts {
                    sumar(ctr.conjunto, ctr.nombre, campo: \.contadores, cantidad: ctr.cantidad)
                }
            }
        }

        for o in equipo.values {
            let ctrs = contadores(en: o.texto)
            if !ctrs.isEmpty {
                for ctr in ctrs {
                    sumar(ctr.conjunto, ctr.nombre, campo: \.equipo, cantidad: ctr.cantidad)
                }
            } else {
                // Objetos guardados antes de leer el contador: se usa lo que ya tuvieran en `conjuntos`.
                for nombre in o.conjuntos {
                    sumar(buscar(nombre), nombre, campo: \.equipo, cantidad: 1)
                }
            }
        }

        return mapa.values.sorted { $0.nombre < $1.nombre }
    }

    /// Quita del texto la parte de bonificación del conjunto (lista de piezas, contador y tramos):
    /// esa bonificación se muestra aparte, en el apartado de bonificación.
    static func sinBonificacion(_ texto: String) -> String {
        var res: [String] = []
        for l in texto.components(separatedBy: "\n") {
            let n = Lector.normaliza(l).trimmingCharacters(in: .whitespaces)
            // «+1 contador del conjunto …» sí es un afijo del propio dije: se conserva.
            if n.contains("contador del conjunto") {
                res.append(l)
                continue
            }
            if esInicioBonificacion(n) { break }
            res.append(l)
        }
        return res.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func esInicioBonificacion(_ n: String) -> Bool {
        if n.isEmpty { return false }
        if n.range(of: #"^conjunto\s*\(\s*[0-9]+"#, options: .regularExpression) != nil { return true }
        if n.range(of: #"\(\s*[0-9]+\s*/\s*[0-9]+\s*\)"#, options: .regularExpression) != nil { return true }
        let cn = canonica(n)
        return todos.contains { c in c.alias.contains { let a = canonica($0); return !a.isEmpty && cn.contains(a) } }
    }

    /// Tramos genéricos para conjuntos que no conozco.
    static let tramosGenericos = [2, 3, 5]
}

extension Nodo {
    /// Guarda el conjunto detectado (antes de quitar su texto) y limpia del texto los tramos de bonificación.
    func limpiandoBonificacion() -> Nodo {
        var n = self
        let c = ConjuntosTalisman.de(n)
        n.texto = ConjuntosTalisman.sinBonificacion(n.texto)
        if n.conjunto == nil, let c { n.conjunto = c.nombreEs }
        return n
    }
}
