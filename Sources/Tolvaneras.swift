import SwiftUI

/// Daño de las tolvaneras de Torbellino (mejora «Tornado»), aparte del golpe de Torbellino.
enum Tolvaneras {
    /// En los textos del árbol, cada tolvanera hace 3.078 cuando el golpe de Torbellino hace 3.556.
    static let proporcion = 3078.0 / 3556.0

    /// «…tolvaneras infligen un 59% más de daño» en los aspectos puestos.
    static func bonusAspectos(_ equipo: [Ranura: Objeto]) -> [Double] {
        equipo.values.flatMap { o -> [Double] in
            let texto = Lector.normaliza(o.aspecto + " " + o.poderUnico).replacingOccurrences(of: "\n", with: " ")
            return Lector.numeros(#"tolvaneras\s+infligen\s+un\s+([0-9][0-9.,]*)\s*%"#, en: texto)
        }
    }

    /// Daño de una tolvanera. `porcentaje` es el % de daño de arma de cada una.
    static func golpe(_ datos: Datos, porcentaje: Double) -> Double {
        guard porcentaje > 0 else { return 0 }
        // Sin las mejoras que son solo para el golpe de Torbellino.
        var d = datos.aplicar(datos.efectosTodos(conMejoras: false))
        d.habilidad.nombre = "Tolvanera"
        d.habilidad.porcentaje = porcentaje
        d.multiplicadores += bonusAspectos(datos.equipo)
        // Nodo legendario de terremotos y tolvaneras, si está marcado.
        for i in datos.miParagon.tableros.indices {
            guard let plano = datos.planoActual(buildID: nil, indice: i), plano.id == "Paragon_Barb_10" else { continue }
            let activos = datos.marcas(mios: true, buildID: nil, indice: i)
            if plano.nodos.contains(where: { $0.tipo == .legendario && activos.contains($0.id) }) { d.multiplicadores.append(45) }
        }
        return Dano.golpe(d)
    }
}

struct TolvanerasSeccion: View {
    @EnvironmentObject var datos: Datos
    @AppStorage("tolvanera_porcentaje") private var propio = 0.0   // 0 = calcularlo a partir de Torbellino

    @AppStorage("tolvanera_por_segundo") private var porSegundo = 0.0

    private var esTorbellino: Bool { Lector.normaliza(datos.dano.habilidad.nombre).contains("torbellino") }

    var body: some View {
        if datos.clase == .barbaro {
            Section {
                if !esTorbellino {
                    Text("Para ver las tolvaneras, pon «Torbellino» como habilidad en el apartado 2.")
                        .font(.footnote).foregroundStyle(.secondary)
                } else if datos.dano.habilidad.porcentaje <= 0 && propio <= 0 {
                    Text("Falta el % de daño de Torbellino (apartado 2).")
                        .font(.footnote).foregroundStyle(.secondary)
                } else {
                    let porcentaje = propio > 0 ? propio : datos.dano.habilidad.porcentaje * Tolvaneras.proporcion
                    let g = Tolvaneras.golpe(datos, porcentaje: porcentaje)
                    if g > 0 {
                        LabeledContent("Cada tolvanera", value: formato(g.rounded()))
                        LabeledContent("Las 2 de «Tornado»", value: formato((2 * g).rounded()))
                        if porSegundo > 0 {
                            LabeledContent("DPS de tolvaneras", value: formato((g * porSegundo).rounded()))
                        }
                    } else {
                        Text("Faltan datos del arma en la hoja.").font(.footnote).foregroundStyle(.secondary)
                    }
                    let extra = Tolvaneras.bonusAspectos(datos.equipo)
                    Text("Usa un \(formato((porcentaje * 10).rounded() / 10)) % de daño de arma"
                         + (extra.isEmpty ? "." : " y el +\(formato(extra.reduce(0, +))) % de tus aspectos."))
                        .font(.footnote).foregroundStyle(.secondary)
                }
                LabeledContent("% por tolvanera (si lo sabes)") {
                    TextField("auto", value: $propio, format: .number)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                LabeledContent("Tolvaneras por segundo") {
                    TextField("—", value: $porSegundo, format: .number)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
            } header: {
                Text("Tolvaneras")
            } footer: {
                Text("Estimación. En 0 se calcula a partir del % de Torbellino. Las webs no dicen cada cuánto salen: si las cuentas en el juego, ponlo para ver su DPS.")
            }.listRowBackground(Color.clear)
        }
    }
}
