import SwiftUI

/// La mecánica única de cada clase (Recursos/mecanicas_clases.json): nombre, introducción y opciones,
/// con los iconos del juego (wow.zamimg.com, se descargan con `Sprites`).
/// El Bárbaro no pasa por aquí: su mecánica es la Pericia con armas, que tiene pantalla propia.
enum MecanicasES {
    struct Parte: Decodable, Identifiable {
        let titulo: String
        let texto: String
        var id: String { titulo }
    }
    struct Opcion: Decodable, Identifiable {
        let nombre: String
        let icono: UInt64?
        let texto: String?
        /// Para el Libro de Muertos: «Mejora 1», «Mejora 2» y «Sacrificio».
        let partes: [Parte]?
        var id: String { nombre }
    }
    struct Grupo: Decodable, Identifiable {
        let nombre: String
        let icono: UInt64?
        let opciones: [Opcion]
        var id: String { nombre }
    }
    struct Mecanica: Decodable {
        let clase: String
        let nombre: String
        let intro: String
        let grupos: [Grupo]
        let opciones: [Opcion]
    }

    private static let lista: [Mecanica] = {
        guard let ruta = Bundle.main.path(forResource: "mecanicas_clases", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)) else { return [] }
        return (try? JSONDecoder().decode([Mecanica].self, from: d)) ?? []
    }()

    static func porClase(_ c: Clase) -> Mecanica? { lista.first { $0.clase == c.rawValue } }
}

/// Pantalla de la mecánica de la clase del perfil (la fila que antes solo existía para el Bárbaro).
struct MecanicaVista: View {
    @EnvironmentObject var datos: Datos
    @ObservedObject private var sprites = Sprites.estado   // redibuja al llegar un icono
    private var m: MecanicasES.Mecanica? { MecanicasES.porClase(datos.clase) }

    var body: some View {
        List {
            if let m {
                Section {
                    Text(m.intro).font(.footnote).foregroundStyle(.secondary)
                } header: { RotuloD4(texto: m.nombre) }.listRowBackground(Color.clear)
                if !m.grupos.isEmpty {
                    ForEach(m.grupos) { g in
                        Section {
                            ForEach(g.opciones) { opcion($0) }
                        } header: {
                            HStack(spacing: 8) {
                                if let i = g.icono, let im = Sprites.imagen("ico_\(i)") {
                                    Image(uiImage: im).resizable().frame(width: 18, height: 18)
                                }
                                Text(g.nombre)
                            }
                        }.listRowBackground(Color.clear)
                    }
                } else if !m.opciones.isEmpty {
                    Section {
                        ForEach(m.opciones) { opcion($0) }
                    }.listRowBackground(Color.clear)
                } else {
                    Section {
                        Text("Esta mecánica todavía no tiene opciones traducidas en la app: de momento solo está su introducción.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }.listRowBackground(Color.clear)
                }
            } else {
                Section {
                    Text("Los textos de la mecánica de \(datos.clase.nombre) aún no están en la app.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle(m?.nombre ?? datos.clase.mecanicaNombre)
    }

    @ViewBuilder private func opcion(_ o: MecanicasES.Opcion) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                if let i = o.icono, let im = Sprites.imagen("ico_\(i)") {
                    Image(uiImage: im).resizable().frame(width: 26, height: 26)
                }
                Text(o.nombre).font(.subheadline.bold())
            }
            if let partes = o.partes, !partes.isEmpty {
                ForEach(partes) { p in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(p.titulo).font(.caption.bold()).foregroundStyle(.orange)
                        Text(p.texto).font(.footnote)
                    }
                }
            } else if let t = o.texto, !t.isEmpty {
                Text(t).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
