import Foundation

// MARK: El dibujo real de cada pieza

extension Datos {
    /// La ranura que sirve para buscar el dibujo cuando no se sabe dónde va puesta.
    static func ranuraDibujo(_ o: Objeto) -> Ranura? {
        Lector.ranura(de: o) ?? Lector.ranurasPosibles(de: o).first
    }

    /// Dibujo del catálogo del juego por el nombre de la pieza.
    static func dibujoCatalogo(_ nombre: String, ranura r: Ranura) -> String? {
        switch r {
        case .manoDerecha, .manoIzquierda, .contundente2M, .cortante2M, .distancia:
            return CatalogoArmas.icono(nombre: nombre)
        default:
            return CatalogoObjetos.icono(nombre: nombre, ranura: r)
        }
    }

    /// Dibujo de lo que pide una build: el que trae o, si sabe el nombre de la pieza, el del catálogo.
    static func dibujo(_ m: Meta, ranura r: Ranura) -> String? {
        if let u = m.iconoURL { return u }
        guard let n = m.nombre, !n.isEmpty else { return nil }
        return dibujoCatalogo(n, ranura: r)
    }
}
