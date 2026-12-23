import Foundation

/// Guía de nodos raros y legendarios del Bárbaro (de tu PDF «Tableros de leyenda del Bárbaro»): nombre en español, bono base y bono adicional con su requisito.
struct InfoNodo {
 let es: String
 let base: String
 let extra: String
 var icono: String = ""   // icono del nodo raro (bono principal)
}

enum GuiaNodos {
    /// Tablero → (nombre del legendario, lo que hace).
    static let legendarios: [String: [String]] = [
        "Paragon_Barb_00": ["Tablero Inicial", ""],
        "Paragon_Barb_02": ["Rabia sangrienta", "Matar a un enemigo afectado por daño en el tiempo tiene un 10% de probabilidad de otorgarte vesania durante 5 s. Tu daño aumenta un 45%[x] mientras tienes vesania."],
        "Paragon_Barb_05": ["Quebrantahuesos", "Cada 12 s, obtienes una carga de arrollamiento. Cada vez que atacas mientras tienes una carga de arrollamiento, tus habilidades definitivas infligen un 10%[x] más de daño durante 10 s, hasta un 80%[x]."],
        "Paragon_Barb_03": ["Matanza", "Ahora, la vesania también otorga un 15%[+] de velocidad de ataque. Infliges un 45%[x] más de daño de fuego y físico."],
        "Paragon_Barb_04": ["Diezmador", "Infliges un 25%[x] más de daño a enemigos vulnerables. Infliges un 25%[x] más de daño mientras tienes cargas de arrollamiento."],
        "Paragon_Barb_06": ["Técnica intachable", "Atacar de forma consecutiva con la misma arma aumenta tu probabilidad de golpe crítico en un 5%[+] y el daño de golpe crítico en un 45%[x] durante 4 s."],
        "Paragon_Barb_10": ["Fuerza de la naturaleza", "Las habilidades que generan terremotos y tolvaneras infligen un 45%[x] más de daño."],
        "Paragon_Barb_01": ["Hemorragia", "Aplicar daño en el tiempo a un enemigo vulnerable inflige un 60%[x] más de daño."],
        "Paragon_Barb_07": ["Invocaguerras", "Por cada 300 de furia que gastes, obtienes un 2% de tu vida máxima como fortificación. Infliges un 45%[x] más de daño mientras tienes fortificación."],
        "Paragon_Barb_08": ["Maestría armamentística", "Cambiar de arma te otorga 4 de furia. Infliges un 75%[x] más de daño a enemigos heridos y saludables."],
    ]

    /// Tablero → nombre en inglés del nodo raro → información.
    static let raros: [String: [String: InfoNodo]] = [
        "Paragon_Barb_00": [
            "Raw Power": InfoNodo(es: "Potencia bruta", base: "+10% de daño y +10 de Fuerza", extra: "+10% de daño · requisito: 190 de Destreza", icono: "todo"),
            "Iron Strength": InfoNodo(es: "Fuerza de hierro", base: "+15% de daño contra enemigos de élite y +10 de Fuerza", extra: "+15% de daño contra enemigos de élite · requisito: 190 de Voluntad", icono: "elite"),
            "Tenacity": InfoNodo(es: "Tenacidad", base: "+4% de vida máxima y +2% de armadura total", extra: "+4% de vida máxima · requisito: 190 de Fuerza", icono: "vida"),
            "Brawn": InfoNodo(es: "Mole", base: "+10% de daño y +4% de vida máxima", extra: "+10% de daño · requisito: 630 de Fuerza", icono: "todo"),
        ],
        "Paragon_Barb_01": [
            "Butcher": InfoNodo(es: "Carnicero", base: "+15% de daño en el tiempo y +10 de Fuerza", extra: "+15% de daño en el tiempo · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "dot"),
            "Flayer": InfoNodo(es: "Desollador", base: "+13% de daño por vulnerabilidad y +10 de Fuerza", extra: "+13% de daño por vulnerabilidad · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vuln"),
            "Blood Clotting": InfoNodo(es: "Coágulo de sangre", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Bloodbathed": InfoNodo(es: "Bañado en sangre", base: "+3% de armadura total y +3% de resistencia a todos los elementos", extra: "+3% de armadura total · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Fleeting": InfoNodo(es: "Fugaz", base: "+12% de reducción de pérdida de control y +2% de probabilidad de esquivar", extra: "+12% de reducción de pérdida de control · requisito: 260 / 330 / 400 / 470 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "ccr"),
            "Lacerator": InfoNodo(es: "Lacerador", base: "+15% de daño en el tiempo y +13% de daño por vulnerabilidad", extra: "+15% de daño en el tiempo · requisito: 1345 / 1800 / 2255 / 2710 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "dot"),
        ],
        "Paragon_Barb_02": [
            "Restorative": InfoNodo(es: "Restaurador", base: "+4% de vida máxima y +6% de curación recibida", extra: "+4% de vida máxima · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vida"),
            "Grit": InfoNodo(es: "Agallas", base: "+3% de armadura total y +6% de curación recibida", extra: "+3% de armadura total · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Wrath": InfoNodo(es: "Cólera", base: "+10% de daño durante Vesania y +10 de Fuerza", extra: "+10% de daño durante Vesania · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vesania"),
            "Revel": InfoNodo(es: "Deleite", base: "+10% de daño a enemigos con el estado Físico y +10 de Fuerza", extra: "+10% de daño a enemigos con el estado Físico · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "sangrado"),
            "Bloodless": InfoNodo(es: "Sin sangre", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Craving": InfoNodo(es: "Antojo", base: "+10% de daño a enemigos con el estado Físico y +10% de daño durante Vesania", extra: "+10% de daño a enemigos con el estado Físico · requisito: 285 / 360 / 435 / 510 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "sangrado"),
        ],
        "Paragon_Barb_03": [
            "Tenacity": InfoNodo(es: "Tenacidad", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 265 / 340 / 415 / 490 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Brash": InfoNodo(es: "Atrevido", base: "+3% de armadura total y +3% de resistencia a todos los elementos", extra: "+3% de armadura total · requisito: 265 / 340 / 415 / 490 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Fierce": InfoNodo(es: "Fiera", base: "+15% de daño de golpe crítico y +10 de Fuerza", extra: "+15% de daño de golpe crítico · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "crit"),
            "Berserker": InfoNodo(es: "Berserker", base: "+10% de daño durante Vesania y +10 de Fuerza", extra: "+10% de daño durante Vesania · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vesania"),
            "Recuperate": InfoNodo(es: "Recuperar", base: "+4% de vida máxima y +0,25 de vida cada 5 s", extra: "+4% de vida máxima · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vida"),
            "Enraged": InfoNodo(es: "Enfurecido", base: "+10% de daño durante Vesania y +1% de probabilidad de golpe crítico", extra: "+10% de daño durante Vesania · requisito: 1155 / 1610 / 2065 / 2520 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vesania"),
        ],
        "Paragon_Barb_04": [
            "Arrogance": InfoNodo(es: "Arrogancia", base: "+3% de armadura total y +6% de curación recibida", extra: "+3% de armadura total · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Brawn": InfoNodo(es: "Mole", base: "+10% de daño y +4% de vida máxima", extra: "+10% de daño · requisito: 1085 / 1540 / 1995 / 2450 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "todo"),
            "Demolish": InfoNodo(es: "Demoler", base: "+13% de daño por vulnerabilidad y +10 de Fuerza", extra: "+13% de daño por vulnerabilidad · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vuln"),
            "Destroyer": InfoNodo(es: "Destructor", base: "+4% de daño por acumulación de arrollamiento y +10 de Fuerza", extra: "+4% de daño por acumulación de arrollamiento · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "sobrepoder"),
            "Pillage": InfoNodo(es: "Pillaje", base: "+2% de armadura total y +13% de daño por vulnerabilidad", extra: "+2% de armadura total · requisito: 1155 / 1610 / 2065 / 2520 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Restorative": InfoNodo(es: "Restaurador", base: "+4% de vida máxima y +6% de curación recibida", extra: "+4% de vida máxima · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vida"),
        ],
        "Paragon_Barb_05": [
            "Bulwark": InfoNodo(es: "Baluarte", base: "+10% de daño con fortificación y +3,2% de generación de fortificación", extra: "+10% de daño con fortificación · requisito: 1155 / 1610 / 2065 / 2520 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "fort"),
            "Tenacity": InfoNodo(es: "Tenacidad", base: "+4% de vida máxima y +2% de armadura total", extra: "+4% de vida máxima · requisito: 265 / 340 / 415 / 490 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vida"),
            "Inner Strength": InfoNodo(es: "Fuerza interior", base: "+10% de daño con fortificación y +12,5% de daño en estado saludable", extra: "+10% de daño con fortificación · requisito: 1155 / 1610 / 2065 / 2520 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "fort"),
            "Vigor": InfoNodo(es: "Vigor", base: "+3% de armadura total y +6% de curación recibida", extra: "+3% de armadura total · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Brutality": InfoNodo(es: "Brutalidad", base: "+2% de daño por acumulación de arrollamiento y +10 de Fuerza", extra: "+2% de daño por acumulación de arrollamiento · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "sobrepoder"),
            "Bludgeoner": InfoNodo(es: "Aporreador", base: "+10% de daño y +10 de Fuerza", extra: "+10% de daño · requisito: 285 / 360 / 435 / 510 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "todo"),
        ],
        "Paragon_Barb_06": [
            "Defensive Stance": InfoNodo(es: "Actitud defensiva", base: "+3% de resistencia a todos los elementos y +4% de vida máxima", extra: "+3% de resistencia a todos los elementos · requisito: 285 / 360 / 435 / 510 de Inteligencia (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Brash": InfoNodo(es: "Atrevido", base: "+3% de armadura total y +3% de resistencia a todos los elementos", extra: "+3% de armadura total · requisito: 265 / 340 / 415 / 490 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Nimble": InfoNodo(es: "Ligereza", base: "+1,3% de velocidad de ataque y +10% de daño", extra: "+1,3% de velocidad de ataque · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vel"),
            "Slayer": InfoNodo(es: "Asesino", base: "+3% de armadura total y +4% de vida máxima", extra: "+3% de armadura total · requisito: 285 / 360 / 435 / 510 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "armadura"),
            "Heavy Blows": InfoNodo(es: "Golpes pesados", base: "+15% de daño de golpe crítico y +10 de Fuerza", extra: "+15% de daño de golpe crítico · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "crit"),
            "Wild Force": InfoNodo(es: "Fuerza salvaje", base: "+10% de daño y +10 de Fuerza", extra: "+10% de daño · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "todo"),
        ],
        "Paragon_Barb_07": [
            "Brute Force": InfoNodo(es: "Fuerza bruta", base: "+10% de daño con fortificación y +10 de Fuerza", extra: "+10% de daño con fortificación · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "fort"),
            "Conditioned": InfoNodo(es: "Condicionado", base: "+3% de resistencia a todos los elementos y +6% de curación recibida", extra: "+3% de resistencia a todos los elementos · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Core Reserve": InfoNodo(es: "Reserva principal", base: "+4 de furia máxima y +4% de vida máxima", extra: "+4 de furia máxima · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "recurso"),
            "Fire Resilience": InfoNodo(es: "Resiliencia ante el fuego", base: "+3% de resistencia a todos los elementos y +4% de vida máxima", extra: "+3% de resistencia a todos los elementos · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Hungering Fury": InfoNodo(es: "Furia hambrienta", base: "+4 de furia máxima y +2 de furia al matar", extra: "+4 de furia máxima · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "recurso"),
            "Raw Power": InfoNodo(es: "Potencia bruta", base: "+10% de daño y +10 de Fuerza", extra: "+10% de daño · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "todo"),
        ],
        "Paragon_Barb_08": [
            "Raw Power": InfoNodo(es: "Potencia bruta", base: "+10% de daño y +10 de Fuerza", extra: "+10% de daño · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "todo"),
            "Iron Strength": InfoNodo(es: "Fuerza de hierro", base: "+2 de furia máxima y +10 de Fuerza", extra: "+2 de furia máxima · requisito: 265 / 340 / 415 / 490 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "recurso"),
            "Hunter Killer": InfoNodo(es: "Asesino cazador", base: "+2 de furia al matar y +20% de velocidad de movimiento durante 4 s tras matar a un enemigo de élite", extra: "+2 de furia al matar · requisito: 285 / 360 / 435 / 510 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "recurso"),
            "Nimble": InfoNodo(es: "Ligereza", base: "+1,3% de velocidad de ataque y +10% de daño", extra: "+1,3% de velocidad de ataque · requisito: 305 / 380 / 455 / 530 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vel"),
            "Denial": InfoNodo(es: "Negación", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Deflection": InfoNodo(es: "Desvío", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
        ],
        "Paragon_Barb_10": [
            "Squall": InfoNodo(es: "Borrasca", base: "+15% de daño de Tolvanera y +10 de Fuerza", extra: "+15% de daño de Tolvanera · requisito: 285 / 360 / 435 / 510 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "danoTolvanera"),
            "Raw Might": InfoNodo(es: "Poderío puro", base: "+12% de daño a enemigos cercanos y +10 de Fuerza", extra: "+12% de daño a enemigos cercanos · requisito: 285 / 360 / 435 / 510 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "near"),
            "Alloyed": InfoNodo(es: "Aleación", base: "+10% de duración de Terremoto y +10% de tamaño de Tolvanera", extra: "+10% de duración de Terremoto · requisito: 305 / 380 / 455 / 530 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "durTerremoto"),
            "Denial": InfoNodo(es: "Negación", base: "+3% de resistencia a todos los elementos y +2% de armadura total", extra: "+3% de resistencia a todos los elementos · requisito: 265 / 340 / 415 / 490 de Destreza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "resall"),
            "Tenacity": InfoNodo(es: "Tenacidad", base: "+4% de vida máxima y +2% de armadura total", extra: "+4% de vida máxima · requisito: 265 / 340 / 415 / 490 de Fuerza (como 2.º / 3.º / 4.º / 5.º panel)", icono: "vida"),
            "Catalyst": InfoNodo(es: "Catalizador", base: "+35% de daño de Terremoto y +10% de daño físico", extra: "+35% de daño de Terremoto · requisito: 265 / 340 / 415 / 490 de Voluntad (como 2.º / 3.º / 4.º / 5.º panel)", icono: "danoTerremoto"),
        ],
    ]

    static func raro(_ tablero: String, _ ingles: String) -> InfoNodo? { raros[tablero]?[ingles] }
    static func legendario(_ tablero: String) -> (nombre: String, texto: String)? {
        guard let l = legendarios[tablero], l.count == 2 else { return nil }
        return (l[0], l[1])
    }
}
