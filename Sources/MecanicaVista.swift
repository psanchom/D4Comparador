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
    /// Efecto pasivo de un encantamiento del Hechicero (habilidad + texto oficial en español).
    struct Efecto: Decodable, Identifiable {
        let habilidad: String
        let texto: String
        var id: String { habilidad }
    }
    struct Mecanica: Decodable {
        let clase: String
        let nombre: String
        let intro: String
        let grupos: [Grupo]
        let opciones: [Opcion]
        let efectos: [Efecto]?
    }

    private static let lista: [Mecanica] = {
        guard let ruta = Bundle.main.path(forResource: "mecanicas_clases", ofType: "json"),
              let d = try? Data(contentsOf: URL(fileURLWithPath: ruta)) else { return [] }
        return (try? JSONDecoder().decode([Mecanica].self, from: d)) ?? []
    }()

    static func porClase(_ c: Clase) -> Mecanica? { lista.first { $0.clase == c.rawValue } }
}

/// Pantalla de la mecánica de la clase del perfil: se elige y queda guardado.
struct MecanicaVista: View {
    @EnvironmentObject var datos: Datos
    @ObservedObject private var sprites = Sprites.estado   // redibuja al llegar un icono
    @State private var elegido: [String: String] = [:]     // copia en memoria de lo guardado
    private var m: MecanicasES.Mecanica? { MecanicasES.porClase(datos.clase) }

    private func valor(_ hueco: String) -> String { elegido[hueco] ?? Elecciones.leer(datos, hueco) }

    private func fijar(_ hueco: String, _ v: String) {
        elegido[hueco] = v
        Elecciones.guardar(datos, hueco, v)
    }

    /// Botón que marca o desmarca una opción en un hueco.
    private func boton(_ titulo: String, hueco: String, v: String) -> some View {
        let si = valor(hueco) == v
        return Button {
            fijar(hueco, si ? "" : v)
        } label: {
            Label(titulo, systemImage: si ? "checkmark.circle.fill" : "circle")
                .font(.footnote.bold())
                .foregroundStyle(si ? Color.green : Color.secondary)
        }
        .buttonStyle(.borderless)
    }

    var body: some View {
        List {
            if let m {
                Section {
                    Text(m.intro).font(.footnote).foregroundStyle(.secondary)
                    Text("Tu elección se guarda en este personaje. Lo que multiplica el daño se ve en Daño → En combate.")
                        .font(.footnote).foregroundStyle(.secondary)
                } header: { RotuloD4(texto: m.nombre) }.listRowBackground(Color.clear)
                switch datos.clase {
                case .druida: druida(m)
                case .nigromante: nigromante(m)
                case .hechicero: hechicero(m)
                case .brujo: brujo
                case .espiritista: espiritista(m)
                default: unaSola(m)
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
        .onAppear { elegido = [:] }
    }

    /// Pícaro y Paladín: una sola opción.
    private func unaSola(_ m: MecanicasES.Mecanica) -> some View {
        Section {
            ForEach(m.opciones) { o in
                VStack(alignment: .leading, spacing: 6) {
                    opcion(o)
                    boton("Elegir", hueco: "eleccion", v: o.nombre)
                }
            }
        }.listRowBackground(Color.clear)
    }

    private func espiritista(_ m: MecanicasES.Mecanica) -> some View {
        Section {
            ForEach(m.opciones) { o in
                VStack(alignment: .leading, spacing: 6) {
                    opcion(o)
                    HStack(spacing: 24) {
                        boton("Principal", hueco: "principal", v: o.nombre)
                        boton("Secundario", hueco: "secundario", v: o.nombre)
                    }
                }
            }
        }.listRowBackground(Color.clear)
    }

    /// Un favor por animal y uno adicional de cualquiera (distinto de los ya elegidos).
    @ViewBuilder private func druida(_ m: MecanicasES.Mecanica) -> some View {
        ForEach(m.grupos) { g in
            Section {
                ForEach(g.opciones) { o in
                    VStack(alignment: .leading, spacing: 6) {
                        opcion(o)
                        HStack(spacing: 24) {
                            if valor("extra") != o.nombre { boton("Favor", hueco: g.nombre, v: o.nombre) }
                            if valor(g.nombre) != o.nombre { boton("Adicional", hueco: "extra", v: o.nombre) }
                        }
                    }
                }
            } header: { cabecera(g) }.listRowBackground(Color.clear)
        }
    }

    /// Por cada tipo de esbirro: una variante con una de sus dos mejoras, o su sacrificio.
    @ViewBuilder private func nigromante(_ m: MecanicasES.Mecanica) -> some View {
        ForEach(m.grupos) { g in
            Section {
                ForEach(g.opciones) { o in
                    VStack(alignment: .leading, spacing: 6) {
                        opcion(o)
                        HStack(spacing: 16) {
                            ForEach(o.partes ?? []) { p in
                                boton(p.titulo, hueco: g.nombre, v: o.nombre + "#" + p.titulo)
                            }
                        }
                    }
                }
            } header: { cabecera(g) }.listRowBackground(Color.clear)
        }
    }

    private var encantables: [String] {
        CatalogoHabilidades.todas(de: .hechicero).filter { $0.categoria != "Definitiva" }.map { $0.nombre }
    }

    @ViewBuilder private func hechicero(_ m: MecanicasES.Mecanica) -> some View {
        Section {
            ForEach(["enc1", "enc2"], id: \.self) { hueco in
                VStack(alignment: .leading, spacing: 6) {
                    Picker(hueco == "enc1" ? "Encantamiento 1" : "Encantamiento 2 (nivel 30)",
                           selection: Binding(get: { valor(hueco) }, set: { fijar(hueco, $0) })) {
                        Text("Sin elegir").tag("")
                        ForEach(encantables.filter { $0 != valor(hueco == "enc1" ? "enc2" : "enc1") }, id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    if let e = m.efectos?.first(where: { $0.habilidad == valor(hueco) }) {
                        Text(e.texto).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
        }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var brujo: some View {
        ForEach(Esquirla.todas) { e in
            Section("\(e.nombre) · \(e.demonio)") {
                VStack(alignment: .leading, spacing: 6) {
                    Text(e.texto).font(.footnote)
                    boton("Usar esta esquirla", hueco: "esquirla", v: e.nombre)
                }
                ForEach(e.fragmentos) { f in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(f.nombre).font(.subheadline.bold())
                        Text(f.texto).font(.footnote).foregroundStyle(.secondary)
                        boton("Elegir fragmento", hueco: e.nombre, v: f.nombre)
                    }
                }
            }.listRowBackground(Color.clear)
        }
    }

    private func cabecera(_ g: MecanicasES.Grupo) -> some View {
        HStack(spacing: 8) {
            if let i = g.icono, let im = Sprites.imagen("ico_\(i)") {
                Image(uiImage: im).resizable().frame(width: 18, height: 18)
            }
            Text(g.nombre)
        }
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
