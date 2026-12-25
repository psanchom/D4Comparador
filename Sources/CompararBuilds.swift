import SwiftUI

struct CompararBuilds: View {
    @EnvironmentObject var datos: Datos
    @State private var a = 0
    @State private var b = 1

    var body: some View {
        List {
            Picker("Build A", selection: $a) { Text("Build \(a)").tag(0) }
            Picker("Build B", selection: $b) { Text("Build \(b)").tag(1) }
        }
    }
}