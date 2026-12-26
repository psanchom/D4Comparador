import Foundation

/// Nombres de habilidades en ingl?s tal como los traen las webs (D4Builds y Maxroll) y su
/// nombre oficial en espa?ol de la app. Clave = clase (`Clase.rawValue`), valor =
/// nombre en ingl?s sin espacios ni tildes en min?sculas ? nombre en espa?ol.
/// Generado de las gu?as reales de Maxroll contra `CatalogoHabilidades` (ver
/// `Herramientas/`); no se inventa ning?n nombre: lo que no est? aqu? se queda en ingl?s.
enum HabilidadesWebES {
    static let tablas: [String: [String: String]] = [
        "Barbarian": [
            "bash": "Porrazo",
            "calloftheancients": "Llamada a los Ancestros",
            "challengingshout": "Grito desafiante",
            "charge": "Carga",
            "deathblow": "Golpe mortal",
            "doubleswing": "Ataque doble",
            "flay": "Desollar",
            "frenzy": "Frenesí",
            "groundstomp": "Pisotón",
            "hammeroftheancients": "Martillo de los Ancestros",
            "ironmaelstrom": "Vorágine de hierro",
            "ironskin": "Piel férrea",
            "kick": "Patada",
            "leap": "Salto ofensivo",
            "lungingstrike": "Acometida",
            "rallyingcry": "Grito alentador",
            "rend": "Hender",
            "rupture": "Ruptura",
            "steelgrasp": "Tenaza de acero",
            "upheaval": "Ataque tectónico",
            "warcry": "Grito de guerra",
            "whirlwind": "Torbellino",
            "wrathoftheberserker": "Cólera de berserker",
        ],
        "Druid": [
            "bloodhowl": "Aullido de sangre",
            "boulder": "Peñasco",
            "cataclysm": "Cataclismo",
            "claw": "Desgarrar",
            "cyclonearmor": "Armadura de ciclón",
            "debilitatingroar": "Rugido debilitante",
            "earthenbulwark": "Baluarte de tierra",
            "earthspike": "Aguja de tierra",
            "grizzlyrage": "Ira de oso pardo",
            "hurricane": "Huracán",
            "lacerate": "Lacerar",
            "landslide": "Alud",
            "lightningstorm": "Tormenta de rayos",
            "maul": "Vapulear",
            "petrify": "Petrificar",
            "poisoncreeper": "Enredadera venenosa",
            "pulverize": "Pulverizar",
            "rabies": "Rabia",
            "ravens": "Cuervos",
            "shred": "Despedazar",
            "stoneburst": "Estallido de piedras",
            "stormstrike": "Golpe de tormenta",
            "tornado": "Tornado",
            "trample": "Atropellar",
            "windshear": "Cortante de viento",
            "wolves": "Lobos",
        ],
        "Necromancer": [
            "armyofthedead": "Ejército de muertos",
            "blight": "Peste",
            "bloodlance": "Lanza de sangre",
            "bloodmist": "Bruma de sangre",
            "bloodsurge": "Andanada de sangre",
            "bloodwave": "Ola de sangre",
            "boneprison": "Prisión de huesos",
            "bonespear": "Lanza de hueso",
            "bonespirit": "Espíritu de hueso",
            "bonesplinters": "Astillas de hueso",
            "bonestorm": "Tormenta de hueso",
            "corpseexplosion": "Explosión de cadáveres",
            "corpsetendrils": "Zarcillos cadavéricos",
            "decompose": "Descomponer",
            "decrepify": "Decrepitud",
            "golem": "Gólem",
            "hemorrhage": "Hemorragia",
            "ironmaiden": "Doncella de hierro",
            "reap": "Cosechar",
            "sever": "Cercenar",
            "skeletonmage": "Mago esqueleto",
            "skeletonwarrior": "Guerrero esqueleto",
        ],
        "Sorcerer": [
            "arclash": "Arco eléctrico",
            "balllightning": "Bola de rayos",
            "blizzard": "Ventisca",
            "chainlightning": "Cadena de rayos",
            "chargedbolts": "Descarga de energía",
            "deepfreeze": "Congelación total",
            "familiar": "Familiar",
            "fireball": "Bola de fuego",
            "firebolt": "Descarga de fuego",
            "firewall": "Muro de fuego",
            "flameshield": "Escudo de llamas",
            "frostbolt": "Descarga de escarcha",
            "frostnova": "Nova de escarcha",
            "frozenorb": "Orbe congelado",
            "hydra": "Hidra",
            "icearmor": "Armadura de hielo",
            "iceblades": "Hojas de hielo",
            "iceshards": "Esquirlas de hielo",
            "incinerate": "Incinerar",
            "inferno": "Averno",
            "lightningspear": "Lanza de rayos",
            "meteor": "Meteorito",
            "spark": "Chispa",
            "teleport": "Teletransporte",
            "unstablecurrents": "Corrientes inestables",
        ],
        "Rogue": [
            "barrage": "Ráfaga",
            "bladeshift": "Traslación eviscerante",
            "caltrops": "Abrojos",
            "coldimbuement": "Imbuición de frío",
            "concealment": "Ocultación",
            "danceofknives": "Danza de cuchillos",
            "darkshroud": "Embozo oscuro",
            "dash": "Carrera",
            "deathtrap": "Trampa mortal",
            "flurry": "Aluvión",
            "forcefularrow": "Flecha impetuosa",
            "heartseeker": "Buscacorazones",
            "invigoratingstrike": "Golpe vigorizador",
            "penetratingshot": "Disparo penetrante",
            "poisonimbuement": "Imbuición de veneno",
            "poisontrap": "Trampa de veneno",
            "puncture": "Pinchar",
            "rainofarrows": "Lluvia de flechas",
            "rapidfire": "Fuego rápido",
            "shadowclone": "Clon tenebroso",
            "shadowimbuement": "Imbuición de sombra",
            "shadowstep": "Paso de las sombras",
            "smokegrenade": "Granada de humo",
            "twistingblades": "Hojas retorcidas",
        ],
        "Spiritborn": [
            "armoredhide": "Piel blindada",
            "concussivestomp": "Pisotón conmocionante",
            "counterattack": "Contraataque",
            "crushinghand": "Mano aplastante",
            "payback": "Resarcimiento",
            "quillvolley": "Salva de cálamos",
            "rake": "Arpar",
            "ravager": "Estragador",
            "razorwings": "Alas afiladas",
            "rocksplitter": "Parterrocas",
            "rushingclaw": "Garra rauda",
            "scourge": "Azote",
            "soar": "Ascender",
            "stinger": "Aguijón",
            "thedevourer": "El Devorador",
            "thehunter": "El Cazador",
            "theprotector": "El Protector",
            "theseeker": "El Buscador",
            "thrash": "Trizar",
            "thunderspike": "Perforatrueno",
            "touchofdeath": "Toque de la muerte",
            "toxicskin": "Piel tóxica",
            "vortex": "Vórtice",
            "witheringfist": "Puño marchitador",
        ],
        "Paladin": [
            "advance": "Avanzar",
            "aegis": "Égida",
            "arbiterofjustice": "Árbitro justiciero",
            "blessedhammer": "Martillo bendito",
            "blessedshield": "Escudo bendito",
            "brandish": "Blandir",
            "clash": "Enfrentamiento",
            "condemn": "Punición",
            "consecration": "Consagración",
            "credwipshieldchargec": "Carga con escudo",
            "defianceaura": "Aura desafiante",
            "divinelance": "Lanza divina",
            "fallingstar": "Estrella caída",
            "fanaticismaura": "Aura de fanatismo",
            "fortress": "Fortaleza",
            "heavensfury": "Furia celeste",
            "holybolt": "Saeta sagrada",
            "holylightaura": "Aura de Luz sagrada",
            "purify": "Purificar",
            "rally": "Reunir",
            "shieldbash": "Golpe de escudo",
            "shieldcharge": "Carga con escudo",
            "spearoftheheavens": "Lanza de los cielos",
            "zeal": "Ahínco",
            "zenith": "Cénit",
        ],
        "Warlock": [
            "apocalypse": "Apocalipsis",
            "blazingscream": "Grito llameante",
            "bombardment": "Bombardeo",
            "commandfallen": "Comandar a los caídos",
            "darkprison": "Prisión oscura",
            "doom": "Fatalidad",
            "dreadclaws": "Garras pavorosas",
            "fiendofabaddon": "Maligno de Abadón",
            "hellfracture": "Fractura infernal",
            "hellionsting": "Aguijón daemónico",
            "infernalbreath": "Aliento infernal",
            "metamorphosis": "Metamorfosis",
            "moltenbomb": "Bomba fundida",
            "netherstep": "Paso abisal",
            "profanesentinel": "Centinela profano",
            "rampage": "Desenfreno",
            "sigilofchaos": "Sigilo de caos",
            "sigilofsubversion": "Sigilo desestabilizador",
            "sigilofsummons": "Sigilo de invocación",
            "summonabodian": "Invocar a Abodian",
            "summonaegrom": "Invocar a Ae'grom",
            "summonlaalish": "Invocar a Laalish",
            "summonvalloch": "Invocar a Valloch",
            "terrorswarm": "Enjambre terrorífico",
            "torturedwretch": "Despojo torturado",
            "tyrantsgrasp": "Agarre de tirano",
            "umbralchains": "Cadenas umbrías",
            "wallofagony": "Muro de agonía",
        ],
    ]

    /// Traduce el nombre EN de una habilidad de esa clase. Si no se conoce, se queda tal cual.
    static func es(_ nombre: String, clase: Clase) -> String {
        let k = clave(nombre)
        guard !k.isEmpty else { return nombre }
        if let t = tablas[clase.rawValue], let v = t[k] { return v }
        // Si la clase no está guardada, se prueba con cualquier tabla (hay pocos repetidos).
        for t in tablas.values { if let v = t[k] { return v } }
        return nombre
    }

    /// Igual que `es`, pero aceptando la clave que usa Maxroll (?Barbarian_Whirlwind?,
    /// ?X1_Sorcerer_Familiar??): se quita el prefijo de clase y se traduce lo que queda.
    /// Devuelve también `false` si no se ha encontrado, para poder avisar.
    static func esClaveMaxroll(_ claveMaxroll: String, clase: Clase) -> (String, Bool) {
        let nombre = sinPrefijoDeClase(claveMaxroll)
        let k = clave(nombre)
        guard !k.isEmpty else { return (nombre, false) }
        if let t = tablas[clase.rawValue], let v = t[k] { return (v, true) }
        for t in tablas.values { if let v = t[k] { return (v, true) } }
        return (nombre, false)
    }

    /// ?X1_Sorcerer_Familiar? → ?Familiar?; ?Barbarian_Whirlwind? → ?Whirlwind?.
    static func sinPrefijoDeClase(_ claveMaxroll: String) -> String {
        var s = claveMaxroll
        if s.hasPrefix("X1_") { s = String(s.dropFirst(3)) }
        for c in Clase.allCases where s.hasPrefix(c.rawValue + "_") {
            s = String(s.dropFirst(c.rawValue.count + 1))
            break
        }
        return s
    }

    /// Letras y números en minúsculas, sin espacios ni signos (la misma clave que usa el JSON).
    private static func clave(_ nombre: String) -> String {
        Lector.normaliza(nombre).filter { $0.isLetter || $0.isNumber }.lowercased()
    }
}
