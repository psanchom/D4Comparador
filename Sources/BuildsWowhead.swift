import SwiftUI

/// Las builds publicadas en Wowhead, ya traducidas (Recursos/builds_wowhead.json). No hace falta conexión.
/// Solo traen equipo (afijos, aspectos, únicos y engarces); las habilidades y glifos salen en las notas.
struct BuildWowhead: Decodable, Identifiable {
    let id: Int
    let nombre: String
    let clase: String
    let temporada: Int
    let popularidad: Int
    let url: String
    let metas: [String: Meta]
    let avisos: [String]

    static let todas: [BuildWowhead] = {
        guard let u = Bundle.main.url(forResource: "builds_wowhead", withExtension: "json"),
              let d = try? Data(contentsOf: u),
              let lista = try? JSONDecoder().decode([BuildWowhead].self, from: d) else { return [] }
        return lista
    }()

    /// Nombre con el que se guarda (la temporada evita confundir dos versiones de la misma build).
    var titulo: String { nombre.contains("Temporada \(temporada)") ? nombre : "\(nombre) (T\(temporada))" }

    func crear() -> Build {
        var m: [Ranura: Meta] = [:]
        for (clave, meta) in metas {
            if let r = Ranura(rawValue: clave) { m[r] = meta }
        }
        var b = Build(nombre: titulo, metas: m, avisos: avisos + ["Sacada de \(url)"])
        b.clase = Clase(rawValue: clase)
        return b
    }
}

struct BuildsWowheadVista: View {
    @EnvironmentObject var datos: Datos
    let alElegir: (UUID) -> Void
    @State private var clase: Clase = .barbaro
    @State private var buscar = ""
    @State private var soloFavoritas = false
    @AppStorage("build_favoritas") private var favoritasJSON = "[]"

    private var favoritas: Set<Int> {
        let n = (try? JSONDecoder().decode([Int].self, from: Data(favoritasJSON.utf8))) ?? []
        return Set(n)
    }

    private func cambiarFavorita(_ id: Int) {
        var ids = favoritas
        if ids.contains(id) { ids.remove(id) } else { ids.insert(id) }
        favoritasJSON = String(data: (try? JSONEncoder().encode(ids.sorted())) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
    }

    private var lista: [BuildWowhead] {
        let q = buscar.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        return BuildWowhead.todas.filter {
            guard $0.clase == clase.rawValue else { return false }
            if soloFavoritas && !favoritas.contains($0.id) { return false }
            if q.isEmpty { return true }
            let n = $0.nombre.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return n.contains(q)
        }
    }

    var body: some View {
        List {
            Section {
                Picker("Clase", selection: $clase) {
                    // Wowhead no trae builds de todas las clases.
                    ForEach(Clase.allCases.filter { c in BuildWowhead.todas.contains { $0.clase == c.rawValue } }) {
                        Text($0.nombre).tag($0)
                    }
                }
                Toggle("Solo favoritas", isOn: $soloFavoritas)
            } footer: {
                Text("Al tocar una se guarda en tus builds.")
            }.listRowBackground(Color.clear)
            Section {
                ForEach(lista) { w in
                    HStack {
                        Button { elegir(w) } label: {
                            VStack(alignment: .leading) {
                                Text(w.nombre)
                                Text("Temporada \(w.temporada)").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Button {
                            cambiarFavorita(w.id)
                        } label: {
                            Image(systemName: favoritas.contains(w.id) ? "star.fill" : "star")
                                .foregroundStyle(.yellow)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(favoritas.contains(w.id) ? "Quitar de favoritas" : "Añadir a favoritas")
                    }
                }
            }.listRowBackground(Color.clear)
        }
        .searchable(text: $buscar, prompt: "Buscar por habilidad o nombre")
        .fondoD4()
        .navigationTitle("Builds de Wowhead")
    }

    private func elegir(_ w: BuildWowhead) {
        if let ya = datos.builds.first(where: { $0.nombre == w.titulo }) {
            alElegir(ya.id)
            return
        }
        let b = w.crear()
        datos.builds.append(b)
        alElegir(b.id)
    }
}
