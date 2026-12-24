import SwiftUI

// MARK: Lo que ganas o pierdes de defensa

struct CambioDefensa: Identifiable {
    let nombre: String
    let dif: Double
    var id: String { nombre }
}

enum Defensa {
    private static let stats: [Stat] = [.vida, .armadura, .resTodos, .resFisico, .resFuego, .resFrio, .resRayos,
                                        .resVeneno, .resSombra, .barrera, .fortificacion]

    /// Diferencia entre dos juegos de piezas, sumando los afijos defensivos y la armadura base.
    static func cambios(de a: [Ranura: Objeto], a b: [Ranura: Objeto]) -> [CambioDefensa] {
        func suma(_ eq: [Ranura: Objeto], _ s: Stat) -> Double { eq.values.reduce(0) { $0 + ($1.stats[s] ?? 0) } }
        var r: [CambioDefensa] = []
        // La armadura base solo se compara en las ranuras donde se leyó en las dos piezas.
        var base = 0.0
        for ran in Ranura.allCases {
            if let x = a[ran]?.armaduraBase, let y = b[ran]?.armaduraBase { base += y - x }
        }
        if base != 0 { r.append(CambioDefensa(nombre: "Armadura de la pieza", dif: base)) }
        for s in stats {
            let d = suma(b, s) - suma(a, s)
            if d != 0 { r.append(CambioDefensa(nombre: s.rawValue, dif: d)) }
        }
        return r
    }
}

struct DefensaSeccion: View {
    @EnvironmentObject var datos: Datos
    let antes: [Ranura: Objeto]
    let despues: [Ranura: Objeto]

    var body: some View {
        let cambios = Defensa.cambios(de: antes, a: despues)
        if !cambios.isEmpty {
            Section {
                ForEach(cambios) { c in
                    LabeledContent(c.nombre, value: (c.dif > 0 ? "+" : "−") + formato(abs(c.dif)))
                        .foregroundStyle(c.dif > 0 ? Color.green : Color.red)
                }
                if let total = datos.dano.valores[.vidaMaxima], total > 0,
                   let v = cambios.first(where: { $0.nombre == Stat.vida.rawValue }) {
                    Text("La vida es un \(Dano.porcentaje(v.dif / total * 100)) de la tuya.").font(.footnote)
                }
            } header: {
                Text("Defensa")
            } footer: {
                Text("Solo los números de las piezas. No incluye reducciones de daño de aspectos, habilidades ni conjuntos.")
            }.listRowBackground(Color.clear)
        }
    }
}
