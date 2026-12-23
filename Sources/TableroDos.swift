import SwiftUI

extension Datos {
    /// Tablero número `i` de un perfil (yo o una build).
    func tableroDe(_ e: Entidad, _ i: Int) -> Tablero? {
        switch e {
        case .yo: return miParagon.tableros[safe: i]
        case .build(let id): return tableroDeBuild(id, i)
        }
    }

    func marcasDe(_ e: Entidad, _ i: Int) -> Set<Int> { tableroDe(e, i)?.activos ?? [] }

    func planoDe(_ e: Entidad, _ i: Int) -> PlanoTablero? {
        guard let t = tableroDe(e, i) else { return nil }
        if let id = t.planoID, let p = Planos.porID(id) { return p }
        return Planos.buscar(t.nombre, clase: claseDe(entidad: e))
    }
}

/// Dos perfiles (tú y una build, o dos builds) superpuestos en el mismo tablero del juego.
struct TableroDos: View {
    @EnvironmentObject var datos: Datos
    @State var a: Entidad
    @State var b: Entidad
    @State private var indice = 0
    @State private var celda: CGFloat = 26
    @State private var seleccion: Int?

    private var todos: [Entidad] { [.yo] + datos.builds.map { Entidad.build($0.id) } }
    private func nombre(_ e: Entidad) -> String { datos.nombre(e) }

    private var numTableros: Int { max(count(a), count(b)) }
    private func count(_ e: Entidad) -> Int {
        switch e {
        case .yo: return datos.miParagon.tableros.count
        case .build(let id): return datos.builds.first { $0.id == id }?.paragon?.tableros.count ?? 0
        }
    }

    private func idGlifo(_ t: Tablero) -> String? {
        GlifoCalculo.glifo(de: t, clase: datos.clase)?.id
    }
    private var plano: PlanoTablero? { datos.planoDe(a, indice) ?? datos.planoDe(b, indice) }
    /// Tablero cuyo glifo se dibuja: el de A y, si no lleva, el de B.
    private var glifoTab: Tablero? {
        if let t = datos.tableroDe(a, indice), idGlifo(t) != nil { return t }
        if let t = datos.tableroDe(b, indice), idGlifo(t) != nil { return t }
        return nil
    }
    private var ma: Set<Int> { datos.marcasDe(a, indice) }
    private var mb: Set<Int> { datos.marcasDe(b, indice) }

    private func tituloTablero(_ i: Int) -> String {
        let n = datos.tableroDe(a, i)?.nombre ?? datos.tableroDe(b, i)?.nombre ?? ""
        return "\(i + 1) · \(n.isEmpty ? "Tablero" : n)"
    }

    var body: some View {
        List {
            Section {
                Picker("A", selection: $a) { ForEach(todos) { Text(nombre($0)).tag($0) } }
                Picker("B", selection: $b) { ForEach(todos) { Text(nombre($0)).tag($0) } }
                if numTableros > 0 {
                    Picker("Tablero", selection: $indice) {
                        ForEach(0..<numTableros, id: \.self) { Text(tituloTablero($0)).tag($0) }
                    }
                }
                HStack {
                    Image(systemName: "minus.magnifyingglass")
                    Slider(value: $celda, in: 16...48)
                    Image(systemName: "plus.magnifyingglass")
                }
                Text("Verde: lo tienen los dos · Naranja: solo \(nombre(a)) · Rojo: solo \(nombre(b)). Toca una casilla para ver cuál es.")
                    .font(.footnote)
            }.listRowBackground(Color.clear)
            if let p = plano {
                Section {
                    ScrollView([.horizontal, .vertical]) {
                        TableroLienzo(plano: p, build: mb, mio: ma, capa: .comparar, celda: celda,
                                      seleccion: seleccion,
                                      giro: datos.tableroDe(a, indice)?.giro ?? 0,
                                      glifo: glifoTab.flatMap { idGlifo($0) },
                                      radioGlifo: glifoTab.map { GlifoCalculo.radio(nivel: $0.glifoNivel, manual: $0.glifoRadio) } ?? 0) { i in
                            seleccion = p.porIndice[i] == nil ? nil : i
                        }
                        .padding(4)
                    }
                    .frame(height: 430)
                    .background(Color.black.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .listRowBackground(Color.clear)
                if let s = seleccion, let n = p.porIndice[s] {
                    Section("Casilla elegida") {
                        Text(n.tipo.nombre + (n.nombre.isEmpty ? "" : " · " + p.nombreEs(n))).font(.subheadline.bold())
                        Text(estado(s)).font(.footnote)
                    }.listRowBackground(Color.clear)
                }
                resumen(p)
            } else {
                Section {
                    Text("Ese tablero no tiene todavía su plano del juego. Ábrelo desde el Paragon de un perfil y elige cuál es.")
                        .font(.footnote)
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle("Tablero a tablero")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func estado(_ i: Int) -> String {
        switch (ma.contains(i), mb.contains(i)) {
        case (true, true): return "Lo tienen los dos."
        case (true, false): return "Solo \(nombre(a))."
        case (false, true): return "Solo \(nombre(b))."
        default: return "Ninguno lo tiene marcado."
        }
    }

    @ViewBuilder private func resumen(_ p: PlanoTablero) -> some View {
        let ca = p.cuenta(ma), cb = p.cuenta(mb)
        Section("Nodos marcados (\(nombre(a)) / \(nombre(b)))") {
            ForEach([TipoNodo.normal, .magico, .raro, .legendario, .hueco], id: \.rawValue) { t in
                let x = ca[t] ?? 0, y = cb[t] ?? 0
                LabeledContent(t.nombre) {
                    Text("\(x) / \(y)").foregroundStyle(x == 0 && y == 0 ? Color.secondary : (x == y ? Color.green : Color.orange))
                }
            }
            LabeledContent("Total", value: "\(ma.count) / \(mb.count)")
            let soloB = p.nodos.filter { mb.contains($0.id) && !ma.contains($0.id) && !$0.nombre.isEmpty }
            if !soloB.isEmpty {
                Text("Solo \(nombre(b)): " + soloB.map { p.nombreEs($0) }.joined(separator: ", "))
                    .font(.footnote).foregroundStyle(Color.red)
            }
            let soloA = p.nodos.filter { ma.contains($0.id) && !mb.contains($0.id) && !$0.nombre.isEmpty }
            if !soloA.isEmpty {
                Text("Solo \(nombre(a)): " + soloA.map { p.nombreEs($0) }.joined(separator: ", "))
                    .font(.footnote).foregroundStyle(Color.orange)
            }
        }.listRowBackground(Color.clear)
    }
}
