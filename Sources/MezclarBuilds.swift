import SwiftUI

struct MezclarBuilds: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    @State private var elegidas: [UUID] = []

    var body: some View {
        List {
            Section("Toca en orden de preferencia: la primera desempata") {
                ForEach(datos.builds) { b in
                    Button {
                        if let i = elegidas.firstIndex(of: b.id) { elegidas.remove(at: i) } else { elegidas.append(b.id) }
                    } label: {
                        LabeledContent(b.nombre, value: elegidas.firstIndex(of: b.id).map { "\($0 + 1)º" } ?? "")
                    }
                }
            }
            Button("Crear mixta") {
                cerrar()
            }
            .disabled(elegidas.count < 2)
        }
    }
}