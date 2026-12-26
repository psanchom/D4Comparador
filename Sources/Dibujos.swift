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
        // El objeto concreto: por el nombre de la pieza o, en los únicos, por el de su poder.
        for n in [m.nombre ?? "", m.poder, m.poderIngles ?? ""] where !n.isEmpty && !NombrePieza.esRasgo(n) {
            if let u = dibujoCatalogo(Traductor.es(n), ranura: r) { return u }
        }
        // Un legendario no es un objeto concreto: se dibuja la pieza genérica de esa ranura.
        return m.poder.isEmpty && m.prioridades.isEmpty ? nil : dibujoGenerico(r)
    }

    /// Categoría de lo que pide una build (color del borde y del nombre).
    static func rarezaBuild(_ m: Meta) -> Rareza? {
        let nombres = [m.nombre ?? "", m.poder, m.poderIngles ?? ""].filter { !$0.isEmpty }
        let claves = nombres.map { Comparador.clave(Traductor.es($0)) }
        if claves.contains(where: { k in Rareza.miticosConocidos.contains { k.contains($0) } }) { return .mitico }
        if let t = m.tipo, !t.isEmpty { return rareza(tipo: t, poder: m.poder) }
        if nombres.contains(where: { NombresOficiales.esUnico($0) }) { return .unico }
        if !m.poder.isEmpty || m.poderIngles != nil { return .legendario }
        return nil
    }

    static func dibujoGenerico(_ r: Ranura) -> String? {
        switch r {
        case .anillo1, .anillo2: return dibujoCatalogo("Anillo", ranura: r)
        case .contundente2M: return dibujoCatalogo("Maza", ranura: r)
        case .cortante2M: return dibujoCatalogo("Espada", ranura: r)
        case .manoDerecha, .manoIzquierda: return dibujoCatalogo("Hacha", ranura: r)
        case .distancia: return nil
        default: return dibujoCatalogo(r.rawValue, ranura: r)
        }
    }
}
