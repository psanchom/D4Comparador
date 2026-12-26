import Foundation

/// Decide qué importador nativo corresponde a una dirección web y lo llama.
///
/// Hoy reconocen la fuente D4Builds.gg y Maxroll.gg (guía o planner): bajan los datos reales de
/// la web y devuelven una `Build` con equipo, afijos, habilidades y Paragon. Las demás fuentes
/// (Wowhead, op.gg…) devuelven `reconocida == false` y la vista sigue con el texto de la página,
/// que es lo que ya funcionaba. Nunca se inventa un dato ni se mezclan fuentes.
enum ImportadorWeb {
    struct Resultado {
        /// La build ya montada, si la fuente tiene importador propio.
        var build: Build? = nil
        /// Motivo por el que no se ha podido importar (si la fuente sí estaba reconocida).
        var error: String? = nil
        /// false = esta fuente no tiene importador propio; hay que seguir con el texto de la página.
        var reconocida = false
    }

    /// ¿La dirección es de una fuente con importador propio?
    static func esDeFuentePropia(_ url: String) -> Bool {
        ImportadorMaxroll.esDeMaxroll(url) || ImportadorD4Builds.esDeD4Builds(url)
    }

    /// Importa la build de la dirección dada, si la fuente está reconocida.
    /// `html` es la página que ya tiene el navegador cargada (Maxroll la usa; D4Builds la ignora
    /// porque va a buscar sus JSON).
    static func importar(url: String, html: String? = nil) async -> Resultado {
        if ImportadorMaxroll.esDeMaxroll(url) {
            let r: ImportadorMaxroll.Resultado
            if let html = html, html.contains("__remixContext") {
                r = await ImportadorMaxroll.importar(url: url, html: html)
            } else {
                r = await ImportadorMaxroll.importar(url: url)
            }
            return Resultado(build: r.build, error: r.error, reconocida: true)
        }
        if ImportadorD4Builds.esDeD4Builds(url) {
            let r = await ImportadorD4Builds.importar(url: url)
            return Resultado(build: r.build, error: r.error, reconocida: true)
        }
        return Resultado()
    }
}
