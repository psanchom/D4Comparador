import Foundation

/// Lo que suma al daño el nodo legendario de cada tablero en las clases que no son el Bárbaro.
/// Cifras de los textos en español de la app (Recursos/datos_es.json, de Wowhead).
/// Lo que no está aquí no se calcula (depende de armadura, bloqueo, barrera, puntos de dominio…).
enum LegendariosClases {
    enum Tipo { case mult, critico, probCritico, velAtaque }

    struct Regla {
        let valor: Double
        let texto: String
        var tipo = Tipo.mult
        var condicion: String? = nil   // la marcas tú en «En combate»
        var vulnerable = false         // solo con «El enemigo está vulnerable»
        var categoria: String? = nil   // categoría que debe tener la habilidad
    }

    /// Un [x]% que depende de algo que la app no puede saber.
    private static func si(_ valor: Double, _ condicion: String, _ tipo: Tipo = .mult) -> Regla {
        let que: String
        switch tipo {
        case .mult: que = "%[x] de daño"
        case .critico: que = "%[x] de daño crítico"
        case .probCritico: que = "% de probabilidad de crítico"
        case .velAtaque: que = "% de velocidad de ataque (solo DPS)"
        }
        return Regla(valor: valor, texto: "+\(formato(valor))\(que)", tipo: tipo, condicion: condicion)
    }

    private static func siempre(_ valor: Double) -> Regla {
        Regla(valor: valor, texto: "+\(formato(valor))%[x] de daño")
    }

    private static func aVulnerables(_ valor: Double) -> Regla {
        Regla(valor: valor, texto: "+\(formato(valor))%[x] de daño a vulnerables", vulnerable: true)
    }

    private static let todas: [String: [Regla]] = [
        // Druida
        "Paragon_Druid_00": [si(10, "inteligencia alta")],  // Impel/Prime/Reclaim/Tenacity legendarios
        "Paragon_Druid_01": [si(70, "habilidad de tormenta"), si(5, "habilidad de tormenta", .probCritico)],
        "Paragon_Druid_02": [si(70, "habilidad de tierra", .critico)],
        "Paragon_Druid_03": [si(30, "en forma de hombre oso")],
        "Paragon_Druid_04": [si(70, "habilidad de hombre lobo", .critico)],
        "Paragon_Druid_05": [si(35, "hay un enemigo envenenado cerca")],
        "Paragon_Druid_06": [si(70, "impulso"), si(5, "impulso", .probCritico)],
        "Paragon_Druid_07": [si(40, "el enemigo está envenenado")],
        "Paragon_Druid_08": [si(40, "acabas de gastar 75 de espíritu")],
        "Paragon_Druid_10": [si(80, "daño de compañeros, acumulado al máximo")],
        // Brujo
        "Paragon_Warlock_00": [si(15, "fuerza alta")],  // Domination/Prime/Resilience/Warped legendarios
        "Paragon_Warlock_01": [si(105, "demonios invocados al máximo")],
        "Paragon_Warlock_02": [si(120, "demonología, acumulado al máximo")],
        "Paragon_Warlock_03": [si(70, "refuerzo")],
        "Paragon_Warlock_04": [si(450, "fuego infernal contra enemigo saludable")],
        "Paragon_Warlock_05": [si(45, "abismo contra enemigo con control de masas y de élite"),
                               si(65, "abismo contra enemigo con control de masas y de élite")],
        "Paragon_Warlock_06": [si(75, "enemigo embrujado, vulnerable o debilitado")],
        "Paragon_Warlock_07": [si(90, "acabas de usar un sigilo")],
        "Paragon_Warlock_08": [si(100, "habilidad esotérica con arrollamiento")],
        "Paragon_Warlock_10": [si(80, "acabas de invocar gastando dominio")],
        // Espiritista
        "Paragon_Spirit_0": [si(10, "inteligencia alta")],  // Prime/Skillful/Spiritual/Tenacity legendarios
        "Paragon_Spirit_00": [si(15, "inteligencia alta")],  // Prime/Skillful/Spiritual/Tenacity legendarios
        "Paragon_Spirit_02": [si(60, "espinas")],  // Bristles/Decay/Defiance/Prophetic/Stoic/Vigilant legendarios
        "Paragon_Spirit_03": [si(30, "miedo")],  // Bristle/Fearless/Primal Ward/Raptor/Sentinel/Slayer legendarios
        "Paragon_Spirit_08": [si(60, "concentración")],  // Concentrated/Denial/Eager Prey/Opportunist/Resilience/Sprightful legendarios
        "Paragon_Spirit_01": [si(45, "acabas de esquivar o bloquear"), si(20, "acabas de esquivar o bloqueo", .velAtaque)],
        "Paragon_Spirit_04": [si(80, "daño de veneno tras curarte")],
        "Paragon_Spirit_05": [siempre(30)],
        "Paragon_Spirit_06": [si(120, "20 acumulaciones tras desplazarte")],
        "Paragon_Spirit_07": [si(60, "bonus de daño combinados al máximo")],
        "Paragon_Spirit_10": [si(100, "enjambres o Tormentas de espíritus")],
        // Hechicero
        "Paragon_Sorc_00": [si(15, "destreza alta")],  // Elemental Balance/Elementalist/Resilience/Studied legendarios
        "Paragon_Sorc_01": [si(70, "bonus de daño crítico al máximo")],
        "Paragon_Sorc_08": [si(60, "suficiencia resiliente")],  // Blessing/Elemental Balance/Ruinous/Suffused Resilience/Tactical/Toughened legendarios
        "Paragon_Sorc_02": [aVulnerables(60)],
        "Paragon_Sorc_03": [si(50, "8 golpes de electrocución en un segundo")],
        "Paragon_Sorc_04": [si(50, "evocación del mismo elemento recién lanzada")],
        "Paragon_Sorc_05": [si(90, "daño de quemadura")],
        "Paragon_Sorc_06": [si(35, "habilidad de escarcha")],
        "Paragon_Sorc_07": [si(45, "tienes cargas de energía crepitante")],
        "Paragon_Sorc_10": [si(70, "balance elemental")],
        // Nigromante
        "Paragon_Necro_00": [si(15, "destreza alta")],  // Grasp/Knowledge/Prime/Resilience legendarios
        "Paragon_Necro_01": [si(40, "daño de hueso")],
        "Paragon_Necro_02": [si(100, "daño del gólem")],
        "Paragon_Necro_03": [si(60, "acabas de consumir un cadáver")],
        "Paragon_Necro_04": [siempre(45)],
        "Paragon_Necro_05": [si(40, "habilidad de hueso")],
        "Paragon_Necro_06": [si(60, "orbes de sangre al máximo")],
        "Paragon_Necro_07": [si(20, "tienes arrollamiento y acaba de cambiar"), si(50, "tienes arrollamiento y acaba de cambiar")],
        "Paragon_Necro_08": [si(60, "sombras al máximo")],  // Dragging Shadows/Gnawing Darkness/Lingering Shadows/Malediction/Restorative legendarios
        "Paragon_Necro_10": [si(60, "el enemigo está maldito")],
        // Paladín
        "Paragon_Paladin_00": [si(10, "fuerza alta")],  // Brawn/Iron Strength/Raw Power/Tenacity legendarios
        "Paragon_Paladin_01": [si(30, "defensa alta")],  // Defiance/Grappler/Insulate/Ironclad/Knight/Stalwart legendarios
        "Paragon_Paladin_02": [si(30, "golpe contundente")],  // Bludgeoning/Bodyguard/Constrict/Growth/Knight/Stalwart legendarios
        "Paragon_Paladin_03": [si(30, "constitución")],  // Constitution/Fencing/Knight/Skirmish/Sturdy/Surgical legendarios
        "Paragon_Paladin_04": [si(15, "habilidad de zelote", .velAtaque)],
        "Paragon_Paladin_05": [Regla(valor: 90, texto: "+90%[x] de daño a vulnerables", condicion: "en forma de árbitro", vulnerable: true)],
        "Paragon_Paladin_06": [si(80, "te estás moviendo")],
        "Paragon_Paladin_07": [si(90, "el enemigo está juzgado")],
        "Paragon_Paladin_08": [si(60, "ira")],  // Anointed/Grace/Radiance/Restorative/Wrathful legendarios
        "Paragon_Paladin_09": [si(90, "hay un aliado en tus auras")],
        // Pícaro
        "Paragon_Rogue_00": [si(15, "fuerza alta")],  // Outlaw/Prime/Resilience/Skillful legendarios
        "Paragon_Rogue_01": [si(60, "daño de frío, veneno o sombra")],
        "Paragon_Rogue_06": [si(60, "daño definitivo")],  // Culler/Deliverance/Fleeting/Recover/Skillful/Training legendarios
        "Paragon_Rogue_08": [si(60, "denegación")],  // Denial/Dominant/Finisher/ Fundamentals/Haven/Slayer legendarios
        "Paragon_Rogue_02": [si(60, "degollador y tirador combinados")],
        "Paragon_Rogue_03": [siempre(50)],
        "Paragon_Rogue_04": [si(60, "enemigo afectado por una trampa", .critico)],
        "Paragon_Rogue_05": [Regla(valor: 60, texto: "+60%[x] de daño de habilidades principales", categoria: "Principal")],
        "Paragon_Rogue_07": [aVulnerables(60)],
        "Paragon_Rogue_10": [si(60, "acabas de usar movilidad o subterfugio")],
        // Bárbaro
        "Paragon_Barb_00": [si(10, "fuerza alta")],  // Brawn/Iron Strength/Raw Power/Tenacity legendarios
        "Paragon_Barb_01": [si(60, "daño en el tiempo a enemigo vulnerable")],  // Hemorragia
        "Paragon_Barb_02": [si(60, "enemigo afectado por control de masas")],  // Grit/Wrath/Revel/Bloodless/Craving
        "Paragon_Barb_03": [siempre(30)],  // Tenacity/Brash/Fierce/Berserker/Recuperate/Enraged
        "Paragon_Barb_04": [si(30, "golpe contundente")],  // Arrogance/Brawn (first version)
        "Paragon_Barb_05": [siempre(45)],  // Quebrantahuesos
        "Paragon_Barb_06": [si(60, "golpe consecutivo con misma arma")],  // Técnica intachable
        "Paragon_Barb_07": [si(45, "tienes fortificación")],  // Invocaguerras
        "Paragon_Barb_08": [si(75, "enemigo herido y saludable")],  // Maestría armamentística
        "Paragon_Barb_10": [si(45, "habilidades que generan terremotos y tolvaneras")],  // Fuerza de la naturaleza
    ]

    static func reglas(_ tablero: String) -> [Regla] { todas[tablero] ?? [] }
}

extension Datos {
    /// Mis legendarios marcados que piden algo que hay que indicar a mano.
    var legendariosConCondicion: [(tablero: String, nombre: String, condicion: String)] {
        var vistos = Set<String>()
        return miParagon.tableros.indices.compactMap { i -> (tablero: String, nombre: String, condicion: String)? in
            guard let plano = planoActual(buildID: nil, indice: i),
                  plano.nodos.contains(where: { $0.tipo == .legendario && marcas(mios: true, buildID: nil, indice: i).contains($0.id) }),
                  let c = LegendariosClases.reglas(plano.id).compactMap(\.condicion).first,
                  vistos.insert(plano.id).inserted else { return nil }
            return (plano.id, ParagonES.tablero(plano.id)?.es ?? plano.nombre, c)
        }
    }
}
