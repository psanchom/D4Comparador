import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

enum HojaNueva: String, Identifiable {
    case nodo, glifo
    var id: String { rawValue }
}

enum Estado {
    case igual, distinto, falta, sinDatos
    var color: Color {
        switch self {
        case .igual: return Color.green
        case .distinto: return Color.orange
        case .falta: return Color.red
        case .sinDatos: return Color.secondary
        }
    }
}

/// Verde: igual. Rojo: te falta. Naranja: distinto (te sobra o llevas otro). Gris: sin datos tuyos.
enum CompararParagon {
    static func atributo(build: Int?, mio: Int?) -> Estado {
        guard let b = build, let m = mio else { return .sinDatos }
        if m == b { return .igual }
        return m < b ? .falta : .distinto
    }

    static func glifo(build: Tablero, mio: Tablero?) -> Estado {
        guard let m = mio else { return .falta }
        // Si los dos tienen el nombre leído de una foto, se comparan esos nombres.
        if m.glifoPuesto == .sinIndicar, let a = build.glifoNombreFoto, let b = m.glifoNombreFoto {
            return Comparador.clave(a) == Comparador.clave(b) ? .igual : .distinto
        }
        switch m.glifoPuesto {
        case .sinIndicar: return .sinDatos
        case .igual: return .igual
        case .otro: return .distinto
        case .ninguno: return .falta
        }
    }

    static func faltantes(build: Tablero, mio: Tablero?) -> [Nodo] {
        let mios = Set((mio?.nodos ?? []).map { Comparador.clave($0.nombre) })
        return build.nodos.filter { !mios.contains(Comparador.clave($0.nombre)) }
    }

    static func tablero(build: Tablero, mio: Tablero?) -> Estado {
        guard let m = mio else { return .falta }
        var estados = [glifo(build: build, mio: m)]
        for a in Tablero.atributos {
            estados.append(atributo(build: build[keyPath: a.ruta], mio: m[keyPath: a.ruta]))
        }
        if build.glifoNivel != nil {
            estados.append(atributo(build: build.glifoNivel, mio: m.glifoNivel))
        }
        if !build.nodos.isEmpty {
            if m.nodos.isEmpty { estados.append(.sinDatos) }
            else { estados.append(faltantes(build: build, mio: m).isEmpty ? .igual : .falta) }
        }
        if estados.contains(.falta) { return .falta }
        if estados.contains(.distinto) { return .distinto }
        if estados.contains(.sinDatos) { return .sinDatos }
        return .igual
    }

    /// Lo que cojea en un tablero, en una línea.
    static func resumen(build: Tablero, mio: Tablero?) -> String {
        guard let m = mio else { return "Sin datos tuyos" }
        var partes: [String] = []
        if m.glifoPuesto == .otro { partes.append("glifo distinto") }
        if m.glifoPuesto == .ninguno { partes.append("sin glifo") }
        for a in Tablero.atributos {
            if let b = build[keyPath: a.ruta], let v = m[keyPath: a.ruta], v != b {
                partes.append("\(a.nombre) \(v > b ? "+" : "−")\(abs(v - b))")
            }
        }
        if !build.nodos.isEmpty && !m.nodos.isEmpty {
            let n = faltantes(build: build, mio: m).count
            if n > 0 { partes.append("faltan \(n) nodos") }
        }
        return partes.joined(separator: " · ")
    }
}

struct ParagonVista: View {
    @EnvironmentObject var datos: Datos
    var buildID: UUID? = nil      // nil = mi Paragon; si no, el de esa build
    @State private var estado = ""
    @State private var pegar = false

    private var actual: Build? { buildID.flatMap { id in datos.builds.first { $0.id == id } } }

    var body: some View {
        
            List {
                if buildID == nil { miParagonSeccion }
                if buildID != nil, let b = actual, let p = b.paragon {
                    puntos(p)
                    Section {
                        NavigationLink { MapaParagon(entidad: .build(b.id)) } label: {
                            Label("Mapa de los tableros de la build", systemImage: "map")
                        }
                    }
                    Section {
                        ForEach(p.tableros.indices, id: \.self) { i in
                            NavigationLink {
                                TableroDetalle(buildID: b.id, indice: i)
                            } label: {
                                fila(p.tableros[i], i)
                            }
                        }
                    } header: {
                        Text("Tableros (se comparan por orden: el 1 con el 1)")
                    }
                    atributosTotales(p)
                    Section {
                        Button("Copiar los nombres de la build a mis tableros") { datos.copiarNombres(de: p) }
                    }
                } else if buildID != nil, let b = actual {
                    Section { Text("Preparando los 5 tableros de «\(b.nombre)»…").font(.footnote) }
                }
            }
            .navigationTitle(buildID == nil ? "Mi Paragon" : "Paragon de la build")
            .onAppear {
                if let id = buildID { datos.asegurarTablerosBuild(id, 5) } else { datos.asegurarTableros(5) }
            }
            .sheet(isPresented: $pegar) {
                PegarTexto(titulo: "Mi Paragon desde web") { texto in
                    if let p = Importador.paragon(texto) {
                        datos.miParagon = p
                        _ = datos.traducirTodo()
                        estado = "Cargados \(p.tableros.count) tableros desde el texto."
                    } else {
                        estado = "No encuentro el paragon en ese texto."
                    }
                }
            }
        
    }

    /// Enlace a un número del paragon de la build que se está comparando (para poder corregirlo).
    private func enlaceBuild(_ p: Paragon, _ ruta: WritableKeyPath<Paragon, Int>) -> Binding<Int> {
        let id = actual?.id
        return Binding(
            get: { datos.builds.first { $0.id == id }?.paragon?[keyPath: ruta] ?? 0 },
            set: { v in
                if let i = datos.builds.firstIndex(where: { $0.id == id }) { datos.builds[i].paragon?[keyPath: ruta] = v }
            })
    }

    @ViewBuilder private var miParagonSeccion: some View {
        Section {
            LabeledContent("Puntos gastados") {
                TextField("0", value: $datos.miParagon.gastados, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Puntos sin gastar") {
                TextField("0", value: $datos.miParagon.restantes, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            ForEach(datos.miParagon.tableros.indices, id: \.self) { i in
                NavigationLink {
                    EditarTablero(indice: i, referencia: referencia(i))
                } label: {
                    let t = datos.miParagon.tableros[i]
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(i + 1) · \(t.nombre.isEmpty ? "Sin nombre" : t.nombre)")
                        Text(resumenMio(t)).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            LabeledContent("Suma de tus tableros", value: "\(datos.miParagon.tableros.compactMap { $0.puntosEfectivos }.reduce(0, +))")
            NavigationLink { MapaParagon(entidad: .yo) } label: {
                Label("Mapa de mis tableros", systemImage: "map")
            }
            if !estado.isEmpty { Text(estado).font(.footnote) }
        } header: {
            Text("Mi Paragon")
        } footer: {
            Text("Son 5 tableros fijos. Toca uno para leerlo con foto o desde una web, corregirlo, girarlo y marcar sus nodos. Se comparan por orden: el 1 con el 1.")
        }
    }

    private func referencia(_ i: Int) -> Tablero {
        guard let t = actual?.paragon?.tableros, t.indices.contains(i) else { return Tablero() }
        return t[i]
    }

    private func resumenMio(_ t: Tablero) -> String {
        var partes: [String] = []
        if let p = t.puntosEfectivos { partes.append("\(p) \((t.activosLista ?? []).isEmpty ? "puntos" : "nodos marcados")") }
        if let g = t.glifoNombreFoto ?? (t.glifo.isEmpty ? nil : t.glifo) { partes.append("glifo: \(g)") }
        if !t.nodos.isEmpty { partes.append("\(t.nodos.count) nodos") }
        return partes.isEmpty ? "Sin datos todavía" : partes.joined(separator: " · ")
    }

    @MainActor private func leerTableros(_ imgs: [UIImage]) async {
        estado = "Leyendo \(imgs.count) imagen(es)…"
        var n = 0
        for img in imgs {
            guard let lineas = try? await Lector.leer(img) else { continue }
            datos.miParagon.tableros.append(LectorParagon.tablero(lineas))
            n += 1
        }
        _ = datos.traducirTodo()
        estado = "Añadidos \(n) tableros. Revisa cada uno: la lectura de un tablero entero es aproximada."
    }

    @ViewBuilder private func puntos(_ p: Paragon) -> some View {
        let sumaMia = datos.miParagon.tableros.compactMap { $0.puntosEfectivos }.reduce(0, +)
        let dif = datos.miParagon.gastados - p.gastados
        Section("Puntos") {
            LabeledContent("Build: gastados") {
                TextField("0", value: enlaceBuild(p, \.gastados), format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Build: sin gastar") {
                TextField("0", value: enlaceBuild(p, \.restantes), format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Build: total", value: "\(p.gastados + p.restantes)")
            LabeledContent("Tus puntos gastados", value: "\(datos.miParagon.gastados)")
            if datos.miParagon.gastados > 0 {
                if dif < 0 {
                    Text("Te faltan \(-dif) para igualar a la build").foregroundStyle(Color.red)
                } else if dif == 0 {
                    Text("Igual que la build").foregroundStyle(Color.green)
                } else {
                    Text("Gastas \(dif) más que la build").foregroundStyle(Color.orange)
                }
            }
            if sumaMia > 0 {
                LabeledContent("Suma de tus tableros", value: "\(sumaMia)")
            }
        }
    }

    @ViewBuilder private func fila(_ t: Tablero, _ i: Int) -> some View {
        let mio = datos.miParagon.tableros.indices.contains(i) ? datos.miParagon.tableros[i] : nil
        let estado = CompararParagon.tablero(build: t, mio: mio)
        let resumen = CompararParagon.resumen(build: t, mio: mio)
        VStack(alignment: .leading, spacing: 2) {
            Text("\(i + 1) · \(t.nombre)").foregroundStyle(estado.color)
            Text(resumen.isEmpty ? "Glifo: \(t.glifo)" : resumen)
                .font(.footnote).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func atributosTotales(_ p: Paragon) -> some View {
        Section("Suma de atributos de los tableros") {
            ForEach(Tablero.atributos) { a in
                let build = p.tableros.compactMap { $0[keyPath: a.ruta] }.reduce(0, +)
                let mios = datos.miParagon.tableros.indices.prefix(p.tableros.count).compactMap { datos.atributoMio($0, a) }
                let completo = !mios.isEmpty
                let mio = Int(mios.reduce(0, +))
                let estado = completo ? CompararParagon.atributo(build: build, mio: mio) : Estado.sinDatos
                LabeledContent(a.nombre, value: completo ? "\(mio) / \(build)" : "— / \(build)")
                    .foregroundStyle(estado.color)
            }
        }
    }
}

struct TableroDetalle: View {
    @EnvironmentObject var datos: Datos
    let buildID: UUID
    let indice: Int
    @Environment(\.dismiss) private var cerrar
    @State private var hoja: HojaNueva?
    @State private var editando: Nodo?
    @State private var pegar = false
    @State private var estadoLectura = ""

    private var build: Tablero {
        if let t = datos.builds.first(where: { $0.id == buildID })?.paragon?.tableros, t.indices.contains(indice) {
            return t[indice]
        }
        return Tablero()
    }

    private func loTengo(_ n: Nodo) -> Bool {
        let c = Comparador.clave(n.nombre)
        return mio?.nodos.contains { Comparador.clave($0.nombre) == c } ?? false
    }

    private var extras: [Nodo] {
        let b = Set(build.nodos.map { Comparador.clave($0.nombre) })
        return (mio?.nodos ?? []).filter { !b.contains(Comparador.clave($0.nombre)) }
    }

    private var mio: Tablero? {
        datos.miParagon.tableros.indices.contains(indice) ? datos.miParagon.tableros[indice] : nil
    }

    var body: some View {
        List {
            Section {
                NavigationLink {
                    TableroExacto(buildID: buildID, indice: indice)
                } label: {
                    EnlaceGrande(simbolo: "square.grid.3x3.fill", titulo: "Ver el tablero exacto",
                                 detalle: "Igual que en el juego: marca nodos y compara")
                }
                .listRowBackground(Color.clear)
            }
            Section("Dibujo: yo frente a la build") {
                TableroDibujo(ref: build, otro: mio, nombreRef: "Build", nombreOtro: datos.miNombre)
            }
            if let plano = datos.planoActual(buildID: buildID, indice: indice),
               !(GuiaNodos.legendario(plano.id)?.texto ?? "").isEmpty {
                Section("Nodo legendario del tablero") {
                    FichaLegendario(tablero: plano.id)
                }
            }
            Section("Glifo") {
                FilaComparada(titulo: "Glifo", build: build.glifo, mio: textoGlifo, estado: CompararParagon.glifo(build: build, mio: mio))
                if let n = build.glifoNombreFoto {
                    Text("En tu juego: \(n)").font(.footnote)
                }
                if let t = build.glifoTextoFoto, !t.isEmpty {
                    Text(t).font(.footnote).foregroundStyle(.secondary)
                }
                if build.glifoNivel != nil {
                    FilaComparada(titulo: "Nivel del glifo",
                                  build: build.glifoNivel.map { "\($0)" } ?? "—",
                                  mio: mio?.glifoNivel.map { "\($0)" } ?? "",
                                  estado: CompararParagon.atributo(build: build.glifoNivel, mio: mio?.glifoNivel))
                }
                Button("Añadir glifo de la build (foto)") { hoja = .glifo }
                NavigationLink("Editar tablero de la build (nombre, glifo, atributos)") {
                    EditarTableroBuild(buildID: buildID, indice: indice)
                }
            }
            Section("Atributos de este tablero") {
                ForEach(Tablero.atributos) { a in
                    let b = build[keyPath: a.ruta]
                    let m = mio?[keyPath: a.ruta]
                    FilaComparada(titulo: a.nombre,
                                  build: b.map { "\($0)" } ?? "—",
                                  mio: textoAtributo(b, m),
                                  estado: CompararParagon.atributo(build: b, mio: m))
                }
            }
            if let p = mio?.puntosEfectivos {
                Section { LabeledContent("Puntos que gastas aquí", value: "\(p)") }
            }
            Section("Nodos de la build") {
                if build.nodos.isEmpty {
                    Text("Aún no hay nodos. Añade los de la build haciendo foto al texto de cada uno.")
                        .font(.footnote)
                }
                ForEach(build.nodos) { n in
                    Button { editando = n } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(n.nombre).foregroundStyle(loTengo(n) ? Color.green : Color.red)
                            if !n.texto.isEmpty { Text(n.texto).font(.footnote).foregroundStyle(.secondary) }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { datos.quitarNodosBuild(buildID: buildID, indice: indice, en: $0) }
                Button("Añadir nodos de la build (fotos)") { hoja = .nodo }
                if !build.nodos.isEmpty { Text("Toca un nodo para corregirlo.").font(.footnote) }
            }
            if !extras.isEmpty {
                Section("Tienes y la build no") {
                    ForEach(extras) { n in Text(n.nombre).foregroundStyle(Color.orange) }
                }
            }
            Section {
                NavigationLink("Editar mi tablero") { EditarTablero(indice: indice, referencia: build) }
            }
            Section {
                Text("Verde: igual · Rojo: te falta · Naranja: distinto o te sobra · Gris: sin datos tuyos")
                    .font(.footnote)
            }
        }
        .navigationTitle(build.nombre)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Guardar") { cerrar() } } }
        .sheet(item: $editando) { n in
            EditarNodoHoja(n) { datos.cambiarNodoBuild($0, buildID: buildID, indice: indice) }
        }
        .sheet(item: $hoja) { h in
            if h == .glifo {
                AnadirNodo(titulo: "Añadir glifo de la build", varios: false) {
                    datos.guardarGlifoBuild($0, buildID: buildID, indice: indice)
                }
            } else {
                AnadirNodo { datos.anadirNodoBuild($0, buildID: buildID, indice: indice) }
            }
        }
    }

    private var textoGlifo: String {
        guard let m = mio else { return "" }
        switch m.glifoPuesto {
        case .sinIndicar: return ""
        case .igual: return build.glifo
        case .otro: return m.glifo.isEmpty ? "Otro" : m.glifo
        case .ninguno: return "Ninguno"
        }
    }

    private func textoAtributo(_ b: Int?, _ m: Int?) -> String {
        guard let m else { return "" }
        guard let b, b != m else { return "\(m)" }
        return "\(m) (\(m > b ? "+" : "−")\(abs(m - b)))"
    }
}

struct FilaComparada: View {
    let titulo: String
    let build: String
    let mio: String
    let estado: Estado

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(titulo).bold()
                Spacer()
                Text(mio.isEmpty ? "—" : mio)
            }
            .foregroundStyle(estado.color)
            Text("Build: \(build)").font(.footnote).foregroundStyle(.secondary)
        }
    }
}

struct EditarTablero: View {
    @EnvironmentObject var datos: Datos
    let indice: Int
    let referencia: Tablero
    @Environment(\.dismiss) private var cerrar
    @State private var hoja: HojaNueva?
    @State private var editando: Nodo?
    @State private var pegar = false
    @State private var estadoLectura = ""

    @MainActor private func leerEsteTablero(_ imgs: [UIImage]) async {
        guard let img = imgs.first else { return }
        estadoLectura = "Leyendo…"
        guard let lineas = try? await Lector.leer(img) else { estadoLectura = "No he podido leer la imagen."; return }
        datos.aplicarLectura(LectorParagon.tablero(lineas), en: indice)
        _ = datos.traducirTodo()
        estadoLectura = "Leído. Revisa el nombre, el glifo y los atributos."
    }

    private var misNodosGlifo: String? {
        datos.miParagon.tableros.indices.contains(indice) ? datos.miParagon.tableros[indice].glifoNombreFoto : nil
    }

    private var misNodos: [Nodo] {
        datos.miParagon.tableros.indices.contains(indice) ? datos.miParagon.tableros[indice].nodos : []
    }

    private var misMarcas: Int {
        datos.miParagon.tableros.indices.contains(indice) ? (datos.miParagon.tableros[indice].activosLista ?? []).count : 0
    }

    /// Calculado con los nodos marcados: lo que suma este tablero según los datos del juego.
    private var calculado: [String: Double] {
        guard misMarcas > 0, let plano = datos.planoActual(buildID: nil, indice: indice) else { return [:] }
        return ParagonCalculo.total(plano: plano, activos: datos.marcas(mios: true, buildID: nil, indice: indice),
                                    tablero: datos.miParagon.tableros[safe: indice])
    }

    /// Resultado del glifo elegido con tus nodos marcados (radio por nivel, puntos, bonus adicional y legendario).
    private var glifoCalc: GlifoResultado? {
        guard datos.miParagon.tableros.indices.contains(indice),
              let plano = datos.planoActual(buildID: nil, indice: indice) else { return nil }
        return GlifoCalculo.evaluar(plano: plano, activos: datos.marcas(mios: true, buildID: nil, indice: indice),
                                    tablero: datos.miParagon.tableros[indice])
    }

    /// Glifo elegido de la lista del juego.
    private var glifoLista: Binding<String> {
        Binding(
            get: {
                guard datos.miParagon.tableros.indices.contains(indice) else { return "" }
                return GlifoCalculo.glifo(de: datos.miParagon.tableros[indice])?.nombre ?? ""
            },
            set: { nuevo in
                guard datos.miParagon.tableros.indices.contains(indice) else { return }
                datos.miParagon.tableros[indice].glifoNombreFoto = nuevo.isEmpty ? nil : nuevo
                datos.miParagon.tableros[indice].glifoValor = nil
            })
    }

    /// Atributos que suman tus nodos marcados dentro del radio del glifo (distancia en casillas, en diamante).
    private var enRadio: [(String, String)] {
        guard let plano = datos.planoActual(buildID: nil, indice: indice),
              let hueco = plano.nodos.first(where: { $0.tipo == .hueco }), misMarcas > 0 else { return [] }
        let r = datos.miParagon.tableros[safe: indice]?.glifoRadio ?? 5
        let activos = datos.marcas(mios: true, buildID: nil, indice: indice)
        var dentro = 0
        var suma: [String: Double] = [:]
        for i in activos {
            guard let n = plano.porIndice[i], abs(n.col - hueco.col) + abs(n.fila - hueco.fila) <= r else { continue }
            dentro += 1
            for (k, v) in ParagonCalculo.efectoNodo(n) where ["Str", "Dex", "Int", "Will"].contains(k) { suma[k, default: 0] += v }
        }
        var filas = [("Nodos marcados en el radio", "\(dentro)")]
        for k in ["Str", "Dex", "Int", "Will"] {
            guard let v = suma[k] else { continue }
            let n = Int(v)
            filas.append(("\(ParagonCalculo.nombres[k] ?? k) en el radio",
                          "\(n) · umbral 25 \(n >= 25 ? "✓" : "✗") · 40 \(n >= 40 ? "✓" : "✗")"))
        }
        return filas
    }

    private func claveAtributo(_ id: String) -> String {
        ["Fuerza": "Str", "Destreza": "Dex", "Inteligencia": "Int", "Voluntad": "Will"][id] ?? id
    }

    private func enlaceTexto(_ ruta: WritableKeyPath<Tablero, String?>) -> Binding<String> {
        Binding(
            get: {
                datos.miParagon.tableros.indices.contains(indice) ? (datos.miParagon.tableros[indice][keyPath: ruta] ?? "") : ""
            },
            set: { nuevo in
                if datos.miParagon.tableros.indices.contains(indice) {
                    datos.miParagon.tableros[indice][keyPath: ruta] = nuevo.isEmpty ? nil : nuevo
                }
            })
    }

    private func enlace<T>(_ ruta: WritableKeyPath<Tablero, T>) -> Binding<T> {
        Binding(
            get: {
                datos.miParagon.tableros.indices.contains(indice)
                    ? datos.miParagon.tableros[indice][keyPath: ruta] : Tablero()[keyPath: ruta]
            },
            set: { nuevo in
                if datos.miParagon.tableros.indices.contains(indice) {
                    datos.miParagon.tableros[indice][keyPath: ruta] = nuevo
                }
            })
    }

    var body: some View {
        List {
            Section("Tablero") {
                TextField("Nombre", text: enlace(\.nombre))
                if misMarcas > 0 {
                    LabeledContent("Puntos (nodos marcados)", value: "\(misMarcas)")
                } else {
                    LabeledContent("Puntos gastados aquí") {
                        TextField("0", value: enlace(\.puntos), format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            Section {
                BotonesImagen { imgs in Task { await leerEsteTablero(imgs) } }
                Button("Pegar texto de una web (D4Builds)") { pegar = true }
                if !estadoLectura.isEmpty { Text(estadoLectura).font(.footnote) }
            } header: {
                Text("Leer este tablero")
            } footer: {
                Text("Con foto (se lee el nombre, el glifo y los atributos) o con el texto de una web. Solo rellena este tablero.")
            }
            Section("Posición") {
                Button {
                    datos.girarMio(indice)
                } label: {
                    Label("Girar el tablero (ahora \(((datos.miParagon.tableros[safe: indice]?.giro ?? 0) % 4) * 90)°)",
                          systemImage: "rotate.right")
                }
                NavigationLink { MapaParagon(entidad: .yo) } label: { Label("Colocar en el mapa", systemImage: "map") }
            }
            Section {
                NavigationLink {
                    TableroExacto(buildID: nil, indice: indice)
                } label: {
                    EnlaceGrande(simbolo: "square.grid.3x3.fill", titulo: "Marcar mis nodos en el tablero",
                                 detalle: "Igual que en el juego")
                }
                .listRowBackground(Color.clear)
            }
            Section("Glifo") {
                Text("La build lleva: \(referencia.glifo)").font(.footnote)
                if misNodosGlifo != nil {
                    TextField("Tu glifo", text: enlaceTexto(\.glifoNombreFoto))
                } else {
                    Picker("Tu glifo", selection: enlace(\.glifoPuesto)) {
                        ForEach(GlifoPuesto.allCases) { Text($0.rawValue).tag($0) }
                    }
                    if datos.miParagon.tableros.indices.contains(indice),
                       datos.miParagon.tableros[indice].glifoPuesto == .otro {
                        TextField("Cuál llevas", text: enlace(\.glifo))
                    }
                }
                LabeledContent("Nivel del glifo") {
                    TextField("0", value: enlace(\.glifoNivel), format: .number)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Radio del glifo (casillas)") {
                    TextField("5", value: enlace(\.glifoRadio), format: .number)
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
                Picker("Glifo (lista del juego)", selection: glifoLista) {
                    Text("Sin elegir").tag("")
                    ForEach(Glifos.todos) { Text($0.nombre).tag($0.nombre) }
                }
                if let r = glifoCalc {
                    ResumenGlifoVista(r: r)
                } else {
                    if enRadio.isEmpty {
                        Text("Elige el glifo y marca nodos de este tablero en el mapa para ver cuántos caen dentro del radio.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(Array(enRadio.enumerated()), id: \.offset) { _, fila in
                        LabeledContent(fila.0, value: fila.1)
                    }
                }
                TextField("Bonificación del glifo", text: enlaceTexto(\.glifoBonus), axis: .vertical)
                TextField("Bono adicional (al cumplir el requisito)", text: enlaceTexto(\.glifoExtra), axis: .vertical)
                Button("Añadir mi glifo con foto") { hoja = .glifo }
            }
            Section("Mis nodos") {
                ForEach(misNodos) { n in
                    Button { editando = n } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(n.nombre)
                            if !n.texto.isEmpty { Text(n.texto).font(.footnote).foregroundStyle(.secondary) }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { datos.quitarNodosMios(indice: indice, en: $0) }
                Button("Añadir nodos con fotos") { hoja = .nodo }
            }
            if !calculado.isEmpty {
                Section {
                    ForEach(calculado.keys.sorted(), id: \.self) { k in
                        LabeledContent(ParagonCalculo.nombres[k] ?? k, value: "+" + formato(calculado[k] ?? 0))
                    }
                } header: {
                    Text("Calculado con tus nodos marcados")
                } footer: {
                    Text("Incluye lo que suman de más los nodos potenciados por tu glifo; sin nodos legendarios. Si no coincide con lo que ves en el juego, corrígelo abajo.")
                }
            }
            Section("Atributos que suma este tablero") {
                ForEach(Tablero.atributos) { a in
                    LabeledContent(a.nombre) {
                        TextField(calculado[claveAtributo(a.id)].map { "\(Int($0)) (calculado)" } ?? "\(referencia[keyPath: a.ruta] ?? 0)",
                                  value: enlace(a.ruta), format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
        }
        .navigationTitle(datos.miParagon.tableros[safe: indice]?.nombre.isEmpty == false
                         ? datos.miParagon.tableros[safe: indice]!.nombre : "Mi tablero \(indice + 1)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Guardar") { cerrar() } } }
        .onAppear { datos.asegurarTableros(indice + 1) }
        .sheet(item: $editando) { n in
            EditarNodoHoja(n) { datos.cambiarNodoMio($0, indice: indice) }
        }
        .sheet(isPresented: $pegar) {
            PegarTexto(titulo: "Este tablero desde una web") { texto in
                if let p = Importador.paragon(texto), let t = p.tableros[safe: indice] ?? p.tableros.first {
                    datos.aplicarLectura(t, en: indice)
                    _ = datos.traducirTodo()
                    estadoLectura = "Cargado desde el texto."
                } else {
                    estadoLectura = "No encuentro el tablero en ese texto."
                }
            }
        }
        .sheet(item: $hoja) { h in
            if h == .glifo {
                AnadirNodo(titulo: "Añadir mi glifo", varios: false) { datos.guardarGlifoMio($0, indice: indice) }
            } else {
                AnadirNodo { datos.anadirNodoMio($0, indice: indice) }
            }
        }
    }
}

/// Fotos del texto de nodos (el que sale en el juego al pasar el ratón): cada imagen es un nodo.
/// Con varias imágenes se guardan todos a la vez y se corrigen después tocándolos.
struct AnadirNodo: View {
    var titulo = "Añadir nodos"
    var varios = true
    var validar: ((Nodo) -> String?)? = nil
    let alGuardar: (Nodo) -> Void
    @Environment(\.dismiss) private var cerrar
    @State private var nombre = ""
    @State private var texto = ""
    @State private var estado = ""
    @State private var aviso = ""
    @State private var guardados = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    BotonesImagen { imgs in Task { await procesar(imgs) } }
                    if !estado.isEmpty { Text(estado).font(.footnote) }
                    if !aviso.isEmpty { Text(aviso).font(.footnote).foregroundStyle(.red) }
                } footer: {
                    Text(varios ? "Puedes elegir todas las imágenes a la vez: cada una se guarda como un nodo. Luego toca cada nodo para corregir nombre y texto."
                                : "Se lee la primera imagen; revisa el nombre y el texto antes de guardar.")
                }
                Section("A mano (o revisar lo leído)") {
                    TextField("Nombre", text: $nombre)
                    TextField("Texto", text: $texto, axis: .vertical)
                }
                Section {
                    Button("Guardar") {
                        let n = Nodo(nombre: Traductor.es(nombre.trimmingCharacters(in: .whitespaces)), texto: texto)
                        if let fallo = validar?(n) {
                            aviso = fallo
                            return
                        }
                        alGuardar(n)
                        guardados += 1
                        aviso = ""
                        estado = "Guardado. Total en esta hoja: \(guardados)."
                        nombre = ""; texto = ""
                    }
                    .disabled(nombre.trimmingCharacters(in: .whitespaces).isEmpty)
                    Button("Terminar") { cerrar() }
                }
            }
            .navigationTitle(titulo)
        }
    }

    @MainActor private func procesar(_ imgs: [UIImage]) async {
        if !varios {
            estado = "Leyendo…"
            aviso = ""
            await rellenar(imgs[0])
            return
        }
        estado = "Leyendo \(imgs.count) imagen(es)…"
        aviso = ""
        var n = 0
        var rechazados: [String] = []
        for img in imgs {
            guard let lineas = try? await Lector.leer(img).filter({ !Lector.esRuido($0.texto) }).sorted(by: { $0.caja.midY > $1.caja.midY }).map({ $0.texto }),
                  !lineas.isEmpty else { continue }
            let f = LectorFicha.leer(lineas)
            let nodo = Nodo(nombre: Traductor.es(f.nombre), texto: f.texto)
            if let fallo = validar?(nodo) {
                rechazados.append(fallo)
                continue
            }
            alGuardar(nodo)
            n += 1
        }
        guardados += n
        var msg = "Guardados \(n) de \(imgs.count) nodos. Ciérrala y toca cada uno para corregirlo."
        if let r = rechazados.first { msg += " Rechazados \(rechazados.count): \(r)" }
        estado = msg
    }

    @MainActor private func rellenar(_ img: UIImage) async {
        do {
            let lineas = try await Lector.leer(img).filter { !Lector.esRuido($0.texto) }.sorted { $0.caja.midY > $1.caja.midY }.map { $0.texto }
            guard !lineas.isEmpty else {
                estado = "No encuentro texto. Repite la foto más cerca."
                return
            }
            let f = LectorFicha.leer(lineas)
            nombre = f.nombre
            texto = f.texto
            estado = "Leído. Revisa el nombre y el texto antes de guardar."
        } catch {
            estado = "Error al leer: \(error.localizedDescription)"
        }
    }
}

/// Lectura aproximada de un tablero de Paragon a partir de una captura.
enum LectorParagon {
    static func tablero(_ lineas: [Linea]) -> Tablero {
        var t = Tablero()
        let orden = lineas.filter { !Lector.esRuido($0.texto) }.sorted { $0.caja.midY > $1.caja.midY }
        t.nombre = Traductor.es(orden.first {
            $0.texto.filter(\.isLetter).count >= 4 && !$0.texto.contains(where: \.isNumber)
        }?.texto ?? "")
        if let g = orden.first(where: { Lector.normaliza($0.texto).contains("glifo") }) {
            t.glifoNombreFoto = Traductor.es(g.texto)
        }
        let todo = Lector.normaliza(orden.map(\.texto).joined(separator: "\n"))
        for a in Tablero.atributos {
            let nombre = Lector.normaliza(a.nombre)
            var total = Lector.numeros(#"\+ ?([0-9]+) (?:de )?"# + nombre, en: todo).reduce(0, +)
            if total == 0 { total = Lector.numeros(nombre + #"[: ]+\+? ?([0-9]+)"#, en: todo).reduce(0, +) }
            if total > 0 { t[keyPath: a.ruta] = Int(total) }
        }
        return t
    }
}
