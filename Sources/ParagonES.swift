import Foundation

/// Nombres en español e iconos del Paragon de todas las clases (Recursos/paragon_es.json, de Wowhead).
/// Los iconos se piden como «ico_<id>» a `Sprites`, que los descarga y guarda.
enum ParagonES {
    struct Tablero: Decodable {
        let es: String
        let icono: UInt64                 // del nodo legendario (0 = no hay)
        let nodos: [String: Nodo]         // casilla → nombre e icono (mágicos, raros y legendario)
    }
    struct Nodo: Decodable {
        let es: String
        let icono: UInt64
        init(from d: Decoder) throws {    // se guarda como ["nombre", id]
            var c = try d.unkeyedContainer()
            es = try c.decode(String.self)
            icono = try c.decode(UInt64.self)
        }
    }
    struct Glifo: Decodable, Identifiable {
        let id: String                    // archivo del juego: icono «gl_<id>»
        let es: String
        let attr: String
        let icono: UInt64
    }
    private struct Raiz: Decodable {
        let tableros: [String: Tablero]
        let glifos: [String: [Glifo]]
    }

    private static let datos: Raiz? = {
        guard let ruta = Bundle.main.path(forResource: "paragon_es", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)) else { return nil }
        return try? JSONDecoder().decode(Raiz.self, from: d)
    }()

    static func tablero(_ id: String) -> Tablero? { datos?.tableros[id] }
    static func nodo(_ tablero: String, _ casilla: Int) -> Nodo? { datos?.tableros[tablero]?.nodos[String(casilla)] }
    static func glifos(de clase: Clase) -> [Glifo] { datos?.glifos[clase.rawValue] ?? [] }
    static func glifo(_ nombre: String, clase: Clase) -> Glifo? {
        let k = Comparador.clave(nombre)
        return glifos(de: clase).first { Comparador.clave($0.es) == k }
    }
}
