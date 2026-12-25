import SwiftUI

/// Lo que se elige en la mecánica de clase. Se guarda aparte para cada personaje (o build) y clase.
enum Elecciones {
    static let prefijo = "mecanica|"

    static func clave(_ datos: Datos, _ hueco: String) -> String {
        let dueno = (datos.perfilBuild ?? datos.personajeActivo)?.uuidString ?? "yo"
        return prefijo + dueno + "|" + datos.clase.rawValue + "|" + hueco
    }

    /// Nombres antiguos en inglés de los fragmentos del Brujo (antes de usar los oficiales en español).
    private static let fragmentosAntiguos: [String: String] = [
        "Spawn": "Fragmento de engendro",
        "Sacrificial": "Fragmento sacrificial",
        "Evisceration": "Fragmento de destripamiento",
        "Hellguard": "Fragmento de guardia infernal",
        "Warden": "Fragmento de guardián",
        "Inferno": "Fragmento de averno",
        "Unfathomable": "Fragmento inconcebible",
        "Blasphemous": "Fragmento blasfemo",
        "Subjugation": "Fragmento de subyugación",
        "Abyssal": "Fragmento abisal",
        "Scorching": "Fragmento calcinante",
        "Twisted": "Fragmento retorcido",
    ]

    static func leer(_ datos: Datos, _ hueco: String) -> String {
        let v = UserDefaults.standard.string(forKey: clave(datos, hueco)) ?? ""
        return fragmentosAntiguos[v] ?? v
    }

    static func guardar(_ datos: Datos, _ hueco: String, _ valor: String) {
        let k = clave(datos, hueco)
        if valor.isEmpty {
            UserDefaults.standard.removeObject(forKey: k)
        } else {
            UserDefaults.standard.set(valor, forKey: k)
        }
        // La copia automática se escribe siempre desde el perfil principal, no desde la vista de una build.
        (datos.padre ?? datos).volcarArchivo()
    }

    // MARK: Para las copias de seguridad (incluye también la Pericia con armas)

    private static func esAjuste(_ k: String) -> Bool { k.hasPrefix(prefijo) || k.contains("pericia_") }

    static func exportar() -> [String: String] {
        var r: [String: String] = [:]
        for (k, v) in UserDefaults.standard.dictionaryRepresentation() where esAjuste(k) {
            if let s = v as? String { r[k] = s } else if let n = v as? Int { r[k] = String(n) }
        }
        return r
    }

    static func importar(_ a: [String: String], reemplazar: Bool) {
        let d = UserDefaults.standard
        if reemplazar {
            for k in d.dictionaryRepresentation().keys where esAjuste(k) { d.removeObject(forKey: k) }
        }
        for (k, v) in a where esAjuste(k) && (reemplazar || d.object(forKey: k) == nil) {
            // Los rangos de pericia son números; el resto, texto.
            if k.contains("pericia_") && !k.hasSuffix("pericia_elegida"), let n = Int(v) {
                d.set(n, forKey: k)
            } else {
                d.set(v, forKey: k)
            }
        }
    }
}

/// Las esquirlas de alma del Brujo (nombres y textos oficiales en español, de Infinitybuilds).
struct Esquirla: Identifiable {
    struct Fragmento: Identifiable {
        let nombre: String
        let texto: String
        var id: String { nombre }
    }
    let nombre: String
    let demonio: String
    let texto: String
    let fragmentos: [Fragmento]
    var id: String { nombre }

    static let todas: [Esquirla] = [
        Esquirla(nombre: "Esquirla de legión", demonio: "Ae'grom",
                 texto: "Lanzar una habilidad de demonio superior aumenta la velocidad de lanzamiento de habilidades de demonio inferior un 25%[+] y el tiempo de reutilización un 20% durante 20 s.\n\nCuando 200 de tus demonios inferiores mueren, tu siguiente lanzamiento de habilidad de demonio superior no tiene coste de dominio.",
                 fragmentos: [
                    .init(nombre: "Fragmento de engendro", texto: "Ae'grom ahora invoca pasivamente a un demonio inferior niño vil cada 0.5 s e inflige un 90%[x] más de daño con su ataque tajante.\n\nOrden a Ae'grom ya no genera niños viles; en su lugar, hace que todos tus demonios inferiores exploten para infligir 382% de daño."),
                    .init(nombre: "Fragmento sacrificial", texto: "Eres imparable y tus habilidades de demonología infligen un 20%[x] más de daño mientras tengas activas invocaciones de demonios inferiores. Cuando vas a sufrir un efecto de control de masas, 1 de tus invocaciones de demonios inferiores se sacrifica."),
                    .init(nombre: "Fragmento de destripamiento", texto: "Si hay un enemigo eviscerado, tus demonios invocados lo priorizan y obtienen un 50% más velocidad de movimiento. Las habilidades de demonio inferior tienen un 5% de probabilidad de eviscerar a los enemigos que ya están eviscerados."),
                 ]),
        Esquirla(nombre: "Esquirla de vanguardia", demonio: "Abodian",
                 texto: "Mientras estás en forma demoníaca, lanzar habilidades de archidemonio también invoca un archidemonio:\n• Desenfreno invoca a un bruto durante 10 s que te sigue y lanza ataques de barrido a los enemigos, que infligen 40% de daño.\n• Aliento infernal invoca una cabeza demoníaca que orbita a tu alrededor y escupe llamas que infligen 8% de daño por golpe.\n• Agarre de tirano invoca 2 manos demoníacas adicionales, cada una de las cuales inflige 100% de daño.\n• Centinela profano invoca un ojo adicional durante 10 s que te sigue y hace estallar a los enemigos, lo que inflige 59% de daño.",
                 fragmentos: [
                    .init(nombre: "Fragmento de guardia infernal", texto: "Abodian obtiene un 50%[+] más de velocidad de lanzamiento, 20%[x] de velocidad de movimiento, y sus ataques asestan tajos.\n\nAbodian lanza azufre periódicamente durante Orden a Abodian mientras se mueve y 6 al desmontar. Cada lanzamiento de azufre inflige 89% de daño."),
                    .init(nombre: "Fragmento de guardián", texto: "La forma demoníaca aumenta el daño de las habilidades demonológicas de fuego infernal un 30%[x] y drena 0.4 de Dominio por cada invocación demonológica de fuego infernal cercana para alargar su duración."),
                    .init(nombre: "Fragmento de averno", texto: "Mientras seas volátil en forma demoníaca, las habilidades de fuego infernal te hacen emanar fuego temporalmente durante 2 s para infligir un 25% de ese daño a los enemigos cercanos periódicamente durante 2 s."),
                 ]),
        Esquirla(nombre: "Esquirla de mente maestra", demonio: "Laalish",
                 texto: "Las habilidades de relanzamiento ya no rompen el sigilo de forma de sombra.\n\nMientras estés en forma de sombra, las habilidades de abismo infligen un 30%[x] más de daño y tú ganas un 5%[+] más de velocidad de movimiento por acumulación.",
                 fragmentos: [
                    .init(nombre: "Fragmento inconcebible", texto: "Laalish ahora debilita y ejecuta a los enemigos. Laalish aumenta de forma pasiva tu forma de sombra máxima en 4.\n\nTus habilidades que no sean de relanzamiento de abismo infligen un 20%[x] más de daño y no interrumpen el sigilo de la forma de sombra a costa de 1 acumulaciones de forma de sombra por lanzamiento."),
                    .init(nombre: "Fragmento blasfemo", texto: "Las habilidades de relanzamiento embrujan a los enemigos al golpearlos y tienen un 20% menos de coste de recursos y tiempos de reutilización.\n\nTus habilidades de invocación de abismo infligen 35%[x] más de daño a los enemigos embrujados."),
                    .init(nombre: "Fragmento de subyugación", texto: "Al invocar un demonio superior del abismo consume todo el Dominio, lo que aumenta su daño en 2.50%[x] por cada punto de Dominio consumido.\n\nMantener la forma de sombra te otorga 2 de Dominio cada 1 s."),
                 ]),
        Esquirla(nombre: "Esquirla de ritualista", demonio: "Valloch",
                 texto: "Las habilidades esotéricas infligen un 3.5%[x] más de daño por 1 acumulación de arrollamiento y obtienen un 10%[+] más de tamaño por 2 acumulaciones de arrollamiento.\n\nCon al menos 4 acumulaciones de arrollamiento, las habilidades esotéricas de abismo aplican 1 embrujo adicional a los enemigos golpeados y las habilidades esotéricas de fuego infernal tienen un 30% de probabilidad de otorgar volatilidad durante 4 s al lanzarse.",
                 fragmentos: [
                    .init(nombre: "Fragmento abisal", texto: "Embrujo se acumula hasta un máximo de 4. Cuando un objetivo tenga 4 acumulaciones, un 25% del daño de las habilidades esotéricas del abismo infligido al objetivo se repite al cabo de 4 s y elimina todas las acumulaciones de embrujo.\n\nLanzar Orden a Valloch ahora hace que los enemigos embrujados reciban al instante un 100% del daño de la habilidad esotérica de abismo y los asesinatos reducen los tiempos de reutilización de tus habilidades esotéricas de abismo 0.5 s mientras hayas absorbido su poder."),
                    .init(nombre: "Fragmento calcinante", texto: "Las habilidades esotéricas de fuego infernal siempre están potenciadas y consumen un 4% de tu vida máxima.\n\nVolatilidad ahora se puede acumular hasta 3 veces, lo que aumenta el daño de las habilidades potenciadas un 10%[x] y la vida que consumen un 1%[+] por acumulación.\n\nOrden a Valloch también absorbe su vida para fortificar un 8% de tu vida máxima y hace que Valloch pague un 100% de los costes de vida mientras hayas absorbido su poder."),
                    .init(nombre: "Fragmento retorcido", texto: "Los golpes de habilidades esotéricas de fuego infernal consumen 1 acumulación de embrujo de un objetivo para aumentar su daño contra el objetivo en un 25%[x], que aumenta con tus bonus de embrujo por acumulación.\n\nLas habilidades esotéricas del abismo pueden potenciarse con volatilidad para crear explosiones al golpear a un enemigo por primera vez que infligen 50% de daño, aumentado por el rango de la habilidad.\n\nCada 50 de cólera gastados otorga 1 arrollamiento.\nOrden a Valloch se convierte además en una habilidad de fuego infernal de abismo."),
                 ]),
    ]
}
