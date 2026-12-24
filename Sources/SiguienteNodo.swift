import SwiftUI

// MARK: Qué nodo del Paragon marcar a continuación

struct SiguienteNodo: Identifiable {
    let id: Int              // casilla objetivo
    let nombre: String
    let puntos: [Int]        // casillas que hay que marcar, en orden
    let golpe: Double        // % que subiría el golpe
    var porPunto: Double { golpe / Double(max(puntos.count, 1)) }
}

enum Siguiente {
    private static func vecinos(_ i: Int, _ p: PlanoTablero) -> [Int] {
        var r = [i - p.ancho, i + p.ancho]
        if i % p.ancho > 0 { r.append(i - 1) }
        if i % p.ancho < p.ancho - 1 { r.append(i + 1) }
        return r.filter { p.porIndice[$0] != nil }
    }

    /// Los mejores nodos a un máximo de `alcance` puntos de lo que ya tienes marcado.
    static func mejores(_ datos: Datos, tablero i: Int, plano: PlanoTablero, alcance: Int = 6) -> [SiguienteNodo] {
        let activos = datos.marcas(mios: true, buildID: nil, indice: i)
        guard !activos.isEmpty, datos.miParagon.tableros.indices.contains(i) else { return [] }
        let t = datos.miParagon.tableros[i]
        // Búsqueda en anchura: el camino más corto hasta cada casilla.
        var camino: [Int: [Int]] = [:]
        var frente = activos.sorted()
        for a in frente { camino[a] = [] }
        for _ in 0..<alcance {
            var nuevo: [Int] = []
            for x in frente {
                for v in vecinos(x, plano) where camino[v] == nil {
                    camino[v] = (camino[x] ?? []) + [v]
                    nuevo.append(v)
                }
            }
            frente = nuevo
        }
        let actual = datos.danoEfectivo
        let base = Dano.golpe(actual)
        guard base > 0 else { return [] }
        let antes = ParagonCalculo.total(plano: plano, activos: activos, tablero: t)
        var res: [SiguienteNodo] = []
        for (casilla, pasos) in camino where !pasos.isEmpty {
            guard let n = plano.porIndice[casilla], n.tipo == .raro || n.tipo == .magico || n.tipo == .legendario else { continue }
            let despues = ParagonCalculo.total(plano: plano, activos: activos.union(pasos), tablero: t)
            var resta: [String: Double] = [:]      // en negativo, para que `datosSin` lo sume
            for k in Set(antes.keys).union(despues.keys) { resta[k] = (antes[k] ?? 0) - (despues[k] ?? 0) }
            let g = (Dano.golpe(ParagonCalculo.datosSin(actual, resta)) / base - 1) * 100
            if g > 0.001 {
                res.append(SiguienteNodo(id: casilla, nombre: "\(plano.nombreEs(n)) (\(n.tipo.nombre.lowercased()))",
                                         puntos: pasos, golpe: g))
            }
        }
        return Array(res.sorted { $0.porPunto == $1.porPunto ? $0.id < $1.id : $0.porPunto > $1.porPunto }.prefix(3))
    }
}

/// Dibujo pequeño del tablero: naranja lo que tienes, verde lo que habría que marcar.
struct MiniPlano: View {
    let plano: PlanoTablero
    let activos: Set<Int>
    let camino: [Int]
    let giro: Int

    var body: some View {
        Canvas { ctx, size in
            let w = plano.ancho
            let lado = min(size.width, size.height) / CGFloat(w)
            for n in plano.nodos {
                var f = n.fila
                var c = n.col
                // Girado igual que lo ves en tu tablero.
                for _ in 0..<(((giro % 4) + 4) % 4) { (f, c) = (c, w - 1 - f) }
                let r = CGRect(x: CGFloat(c) * lado, y: CGFloat(f) * lado, width: lado * 0.85, height: lado * 0.85)
                let color: Color = camino.contains(n.id) ? .green : (activos.contains(n.id) ? .orange : Color.gray.opacity(0.35))
                ctx.fill(Path(r), with: .color(color))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 260)
        .frame(maxWidth: .infinity)
    }
}

struct SiguienteNodoVista: View {
    @EnvironmentObject var datos: Datos

    var body: some View {
        List {
            AvisosDatosSeccion()
            ForEach(Array(datos.miParagon.tableros.indices), id: \.self) { i in
                if let plano = datos.planoActual(buildID: nil, indice: i) {
                    seccion(i, plano)
                }
            }
            Section {
                Text("Cuenta los números de los nodos y lo que potencia el glifo, hasta 6 puntos de distancia. No cuenta los bonos extra con requisito de los raros ni activar glifos o nodos legendarios nuevos.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Siguiente nodo")
    }

    @ViewBuilder private func seccion(_ i: Int, _ plano: PlanoTablero) -> some View {
        let activos = datos.marcas(mios: true, buildID: nil, indice: i)
        if !activos.isEmpty {
            let ideas = Siguiente.mejores(datos, tablero: i, plano: plano)
            Section("Tablero \(i + 1) · \(plano.nombre)") {
                if ideas.isEmpty { Text("No hay nada de daño a tu alcance (o faltan datos en Daño).").font(.footnote) }
                ForEach(ideas) { x in
                    DisclosureGroup {
                        MiniPlano(plano: plano, activos: activos, camino: x.puntos,
                                  giro: datos.miParagon.tableros[safe: i]?.giro ?? 0)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(x.nombre).font(.subheadline.bold())
                                Text("\(x.puntos.count) punto(s)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(Dano.porcentaje(x.golpe)).bold()
                        }
                    }
                }
            }.listRowBackground(Color.clear)
        }
    }
}
