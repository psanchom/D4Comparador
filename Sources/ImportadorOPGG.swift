import Foundation

/// Lee una build de op.gg (https://op.gg/es/diablo4/builds/…). La página trae los datos dentro del HTML,
/// con los nombres ya en español y la dirección del dibujo de cada objeto.
enum ImportadorOPGG {
    static func esDeOPGG(_ html: String) -> Bool {
        html.contains("s-stats-platform-cdn.op.gg/diablo4") && html.contains("itemId")
    }

    static let ranuras: [String: Ranura] = [
        "helm": .yelmo, "chest": .peto, "gloves": .guantes, "pants": .pantalones, "boots": .botas,
        "amulet": .amuleto, "ring1": .anillo1, "ring2": .anillo2,
        "bludgeoning": .contundente2M, "slashing": .cortante2M,
        "ranged": .distancia, "mainhand": .manoDerecha, "offhand": .manoIzquierda,
    ]

    /// Código corto de la tabla de afijos -> dato de la app.
    static let codigos: [String: Stat] = [
        "fuerza": .fuerza, "todas": .todasEstadisticas, "prob": .probCritico, "crit": .danoCritico,
        "dano": .danoTodo, "vuln": .danoVulnerable, "cdr": .reutilizacion, "mov": .velMovimiento,
        "vel": .velAtaque, "recmax": .recursoMaximo, "resall": .resTodos, "torb": .torbellino,
        "regen": .regenFuria, "arm": .armadura, "vida": .vida, "coste": .costeRecursos, "gen": .genRecursos,
    ]

    static let gemas: [String: String] = [
        "Skull": "Calavera", "Ruby": "Rubí", "Emerald": "Esmeralda", "Topaz": "Topacio",
        "Sapphire": "Zafiro", "Diamond": "Diamante", "Amethyst": "Amatista",
    ]

    /// Quita las marcas de género de la web: «[ms]Amuleto[fs]Amuleta» -> «Amuleto».
    static func limpiar(_ s: String) -> String {
        var t = s
        if let r = t.range(of: "[fs]") { t = String(t[..<r.lowerBound]) }
        for m in ["[ms]", "[fs]", "[mp]", "[fp]"] { t = t.replacingOccurrences(of: m, with: "") }
        return t.trimmingCharacters(in: .whitespaces)
    }

    static func gema(_ id: String) -> String {
        if id.hasPrefix("gem:") {
            let partes = id.dropFirst(4).components(separatedBy: "_")   // Gem_Skull_09
            if partes.count >= 2, let n = gemas[partes[1]] { return n }
            return String(id.dropFirst(4)).replacingOccurrences(of: "_", with: " ")
        }
        return "Runa " + id.components(separatedBy: ":").last!
            .replacingOccurrences(of: "Rune_", with: "").replacingOccurrences(of: "_", with: " ")
    }

    /// Texto del objeto JSON que empieza en `ini` (respeta las comillas).
    private static func objeto(_ s: String, desde ini: String.Index) -> String? {
        var prof = 0, dentro = false, esc = false
        var i = ini
        while i < s.endIndex {
            let c = s[i]
            if dentro {
                if esc { esc = false } else if c == "\\" { esc = true } else if c == "\"" { dentro = false }
            } else if c == "\"" {
                dentro = true
            } else if c == "{" {
                prof += 1
            } else if c == "}" {
                prof -= 1
                if prof == 0 { return String(s[ini...i]) }
            }
            i = s.index(after: i)
        }
        return nil
    }

    static func crear(_ htmlOriginal: String) -> Build? {
        let html = htmlOriginal.replacingOccurrences(of: "\\\"", with: "\"")
        guard let r = html.range(of: "\"items\":{\"helm\""),
              let ini = html.index(r.lowerBound, offsetBy: 8, limitedBy: html.endIndex),
              let texto = objeto(html, desde: ini),
              let datos = texto.data(using: .utf8),
              let items = (try? JSONSerialization.jsonObject(with: datos)) as? [String: Any] else { return nil }

        var metas: [Ranura: Meta] = [:]
        var avisos: [String] = []
        for (clave, ranura) in ranuras {
            guard let it = items[clave] as? [String: Any] else { continue }
            var m = Meta()
            var nombre = limpiar(it["name"] as? String ?? "")
            if (it["sourceKind"] as? String) == "aspect" {
                for pre in ["Rasgo del ", "Rasgo de la ", "Rasgo de ", "Rasgo "] where nombre.hasPrefix(pre) {
                    nombre = String(nombre.dropFirst(pre.count)); break
                }
            }
            m.poder = nombre
            m.iconoURL = it["iconUrl"] as? String
            let cfg = it["config"] as? [String: Any] ?? [:]
            var sinLeer = 0
            for lista in ["affixes", "tempering"] {
                for a in cfg[lista] as? [[String: Any]] ?? [] {
                    let k = a["affixKey"] as? String ?? ""
                    if k == "Primary_Core_Stat" {
                        if !m.prioridades.contains(.fuerza) { m.prioridades.append(.fuerza) }
                    } else if let n = Int(k), let c = AfijosOPGG.tabla[n], let s = codigos[c] {
                        if !m.prioridades.contains(s) { m.prioridades.append(s) }
                    } else if Int(k) != nil, (a["locked"] as? Bool) != true {
                        sinLeer += 1
                    }
                }
            }
            if let g = (cfg["sockets"] as? [String: Any])?["gems"] as? [String] {
                m.engarces = g.map(gema)
            }
            if sinLeer > 0 { avisos.append("\(ranura.rawValue): \(sinLeer) afijo(s) que la app aún no sabe leer.") }
            metas[ranura] = m
        }
        guard !metas.isEmpty else { return nil }

        var nombre = "Build de op.gg"
        if let t = html.range(of: "<title>"), let f = html.range(of: "</title>", range: t.upperBound..<html.endIndex) {
            let titulo = String(html[t.upperBound..<f.lowerBound])
            nombre = titulo.components(separatedBy: " - ").first?.trimmingCharacters(in: .whitespaces) ?? nombre
        }
        var build = Build(nombre: NombreBuild.es(nombre), metas: metas, avisos: avisos)
        build.clase = Clase.detectar(en: nombre)   // si el nombre no la dice, se queda en Bárbaro
        return build
    }
}
