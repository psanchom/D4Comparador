import SwiftUI

/// Gemas (desde «sin defectos», las que traen números) y runas, sacadas de Wowhead (Recursos/gemas_runas.json).
/// De las runas no hay efecto en los datos: solo nombre y tipo.
struct GemaRuna: Decodable, Identifiable {
    let id: Int
    let nombre: String
    let clase: String           // «Gema», «Runa de ritual» o «Runa de invocación»
    let arma: String?
    let armadura: String?
    let joyeria: String?

    var esGema: Bool { clase == "Gema" }

    static let todas: [GemaRuna] = {
        guard let u = Bundle.main.url(forResource: "gemas_runas", withExtension: "json"),
              let d = try? Data(contentsOf: u),
              let lista = try? JSONDecoder().decode([GemaRuna].self, from: d) else { return [] }
        return lista
    }()

    /// Lo que da la gema en la pieza de esa ranura.
    func efecto(en r: Ranura) -> String? {
        switch r {
        case .yelmo, .peto, .guantes, .pantalones, .botas: return armadura
        case .amuleto, .anillo1, .anillo2: return joyeria
        case .contundente2M, .cortante2M, .manoDerecha, .manoIzquierda, .distancia: return arma
        }
    }

    /// Texto que se guarda como engarce. En una pieza tuya, el efecto (así suma en las comparaciones, como al leer
    /// una foto); en lo que pide una build, el nombre.
    func engarce(en r: Ranura, conEfecto: Bool) -> String {
        if !esGema { return "Runa \(nombre)" }
        return (conEfecto ? efecto(en: r) : nil) ?? nombre
    }

    var iconoTexto: String { esGema ? nombre : "Runa \(nombre)" }
}

/// Lista de gemas y runas. Con `alElegir` sirve para engarzar; sin él, solo para consultar.
struct GemasVista: View {
    var ranura: Ranura?
    var alElegir: ((GemaRuna) -> Void)?
    @Environment(\.dismiss) private var cerrar
    @State private var tipo = "Gema"
    @State private var buscar = ""

    private var lista: [GemaRuna] {
        GemaRuna.todas.filter {
            $0.clase == tipo && (buscar.isEmpty || Lector.normaliza($0.nombre).contains(Lector.normaliza(buscar)))
        }
    }

    var body: some View {
        List {
            Section {
                if alElegir != nil {
                    Picker("Tipo", selection: $tipo) {
                        Text("Gemas").tag("Gema")
                        Text("Ritual").tag("Runa de ritual")
                        Text("Invocación").tag("Runa de invocación")
                    }
                    .pickerStyle(.segmented)
                }
            }.listRowBackground(Color.clear)
            Section {
                ForEach(lista) { g in
                    if let alElegir {
                        Button {
                            alElegir(g)
                            cerrar()
                        } label: { fila(g) }
                    } else {
                        fila(g)
                    }
                }
            }.listRowBackground(Color.clear)
        }
        .searchable(text: $buscar, prompt: "Buscar por nombre")
        .fondoD4()
        .navigationTitle(alElegir == nil ? "Gemas" : "Gemas y runas")
    }

    private func fila(_ g: GemaRuna) -> some View {
        HStack(alignment: .top, spacing: 10) {
            IconoEngarce(texto: g.iconoTexto, lado: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(g.nombre).font(.subheadline.bold())
                if let ranura, let e = g.efecto(en: ranura) {
                    Text(e).font(.caption).foregroundStyle(.secondary)
                } else if g.esGema {
                    Group {
                        Text("Arma: \(g.arma ?? "")")
                        Text("Armadura: \(g.armadura ?? "")")
                        Text("Joyería: \(g.joyeria ?? "")")
                    }
                    .font(.caption).foregroundStyle(.secondary)
                } else if let r = Runas.info(g.nombre, ritual: g.clase == "Runa de ritual") {
                    Text(r.texto).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
