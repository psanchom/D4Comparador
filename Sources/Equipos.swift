import SwiftUI

// MARK: Equipos guardados para comparar

struct EquipoGuardado: Codable, Identifiable {
    var id = UUID()
    var nombre: String
    var equipo: [Ranura: Objeto]
}

enum Equipos {
    // Se guardan junto a las demás elecciones: así entran en las copias de seguridad.
    static func lista(_ datos: Datos) -> [EquipoGuardado] {
        let t = Elecciones.leer(datos, "equipos")
        return (try? JSONDecoder().decode([EquipoGuardado].self, from: Data(t.utf8))) ?? []
    }

    static func guardar(_ datos: Datos, _ lista: [EquipoGuardado]) {
        let d = (try? JSONEncoder().encode(lista)) ?? Data()
        Elecciones.guardar(datos, "equipos", lista.isEmpty ? "" : String(decoding: d, as: UTF8.self))
    }
}

struct EquiposVista: View {
    @EnvironmentObject var datos: Datos
    @State private var lista: [EquipoGuardado] = []
    @State private var nombre = ""
    @State private var idA: UUID?       // nil = lo que llevas puesto
    @State private var idB: UUID?
    @State private var porPoner: EquipoGuardado?

    private func equipo(_ id: UUID?) -> [Ranura: Objeto] {
        lista.first { $0.id == id }?.equipo ?? datos.equipo
    }

    private func selector(_ titulo: String, _ sel: Binding<UUID?>) -> some View {
        Picker(titulo, selection: sel) {
            Text("Lo que llevo puesto").tag(UUID?.none)
            ForEach(lista) { e in Text(e.nombre).tag(Optional(e.id)) }
        }
    }

    var body: some View {
        List {
            Section {
                TextField("Nombre (p. ej. Tornado actual)", text: $nombre)
                Button("Guardar lo que llevo puesto", systemImage: "square.and.arrow.down") {
                    let n = nombre.trimmingCharacters(in: .whitespaces)
                    lista.append(EquipoGuardado(nombre: n.isEmpty ? "Equipo \(lista.count + 1)" : n, equipo: datos.equipo))
                    Equipos.guardar(datos, lista)
                    nombre = ""
                }
                .disabled(datos.equipo.isEmpty)
            } header: {
                Text("Guardar equipo")
            } footer: {
                Text("Guarda este, cambia piezas en Objeto y vuelve aquí a compararlos.")
            }.listRowBackground(Color.clear)
            if !lista.isEmpty {
                Section("Comparar") {
                    selector("De", $idA)
                    selector("A", $idB)
                }.listRowBackground(Color.clear)
                comparacion
                Section("Guardados") {
                    ForEach(lista) { e in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(e.nombre).font(.subheadline.bold())
                                Text("\(e.equipo.count) piezas").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Ponérmelo") { porPoner = e }.buttonStyle(.borderless)
                        }
                    }
                    .onDelete { i in
                        lista.remove(atOffsets: i)
                        if !lista.contains(where: { $0.id == idA }) { idA = nil }
                        if !lista.contains(where: { $0.id == idB }) { idB = nil }
                        Equipos.guardar(datos, lista)
                    }
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle("Equipos")
        .onAppear { lista = Equipos.lista(datos) }
        .confirmationDialog("¿Sustituir lo que llevas puesto?", isPresented: Binding(
            get: { porPoner != nil }, set: { if !$0 { porPoner = nil } }), titleVisibility: .visible) {
            Button("Sustituir", role: .destructive) {
                if let e = porPoner { datos.equipo = e.equipo }
                porPoner = nil
            }
        } message: {
            Text("Si no lo has guardado, lo perderás. Después haz foto nueva de la hoja de personaje: sus números son los del equipo anterior.")
        }
    }

    @ViewBuilder private var comparacion: some View {
        let a = equipo(idA)
        let b = equipo(idB)
        if idA != idB {
            Section("Daño") {
                if let c = datos.cambioEquipo(de: a, a: b) {
                    LabeledContent("Golpe", value: Dano.porcentaje(c.golpe))
                        .foregroundStyle(c.golpe >= 0 ? Color.green : Color.red)
                    LabeledContent("DPS", value: Dano.porcentaje(c.dps))
                        .foregroundStyle(c.dps >= 0 ? Color.green : Color.red)
                    ForEach(c.notas, id: \.self) { Text($0).font(.footnote) }
                } else {
                    Text("Faltan datos en Daño (hoja y habilidad).").font(.footnote)
                }
            }.listRowBackground(Color.clear)
            DefensaSeccion(antes: a, despues: b)
            Section("Piezas distintas") {
                ForEach(Ranura.allCases.filter { a[$0]?.texto != b[$0]?.texto || a[$0]?.nombre != b[$0]?.nombre }) { r in
                    VStack(alignment: .leading) {
                        Text(r.rawValue).font(.subheadline.bold())
                        Text("\(a[r]?.nombre ?? "vacío") → \(b[r]?.nombre ?? "vacío")").font(.footnote)
                    }
                }
            }.listRowBackground(Color.clear)
        }
    }
}
