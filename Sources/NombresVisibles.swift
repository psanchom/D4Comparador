import Foundation

/// Un legendario no tiene nombre propio: arriba sale la pieza («Peto legendario») y debajo solo
/// su rasgo. Los únicos conservan su nombre, con la ranura debajo.
enum NombrePieza {
    static func esRasgo(_ nombre: String) -> Bool {
        nombre.hasPrefix("Rasgo ") || nombre.hasPrefix("Aspecto ")
    }

    static func titulo(_ nombre: String, _ ranura: Ranura) -> String {
        guard esRasgo(nombre) else { return nombre }
        switch ranura {
        case .yelmo, .peto, .amuleto: return ranura.rawValue + " legendario"
        case .anillo1, .anillo2: return "Anillo legendario"
        case .guantes, .pantalones: return ranura.rawValue + " legendarios"
        case .botas: return "Botas legendarias"
        case .contundente2M, .cortante2M, .manoDerecha, .manoIzquierda, .distancia: return "Arma legendaria"
        }
    }

    /// Misma fila para mis piezas y las de una build: debajo, el rasgo si es legendario; si no, la ranura.
    static func debajo(_ o: Objeto, _ ranura: Ranura) -> String {
        if esRasgo(o.nombre) { return o.nombre }
        let a = o.aspecto.trimmingCharacters(in: .whitespacesAndNewlines)
        if o.rareza == .legendario, esRasgo(a), !a.contains("\n") { return a }
        return ranura.rawValue
    }

    static func subtitulo(_ nombre: String, _ ranura: Ranura) -> String {
        esRasgo(nombre) ? nombre : ranura.rawValue
    }
}

/// Nombres de builds de las webs, en castellano: «Whirlwind Barb (S16)» → «Bárbaro: Torbellino (T16)».
enum NombreBuild {
    private static let clases = [("barbarian", "Bárbaro"), ("barb", "Bárbaro"), ("druid", "Druida"),
        ("necromancer", "Nigromante"), ("necro", "Nigromante"), ("sorcerer", "Hechicero"), ("sorc", "Hechicero"),
        ("rogue", "Pícaro"), ("spiritborn", "Espiritista"), ("paladin", "Paladín"), ("warlock", "Brujo"), ("auradin", "Paladín de auras")]

    /// De la frase más larga a la más corta.
    private static let terminos: [(String, String)] = [
        ("hammer of the ancients", "Martillo de los Ancestros"), ("hota", "Martillo de los Ancestros"),
        ("shield of retribution", "Escudo de retribución"), ("fist of the heavens", "Puño de los cielos"),
        ("fiend of abaddon", "Maligno de Abadón"), ("cold penetrating shot", "Disparo penetrante de frío"),
        ("poison rain of arrows", "Lluvia de flechas de veneno"), ("poison barrage", "Ráfaga de veneno"),
        ("rain of arrows", "Lluvia de flechas"), ("penetrating shot", "Disparo penetrante"),
        ("dance of knives", "Danza de cuchillos"), ("twisting blades", "Hojas retorcidas"),
        ("death trap", "Trampa mortal"), ("rapid fire", "Fuego rápido"), ("ball lightning", "Bola de rayos"),
        ("crackling energy", "Energía crepitante"), ("frozen orb", "Orbe congelado"),
        ("ice shards", "Esquirlas de hielo"), ("ice spikes", "Púas de hielo"),
        ("lightning storm", "Tormenta de rayos"), ("storm strike", "Golpe de tormenta"),
        ("earth spike", "Aguja de tierra"), ("leap trample", "Salto y Atropellar"), ("leap rend", "Salto y Hender"),
        ("trampleslide", "Atropellar y Alud"), ("double swing", "Ataque doble"), ("lunging strike", "Acometida"),
        ("corpse explosion", "Explosión de cadáveres"), ("blood wave", "Ola de sangre"),
        ("blood lance", "Lanza de sangre"), ("blood surge", "Oleada de sangre"), ("bone spirit", "Espíritu de hueso"),
        ("crushing hand", "Mano aplastante"), ("pestilent swarm", "Enjambre pestilente"),
        ("quill volley", "Salva de cálamos"), ("razor wings", "Alas afiladas"), ("rock splitter", "Parterrocas"),
        ("blessed hammer", "Martillo bendito"), ("blessed shield", "Escudo bendito"),
        ("divine lance", "Lanza divina"), ("shield charge", "Carga con escudo"), ("wing strikes", "Golpe de ala"),
        ("blazing scream", "Grito llameante"), ("command fallen", "Comandar a los caídos"),
        ("dread claws", "Garras pavorosas"), ("umbral chains", "Cadenas umbrías"),
        ("profane sentinel", "Centinela profano"), ("whirlwind", "Torbellino"), ("earthquake", "Terremoto"),
        ("ancients", "Ancestros"), ("charge", "Carga"), ("flay", "Desollar"), ("frenzy", "Frenesí"),
        ("rend", "Hender"), ("shout", "Gritos"), ("minion", "Esbirros"), ("boulder", "Peñasco"),
        ("cataclysm", "Cataclismo"), ("companion", "Compañeros"), ("lacerate", "Lacerar"),
        ("landslide", "Alud"), ("pulverize", "Pulverizar"), ("rabies", "Rabia"), ("shred", "Despedazar"),
        ("tornado", "Tornado"), ("trample", "Atropellar"), ("golem", "Gólem"), ("sever", "Cercenar"),
        ("barrage", "Ráfaga"), ("flurry", "Aluvión"), ("heartseeker", "Buscacorazones"), ("dash", "Carrera"),
        ("shadow", "Sombra"), ("blizzard", "Ventisca"), ("fireball", "Bola de fuego"),
        ("firewall", "Muro de fuego"), ("hydra", "Hidra"), ("incinerate", "Incinerar"), ("meteor", "Meteorito"),
        ("evade", "Evadir"), ("payback", "Resarcimiento"), ("rake", "Arpar"), ("stinger", "Aguijón"),
        ("advance", "Avanzar"), ("brandish", "Blandir"), ("clash", "Enfrentamiento"),
        ("support", "Apoyo"), ("zeal", "Ahínco"), ("zenith", "Cénit"), ("apocalypse", "Apocalipsis"),
        ("doom", "Fatalidad"), ("lunatic", "Lunático"), ("succubus", "Súcubo")]

    /// Coletillas de las variantes («Starter No Mythic»), lleven o no la clase delante.
    private static func variante(_ s: String) -> String {
        var t = s
        for (en, es) in [("No Mythic", "sin míticos"), ("Starter", "Inicial")] {
            t = t.replacingOccurrences(of: "\\b\(en)\\b", with: es, options: [.regularExpression, .caseInsensitive])
        }
        return t
    }

    static func es(_ original: String) -> String {
        let nombre = variante(original)
        var t = nombre
        func busca(_ palabra: String) -> Range<String.Index>? {
            t.range(of: "\\b\(palabra)\\b", options: [.regularExpression, .caseInsensitive])
        }
        func saca(_ palabra: String) -> Bool {
            guard let r = busca(palabra) else { return false }
            t.removeSubrange(r)
            return true
        }
        // Sin una clase en inglés no se toca: puede ser un nombre puesto por ti.
        guard let c = clases.first(where: { busca($0.0) != nil }) else { return nombre }
        let esPaladinEnIngles = c.0 != "paladin" || ["guide", "endgame", "leveling"].contains { busca($0) != nil }
        guard esPaladinEnIngles else { return nombre }
        _ = saca(c.0)
        let subir = saca("leveling"), fin = saca("endgame")
        for p in ["specialized", "build", "guide"] { _ = saca(p) }
        for (en, es) in terminos {
            if let r = busca(en) { t.replaceSubrange(r, with: es) }
        }
        t = t.replacingOccurrences(of: "\\(S(\\d+)\\)", with: "(T$1)", options: .regularExpression)
        t = t.split(separator: " ").joined(separator: " ")
        var res = t.isEmpty ? c.1 : c.1 + ": " + t
        if subir { res += " (para subir de nivel)" }
        if fin { res += " (fin de juego)" }
        return res
    }
}

/// Sellos y dijes de las webs, en castellano al enseñarlos (lo guardado no cambia).
enum TextoDije {
    /// «Fer of the Crucible» → «Fer del crisol», como en el catálogo (así también sale su icono);
    /// los únicos, con la tabla oficial.
    static func nombre(_ s: String) -> String {
        if let r = s.range(of: " of ") {
            var resto = String(s[r.upperBound...])
            if resto.hasPrefix("the ") { resto = String(resto.dropFirst(4)) }
            if let c = ConjuntosTalisman.todos.first(where: { $0.nombreEn.hasSuffix(resto) }) {
                let de: String
                switch c.nombreEs {
                case "Crisol de vesania": de = " del crisol"
                case "Furia de Sescheron": de = " de la Furia de Sescheron"
                default: de = " de " + c.nombreEs
                }
                return String(s[..<r.lowerBound]) + de
            }
        }
        return Traductor.es(s)
    }

    private static let extra: [String: String] = [
        "Charm Slot": "hueco de dije", "Charm Slots": "huecos de dije", "All Resistance": "todas las resistencias",
        "Thorns": "Espinas", "Intelligence": "Inteligencia", "Willpower": "Voluntad", "Dexterity": "Destreza",
    ]

    /// Cambia el nombre del afijo y deja los números de delante.
    static func linea(_ s: String) -> String {
        let claves = Array(Importador.stats.keys) + Array(extra.keys)
        for en in claves.sorted(by: { $0.count > $1.count }) {
            guard let r = s.range(of: en, options: [.caseInsensitive, .anchored, .backwards]) else { continue }
            let es = extra[en] ?? Importador.stats[en]?.rawValue ?? en
            return String(s[..<r.lowerBound]) + es
        }
        return s
    }

    static func texto(_ s: String) -> String {
        s.components(separatedBy: "\n").map { linea($0) }.joined(separator: "\n")
    }
}
