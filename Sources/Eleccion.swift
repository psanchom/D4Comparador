import SwiftUI

/// Lo que se elige en la mecánica de clase. Se guarda aparte para cada personaje (o build) y clase.
enum Elecciones {
    static let prefijo = "mecanica|"

    static func clave(_ datos: Datos, _ hueco: String) -> String {
        let dueno = (datos.perfilBuild ?? datos.personajeActivo)?.uuidString ?? "yo"
        return prefijo + dueno + "|" + datos.clase.rawValue + "|" + hueco
    }

    static func leer(_ datos: Datos, _ hueco: String) -> String {
        UserDefaults.standard.string(forKey: clave(datos, hueco)) ?? ""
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

/// Las esquirlas de alma del Brujo (nombres de los fragmentos en inglés; textos resumidos).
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
                 texto: "Al lanzar una habilidad de demonio mayor, los demonios menores lanzan un 25% más rápido y recargan un 20% antes durante 10 s. Tras morir 200 demonios menores, el siguiente demonio mayor no cuesta Dominio.",
                 fragmentos: [
                    .init(nombre: "Spawn", texto: "Ae'grom genera Niños viles de forma pasiva."),
                    .init(nombre: "Sacrificial", texto: "Eres imparable mientras tienes demonios menores activos."),
                    .init(nombre: "Evisceration", texto: "Tus invocaciones se mueven más rápido y van a por los enemigos destripados."),
                 ]),
        Esquirla(nombre: "Esquirla de vanguardia", demonio: "Abodian",
                 texto: "En forma demoníaca, las habilidades de archidemonio también invocan archidemonios, y ganas +20% de vida máxima y +30% de daño con habilidades de demonología.",
                 fragmentos: [
                    .init(nombre: "Hellguard", texto: "Abodian gana velocidad y ataques en arco."),
                    .init(nombre: "Warden", texto: "Pierdes Dominio para alargar la duración de tus demonios mayores."),
                    .init(nombre: "Inferno", texto: "Las habilidades de fuego infernal emiten fuego mientras estás Volátil en forma demoníaca."),
                 ]),
        Esquirla(nombre: "Esquirla de mente maestra", demonio: "Laalish",
                 texto: "Relanzar habilidades ya no rompe el sigilo de Forma de sombra, pero gasta 2 acumulaciones. Con Forma de sombra, las habilidades de abismo hacen un 30% más de daño y cada acumulación da +5% de movimiento.",
                 fragmentos: [
                    .init(nombre: "Unfathomable", texto: "Laalish debilita y ejecuta enemigos."),
                    .init(nombre: "Blasphemous", texto: "Al relanzar habilidades aplicas maleficio."),
                    .init(nombre: "Subjugation", texto: "Invoca un demonio mayor del abismo que consume todo el Dominio."),
                 ]),
        Esquirla(nombre: "Esquirla de ritualista", demonio: "Valloch",
                 texto: "Las habilidades de ocultismo ganan daño y tamaño con las acumulaciones de Abrumar (hasta 4).",
                 fragmentos: [
                    .init(nombre: "Abyssal", texto: "El maleficio repite daño."),
                    .init(nombre: "Scorching", texto: "El fuego infernal de ocultismo siempre va potenciado y cuesta vida."),
                    .init(nombre: "Twisted", texto: "El fuego infernal de ocultismo consume el maleficio para hacer más daño."),
                 ]),
    ]
}
