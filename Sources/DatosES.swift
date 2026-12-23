import Foundation

/// Textos en español de Wowhead que no traían los datos del planificador
/// (Recursos/datos_es.json): descripción de cada habilidad del árbol, texto de cada
/// nodo del Paragon, el nombre en español de los nodos internos que venían en inglés
/// y el nombre + descripción en español de cada mejora del árbol (variantes y modificadores).
enum DatosES {
    private struct MejoraES: Decodable {
        let n: String
        let d: String
    }

    private struct Raiz: Decodable {
        let habilidades: [String: String]
        let nodos: [String: String]
        let nombresNodos: [String: String]
        let mejoras: [String: MejoraES]?
    }

    private static let datos: Raiz = {
        guard let ruta = Bundle.main.path(forResource: "datos_es", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode(Raiz.self, from: d) else {
            return Raiz(habilidades: [:], nodos: [:], nombresNodos: [:], mejoras: nil)
        }
        return t
    }()

    /// Descripción en español de una habilidad del árbol (por su nombre).
    static func habilidad(_ nombre: String) -> String? {
        let k = Comparador.clave(nombre)
        guard !k.isEmpty else { return nil }
        return datos.habilidades[k]
    }

    /// Nombre en español de un nodo del Paragon que venía en inglés
    /// («Generic Magic HPPercent» → «Vida máxima»).
    static func nodoNombre(_ nombre: String) -> String? {
        let k = Comparador.clave(nombre)
        guard !k.isEmpty else { return nil }
        return datos.nombresNodos[k]
    }

    /// Qué hace un nodo del Paragon, en español (para la ficha del nodo).
    static func nodoDescripcion(_ nombre: String) -> String? {
        let k = Comparador.clave(nombre)
        guard !k.isEmpty else { return nil }
        return datos.nodos[k]
    }

    /// Nombre y descripción en español de una mejora del árbol (variante o modificador).
    /// La clave es «clase|habilidad|nombre en inglés», todo con Comparador.clave.
    static func mejora(_ clave: String) -> (nombre: String, descripcion: String)? {
        guard let m = datos.mejoras?[clave] else { return nil }
        return (m.n, m.d)
    }
}
