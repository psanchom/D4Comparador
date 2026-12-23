import Foundation

/// Convierte el texto de una página de D4Builds en una build de la app.
enum Importador {
    static let ranuras: [String: Ranura] = [
        "Helm": .yelmo, "Chest Armor": .peto, "Gloves": .guantes, "Pants": .pantalones, "Boots": .botas,
        "Amulet": .amuleto, "Ring 1": .anillo1, "Ring 2": .anillo2,
        "Bludgeoning Weapon": .contundente2M, "Slashing Weapon": .cortante2M,
        "Ranged Weapon": .distancia, "Dual-Wield Weapon 1": .manoDerecha, "Dual-Wield Weapon 2": .manoIzquierda,
    ]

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
            guard let r = ranuras[lineas[i]] else { continue }
            var m = metas[r] ?? Meta()
            m.poderIngles = lineas[i - 1]
            m.poder = nombres[lineas[i - 1]] ?? ""
            metas[r] = m
        }

        // 2. "Gear Stats": la ranura y debajo sus estadísticas, en orden.
        var actual: Ranura?
        var otros: [Ranura: [String]] = [:]
        for linea in lineas[(detalle + 1)...] {
            if linea.hasPrefix("D4Builds.gg") { break }
            if let r = ranuras[linea] { actual = r; continue }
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
        var build = Build(nombre: nombre, metas: metas, avisos: avisos)
        build.clase = Clase.detectar(en: nombre)   // si el nombre no la dice, se queda en Bárbaro
        return build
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
