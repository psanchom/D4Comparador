import Foundation

/// Datos del árbol de las clases que no son el Bárbaro (Recursos/arboles_clases.json, del planificador de Wowhead).
/// Los pinta la misma pantalla que al Bárbaro (ArbolHabilidadesVista). Las descripciones de las
/// habilidades vienen de Recursos/datos_es.json (Wowhead en español), y el nombre y la descripción
/// en español de cada mejora (variante o modificador) también, con la clave «clase|habilidad|nombre».
enum ArbolClases {
    private struct Habilidad: Decodable {
        let i: UInt64
        let v: [Mejora]        // variantes (rombos)
        let a: [Mejora]        // modificadores de arriba
        let b: [Mejora]        // modificadores de abajo
        let c: [Mejora]        // tercer grupo (formas del Druida)
    }
    private struct Mejora: Decodable {
        let nombre: String
        let icono: UInt64
        init(from d: Decoder) throws {    // se guarda como ["nombre", id]
            var u = try d.unkeyedContainer()
            nombre = try u.decode(String.self)
            icono = try u.decode(UInt64.self)
        }
        /// Traducción en español (nombre + descripción) de la mejora; si no está,
        /// se queda con el nombre original y sin descripción.
        func mejora(clase: String, habilidad: String) -> MejoraHabilidad {
            if let m = DatosES.mejora(clase + "|" + habilidad + "|" + Comparador.clave(nombre)) {
                return MejoraHabilidad(nombre: m.nombre, descripcion: m.descripcion, icono: "ico_\(icono)")
            }
            return MejoraHabilidad(nombre: nombre, descripcion: "", icono: "ico_\(icono)")
        }
    }

    private static let todos: [String: [String: Habilidad]] = {
        guard let ruta = Bundle.main.path(forResource: "arboles_clases", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: [String: Habilidad]].self, from: d) else { return [:] }
        return t
    }()

    static func arbol(_ info: HabilidadInfo, clase: Clase) -> HabilidadArbol? {
        let k = Comparador.clave(info.nombre)
        guard let h = todos[clase.rawValue]?.first(where: { Comparador.clave($0.key) == k })?.value else { return nil }
        let ck = Comparador.clave(clase.rawValue)
        return HabilidadArbol(
            slug: clase.rawValue + "_" + k, nombre: info.nombre, categoria: info.categoria, icono: "ico_\(h.i)",
            etiquetas: [info.categoria], coste: [],
            descripcion: DatosES.habilidad(info.nombre) ?? "Sin descripción todavía.",
            siguiente: "", requisito: "", tipo: "",
            variantes: h.v.map { $0.mejora(clase: ck, habilidad: k) },
            modsA: h.a.map { $0.mejora(clase: ck, habilidad: k) },
            modsB: h.b.map { $0.mejora(clase: ck, habilidad: k) },
            modsC: h.c.map { $0.mejora(clase: ck, habilidad: k) })
    }
}
