import Foundation

/// Suma lo que dan los nodos activos de un tablero, con los números reales del juego (d4data).
/// Los efectos ya vienen en porcentaje (o en unidades para atributos, recursos y duraciones);
/// los nodos normales solo guardan su atributo y aquí se les suma +5.
/// Con `tablero` cuenta también lo que suman de más los nodos potenciados por el glifo. Aún no cuenta: nodos legendarios ni los bonos por umbral de los raros.
enum ParagonCalculo {
    /// Clave del nodo → dato de la hoja de personaje al que suma.
    static let campos: [String: Campo] = [
        "Str": .fuerza, "todo": .todo, "vuln": .vulnerable, "elite": .elite, "near": .cercanos,
        "crit": .danoCritico, "fort": .fortificado, "vel": .velAtaque, "prob": .probCritico,
        "sal": .estadoSaludable, "vesania": .vesania, "fisico": .fisico, "sangrado": .sangrado,
        "sobrepoder": .sobrepoder, "curacion": .curacionRecibida,
    ]

    static let nombres: [String: String] = [
        "Str": "Fuerza", "Dex": "Destreza", "Int": "Inteligencia", "Will": "Voluntad",
        "todo": "Todo el daño", "vuln": "Daño a vulnerables", "elite": "Daño a élites",
        "near": "Daño a cercanos", "crit": "Daño crítico", "fort": "Daño con fortificación",
        "vel": "Velocidad de ataque", "prob": "Prob. de crítico", "sal": "Daño en estado saludable",
        "vesania": "Daño con vesania", "fisico": "Daño físico", "sangrado": "Daño a enemigos con sangrado",
        "dot": "Daño en el tiempo", "sobrepoder": "Daño de sobrepoder por acumulación",
        "vida": "Vida máxima", "armadura": "Armadura total", "resall": "Resistencia a todos los elementos",
        "curacion": "Curación recibida", "fortificar": "Generación de fortificación",
        "ccr": "Reducción de control de masas", "esquiva": "Probabilidad de esquivar",
        "velElite": "Velocidad de movimiento al matar élites",
        "velEliteDur": "Duración de velocidad al matar élites (s)",
        "recurso": "Furia máxima", "recursoMax": "Recurso máximo", "espinas": "Espinas", "recursoMatar": "Furia al matar", "regen": "Vida cada 5 s",
        "poder": "Daño de poder", "duracion": "Duración de poder", "area": "Tamaño de área",
        "danoTerremoto": "Daño de Terremoto", "danoTolvanera": "Daño de Tolvanera",
        "durTerremoto": "Duración de Terremoto", "areaTolvanera": "Tamaño de Tolvanera",
    ]

    static func efectoNodo(_ n: NodoPlano) -> [String: Double] {
        var e = n.efectos
        if n.tipo == .normal {
            switch n.stat {
            case "f": e["Str", default: 0] += 5
            case "d": e["Dex", default: 0] += 5
            case "i": e["Int", default: 0] += 5
            case "v": e["Will", default: 0] += 5
            default: break
            }
        }
        return e
    }

    /// Total de los nodos activos de un plano.
    static func total(plano: PlanoTablero, activos: Set<Int>) -> [String: Double] {
        var t: [String: Double] = [:]
        for i in activos {
            guard let n = plano.porIndice[i] else { continue }
            for (k, v) in efectoNodo(n) { t[k, default: 0] += v }
        }
        return t
    }

    /// Igual que `total`, sumando además el efecto de los nodos potenciados por el glifo del tablero.
    static func total(plano: PlanoTablero, activos: Set<Int>, tablero: Tablero?) -> [String: Double] {
        var t = total(plano: plano, activos: activos)
        if let g = GlifoCalculo.evaluar(plano: plano, activos: activos, tablero: tablero) {
            for (k, v) in g.extra { t[k, default: 0] += v }
        }
        return t
    }

    /// Daño de un golpe sin esos bonos (los resta de la hoja del personaje).
    static func datosSin(_ d: DatosDano, _ ef: [String: Double]) -> DatosDano {
        var x = d
        for (k, v) in ef {
            if let c = campos[k] { x.valores[c, default: 0] -= v }
        }
        return x
    }
}
