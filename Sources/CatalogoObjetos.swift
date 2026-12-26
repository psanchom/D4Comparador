import Foundation

/// Iconos de armaduras y joyas (casco, pecho, guantes, pantalones, botas, anillo, amuleto).
/// Recursos/catalogo_objetos.json: clave "casilla:nombre" (nombre sin tildes ni espacios) → ruta del icono en wow.zamimg.com.
/// Las armas siguen en CatalogoArmas.swift.
enum CatalogoObjetos {
    private static let base = "https://wow.zamimg.com/"

    /// Ponlo a true si la prueba de «Obra maestra de Ramaladni» confirma que las rutas buenas
    /// llevan «d4/d4/texture/…» en vez de «d4/texture/…». Así no hay que regenerar el JSON.
    private static let rutaConD4Doble = false

    /// Nombres de casilla que puede usar la app → nombre de casilla del JSON.
    private static let alias: [String: String] = [
        "casco": "yelmo", "yelmo": "yelmo",
        "pecho": "peto", "peto": "peto", "torso": "peto",
        "guantes": "guantes", "pantalones": "pantalones", "botas": "botas",
        "anillo": "anillo", "anillos": "anillo",
        "amuleto": "amuleto", "amuletos": "amuleto",
        "dije": "dije", "dijes": "dije", "sello": "sello"
    ]

    /// casilla → (nombre sin tildes ni espacios → ruta)
    private static let porCasilla: [String: [String: String]] = {
        guard let ruta = Bundle.main.path(forResource: "catalogo_objetos", ofType: "json"),
              let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: String].self, from: datos) else { return [:] }
        var r: [String: [String: String]] = [:]
        for (k, v) in t {
            guard let i = k.firstIndex(of: ":") else { continue }
            r[String(k[..<i]), default: [:]][String(k[k.index(after: i)...])] = v
        }
        return r
    }()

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

    private static func direccion(_ ruta: String) -> String {
        let r = (rutaConD4Doble && ruta.hasPrefix("d4/texture/")) ? "d4/" + ruta : ruta
        return base + r
    }

    /// Dirección del icono. `casilla` puede ser «Casco», «Pecho», «Guantes», «Pantalones», «Botas», «Anillo»/«Anillos»
    /// o «Amuleto»/«Amuletos». Orden: nombre exacto → nombre parecido → primeras palabras.
    static func icono(nombre: String, casilla: String) -> String? {
        guard let c = alias[Comparador.clave(casilla)] else { return nil }
        // Los sellos y dijes de las webs llegan en inglés: se buscan por su nombre en castellano.
        var buscado = nombre
        if c == "dije" || c == "sello" { buscado = TextoDije.nombre(nombre) }
        if buscado == "Sello" { buscado = "Sello horádrico" }
        let k = Comparador.clave(buscado)
        if k.isEmpty { return nil }
        let mem = c + ":" + k
        if let hecho = memoria[mem] { return hecho }
        let r = buscar(k, buscado, tabla: porCasilla[c] ?? [:]).map { direccion($0) }
        memoria[mem] = .some(r)
        return r
    }

    /// Icono de una pieza según la ranura de la app (los anillos 1 y 2 usan el mismo catálogo).
    /// Devuelve nil para las armas: esas van por CatalogoArmas.
    static func icono(nombre: String, ranura: Ranura) -> String? {
        switch ranura {
        case .anillo1, .anillo2: return icono(nombre: nombre, casilla: "Anillo")
        case .yelmo, .peto, .guantes, .pantalones, .botas, .amuleto: return icono(nombre: nombre, casilla: ranura.rawValue)
        default: return nil
        }
    }

    /// Icono de una gema o runa a partir de su texto («Amatista», «Runa Ceh»…). nil si no se reconoce.
    /// Las gemas se buscan por su nombre (la más larga primero: «Amatista basta» antes que «Amatista»);
    /// una runa solo cuenta si va detrás de la palabra «runa».
    static func iconoEngarce(_ texto: String) -> String? {
        if let hecho = memoriaEngarces[texto] { return hecho }
        let r = buscarEngarce(texto)
        memoriaEngarces[texto] = .some(r)
        return r
    }

    private static var memoriaEngarces: [String: String?] = [:]

    private static func buscarEngarce(_ texto: String) -> String? {
        let gemas = porCasilla["gema"] ?? [:]
        let runas = porCasilla["runa"] ?? [:]
        let p = Lector.normaliza(texto)
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
        if p.isEmpty { return nil }
        for largo in stride(from: min(4, p.count), through: 1, by: -1) {
            for i in 0...(p.count - largo) {
                var clave = p[i..<(i + largo)].joined()
                // op.gg la llama «Calavera»; el catálogo la tiene como «Cráneo».
                if clave.hasPrefix("calavera") { clave = "craneo" + String(clave.dropFirst("calavera".count)) }
                if let ruta = gemas[clave] { return direccion(ruta) }
            }
        }
        // Una runa se reconoce por su nombre antes que por su efecto: el texto de una runa también habla de daño, fuego…
        if let k = claveRuna(texto, runas: runas), let ruta = runas[k] { return direccion(ruta) }
        // Efecto de runa sin nombre: no es una gema; se dibuja la runa genérica.
        if esEfectoRuna(texto) { return nil }
        // Sin nombre (lo normal al leer una foto: el juego solo pone el efecto): se deduce la gema por su afijo.
        let t = Lector.normaliza(texto)
        if let g = gemaPorAfijo(t) {
            if let i = indiceCalidad(gema: g, normalizado: t), let ruta = gemas[g + sufijoCalidad(i, g)] { return direccion(ruta) }
            if let ruta = gemas[g] { return direccion(ruta) }
        }
        return nil
    }

    /// Nombre (clave del catálogo) de la runa de un engarce, o nil. Vale «Runa Ceh», «Runa de ritual: Ceh»
    /// y la línea del juego que empieza por el nombre sin decir «runa» («Ceh - …», «Ceh: …»).
    private static func claveRuna(_ texto: String, runas: [String: String]) -> String? {
        let t = Lector.normaliza(texto)
        let p = t.components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
        if p.isEmpty { return nil }
        if p.contains(where: { $0 == "runa" || $0 == "runas" }) {
            for w in p where runas[w] != nil { return w }
        }
        if let re = try? NSRegularExpression(pattern: #"^\W*(?:\S{1,2} )?([a-z]+)\s*[-:\u2013\u2014]"#),
           let m = re.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)),
           let r = Range(m.range(at: 1), in: t), runas[String(t[r])] != nil {
            return String(t[r])
        }
        if p.count == 1, runas[p[0]] != nil { return p[0] }
        // Sin guion («Ceh Obtienes…», el lector a veces lo pierde): la línea empieza por el nombre.
        // Se salta el icono leído como una o dos letras sueltas.
        let inicio = (p.count > 1 && p[0].count <= 2 && runas[p[0]] == nil) ? p[1] : p[0]
        if inicio.count >= 3, runas[inicio] != nil { return inicio }
        return nil
    }

    /// Efecto de una runa escrito sin su nombre: habla de ofrenda, desbordamiento o invocar.
    private static func esEfectoRuna(_ texto: String) -> Bool {
        let t = Lector.normaliza(texto)
        return ["ofrenda", "desbordamiento", "invoca"].contains { t.contains($0) }
    }

    /// True si el engarce es una runa (por su nombre o porque el texto dice «runa»). Las gemas nunca lo son.
    static func esRuna(_ texto: String) -> Bool {
        if esEfectoRuna(texto) { return true }
        if tipoGema(texto) != nil && claveRuna(texto, runas: porCasilla["runa"] ?? [:]) == nil { return false }
        if claveRuna(texto, runas: porCasilla["runa"] ?? [:]) != nil { return true }
        let p = Lector.normaliza(texto).components(separatedBy: CharacterSet.letters.inverted)
        return p.contains("runa") || p.contains("runas")
    }

    // MARK: Calidad de la gema según el número del afijo (Lord of Hatred)
    // Orden: basta, fragmentada, normal, sin defectos, real, grandiosa, horádrica, horádrica sin defectos.
    private static let armaComun: [Double] = [14, 16, 18, 20, 22, 24, 28, 32]
    private static let armaDiamante: [Double] = [10, 12, 14, 16, 18, 20, 24, 28]
    private static let atributoComun: [Double] = [10, 20, 30, 40, 60, 90, 120, 150]
    private static let atributoDiamante: [Double] = [4, 7, 10, 13, 20, 30, 40, 50]
    private static let barrera: [Double] = [2, 4, 6, 8, 12, 18, 25, 30]       // Amatista en armadura (%)
    private static let curacion: [Double] = [4, 6, 8, 10, 15, 22.5, 30, 38]   // Cráneo en armadura (%)
    private static let resistComun: [Double] = [50, 250, 450, 900, 1750, 2625, 3500, 4375]
    private static let resistDiamante: [Double] = [7, 35, 65, 125, 250, 375, 500, 625]

    /// Primer número del texto: «3.500» y «3,500» son miles; «22.5» o «22,5» son decimales.
    private static func primerNumero(_ t: String) -> Double? {
        guard let r = t.range(of: #"\d[\d.,]*"#, options: .regularExpression) else { return nil }
        var n = String(t[r]).trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
        if n.range(of: #"^\d{1,3}([.,]\d{3})+$"#, options: .regularExpression) != nil {
            n = n.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
        } else {
            n = n.replacingOccurrences(of: ",", with: ".")
        }
        return Double(n)
    }

    /// 0…7 si el número del afijo coincide con una calidad de esa gema; nil si no (entonces se usa el icono normal).
    private static func indiceCalidad(gema: String, normalizado t: String) -> Int? {
        guard let valor = primerNumero(t) else { return nil }
        let diamante = gema == "diamante"
        let tabla: [Double]
        if t.contains("resistencia") { tabla = diamante ? resistDiamante : resistComun }
        else if t.contains("barrera") { tabla = barrera }
        else if t.contains("curacion") { tabla = curacion }
        else if ["fuerza", "voluntad", "inteligencia", "destreza", "atributos", "estadisticas", "caracteristicas"].contains(where: { t.contains($0) }) {
            tabla = diamante ? atributoDiamante : atributoComun
        } else if t.contains("dano") { tabla = diamante ? armaDiamante : armaComun }
        else { return nil }
        return tabla.firstIndex { abs($0 - valor) < 0.01 }
    }

    /// Terminación de la clave del catálogo: «rubigrandioso», «amatistagrandiosa»…
    private static func sufijoCalidad(_ i: Int, _ gema: String) -> String {
        let fem = gema == "amatista" || gema == "esmeralda"
        let m = ["basto", "fragmentado", "", "sindefectos", "real", "grandioso", "horadrico", "horadricosindefectos"]
        let f = ["basta", "fragmentada", "", "sindefectos", "real", "grandiosa", "horadrica", "horadricasindefectos"]
        return (fem ? f : m)[i]
    }

    /// Frases del efecto de cada gema según el tipo de pieza (arma / armadura / joyería), ya sin tildes ni mayúsculas.
    /// Valen las de Lord of Hatred (arma: multiplicador de daño de un elemento; armadura: un atributo;
    /// joyería: resistencia) y las antiguas. El orden importa: lo más específico va antes
    /// («fuerza de voluntad» es Zafiro, «fuerza» sola es Rubí).
    private static func resistencias(_ e: String) -> [String] {
        ["resistencia a \(e)", "resistencia al \(e)", "resistencia de \(e)", "resistencia \(e)", "resistencia a la \(e)", "resistencia a los \(e)"]
    }

    private static let afijosGema: [(gema: String, frases: [String])] = {
        var t: [(gema: String, frases: [String])] = []

        var zafiro: [String] = ["fuerza de voluntad", "voluntad", "dano de frio", "dano frio", "control de multitudes", "fortificacion"]
        zafiro += resistencias("frio")
        t.append((gema: "zafiro", frases: zafiro))

        var esmeralda: [String] = ["destreza", "dano de veneno", "dano veneno", "enemigos vulnerables", "espinas"]
        esmeralda += resistencias("veneno")
        t.append((gema: "esmeralda", frases: esmeralda))

        var topacio: [String] = ["inteligencia", "dano de rayos", "dano de relampago", "dano electrico", "categoria basica"]
        topacio += ["habilidades basicas", "habilidad basica", "perdida de control"]
        topacio += resistencias("rayos")
        topacio += resistencias("relampago")
        t.append((gema: "topacio", frases: topacio))

        var diamante: [String] = ["todos los atributos", "todas las estadisticas", "todas las caracteristicas", "todos los stats", "todo el dano", "dano total", "todo dano", "categoria definitiva"]
        diamante += ["categoria maxima", "habilidad maxima", "habilidades maximas", "habilidades definitivas"]
        diamante += ["todos los elementos", "todas las resistencias"]
        t.append((gema: "diamante", frases: diamante))

        var amatista: [String] = ["dano de sombra", "dano sombra", "generacion de barrera", "barrera", "en el tiempo", "con el tiempo"]
        amatista += resistencias("sombra")
        t.append((gema: "amatista", frases: amatista))

        // Solo efectos actuales del rubí. «Vida máxima», «sobrepoder» y «arrollamiento» eran de temporadas viejas
        // y hacían que afijos con «+x %» salieran como rubí.
        var rubi: [String] = ["fuerza", "dano de fuego", "fuego y sagrado", "dano sagrado", "sagrado y de fuego"]
        rubi += resistencias("fuego")
        t.append((gema: "rubi", frases: rubi))

        var craneo: [String] = ["dano fisico", "dano de fisico", "al matar", "tras matar", "por muerte", "por cada muerte", "curacion recibida", "de armadura"]
        craneo += resistencias("fisica")
        t.append((gema: "craneo", frases: craneo))

        return t
    }()

    /// Tipo de gema de un engarce (nombre o afijo): «rubi», «craneo»… nil si no se reconoce.
    static func tipoGema(_ texto: String) -> String? {
        let t = Lector.normaliza(texto)
        for g in ["amatista", "diamante", "esmeralda", "rubi", "zafiro", "topacio", "craneo", "calavera"] where t.contains(g) {
            return g == "calavera" ? "craneo" : g
        }
        return gemaPorAfijo(t)
    }

    /// Dibujo de respaldo cuando no carga la imagen de la web.
    static func emojiGema(_ texto: String) -> String? {
        switch tipoGema(texto) {
        case "craneo": return "💀"
        case "rubi": return "🔴"
        case "zafiro": return "🔵"
        case "topacio": return "🟡"
        case "esmeralda": return "🟢"
        case "amatista": return "🟣"
        case "diamante": return "⚪️"
        default: return nil
        }
    }

    /// Las runas de un engarce escrito seguido («BacGar», «Cir Mot», «Cir+Mot»): sus nombres en orden, o [] si no es eso.
    /// Solo vale si el texto EMPIEZA por al menos dos nombres de runa.
    static func runasDe(_ texto: String) -> [String] {
        let nombres = Set((porCasilla["runa"] ?? [:]).keys.filter { !$0.hasPrefix("runa") && $0.count >= 2 })
        // Se quita lo que haya delante del nombre (icono leído como cifra, letra suelta o símbolo).
        let t = Lector.normaliza(texto)
            .replacingOccurrences(of: #"^[^a-z]*(?:[a-z] )?"#, with: "", options: .regularExpression)
        let paradas: Set<String> = ["runa", "runas", "de", "ritual", "invocacion", "palabra", "runica", "y"]
        let tokens = t.components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty && !paradas.contains($0) }
        func trocear(_ s: String) -> [String]? {
            if s.isEmpty { return [] }
            for largo in stride(from: min(s.count, 6), through: 2, by: -1) {
                let cabeza = String(s.prefix(largo))
                if nombres.contains(cabeza), let resto = trocear(String(s.dropFirst(largo))) { return [cabeza] + resto }
            }
            return nil
        }
        // Solo cuentan los nombres del principio: detrás puede venir el efecto («CirMot — Obtienes…»).
        var salida: [String] = []
        for tk in tokens {
            guard let r = trocear(tk) else { break }
            salida += r
            if salida.count >= 4 { break }
        }
        return salida.count >= 2 ? Array(salida.prefix(4)) : []
    }

    /// Cada hueco de un engarce como texto suelto: «BacGar» → «Runa Bac», «Runa Gar»; «Bargar — 2 runas» → 2 veces lo mismo.
    static func huecosLista(_ texto: String) -> [String] {
        let r = runasDe(texto)
        if r.count >= 2 { return r.map { "Runa " + String($0.prefix(1)).uppercased() + String($0.dropFirst()) } }
        return Array(repeating: texto, count: huecos(texto))
    }

    /// Cuántos huecos ocupa un engarce: «Bargar — 2 runas» ocupa 2, cualquier otro 1.
    static func huecos(_ texto: String) -> Int {
        let t = Lector.normaliza(texto)
        guard let r = t.range(of: #"(\d+)\s*runas?\b"#, options: .regularExpression) else { return 1 }
        let n = Int(t[r].filter(\.isNumber)) ?? 1
        return min(max(n, 1), 4)
    }

    /// «Bargar — 2 runas» es una palabra rúnica: no dice qué runas lleva, así que se dibuja la runa genérica (imagen local).
    static func esPalabraRunica(_ texto: String) -> Bool {
        Lector.normaliza(texto).range(of: #"\d+\s*runas?\b"#, options: .regularExpression) != nil
    }

    /// Nombre de gema (clave del catálogo, sin calidad) que corresponde al texto de un afijo de engarce. nil si no encaja.
    static func gemaPorAfijo(_ textoNormalizado: String) -> String? {
        // La gema da fuerza como número fijo («+90 de fuerza»): un «+x % de fuerza» no es un rubí.
        let porcentaje = textoNormalizado.contains("%")
        for (gema, frases) in afijosGema
        where frases.contains(where: { textoNormalizado.contains($0) && !(porcentaje && $0 == "fuerza") }) { return gema }
        return nil
    }

    private static func buscar(_ k: String, _ nombre: String, tabla: [String: String]) -> String? {
        if let ruta = tabla[k] { return ruta }
        if k.count >= 8 {
            let tope = min(4, max(1, k.count / 7))
            let mio = Array(k)
            var mejor: (Int, String)?
            for (clave, ruta) in tabla {
                let d = distancia(mio, Array(clave), tope: tope)
                if d <= tope, mejor == nil || d < mejor!.0 { mejor = (d, ruta) }
            }
            if let m = mejor { return m.1 }
        }
        let palabras = Lector.normaliza(nombre)
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
        var n = palabras.count - 1
        while n >= 1 {
            let clave = palabras[0..<n].joined()
            if clave.count >= (n >= 2 ? 4 : 9), let ruta = tabla[clave] { return ruta }
            n -= 1
        }
        return nil
    }
}
