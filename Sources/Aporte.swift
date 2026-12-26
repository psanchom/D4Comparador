import SwiftUI

/// Cuánto daño aporta cada pieza que llevas: daño con todo puesto frente a daño sin esa pieza.
/// Solo cuenta lo que tiene número en los afijos (fuerza, crítico, velocidad de ataque, multiplicadores [x]).
struct AporteFila: Identifiable {
    let id = UUID()
    let ranura: Ranura
    let objeto: Objeto
    let golpe: Double        // % que perderías sin ella (negativo)
    let dps: Double
    let porAfijo: [(String, Double)]   // lo mismo, quitando solo ese afijo
}

struct AporteTablero: Identifiable {
    let id = UUID()
    let indice: Int        // posición del tablero (0 = el 1)
    let nombre: String
    let activos: Int
    let total: [String: Double]
    let golpe: Double      // % que perderías sin este tablero
}

enum Aporte {
    static func tableros(_ datos: Datos) -> [AporteTablero] {
        var res: [AporteTablero] = []
        let base = Dano.golpe(datos.danoEfectivo)
        for i in datos.miParagon.tableros.indices {
            guard let plano = datos.planoActual(buildID: nil, indice: i) else { continue }
            let activos = datos.marcas(mios: true, buildID: nil, indice: i)
            guard !activos.isEmpty else { continue }
            let tot = datos.totalTablero(i, plano: plano)
            var pct = 0.0
            if base > 0 {
                let sin = Dano.golpe(ParagonCalculo.datosSin(datos.danoEfectivo(sinTablero: i), tot))
                pct = (sin / base - 1) * 100
            }
            let nom = datos.miParagon.tableros[i].nombre
            res.append(AporteTablero(indice: i, nombre: nom.isEmpty ? (plano.es.isEmpty ? plano.en : plano.es) : nom,
                                     activos: activos.count, total: tot, golpe: pct))
        }
        return res.sorted { $0.golpe < $1.golpe }
    }

    private static func vacio(_ o: Objeto) -> Objeto {
        Objeto(nombre: "—", tipo: o.tipo, poder: 0, stats: [:], texto: "")
    }

    /// Objeto con un único afijo, para medir lo que aporta por separado.
    private static func soloAfijo(_ o: Objeto, _ s: Stat) -> Objeto {
        var x = vacio(o)
        x.stats = [s: o.stats[s] ?? 0]
        return x
    }

    static func desglose(_ datos: Datos) -> [AporteFila] {
        var filas: [AporteFila] = []
        let dEf = datos.danoEfectivo
        for r in Ranura.allCases {
            guard let o = datos.equipo[r] else { continue }
            guard let c = datos.cambioReal(ranura: r, nuevo: vacio(o)) else { continue }
            var detalle: [(String, Double)] = []
            for s in Stat.allCases where (o.stats[s] ?? 0) != 0 {
                if let d = Dano.cambio(dEf, viejo: soloAfijo(o, s), nuevo: vacio(o)), abs(d.golpe) > 0.0001 {
                    detalle.append((s.rawValue, d.golpe))
                }
            }
            if let m = o.multPoder, m != 0 {
                var x = vacio(o)
                x.multPoder = m
                if let d = Dano.cambio(dEf, viejo: x, nuevo: vacio(o)) { detalle.append(("Aspecto / poder (\(formato(m)) %)", d.golpe)) }
            }
            detalle.sort { $0.1 < $1.1 }
            filas.append(AporteFila(ranura: r, objeto: o, golpe: c.golpe, dps: c.dps, porAfijo: detalle))
        }
        return filas.sorted { $0.golpe < $1.golpe }
    }
}

struct AporteVista: View {
    @EnvironmentObject var datos: Datos

    var body: some View {
        let filas = Aporte.desglose(datos)
        let tabs = Aporte.tableros(datos)
        List {
            if !tabs.isEmpty {
                Section {
                    ForEach(tabs) { t in
                        DisclosureGroup {
                            ForEach(t.total.keys.sorted(), id: \.self) { k in
                                LabeledContent(ParagonCalculo.nombres[k] ?? k, value: "+" + formato(t.total[k] ?? 0))
                            }
                            let extras = datos.lineasLegendario(t.indice) + datos.bonosUmbral(t.indice).map(\.linea)
                            ForEach(Array(extras.enumerated()), id: \.offset) { _, l in
                                Text(l).font(.footnote)
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(t.nombre).font(.subheadline.bold())
                                    Text("\(t.activos) nodos activos").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(Dano.porcentaje(t.golpe))
                                    .foregroundStyle(t.golpe < -0.05 ? Color.orange : Color.secondary).bold()
                            }
                        }
                    }
                } header: {
                    Text("Tableros de Paragon · si los quitas, pegas…")
                } footer: {
                    Text("Con los nodos que marcaste como activos en cada tablero. Atributos: normal +5, mágico +7, raro +10. Incluye los glifos, el nodo legendario marcado y los bonos de los raros cuyo requisito cumples según los atributos de tu hoja.")
                }.listRowBackground(Color.clear)
            }
            let vacias = Ranura.de(datos.clase).filter { datos.equipo[$0] == nil }
            if !vacias.isEmpty {
                Section("Huecos sin pieza") {
                    ForEach(vacias) { r in
                        HStack(spacing: 12) {
                            Baldosa(icono: r.icono, rareza: nil, tam: 40, silueta: r.silueta)
                            VStack(alignment: .leading) {
                                Text(r.rawValue).font(.subheadline.bold())
                                Text("Vacío").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }.listRowBackground(Color.clear)
            }
            if filas.isEmpty && tabs.isEmpty {
                Section {
                    Text("Hace falta tener piezas en «Mi equipo» y los datos de tu personaje y de la habilidad en Perfiles → Tus personajes → tu personaje → Daño.")
                        .foregroundStyle(.secondary)
                }.listRowBackground(Color.clear)
            }
            if !filas.isEmpty {
                Section {
                    ForEach(filas) { f in
                        DisclosureGroup {
                            if f.porAfijo.isEmpty {
                                Text("Ningún afijo con número que afecte al daño.").font(.footnote).foregroundStyle(.secondary)
                            }
                            ForEach(f.porAfijo.indices, id: \.self) { i in
                                LabeledContent(f.porAfijo[i].0, value: Dano.porcentaje(f.porAfijo[i].1))
                            }
                            if datos.aspectoSinContar(f.objeto) {
                                Text("Su aspecto o poder único no está contado: edita la pieza y pon su [x]%.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        } label: {
                            HStack {
                                Baldosa(icono: f.ranura.icono, rareza: f.objeto.rareza, tam: 40,
                                        url: datos.iconoConocido(f.objeto, ranura: f.ranura),
                                        silueta: f.ranura.silueta, engarces: f.objeto.engarces)
                                VStack(alignment: .leading) {
                                    Text(f.ranura.rawValue).font(.subheadline.bold())
                                    Text(f.objeto.nombre).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer()
                                Text(Dano.porcentaje(f.golpe))
                                    .foregroundStyle(f.golpe < -0.05 ? Color.orange : Color.secondary)
                                    .bold()
                            }
                        }
                    }
                } header: {
                    Text("Si te la quitas, pegas…")
                } footer: {
                    Text("Es el cambio de daño por golpe al quitar solo esa pieza con todo lo demás puesto. Los porcentajes no suman 100 % porque los multiplicadores se componen entre sí. Los aspectos y únicos cuentan si se reconocen en su texto o les pones su [x]%. El total de cada pieza incluye sus gemas y lo que pierdes del conjunto; el desglose, solo sus afijos.")
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle("Qué aporta cada pieza")
    }
}
