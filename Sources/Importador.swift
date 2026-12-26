import Foundation

/// Convierte el texto de una página de D4Builds en una build de la app.
enum Importador {
    static let ranuras: [String: Ranura] = [
        "Helm": .yelmo, "Chest Armor": .peto, "Gloves": .guantes, "Pants": .pantalones, "Boots": .botas,
        "Amulet": .amuleto, "Ring 1": .anillo1, "Ring 2": .anillo2,
        "Bludgeoning Weapon": .contundente2M, "Slashing Weapon": .cortante2M,
        "Ranged Weapon": .distancia, "Dual-Wield Weapon 1": .manoDerecha, "Dual-Wield Weapon 2": .manoIzquierda,
    ]

    private static let ranurasInversas: [String: Ranura] = {
        Dictionary(uniqueKeysWithValues: ranuras.map { ($0.key, $0.value) })
    }()

    static let stats: [String: Stat] = [
        "Strength": .fuerza, "Maximum Life": .vida,
        "Critical Strike Chance": .probCritico, "Critcal Strike Chance": .probCritico,  // errata de la web
        "Critical Strike Damage": .danoCritico, "Critical Strike Damage Multiplier": .multCritico,
        "Vulnerable Damage Multiplier": .multVulnerable, "All Damage Multiplier": .multTodo,
        "Physical Damage": .multFisico, "Weapon Damage": .danoArma, "Ranks To Whirlwind": .torbellino,
        "Attack Speed": .velAtaque, "Movement Speed": .velMovimiento, "Cooldown Reduction": .reutilizacion,
        "Resource Cost Reduction": .costeRecursos, "Resource Generation": .genRecursos,
        "Fury Regeneration": .regenFuria, "Armor": .armadura, "Maximum Resource": .recursoMaximo,
    ]

    /// Solo los nombres comprobados en el juego en español.
    static let nombres: [String: String] = [
        "Tuskhelm of Joritz the Mighty": "Casco acolmillado de Joritz el Poderoso",
        "Gohr's Devastating Grips": "Agarres devastadores de Gohr",
        "The Grandfather": "El Padrino",
        "Aspect of Channeling": "canalización",
    ]

    /// Detecta ranuras con nombres de D4Builds y variantes del texto del navegador.
    private static func ranura(of linea: String) -> Ranura? {
        let n = linea.lowercased()
        if n.contains("dual-wield") || n.contains("mainhand") || n.contains("mano derecha") { return .manoDerecha }
        if n.contains("offhand") || n.contains("mano izquierda") { return .manoIzquierda }
        if n.contains("chest") || n.contains("pecho") { return .peto }
        if n.contains("helm") || n.contains("yelmo") || n.contains("helmet") { return .yelmo }
        if n.contains("glove") || n.contains("guante") { return .guantes }
        if n.contains("pants") || n.contains("pantalon") { return .pantalones }
        if n.contains("boot") || n.contains("bota") { return .botas }
        if n.contains("amulet") || n.contains("amuleto") { return .amuleto }
        if n.contains("ring 2") || n.contains("anillo 2") { return .anillo2 }
        if n.contains("ring") || n.contains("anillo") { return .anillo1 }
        if n.contains("bludgeoning") || n.contains("contundente") { return .contundente2M }
        if n.contains("slashing") || n.contains("cortante") { return .cortante2M }
        if n.contains("ranged") || n.contains("arco") || n.contains("ballesta") { return .distancia }
        return nil
    }

    static func crear(_ texto: String) -> Build? {
        let lineas = texto.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard let detalle = lineas.firstIndex(of: "Gear Stats") else { return nil }

        var nombre = "Build de D4Builds"
        if let t = lineas.firstIndex(where: { $0.contains("Build Guide") }), t + 1 < lineas.count {
            nombre = lineas[t + 1]
        }
        var metas: [Ranura: Meta] = [:]

        // 1. Arriba: nombre del único o aspecto, seguido de la ranura.
        for i in 1..<max(detalle, 1) {
            guard let r = ranura(of: lineas[i]) ?? ranuras[lineas[i]] else { continue }
            var m = metas[r] ?? Meta()
            m.poderIngles = lineas[i - 1]
            m.poder = nombres[lineas[i - 1]] ?? NombresOficiales.es(lineas[i - 1]) ?? ""
            metas[r] = m
        }

        // 2. "Gear Stats": la ranura y debajo sus estadísticas, en orden.
        var actual: Ranura?
        var otros: [Ranura: [String]] = [:]
        for linea in lineas[(detalle + 1)...] {
            if linea.hasPrefix("D4Builds.gg") { break }
            if let r = ranura(of: linea) ?? ranuras[linea] { actual = r; continue }
            guard let r = actual else { continue }
            let limpia = linea.components(separatedBy: " (").first ?? linea
            if let s = stats[limpia] {
                var m = metas[r] ?? Meta()
                if !m.prioridades.contains(s) { m.prioridades.append(s) }
                metas[r] = m
            } else if linea != "Horadric Affix" && linea != "Transfigure" {
                otros[r, default: []].append(linea)
            }
        }
        guard !metas.isEmpty else { return nil }

        var avisos: [String] = []
        if let a = lineas.firstIndex(of: "Active Runes"), let b = lineas.firstIndex(of: "Skills"), a + 1 < b {
            avisos.append("Runas: " + lineas[(a + 1)..<b].joined(separator: ", "))
        }
        for r in Ranura.allCases {
            if let o = otros[r] { avisos.append("\(r.rawValue), además: \(o.joined(separator: "; "))") }
        }
        var build = Build(nombre: NombreBuild.es(nombre), metas: metas, avisos: avisos)
        build.clase = Clase.detectar(en: nombre)   // si el nombre no la dice, se queda en Bárbaro
        return build
    }

    /// Convierte texto visible de una guía de Maxroll. Solo extrae lo que encuentra;
    /// el equipo concreto se conserva en avisos si la página no muestra líneas reconocibles.
    /// Convierte el JSON normalizado de D4Builds (documento Firestore) a una build.
    /// No traduce manualmente; usa únicamente `Traductor.es` y los nombres oficiales conocidos.
    static func crearD4BuildsNormalizado(_ jsonTexto: String) -> Build? {
        guard let d = jsonTexto.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return nil }

        let nombreIngles = (obj["nombre"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let nombre = Traductor.es(nombreIngles?.isEmpty == false ? nombreIngles! : "Build de D4Builds")

        var metas: [Ranura: Meta] = [:]
        if let gear = obj["gear"] as? [String: Any] {
            for (clave, raw) in gear {
                guard let r = ranurasInversas[clave], let pieza = raw as? [String: Any] else { continue }
                var m = Meta()
                if let poder = pieza["poder"] as? String, !poder.isEmpty {
                    m.poderIngles = poder
                    m.poder = Traductor.es(poder)
                }

                var notas: [String] = []
                if let tempering = pieza["tempering"] as? [Any] {
                    for v in tempering where !(v is NSNull) { if let s = v as? String { notas.append("Tempering: \(s)") } }
                }
                if let greater = pieza["greaterAffixes"] as? [Any] {
                    let conocidos = greater.compactMap { $0 as? Int }.filter { $0 != 0 }.count
                    if conocidos > 0 { notas.append("Afijos mayores conocidos: \(conocidos)") }
                }
                if let master = pieza["masterworking"] as? [Any] {
                    let conocidos = master.compactMap { $0 as? Int }.filter { $0 != 0 }.count
                    if conocidos > 0 { notas.append("Masterworking: \(conocidos) mejoras") }
                }
                if let runas = pieza["newGems"] as? [Any] {
                    m.engarces = runas.compactMap { $0 as? String }.filter { !$0.isEmpty }.map { Traductor.es($0) }
                }
                if !notas.isEmpty {
                    m.poderTexto = notas.joined(separator: "; ")
                }
                metas[r] = m
            }
        }

        let habilidades = (obj["skills"] as? [Any])?.compactMap { $0 as? String }.map { Traductor.es($0) } ?? []
        var avisos: [String] = []
        if !habilidades.isEmpty { avisos.append("Habilidades: " + habilidades.joined(separator: ", ")) }
        if let variantes = obj["variante"] as? String, !variantes.isEmpty { avisos.append("Variante: \(variantes)") }
        if let notas = obj["notes"] as? String, !notas.isEmpty { avisos.append("Notas: " + notas) }

        var b = Build(nombre: NombreBuild.es(nombre), metas: metas, avisos: avisos)
        b.clase = Clase(rawValue: obj["clase"] as? String ?? "") ?? Clase.detectar(en: nombre)

        if let paragon = obj["paragon"] as? [String: Any], let boards = paragon["boards"] as? [[String: Any]] {
            var p = Paragon()
            for raw in boards {
                var t = Tablero()
                if let name = raw["name"] as? String { t.nombre = Traductor.es(name) }
                if let glyph = raw["glyph"] as? String { t.glifo = Traductor.es(glyph); t.glifoPuesto = .otro }
                if let level = raw["glyphLevel"] as? Int { t.glifoNivel = level }
                if let rotation = raw["rotation"] as? Int { t.giro = rotation / 90 }
                if let x = raw["x"] as? Int { t.mapaX = x }
                if let y = raw["y"] as? Int { t.mapaY = y }
                p.tableros.append(t)
            }
            b.paragon = p.tableros.isEmpty ? nil : p
        }
        return b
    }

    static func crearMaxroll(_ texto: String) -> Build? {
        let l = lineas(texto)
        guard l.contains(where: { $0.localizedCaseInsensitiveContains("Gear") || $0.localizedCaseInsensitiveContains("Equipment") || $0.localizedCaseInsensitiveContains("Skills") }) else { return nil }

        var nombre = "Build de Maxroll"
        if let i = l.firstIndex(where: { $0.localizedCaseInsensitiveContains("Build") || $0.localizedCaseInsensitiveContains("Guide") }),
           i + 1 < l.count,
           l[i + 1].count >= 3 {
            nombre = l[i + 1]
        } else if let i = l.firstIndex(where: { $0.contains("Diablo IV") }), i > 0 {
            nombre = l[max(0, i - 1)]
        }

        var metas: [Ranura: Meta] = [:]
        var actual: Ranura?
        var desconocidos: [Ranura: [String]] = [:]

        let embeds = extrasMaxroll(texto)
        for linea in embeds["objetos"] ?? [] {
            let partes = linea.split(separator: "|", maxSplits: 1).map(String.init)
            guard partes.count == 2 else { continue }
            let id = partes[0].lowercased()
            let nombre = partes[1]
            let r: Ranura? = id.contains("helm") ? .yelmo
                : id.contains("chest") ? .peto
                : id.contains("glove") ? .guantes
                : id.contains("pants") ? .pantalones
                : id.contains("boot") ? .botas
                : id.contains("amulet") ? .amuleto
                : id.contains("ring") ? .anillo1
                : id.contains("2hsword") || id.contains("2hmace") || id.contains("bludgeoning") ? .contundente2M
                : id.contains("1hsword") || id.contains("1hmace") || id.contains("slashing") ? .manoDerecha
                : nil
            if let r {
                var m = metas[r] ?? Meta()
                m.poderIngles = nombre
                m.poder = Traductor.es(nombre)
                m.nombre = nombre
                metas[r] = m
            }
        }

        for linea in l {
            let limpia = linea.trimmingCharacters(in: .whitespacesAndNewlines)
            if let r = ranura(of: limpia) { actual = r; continue }
            guard let r = actual else { continue }
            let clave = limpia.components(separatedBy: " (").first ?? limpia
            if let s = stats[clave] ?? stats.first(where: { clave.localizedCaseInsensitiveContains($0.key) })?.value {
                var m = metas[r] ?? Meta()
                if !m.prioridades.contains(s) { m.prioridades.append(s) }
                metas[r] = m
            } else if !limpia.isEmpty,
                      !limpia.localizedCaseInsensitiveContains("gear"),
                      !limpia.localizedCaseInsensitiveContains("equipment") {
                desconocidos[r, default: []].append(limpia)
            }
        }

        guard !metas.isEmpty else { return nil }
        var avisos: [String] = []
        if texto.localizedCaseInsensitiveContains("skillBar") {
            avisos.append("Datos embebidos de perfil y barra de habilidades encontrados; se requiere parser JSON para convertir IDs numéricos.")
        }
        if texto.localizedCaseInsensitiveContains("Paragon_Barb_") {
            avisos.append("Datos embebidos de Paragon encontrados: tableros, nodos y glifos conservados para importación estructurada.")
        }
        for r in Ranura.allCases {
            if let textos = desconocidos[r], !textos.isEmpty {
                avisos.append("\(r.rawValue): " + Array(textos.prefix(20)).joined(separator: "; "))
            }
        }

        var b = Build(nombre: NombreBuild.es(nombre), metas: metas, avisos: avisos)
        b.clase = Clase.detectar(en: nombre)
        return b
    }

    /// Extrae los datos visibles de embeds de Maxroll: objetos, afijos, habilidades y nodos.
    /// Conserva el ID interno y el nombre mostrado; no inventa valores que no estén en la página.
    static func extrasMaxroll(_ html: String) -> [String: [String]] {
        var r: [String: [String]] = [:]
        let tipos: [(String, String)] = [
            ("d4-item", "objetos"), ("d4-affix", "afijos"), ("d4-skill", "habilidades"),
            ("d4-skill-mod", "modificadores"), ("d4-paragon", "paragon"),
            ("d4-glyph", "glifos"), ("d4-rune", "runas"), ("d4-talisman", "talismanes")
        ]
        for (clase, clave) in tipos {
            let patron = #"data-d4-id="([^"]+)"[^>]*data-d4-text="([^"]*)""#
            guard let re = try? NSRegularExpression(pattern: clase + "[^>]*" + patron) else { continue }
            let rango = NSRange(html.startIndex..., in: html)
            var vistos = Set<String>()
            for m in re.matches(in: html, range: rango) {
                guard m.numberOfRanges >= 3,
                      let ri = Range(m.range(at: 1), in: html),
                      let rn = Range(m.range(at: 2), in: html) else { continue }
                let id = String(html[ri])
                let nombre = String(html[rn]).replacingOccurrences(of: "&#x27;", with: "'")
                    .replacingOccurrences(of: "&amp;", with: "&")
                let linea = "\(id)|\(nombre)"
                if !vistos.contains(linea) { vistos.insert(linea); r[clave, default: []].append(linea) }
            }
        }
        return r
    }

    private static func lineas(_ texto: String) -> [String] {
        texto.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// Nombre de la build tal como lo pone la web (es el mismo en todas las pestañas).
    static func titulo(_ texto: String) -> String? {
        let l = lineas(texto)
        guard let t = l.firstIndex(where: { $0.contains("Build Guide") }), t + 1 < l.count else { return nil }
        return l[t + 1]
    }

    /// Lee la pestaña Paragon: puntos, tableros, glifos y atributos de cada tablero.
    static func paragon(_ texto: String) -> Paragon? {
        let l = lineas(texto)
        guard let p = l.firstIndex(of: "Points:"), p + 1 < l.count, let gastados = Int(l[p + 1]) else { return nil }
        var res = Paragon(gastados: gastados)
        var k = p + 2
        if let r = l.firstIndex(of: "Remaining:"), r + 1 < l.count {
            res.restantes = Int(l[r + 1]) ?? 0
            k = r + 2
        }
        while k < l.count {
            if l[k].hasPrefix("D4Builds.gg") { break }
            // Cada tablero empieza con su número de orden.
            guard Int(l[k]) != nil, k + 2 < l.count else { k += 1; continue }
            var t = Tablero()
            t.nombre = l[k + 1]
            t.glifo = l[k + 2].trimmingCharacters(in: CharacterSet(charactersIn: "()"))
            k += 3
            while k < l.count, Int(l[k]) == nil, !l[k].hasPrefix("D4Builds.gg") {
                if l[k].hasPrefix("Str ") { t.fuerza = Int(l[k].dropFirst(4)) }
                if l[k].hasPrefix("Dex ") { t.destreza = Int(l[k].dropFirst(4)) }
                if l[k].hasPrefix("Int ") { t.inteligencia = Int(l[k].dropFirst(4)) }
                if l[k].hasPrefix("Will ") { t.voluntad = Int(l[k].dropFirst(5)) }
                k += 1
            }
            res.tableros.append(t)
        }
        return res.tableros.isEmpty ? nil : res
    }
}
