import SwiftUI

// MARK: - Mis 5 tableros: pegar uno a uno, 1 toque selecciona, 2 toques abre

/// Filas de los 5 tableros de «Mi Paragon», pensadas para ir dentro de una `Section` de un `List`.
/// - Botón «Pegar tablero N»: N es el tablero seleccionado o, si no hay, el primero que está vacío.
/// - 1 toque en una fila: la selecciona. 2 toques: abre el tablero.
struct TablerosCinco: View {
    @EnvironmentObject var datos: Datos
    @State private var seleccionado: Int?
    @State private var abierto: Int?

    private func vacio(_ t: Tablero) -> Bool {
        let sinMarcas = (t.activosLista ?? []).isEmpty
        return t.nombre.isEmpty && t.glifoNombreFoto == nil && t.puntos == nil && sinMarcas
    }

    private func resumen(_ t: Tablero) -> String {
        var partes: [String] = []
        if let p = t.puntosEfectivos { partes.append("\(p) \((t.activosLista ?? []).isEmpty ? "puntos" : "nodos marcados")") }
        if let g = t.glifoNombreFoto ?? (t.glifo.isEmpty ? nil : t.glifo) { partes.append("glifo: \(g)") }
        return partes.isEmpty ? "Vacío: ábrelo para elegir el tablero" : partes.joined(separator: " · ")
    }

    @ViewBuilder private func fila(_ i: Int) -> some View {
        let t = datos.miParagon.tableros[safe: i] ?? Tablero()
        let marcado = seleccionado == i
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tablero \(i + 1)" + (t.nombre.isEmpty ? "" : " · \(t.nombre)"))
                    .font(.subheadline.bold())
                    .foregroundColor(marcado ? Color.blue : Color.primary)
                Text(resumen(t)).font(.footnote).foregroundColor(Color.secondary)
            }
            Spacer()
            if marcado { Image(systemName: "checkmark.circle.fill").foregroundColor(Color.blue) }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { seleccionado = i; abierto = i }
        .onTapGesture { seleccionado = (seleccionado == i) ? nil : i }
        .listRowBackground(marcado ? Color.blue.opacity(0.18) : Color.clear)
    }

    var body: some View {
        Group {
            ForEach(0..<5, id: \.self) { i in fila(i) }
            Text("1 toque = selecciona el tablero. 2 toques = lo abre. Dentro eliges el tablero de la lista y añades tus nodos.")
                .font(.footnote).foregroundColor(Color.secondary)
        }
        .navigationDestination(item: $abierto) { i in
            EditarTablero(indice: i, referencia: Tablero()).environmentObject(datos)
        }
    }
}
