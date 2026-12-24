import UIKit
import Vision

struct Linea { let texto: String; let caja: CGRect; var naranja = false; var brillo = 0.0; var sat = 0.0; var rar: String? = nil }  // caja normalizada, origen abajo a la izquierda

enum Lector {
    static func normaliza(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "es_ES"))
    }

    static func leer(_ original: UIImage) async throws -> [Linea] {
        // Se redibuja derecha para que las cajas de texto coincidan con los píxeles (color).
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1
        let lado = max(original.size.width, original.size.height) * original.scale
        let k = min(1, 2400 / lado) * original.scale
        let tam = CGSize(width: original.size.width * k, height: original.size.height * k)
        let imagen = UIGraphicsImageRenderer(size: tam, format: formato).image { _ in
            original.draw(in: CGRect(origin: .zero, size: tam))
        }
        guard let cg = imagen.cgImage else { return [] }
        return try await Task.detached(priority: .userInitiated) {
            let peticion = VNRecognizeTextRequest()
            peticion.recognitionLevel = .accurate
            peticion.recognitionLanguages = ["es-ES"]
            peticion.usesLanguageCorrection = true
            try VNImageRequestHandler(cgImage: cg).perform([peticion])
            return (peticion.results ?? []).compactMap { r in
                r.topCandidates(1).first.map {
                    Linea(texto: $0.string, caja: r.boundingBox, naranja: esNaranja(cg, r.boundingBox),
                          brillo: luz(cg, r.boundingBox).0, sat: luz(cg, r.boundingBox).1,
                          rar: colorRareza(cg, r.boundingBox))
                }
            }
        }.value
    }

    /// Líneas del propio juego que no son del objeto ni del nodo (botones y avisos).
    static func esRuido(_ s: String) -> Bool {
        let n = normaliza(s)
        return ["equipado", "quitar", "enlazar", "hueco de glifo", "desplazar", "favorito", "mayus"].contains { n.contains($0) }
    }

    /// Une el texto de varias fotos de un mismo objeto: cada foto va debajo de la anterior y se quita lo repetido.
    static func combinar(_ tandas: [[Linea]]) -> [Linea] {
        var res: [Linea] = []
        for (n, t) in tandas.enumerated() {
            let orden = t.sorted { $0.caja.midY > $1.caja.midY }
            var nuevas = orden
            if !res.isEmpty {
                let previo = res.sorted { $0.caja.midY > $1.caja.midY }.map { normaliza($0.texto) }
                let nuevo = orden.map { normaliza($0.texto) }
                var k = min(previo.count, nuevo.count)
                var hallado = false
                while k > 0 {
                    let a = Array(previo.suffix(k)), b = Array(nuevo.prefix(k))
                    if zip(a, b).allSatisfy({ parecido($0, $1) }) { nuevas = Array(orden.dropFirst(k)); hallado = true; break }
                    k -= 1
                }
                if !hallado {
                    // Sin solape exacto (el OCR cambia letras): se quitan las primeras líneas que ya estaban.
                    var j = 0
                    while j < nuevo.count, previo.suffix(12).contains(where: { parecido($0, nuevo[j]) }), nuevo[j].count >= 6 { j += 1 }
                    nuevas = Array(orden.dropFirst(j))
                }
            }
            let desplazo = CGFloat(tandas.count - 1 - n)
            for l in nuevas {
                var c = l.caja
                c.origin.y += desplazo
                res.append(Linea(texto: l.texto, caja: c, naranja: l.naranja, brillo: l.brillo, sat: l.sat, rar: l.rar))
            }
        }
        return res
    }

    /// Brillo del texto (percentil 90 de los píxeles claros) y su saturación media. El texto gris de ambientación sale más apagado.
    static func luz(_ cg: CGImage, _ caja: CGRect) -> (Double, Double) {
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let zona = CGRect(x: caja.minX * w, y: (1 - caja.maxY) * h, width: caja.width * w, height: caja.height * h)
        guard let recorte = cg.cropping(to: zona) else { return (0, 0) }
        let ancho = recorte.width, alto = recorte.height
        var px = [UInt8](repeating: 0, count: ancho * alto * 4)
        let dibujado = px.withUnsafeMutableBytes { p -> Bool in
            guard let ctx = CGContext(data: p.baseAddress, width: ancho, height: alto, bitsPerComponent: 8,
                                      bytesPerRow: ancho * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(recorte, in: CGRect(x: 0, y: 0, width: ancho, height: alto))
            return true
        }
        guard dibujado else { return (0, 0) }
        var datos: [(Double, Double)] = []
        for i in stride(from: 0, to: px.count, by: 4) {
            var tono: CGFloat = 0, sat: CGFloat = 0, brillo: CGFloat = 0
            UIColor(red: CGFloat(px[i]) / 255, green: CGFloat(px[i + 1]) / 255, blue: CGFloat(px[i + 2]) / 255, alpha: 1)
                .getHue(&tono, saturation: &sat, brightness: &brillo, alpha: nil)
            if brillo > 0.25 { datos.append((Double(brillo), Double(sat))) }
        }
        guard datos.count >= 8 else { return (0, 0) }
        let orden = datos.map(\.0).sorted()
        let p90 = orden[min(orden.count - 1, Int(Double(orden.count) * 0.9))]
        let claros = datos.filter { $0.0 >= p90 * 0.85 }
        return (p90, claros.map(\.1).reduce(0, +) / Double(max(claros.count, 1)))
    }

    /// Dos líneas leídas por OCR se consideran la misma si coinciden en sus primeros caracteres o en los últimos.
    static func parecido(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        let n = min(a.count, b.count, 14)
        guard n >= 8 else { return false }
        return a.prefix(n) == b.prefix(n) || a.suffix(n) == b.suffix(n)
    }

    /// Rareza según el color del texto (blanco, azul, amarillo, naranja, dorado, morado). Sirve para el nombre del objeto.
    static func colorRareza(_ cg: CGImage, _ caja: CGRect) -> String? {
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let zona = CGRect(x: caja.minX * w, y: (1 - caja.maxY) * h, width: caja.width * w, height: caja.height * h)
        guard let recorte = cg.cropping(to: zona) else { return nil }
        let ancho = recorte.width, alto = recorte.height
        var px = [UInt8](repeating: 0, count: ancho * alto * 4)
        let dibujado = px.withUnsafeMutableBytes { p -> Bool in
            guard let ctx = CGContext(data: p.baseAddress, width: ancho, height: alto, bitsPerComponent: 8,
                                      bytesPerRow: ancho * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(recorte, in: CGRect(x: 0, y: 0, width: ancho, height: alto))
            return true
        }
        guard dibujado else { return nil }
        var claros = 0
        var tonos: [Double] = []
        for i in stride(from: 0, to: px.count, by: 4) {
            var tono: CGFloat = 0, sat: CGFloat = 0, brillo: CGFloat = 0
            UIColor(red: CGFloat(px[i]) / 255, green: CGFloat(px[i + 1]) / 255, blue: CGFloat(px[i + 2]) / 255, alpha: 1)
                .getHue(&tono, saturation: &sat, brightness: &brillo, alpha: nil)
            guard brillo > 0.5 else { continue }
            claros += 1
            if sat > 0.35 { tonos.append(Double(tono)) }
        }
        guard claros >= 8 else { return nil }
        if Double(tonos.count) / Double(claros) < 0.25 { return Rareza.comun.rawValue }
        let tonoMedio = tonos.sorted()[tonos.count / 2]
        if tonoMedio >= 0.55 && tonoMedio < 0.70 { return Rareza.magico.rawValue }
        if tonoMedio >= 0.70 && tonoMedio < 0.92 { return Rareza.mitico.rawValue }
        if tonoMedio >= 0.13 && tonoMedio < 0.22 { return Rareza.raro.rawValue }
        if tonoMedio >= 0.105 && tonoMedio < 0.13 { return Rareza.unico.rawValue }
        if tonoMedio >= 0.02 && tonoMedio < 0.105 { return Rareza.legendario.rawValue }
        return nil
    }

    static func esNaranja(_ cg: CGImage, _ caja: CGRect) -> Bool {
        let w = CGFloat(cg.width), h = CGFloat(cg.height)
        let zona = CGRect(x: caja.minX * w, y: (1 - caja.maxY) * h, width: caja.width * w, height: caja.height * h)
        guard let recorte = cg.cropping(to: zona) else { return false }
        let ancho = recorte.width, alto = recorte.height
        var px = [UInt8](repeating: 0, count: ancho * alto * 4)
        let dibujado = px.withUnsafeMutableBytes { p -> Bool in
            guard let ctx = CGContext(data: p.baseAddress, width: ancho, height: alto, bitsPerComponent: 8,
                                      bytesPerRow: ancho * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(recorte, in: CGRect(x: 0, y: 0, width: ancho, height: alto))
            return true
        }
        guard dibujado else { return false }
        var claros = 0, naranjas = 0
        for i in stride(from: 0, to: px.count, by: 4) {
            var tono: CGFloat = 0, sat: CGFloat = 0, brillo: CGFloat = 0
            UIColor(red: CGFloat(px[i]) / 255, green: CGFloat(px[i + 1]) / 255, blue: CGFloat(px[i + 2]) / 255, alpha: 1)
                .getHue(&tono, saturation: &sat, brightness: &brillo, alpha: nil)
            guard brillo > 0.55 else { continue }
            claros += 1
            if tono > 0.02 && tono < 0.12 && sat > 0.3 { naranjas += 1 }
        }
        return claros > 0 && Double(naranjas) / Double(claros) > 0.012
    }

    private enum Zona { case stats, aspecto, poder, conjunto, engarce, resto }

    /// Se queda con el recuadro del objeto y lo reparte en secciones, de arriba abajo.
    static func interpretar(_ lineas: [Linea]) -> Objeto? {
        guard let ancla = lineas.first(where: { normaliza($0.texto).contains("poder de objeto") }) else { return nil }
        let x = ancla.caja.minX
        let columna = lineas
            .filter { $0.caja.minX > x - 0.06 && $0.caja.minX < x + 0.22 }
            .filter { !normaliza($0.texto).contains("enlazar") && !normaliza($0.texto).contains("hueco de glifo") }
            .sorted { $0.caja.midY > $1.caja.midY }
        guard let i = columna.firstIndex(where: { normaliza($0.texto).contains("poder de objeto") }) else { return nil }

        var cabecera = columna[..<i].map(\.texto)
        var cabLineas = Array(columna[..<i])
        if let e = cabecera.lastIndex(where: { normaliza($0).hasPrefix("equipad") }) {
            cabecera = Array(cabecera[(e + 1)...])
            cabLineas = Array(cabLineas[(e + 1)...])
        }
        let tipos = ["yelmo", "peto", "guantes", "pantalones", "botas", "amuleto", "anillo ", "maza", "espada", "hacha", "arco", "ballesta", "daga"]
        let t = cabecera.firstIndex { l in
            l != l.uppercased() && tipos.contains { normaliza(l).hasPrefix($0) }
        } ?? max(cabecera.count - 1, 0)

        let fin = ["requiere nivel", "valor:", "desplazar", "quitar", "enlazar", "vinculado", "durabilidad"]
        let base = ["calidad", " dps", "dano por golpe", "ataques por segundo", "a todas las resistencias", "indestructible"]
        var cuerpo: [Linea] = []
        // Referencia de brillo del texto del objeto: lo mucho más apagado y sin color es la frase gris de ambientación.
        let brillos = columna[(i + 1)...].map(\.brillo).filter { $0 > 0 }.sorted()
        let referencia = brillos.isEmpty ? 0 : brillos[min(brillos.count - 1, Int(Double(brillos.count) * 0.75))]
        func esGris(_ l: Linea) -> Bool {
            referencia > 0 && l.brillo > 0 && l.brillo < referencia * 0.78 && l.sat < 0.25 && !l.naranja
        }
        var dps: Double?
        var velocidadArma: Double?
        var armadura: Double?
        var baseTxt: [String] = []
        for l in columna[(i + 1)...] {
            let n = normaliza(l.texto)
            if fin.contains(where: { n.contains($0) }) { break }
            if n.contains(" dps"), dps == nil {
                dps = numeros(#"^\D{0,3}([0-9][0-9.,]*) dps"#, en: n).first
            }
            if n.contains("ataques por segundo"), velocidadArma == nil {
                velocidadArma = numeros(#"([0-9][0-9.,]*)\s*ataques por segundo"#, en: n).first
            }
            if base.contains(where: { n.contains($0) }) {
                if n.contains("calidad") {
                    if let q = numeros(#"calidad ([0-9]+)"#, en: n).first { baseTxt.append("Calidad \(Int(q))") }
                } else if n.contains("a todas las resistencias") {
                    baseTxt.append(l.texto)
                }
                continue
            }
            if n.range(of: #"^[0-9.]+ de armadura"#, options: .regularExpression) != nil {
                armadura = numeros(#"^([0-9][0-9.,]*) de armadura"#, en: n).first
                continue
            }
            if esGris(l) { continue }
            cuerpo.append(l)
        }

        var o = Objeto(nombre: cabecera.prefix(t).joined(separator: " "),
                       tipo: cabecera.dropFirst(t).joined(separator: " ")
                           .components(separatedBy: " Has no").first ?? "",  // fallo del propio juego
                       poder: Int(ancla.texto.prefix { $0.isNumber }) ?? 0,
                       stats: [:], texto: cuerpo.map(\.texto).joined(separator: "\n"))

        o.rarezaFoto = cabLineas.first?.rar
        o.dps = dps
        o.velocidadArma = velocidadArma
        o.armaduraBase = armadura
        o.base = baseTxt.isEmpty ? nil : baseTxt

        var zona = Zona.stats
        var k = 0
        while k < cuerpo.count {
            let linea = cuerpo[k].texto
            let n = normaliza(linea)
            let sig = k + 1 < cuerpo.count ? normaliza(cuerpo[k + 1].texto) : ""

            if n.contains("imprimido") {
                zona = .aspecto
                o.aspecto = linea.components(separatedBy: ":").dropFirst().joined(separator: ":")
            } else if n.contains("contador del conjunto") {
                // Si aún no ha empezado la bonificación, los afijos que vengan después se siguen leyendo.
                if zona != .stats { zona = .resto }
                // El nombre del conjunto puede venir en la misma línea o en la siguiente (sin ser otro afijo).
                var partes = [linea]
                var extra = 0
                var hallado = ConjuntosTalisman.contadores(en: linea)
                while !n.hasSuffix("."), hallado.allSatisfy({ $0.conjunto == nil }), extra < 2,
                      k + 1 + extra < cuerpo.count {
                    let sig = cuerpo[k + 1 + extra].texto
                    let ns = normaliza(sig)
                    if sig.isEmpty || ns.hasPrefix("+") || ns.hasPrefix("◆") || ns.hasPrefix("-")
                        || ns.contains("contador del conjunto") { break }
                    partes.append(sig)
                    extra += 1
                    hallado = ConjuntosTalisman.contadores(en: partes.joined(separator: "\n"))
                }
                for c in hallado {
                    let nombre = c.conjunto?.nombreEs ?? c.nombre
                    if !nombre.isEmpty { o.conjuntos.append(nombre) }
                }
                k += extra
            } else if n.hasSuffix(":") && n.split(separator: " ").count <= 5 {
                zona = .conjunto
                let c = String(linea.dropLast()).trimmingCharacters(in: CharacterSet.letters.inverted)
                o.conjuntoPrincipal = c
            } else if n.range(of: #"^\W*(\S{1,2} )?[a-z]+ - [a-z]"#, options: .regularExpression) != nil {
                zona = .engarce
                o.engarces.append(linea)
            } else if esLineaGema(n, sig, zona: zona, afijosLeidos: o.lineas?.count ?? 0) {
                // El efecto de una gema («+24% de daño físico», «+90 de fuerza»): no es un afijo de la pieza.
                zona = .engarce
                o.engarces.append(linea.replacingOccurrences(of: #"^[0-9A-Za-z]{1,2} ?(?=\+)"#, with: "", options: .regularExpression))
            } else if let hallado = estadistica(n, sig) {
                if zona == .stats {
                    let naranja = cuerpo[k].naranja || (hallado.dosLineas && cuerpo[k + 1].naranja)
                    // Cada línea se guarda aparte (salen las dos si se repite); `stats` guarda la suma.
                    var l = o.lineas ?? []
                    l.append(LineaAfijo(stat: hallado.stat, valor: hallado.valor, tipo: naranja ? .maestria : .normal))
                    o.lineas = l
                    o.recalcular()
                } else if zona == .conjunto {
                    o.bonusConjunto += " " + linea
                } else {
                    zona = .engarce
                    let e = hallado.dosLineas ? linea + " " + cuerpo[k + 1].texto : linea
                    // El icono de la gema se lee como un dígito suelto delante: se quita.
                    o.engarces.append(e.replacingOccurrences(of: #"^\S{1,2} (?=\+)"#, with: "", options: .regularExpression))
                }
                if hallado.dosLineas { k += 1 }
            } else {
                switch zona {
                case .stats:
                    // En minúscula es el final de la línea anterior ("recursos"), no un poder.
                    if linea.first(where: \.isLetter)?.isUppercase == true {
                        zona = .poder
                        // Se quita el símbolo que precede al texto del poder.
                        o.poderUnico = linea.replacingOccurrences(of: #"^[^\p{L}]+"#, with: "", options: .regularExpression)
                    }
                case .aspecto: o.aspecto += " " + linea
                case .poder: o.poderUnico += " " + linea
                case .conjunto: o.bonusConjunto += " " + linea
                case .engarce:
                    // Una frase que empieza con mayúscula o comillas ya es el texto de ambientación del final.
                    let c = linea.first(where: { !$0.isWhitespace })
                    if c.map({ $0.isUppercase || "\"“”«„".contains($0) }) ?? false {
                        zona = .resto
                    } else {
                        o.engarces[o.engarces.count - 1] += " " + linea
                    }
                case .resto: break
                }
                if (zona == .aspecto || zona == .poder) && n.hasSuffix(".") { zona = .resto }
            }
            k += 1
        }
        o.aspecto = o.aspecto.trimmingCharacters(in: .whitespaces)
        o.marcarHerrero()
        o.recalcular()
        return o
    }

    /// ¿Es la línea el efecto de una gema? Su frase es de una gema (Lord of Hatred o antigua) y lleva delante el icono
    /// de la gema, que el OCR lee como una cifra o letra suelta («3 +24% de daño físico»). Los afijos llevan un
    /// rombo, no una cifra. Antes estas líneas se ignoraban si aún no había empezado la zona de engarces,
    /// y los efectos que son afijos conocidos («+90 de fuerza») se contaban como un afijo más de la pieza.
    private static func esLineaGema(_ n: String, _ sig: String, zona: Zona, afijosLeidos: Int) -> Bool {
        guard zona != .conjunto else { return false }
        let tramo = sig.isEmpty ? n : n + " " + sig
        guard CatalogoObjetos.gemaPorAfijo(n) != nil || CatalogoObjetos.gemaPorAfijo(tramo) != nil else { return false }
        let conCifra = n.range(of: #"^[0-9]{1,2} *\+ ?[0-9]"#, options: .regularExpression) != nil
        let conIcono = n.range(of: #"^[0-9a-z]{1,2} *\+ ?[0-9]"#, options: .regularExpression) != nil
        let empiezaConMas = n.range(of: #"^\W{0,2}\+ ?[0-9]"#, options: .regularExpression) != nil
        let esAfijo = estadistica(n, sig) != nil
        if zona == .stats {
            if esAfijo { return conCifra && afijosLeidos >= 4 }     // un afijo conocido solo es gema si lleva su icono y ya hay 4
            return conIcono || (empiezaConMas && afijosLeidos >= 4) // «+24% de daño físico» no es un afijo que la app conozca
        }
        return conIcono
    }

    /// Busca una estadística que EMPIECE en esta línea (puede terminar en la siguiente).
    static func estadistica(_ linea: String, _ siguiente: String) -> (stat: Stat, valor: Double, dosLineas: Bool)? {
        for dos in [false, true] {
            if dos && siguiente.isEmpty { break }
            let tramo = dos ? linea + " " + siguiente : linea
            for s in Stat.allCases {
                let patron = #"^(?:\S{1,2} )?[^0-9a-z+]*(?:\+ ?)?"# + s.patron
                if let v = numeros(patron, en: tramo).first { return (s, v, dos) }
            }
        }
        return nil
    }

    static func numeros(_ patron: String, en texto: String) -> [Double] {
        guard let re = try? NSRegularExpression(pattern: patron) else { return [] }
        let todo = NSRange(texto.startIndex..., in: texto)
        return re.matches(in: texto, range: todo).compactMap { m in
            guard let r = Range(m.range(at: 1), in: texto) else { return nil }
            // Formato español: 1.633 y 7,8
            return Double(texto[r].replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "."))
        }
    }

    /// Para lo que puede ir en dos sitios (cuando `ranura(de:)` no decide).
    static func ranurasPosibles(de o: Objeto) -> [Ranura] {
        let t = normaliza(o.tipo)
        if t.hasPrefix("anillo") { return [.anillo1, .anillo2] }
        let armas = ["espada", "maza", "hacha", "daga", "varita", "mangual", "cetro", "guja"]
        if armas.contains(where: { t.hasPrefix($0) }) && !t.contains("dos manos") { return [.manoDerecha, .manoIzquierda] }
        return []
    }

    static func ranura(de o: Objeto) -> Ranura? {
        let t = normaliza(o.tipo)
        let dos = t.contains("dos manos")
        if t.hasPrefix("yelmo") { return .yelmo }
        if t.hasPrefix("peto") { return .peto }
        if t.hasPrefix("guantes") { return .guantes }
        if t.hasPrefix("pantalones") { return .pantalones }
        if t.hasPrefix("botas") { return .botas }
        if t.hasPrefix("amuleto") { return .amuleto }
        if t.hasPrefix("arco") || t.hasPrefix("ballesta") { return .distancia }
        if dos && t.contains("contundente") { return .contundente2M }
        if dos && t.contains("cortante") { return .cortante2M }
        return nil  // anillos y armas de una mano: elige el usuario
    }
}

extension CGImagePropertyOrientation {
    init(_ o: UIImage.Orientation) {
        switch o {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
