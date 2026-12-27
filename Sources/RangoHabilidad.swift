import Foundation

/// De dónde sale cada rango de una habilidad que no son puntos del árbol.
struct FuenteRango {
    let nombre: String
    let rangos: Int
}

/// Daño según el rango: cada rango suma un 10 % del valor de rango 1, y los rangos 5, 10, 15… un 15 %.
enum EscaladoRango {
    static func multiplicador(_ rango: Int) -> Double {
        guard rango > 1 else { return 1 }
        return 1 + 0.10 * Double(rango - 1) + 0.05 * Double(rango / 5)
    }
}

extension Datos {
    /// Piezas, sello, dijes y bonos de conjunto activos que dan rangos a `h`.
    func fuentesRango(_ h: HabilidadInfo, equipo otro: [Ranura: Objeto]? = nil) -> [FuenteRango] {
        let items = otro ?? equipo
        var res: [FuenteRango] = []
        func apunta(_ nombre: String, _ n: Int) {
            if n > 0 { res.append(FuenteRango(nombre: nombre, rangos: n)) }
        }
        for o in items.values {
            apunta(o.tipo, RangosEquipo.de(o, h))
        }
        for d in misDijes {
            apunta(d.nombre.isEmpty ? (d.esSello ? "Sello" : "Dije") : d.nombre,
                   RangosEquipo.de(texto: ConjuntosTalisman.sinBonificacion(d.texto), h))
        }
        for c in ConjuntosTalisman.cuentas(dijes: misDijes, equipo: items, clase: clase) {
            for t in c.info?.tramos ?? [] where c.total >= t.piezas {
                apunta("\(c.nombre) (\(t.piezas) piezas)", RangosEquipo.de(texto: t.texto, h))
            }
        }
        return res
    }

    /// Cambia el % de la habilidad según su rango total (puntos + equipo + dijes + conjuntos).
    func aplicarRango(_ h: inout Habilidad, escrito: Double, conEquipo eq: [Ranura: Objeto]? = nil) {
        guard let info = CatalogoHabilidades.buscar(h.nombre) else { return }
        let rango = rangoTotal(info, equipo: eq)
        guard rango > 0 else { return }
        h.rango = rango
        // Los textos del árbol dan el % de rango 1. Un % distinto escrito a mano o leído
        // de una foto del juego ya lleva su rango, así que no se toca.
        guard let base = DanoAutomatico.porcentajeHabilidad(h.nombre),
              escrito == 0 || abs(escrito - base) < 1 else { return }
        h.porcentaje = base * EscaladoRango.multiplicador(rango)
    }
}
