import SwiftUI

struct MetaVista: View {
    @EnvironmentObject var datos: Datos
    let id: UUID
    let ranura: Ranura

    var body: some View {
        Text("MetaVista para \(ranura.rawValue)").font(.headline)
    }
}