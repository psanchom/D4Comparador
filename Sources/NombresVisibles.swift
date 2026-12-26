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

    static func es(_ nombre: String) -> String {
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
