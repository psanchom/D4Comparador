import SwiftUI

/// Dibuja un tablero de Paragon con colores frente a otro: nodos que tienen los dos (verde),
/// los que le faltan al otro (rojo) y los que solo tiene el otro (naranja).
/// Ojo: los nodos se pintan como puntos en orden, no en su posición real del tablero del juego.
struct TableroDibujo: View {
    let ref: Tablero?
    let otro: Tablero?
    var nombreRef = "Referencia"
    var nombreOtro = "Otro"
    @State private var seleccion: String?

    private struct Punto: Identifiable {
        let id = UUID()
        let nombre: String
        let estado: Estado
    }

    private var puntos: [Punto] {
        let a = ref?.nodos ?? []
        let b = otro?.nodos ?? []
        let kb = Set(b.map { Comparador.clave($0.nombre) })
        var vistos = Set<String>()
        var iguales: [Punto] = [], faltan: [Punto] = [], extra: [Punto] = []
        for n in a {
            let k = Comparador.clave(n.nombre)
            guard vistos.insert(k).inserted else { continue }
            if kb.contains(k) { iguales.append(Punto(nombre: n.nombre, estado: .igual)) }
            else { faltan.append(Punto(nombre: n.nombre, estado: .falta)) }
        }
        for n in b {
            let k = Comparador.clave(n.nombre)
            guard vistos.insert(k).inserted else { continue }
            extra.append(Punto(nombre: n.nombre, estado: .distinto))
        }
        return iguales + faltan + extra
    }

    private func explicacion(_ e: Estado) -> String {
        switch e {
        case .igual: return "lo tienen los dos"
        case .falta: return "le falta a \(nombreOtro)"
        case .distinto: return "solo lo tiene \(nombreOtro)"
        case .sinDatos: return ""
        }
    }

    private var estadoGlifo: Estado {
        guard let r = ref else { return .sinDatos }
        return CompararParagon.glifo(build: r, mio: otro)
    }

    private func barra(_ fraccion: Double, _ color: Color) -> some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color(white: 0.22))
            GeometryReader { g in
                Capsule().fill(color).frame(width: g.size.width * CGFloat(min(max(fraccion, 0), 1)))
            }
        }
        .frame(height: 6)
    }

    var body: some View {
        let ps = puntos
        VStack(alignment: .leading, spacing: 10) {
            Text("\(nombreOtro) frente a \(nombreRef)").font(.subheadline.bold())
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [Color(white: 0.17), Color(white: 0.05)],
                                         startPoint: .top, endPoint: .bottom))
                RoundedRectangle(cornerRadius: 16).strokeBorder(Color(white: 0.32), lineWidth: 1.5)
                VStack(spacing: 14) {
                    VStack(spacing: 6) {
                        Rectangle().fill(estadoGlifo.color.opacity(0.85))
                            .frame(width: 34, height: 34)
                            .rotationEffect(.degrees(45))
                            .overlay(Rectangle().strokeBorder(Color.white.opacity(0.5), lineWidth: 1.5)
                                .frame(width: 34, height: 34).rotationEffect(.degrees(45)))
                            .shadow(color: estadoGlifo.color.opacity(0.7), radius: 6)
                            .padding(.vertical, 8)
                        let g1 = ref.flatMap { $0.glifoNombreFoto ?? ($0.glifo.isEmpty ? nil : $0.glifo) }
                        let g2 = otro.flatMap { $0.glifoNombreFoto ?? ($0.glifo.isEmpty ? nil : $0.glifo) }
                        Text("Glifo: \(g2 ?? "—")").font(.caption.bold()).foregroundStyle(estadoGlifo.color)
                        if let g1, g1 != g2 { Text("\(nombreRef): \(g1)").font(.caption2).foregroundStyle(.secondary) }
                    }
                    if ps.isEmpty {
                        Text("Sin nodos todavía. Añádelos con fotos en la pestaña Paragon.")
                            .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 28), spacing: 8)], spacing: 8) {
                            ForEach(ps) { p in
                                Circle().fill(p.estado.color.opacity(0.85))
                                    .frame(width: 28, height: 28)
                                    .overlay(Circle().strokeBorder(Color.white.opacity(0.55), lineWidth: 1.2))
                                    .shadow(color: p.estado.color.opacity(0.6), radius: 3)
                                    .onTapGesture { seleccion = "\(p.nombre): \(explicacion(p.estado))" }
                            }
                        }
                    }
                }
                .padding(14)
            }
            HStack(spacing: 8) {
                leyenda("Los dos", ps.filter { $0.estado == .igual }.count, .igual)
                leyenda("Faltan", ps.filter { $0.estado == .falta }.count, .falta)
                leyenda("De más", ps.filter { $0.estado == .distinto }.count, .distinto)
            }
            if let s = seleccion {
                Text(s).font(.footnote.bold())
            } else if !ps.isEmpty {
                Text("Toca un punto para ver cuál es.").font(.caption2).foregroundStyle(.secondary)
            }
            ForEach(Tablero.atributos) { a in
                let r = ref?[keyPath: a.ruta]
                let o = otro?[keyPath: a.ruta]
                if r != nil || o != nil {
                    let tope = Double(max(r ?? 0, o ?? 0, 1))
                    let e = CompararParagon.atributo(build: r, mio: o)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(a.nombre).font(.caption)
                            Spacer()
                            Text("\(o.map { "\($0)" } ?? "—") / \(r.map { "\($0)" } ?? "—")")
                                .font(.caption.bold()).foregroundStyle(e.color)
                        }
                        barra(Double(r ?? 0) / tope, Color(white: 0.62))
                        barra(Double(o ?? 0) / tope, e.color)
                    }
                }
            }
        }
    }

    private func leyenda(_ texto: String, _ n: Int, _ e: Estado) -> some View {
        Text("\(texto) \(n)")
            .font(.caption.bold()).foregroundStyle(e.color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Capsule().fill(e.color.opacity(0.16)))
    }
}
