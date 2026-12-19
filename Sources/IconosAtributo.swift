import SwiftUI

/// Iconos de los cuatro atributos del Paragon dibujados con vectores (el juego no entrega sus imágenes recortables):
/// Fuerza = espada, Destreza = flecha, Inteligencia = estrella, Voluntad = llama.
enum IconosAtributo {
    /// f fuerza, d destreza, i inteligencia, v voluntad. En los raros sale del bono de atributo del nodo.
    static func clave(_ n: NodoPlano) -> String? {
        if !n.stat.isEmpty { return n.stat }
        if n.efectos["Str"] != nil { return "f" }
        if n.efectos["Dex"] != nil { return "d" }
        if n.efectos["Int"] != nil { return "i" }
        if n.efectos["Will"] != nil { return "v" }
        return nil
    }

    /// Iconos de bono (recortados del juego): clave del bono → nombre del recurso attr_m_/attr_r_.
    private static let ordenBono = ["resall", "recurso", "todo", "fort", "armadura", "vuln", "sobrepoder", "recursoMatar", "curacion", "vida", "fisico",
        "danoTolvanera", "near", "durTerremoto", "danoTerremoto", "areaTolvanera", "dot", "ccr", "esquiva", "vel", "velElite",
        "vesania", "crit", "regen", "prob", "fortificar", "sal", "sangrado", "elite"]
    private static let bonoMagico: Set<String> = Set(ordenBono)
    private static let bonoRaro: Set<String> = ["resall", "recurso", "todo", "fort", "armadura", "vuln", "sobrepoder", "vida",
        "danoTolvanera", "near", "durTerremoto", "danoTerremoto", "dot", "ccr", "vel", "vesania", "crit", "sangrado", "elite"]

    private static func bono(_ n: NodoPlano, _ validos: Set<String>) -> String? {
        ordenBono.first { validos.contains($0) && n.efectos[$0] != nil }
    }

    /// Icono de una casilla mágica o rara. Mágicas: atributo y, si no, su bono. Raras: en Invocaguerras el icono
    /// sigue a su bono principal (Potencia bruta = daño, Fuerza bruta = fortificación); en el resto, el atributo primero.
    static func claveIcono(_ n: NodoPlano, tablero: String) -> String? {
        switch n.tipo {
        case .magico: return clave(n) ?? bono(n, bonoMagico)
        case .raro:
            if let i = GuiaNodos.raro(tablero, n.nombre), !i.icono.isEmpty { return i.icono }
            return clave(n) ?? bono(n, bonoRaro)
        default: return clave(n)
        }
    }

    static func color(_ k: String) -> Color {
        switch k {
        case "f": return Color(red: 0.95, green: 0.45, blue: 0.35)
        case "d": return Color(red: 0.55, green: 0.90, blue: 0.55)
        case "i": return Color(red: 0.50, green: 0.75, blue: 1.00)
        default: return Color(red: 0.85, green: 0.65, blue: 1.00)
        }
    }

    static func camino(_ k: String, _ r: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * r.width, y: r.minY + y * r.height) }
        func poligono(_ pts: [(CGFloat, CGFloat)]) -> Path {
            var ph = Path()
            ph.move(to: p(pts[0].0, pts[0].1))
            for q in pts.dropFirst() { ph.addLine(to: p(q.0, q.1)) }
            ph.closeSubpath()
            return ph
        }
        var ph = Path()
        switch k {
        case "f":   // espada
            ph.addPath(poligono([(0.5, 0), (0.6, 0.12), (0.6, 0.62), (0.4, 0.62), (0.4, 0.12)]))
            ph.addPath(poligono([(0.2, 0.62), (0.8, 0.62), (0.8, 0.72), (0.2, 0.72)]))
            ph.addPath(poligono([(0.45, 0.72), (0.55, 0.72), (0.55, 0.92), (0.45, 0.92)]))
        case "d":   // flecha
            ph.addPath(poligono([(0.5, 0), (0.76, 0.3), (0.56, 0.3), (0.56, 0.86), (0.44, 0.86), (0.44, 0.3), (0.24, 0.3)]))
            ph.addPath(poligono([(0.5, 0.74), (0.76, 1.0), (0.5, 0.94), (0.24, 1.0)]))
        case "i":   // estrella de cuatro puntas
            ph.addPath(poligono([(0.5, 0), (0.62, 0.38), (1, 0.5), (0.62, 0.62), (0.5, 1), (0.38, 0.62), (0, 0.5), (0.38, 0.38)]))
        default:    // llama
            ph.move(to: p(0.5, 0))
            ph.addCurve(to: p(0.85, 0.58), control1: p(0.55, 0.25), control2: p(0.85, 0.36))
            ph.addCurve(to: p(0.5, 1.0), control1: p(0.85, 0.82), control2: p(0.7, 1.0))
            ph.addCurve(to: p(0.15, 0.62), control1: p(0.3, 1.0), control2: p(0.15, 0.82))
            ph.addCurve(to: p(0.36, 0.26), control1: p(0.15, 0.46), control2: p(0.3, 0.4))
            ph.addCurve(to: p(0.5, 0), control1: p(0.38, 0.15), control2: p(0.45, 0.07))
            ph.closeSubpath()
        }
        return ph
    }
}
