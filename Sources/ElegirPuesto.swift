import SwiftUI

struct ElegirPuesto: View {
    @EnvironmentObject var datos: Datos
    let ranura: Ranura
    @Environment(\.dismiss) private var cerrar
    @State private var aviso = ""

    var body: some View {
        NavigationView {
            VStack {
                Text("Elige un objeto para \(ranura.rawValue)").font(.headline)
                BotonPersonalizado(titulo: "Leer objeto") {
                    // Placeholder
                }
                if !aviso.isEmpty { Text(aviso).font(.footnote).foregroundStyle(.orange) }
                BotonPersonalizado(titulo: "Guardar") {
                    // Placeholder
                }
            }
            .fondoD4()
            .navigationTitle("Elegir objeto para \(ranura.rawValue)")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } } }
        }
    }
}