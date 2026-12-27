import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

/// Tres formas de dar imágenes: cámara, Fotos (varias a la vez) y Archivos (varias a la vez).
/// Entrega todas las imágenes de una vez en `alElegir`.
struct BotonesImagen: View {
    let alElegir: ([UIImage]) -> Void
    @State private var fotos: [PhotosPickerItem] = []
    @State private var camara = false
    @State private var archivos = false

    private func ficha(_ simbolo: String, _ texto: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: simbolo).font(.title2)
            Text(texto).font(.caption.bold()).multilineTextAlignment(.center)
        }
        .foregroundStyle(Color.orange)
        .frame(maxWidth: .infinity, minHeight: 66)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.orange.opacity(0.14)))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.orange.opacity(0.5), lineWidth: 1))
    }

    var body: some View {
        HStack(spacing: 10) {
            Button { camara = true } label: { ficha("camera.fill", "Hacer foto") }
                .fullScreenCover(isPresented: $camara) {
                    Camara { img in alElegir([img]) }.ignoresSafeArea()
                }
            PhotosPicker(selection: $fotos, maxSelectionCount: 30, matching: .images) {
                ficha("photo.on.rectangle.angled", "Fotos (varias)")
            }
            .onChange(of: fotos) { _, nuevas in
                guard !nuevas.isEmpty else { return }
                Task {
                    var imagenes: [UIImage] = []
                    for n in nuevas {
                        if let d = try? await n.loadTransferable(type: Data.self), let img = UIImage(data: d) {
                            imagenes.append(img)
                        }
                    }
                    fotos = []
                    if !imagenes.isEmpty { alElegir(imagenes) }
                }
            }
            Button { archivos = true } label: { ficha("folder.fill", "Archivos (varios)") }
                .fileImporter(isPresented: $archivos, allowedContentTypes: [.image],
                              allowsMultipleSelection: true) { resultado in
                    guard case .success(let urls) = resultado else { return }
                    let imagenes = urls.compactMap { url -> UIImage? in
                        let permiso = url.startAccessingSecurityScopedResource()
                        defer { if permiso { url.stopAccessingSecurityScopedResource() } }
                        return (try? Data(contentsOf: url)).flatMap { UIImage(data: $0) }
                    }
                    if !imagenes.isEmpty { alElegir(imagenes) }
                }
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
    }
}

/// Hoja para pegar texto copiado de una web.
struct PegarTexto: View {
    let titulo: String
    let alAceptar: (String) -> Void
    @Environment(\.dismiss) private var cerrar
    @State private var texto = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("En la web: seleccionar todo, copiar. Luego pulsa «Pegar».") {
                    Button("Pegar del portapapeles") { texto = UIPasteboard.general.string ?? "" }
                    TextEditor(text: $texto).frame(minHeight: 220)
                }.listRowBackground(Color.clear)
                Section {
                    Button("Aceptar") { alAceptar(texto); cerrar() }
                        .disabled(texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.listRowBackground(Color.clear)
            }
            .fondoD4()
            .navigationTitle(titulo)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } } }
        }
    }
}

// MARK: Traducciones

/// Nombres en inglés (de las webs) → nombre en el juego en español.
/// No hay una lista oficial a mano: se rellena sola cuando corriges un nombre
/// («Recordar») y también se puede editar en Ajustes → Traducciones.
/// Nombres oficiales de rasgos (aspectos) y únicos: inglés → castellano del juego.
/// Salen de `Recursos/nombres_es.json` (datos de Diablo4Companion, licencia MIT).
enum NombresOficiales {
    private struct Raiz: Decodable {
        let aspectos: [String: String]
        let unicos: [String: String]
    }

    private static func clave(_ s: String) -> String {
        Lector.normaliza(s.replacingOccurrences(of: "’", with: "'")).trimmingCharacters(in: .whitespaces)
    }

    private static let tabla: [String: String] = {
        guard let url = Bundle.main.url(forResource: "nombres_es", withExtension: "json"),
              let datos = try? Data(contentsOf: url),
              let r = try? JSONDecoder().decode(Raiz.self, from: datos) else { return [:] }
        var t: [String: String] = [:]
        for (en, es) in r.aspectos { t[clave(en)] = es }
        for (en, es) in r.unicos { t[clave(en)] = es }
        return t
    }()

    static func es(_ ingles: String) -> String? { tabla[clave(ingles)] }

    private static let clavesUnicos: Set<String> = {
        guard let url = Bundle.main.url(forResource: "nombres_es", withExtension: "json"),
              let datos = try? Data(contentsOf: url),
              let r = try? JSONDecoder().decode(Raiz.self, from: datos) else { return [] }
        return Set(r.unicos.flatMap { [clave($0.key), clave($0.value)] })
    }()

    /// True si el nombre (en inglés o en castellano) es el de un único.
    static func esUnico(_ nombre: String) -> Bool { clavesUnicos.contains(clave(nombre)) }
}

enum Traductor {
    private static let clave = "traducciones"

    static var tabla: [String: String] {
        get { (UserDefaults.standard.dictionary(forKey: clave) as? [String: String]) ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: clave) }
    }

    static func es(_ s: String) -> String {
        let k = Lector.normaliza(s).trimmingCharacters(in: .whitespaces)
        if k.isEmpty { return s }
        for (o, d) in tabla where Lector.normaliza(o).trimmingCharacters(in: .whitespaces) == k { return d }
        for (o, d) in Importador.nombres where Lector.normaliza(o) == k { return d }
        if let oficial = NombresOficiales.es(s) { return oficial }
        return s
    }

    static func recordar(_ original: String, _ nuevo: String) {
        let o = original.trimmingCharacters(in: .whitespaces)
        let n = nuevo.trimmingCharacters(in: .whitespaces)
        guard !o.isEmpty, !n.isEmpty, Lector.normaliza(o) != Lector.normaliza(n) else { return }
        var t = tabla
        t[o] = n
        tabla = t
    }
}

struct TraduccionesVista: View {
    @EnvironmentObject var datos: Datos
    @State private var lista: [(String, String)] = []
    @State private var original = ""
    @State private var traduccion = ""
    @State private var aviso = ""

    var body: some View {
        List {
            Section("Añadir o cambiar") {
                TextField("Nombre en inglés (como sale en la web)", text: $original)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField("Nombre en el juego (español)", text: $traduccion)
                Button("Guardar traducción") {
                    Traductor.recordar(original, traduccion)
                    original = ""; traduccion = ""
                    recargar()
                }
                .disabled(original.isEmpty || traduccion.isEmpty)
            }.listRowBackground(Color.clear)
            Section("Guardadas (se aplican al importar y al pulsar el botón)") {
                if lista.isEmpty { Text("Todavía ninguna.").foregroundStyle(.secondary) }
                ForEach(lista, id: \.0) { par in
                    VStack(alignment: .leading) {
                        Text(par.1)
                        Text(par.0).font(.footnote).foregroundStyle(.secondary)
                    }
                    .onTapGesture { original = par.0; traduccion = par.1 }
                }
                .onDelete { posiciones in
                    var t = Traductor.tabla
                    for i in posiciones { t[lista[i].0] = nil }
                    Traductor.tabla = t
                    recargar()
                }
            }.listRowBackground(Color.clear)
            Section {
                Button("Aplicar las traducciones a todo lo guardado") {
                    let n = datos.traducirTodo()
                    aviso = n == 0 ? "No había nada que cambiar." : "Cambiados \(n) nombres."
                }
                if !aviso.isEmpty { Text(aviso).font(.footnote) }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Traducciones")
        .onAppear(perform: recargar)
    }

    private func recargar() {
        lista = Traductor.tabla.sorted { $0.value < $1.value }.map { ($0.key, $0.value) }
    }
}

// MARK: Edición de nodos, glifos y dijes

/// Cambia el nombre y el texto de un nodo/dije ya guardado.
struct EditarNodoHoja: View {
    let original: Nodo
    let alGuardar: (Nodo) -> Void
    var alEliminar: (() -> Void)? = nil
    var conConjunto = false
    var clase: Clase? = nil
    @Environment(\.dismiss) private var cerrar
    @State private var nombre: String
    @State private var texto: String
    @State private var conjunto: String
    @State private var recordar = true

    init(_ n: Nodo, conConjunto: Bool = false, clase: Clase? = nil, alEliminar: (() -> Void)? = nil, alGuardar: @escaping (Nodo) -> Void) {
        original = n
        self.conConjunto = conConjunto
        self.clase = clase
        self.alEliminar = alEliminar
        self.alGuardar = alGuardar
        _nombre = State(initialValue: n.nombre)
        _texto = State(initialValue: n.texto)
        _conjunto = State(initialValue: n.conjunto ?? "")
    }

    /// Conjuntos que se pueden elegir: los de tu clase y los genéricos (más el que ya tuviera el dije guardado).
    private var opcionesConjunto: [ConjuntoTalisman] {
        var l = ConjuntosTalisman.para(clase)
        if !conjunto.isEmpty, !l.contains(where: { $0.nombreEs == conjunto }) {
            if let actual = ConjuntosTalisman.todos.first(where: { $0.nombreEs == conjunto }) ?? ConjuntosTalisman.buscar(conjunto) {
                l.append(actual)
            }
        }
        return l
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nombre y texto") {
                    TextField("Nombre", text: $nombre)
                    TextField("Texto", text: $texto, axis: .vertical)
                }.listRowBackground(Color.clear)
                if conConjunto {
                    Section {
                        Picker("Conjunto", selection: $conjunto) {
                            Text("Automático").tag("")
                            ForEach(opcionesConjunto, id: \.nombreEs) { Text($0.nombreEs).tag($0.nombreEs) }
                            if !conjunto.isEmpty && !opcionesConjunto.contains(where: { $0.nombreEs == conjunto }) {
                                Text(conjunto).tag(conjunto)
                            }
                        }
                    } footer: {
                        Text("Si la lectura no detecta a qué conjunto pertenece el dije, elígelo aquí. Solo salen los conjuntos de tu clase y los genéricos.")
                    }.listRowBackground(Color.clear)
                }
                Section {
                    Toggle("Recordar este nombre como traducción", isOn: $recordar)
                } footer: {
                    Text("Si cambias el nombre inglés por el del juego, la próxima vez que lo importes saldrá ya en español.")
                }.listRowBackground(Color.clear)
                Section {
                    Button("Guardar cambios") {
                        var n = original
                        n.nombre = nombre.trimmingCharacters(in: .whitespaces)
                        n.texto = texto
                        n.conjunto = conjunto.isEmpty ? nil : conjunto
                        if recordar { Traductor.recordar(original.nombre, n.nombre) }
                        alGuardar(n)
                        cerrar()
                    }
                    .disabled(nombre.trimmingCharacters(in: .whitespaces).isEmpty)
                }.listRowBackground(Color.clear)
                if let alEliminar = alEliminar {
                    Section {
                        Button("Eliminar", role: .destructive) {
                            alEliminar()
                            cerrar()
                        }
                    }.listRowBackground(Color.clear)
                }
            }
            .fondoD4()
            .navigationTitle("Editar")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } } }
        }
    }
}

/// Edita un objeto ya guardado en «Mi equipo»: nombre, números, golpe maestro, textos y engarces.
struct EditarObjeto: View {
    @EnvironmentObject var datos: Datos
    let ranura: Ranura

    private var obj: Binding<Objeto> {
        Binding(
            get: { datos.equipo[ranura] ?? Objeto(nombre: "", tipo: "", poder: 0, stats: [:], texto: "") },
            set: { datos.equipo[ranura] = $0 })
    }

    private var rarezaElegida: Binding<String> {
        Binding(
            get: { obj.wrappedValue.rarezaManual ?? "" },
            set: { obj.wrappedValue.rarezaManual = $0.isEmpty ? nil : $0 })
    }

    private func valor(_ s: Stat) -> Binding<Double> {
        Binding(get: { obj.wrappedValue.stats[s] ?? 0 }, set: { obj.wrappedValue.stats[s] = $0 })
    }

    private func engarce(_ i: Int) -> Binding<String> {
        Binding(
            get: { obj.wrappedValue.engarces.indices.contains(i) ? obj.wrappedValue.engarces[i] : "" },
            set: { if obj.wrappedValue.engarces.indices.contains(i) { obj.wrappedValue.engarces[i] = $0 } })
    }

    /// Cambia la lista de afijos y vuelve a calcular las sumas.
    private func cambiarLineas(_ f: (inout [LineaAfijo]) -> Void) {
        var l = obj.wrappedValue.lineas ?? obj.wrappedValue.afijos
        f(&l)
        obj.wrappedValue.lineas = l
        obj.wrappedValue.recalcular()
    }

    private func valorLinea(_ id: UUID) -> Binding<Double> {
        Binding(
            get: { obj.wrappedValue.afijos.first { $0.id == id }?.valor ?? 0 },
            set: { v in cambiarLineas { l in
                if let i = l.firstIndex(where: { $0.id == id }) {
                    l[i].valor = v
                    l[i].valorTexto = nil   // el número escrito a mano manda sobre el de la web
                }
            } })
    }

    private func tipoLinea(_ id: UUID) -> Binding<TipoAfijo> {
        Binding(
            get: { obj.wrappedValue.afijos.first { $0.id == id }?.tipo ?? .normal },
            set: { t in
                cambiarLineas { l in
                    if let i = l.firstIndex(where: { $0.id == id }) {
                        l[i].tipo = t
                        if t.esHerrero && l[i].simbolo == nil { l[i].simbolo = LineaAfijo.simboloPorDefecto(l[i].stat) }
                    }
                }
            })
    }

    private func simboloLinea(_ id: UUID) -> Binding<String> {
        Binding(
            get: { obj.wrappedValue.afijos.first { $0.id == id }?.simbolo ?? "🪓" },
            set: { v in cambiarLineas { l in if let i = l.firstIndex(where: { $0.id == id }) { l[i].simbolo = v } } })
    }

    var body: some View {
        List {
            Section("Objeto") {
                TextField("Nombre", text: obj.nombre)
                TextField("Tipo", text: obj.tipo)
                Picker("Rareza (color del borde y del nombre)", selection: rarezaElegida) {
                    Text("Automática").tag("")
                    ForEach(Rareza.allCases, id: \.rawValue) { r in
                        Text(r.nombre).tag(r.rawValue)
                    }
                }
                LabeledContent("Poder de objeto") {
                    TextField("0", value: obj.poder, format: .number)
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
                LabeledContent("Armadura base") {
                    TextField("—", value: obj.armaduraBase, format: .number)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                LabeledContent("DPS del arma") {
                    TextField("—", value: obj.dps, format: .number)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
            }.listRowBackground(Color.clear)
            Section {
                ForEach(obj.wrappedValue.afijos) { l in
                    VStack(alignment: .leading, spacing: 4) {
                        FilaAfijoColor(linea: l)
                        HStack {
                            if l.esLibre {
                                // Línea de la web: su número es el de la fuente (o «—» si no lo trae).
                                Text(l.valorTexto ?? "—")
                                    .font(.footnote).foregroundStyle(.secondary)
                                    .frame(maxWidth: 110, alignment: .trailing)
                            } else {
                                TextField("0", value: valorLinea(l.id), format: .number)
                                    .keyboardType(.decimalPad).textFieldStyle(.roundedBorder).frame(maxWidth: 110)
                            }
                            Picker("Tipo", selection: tipoLinea(l.id)) {
                                ForEach(TipoAfijo.allCases) { Text($0.rawValue).tag($0) }
                            }
                            .pickerStyle(.menu)
                            if l.tipo.esHerrero {
                                Picker("Dibujo", selection: simboloLinea(l.id)) {
                                    ForEach(["🛡️", "🪓", "⚔️"], id: \.self) { Text($0).tag($0) }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Quitar", role: .destructive) { cambiarLineas { $0.removeAll { $0.id == l.id } } }
                    }
                }
                Menu("Añadir afijo") {
                    ForEach(Stat.allCases) { s in
                        Button(s.rawValue) { cambiarLineas { $0.append(LineaAfijo(stat: s, valor: 0)) } }
                    }
                }
            } header: {
                Text("Afijos")
            } footer: {
                Text("Si un afijo sale dos veces, añádelo otra vez: salen las dos líneas. Naranja = golpe maestro · amarillo = lo añadió el herrero (con su dibujo) · naranja oscuro = del herrero con golpe maestro. Normalmente hay 4 afijos; el quinto es del herrero. Los que vienen de una web salen con su nombre y su número tal cual los da la fuente.")
            }.listRowBackground(Color.clear)
            Section("Poderes") {
                TextField("Aspecto imprimido", text: obj.aspecto, axis: .vertical)
                TextField("Poder único", text: obj.poderUnico, axis: .vertical)
            }.listRowBackground(Color.clear)
            Section {
                LabeledContent("Daño extra siempre activo (%)") {
                    TextField("—", value: obj.multPoder, format: .number)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                let cands = LectorHabilidad.candidatas(obj.wrappedValue.aspecto + " " + obj.wrappedValue.poderUnico, espanol: true)
                ForEach(cands) { c in
                    Button {
                        obj.wrappedValue.multPoder = c.valor
                    } label: {
                        Text("Usar \(formato(c.valor)) %  ·  …\(c.texto)…").font(.footnote).lineLimit(3)
                    }
                }
            } header: {
                Text("Número del aspecto o poder único")
            } footer: {
                Text("Pon aquí el % de daño que da de forma permanente (por ejemplo, un «+30 % de daño»). Si solo se activa en ciertas situaciones, déjalo vacío. Se usa en «Qué aporta cada pieza» y al compararla con otra.")
            }.listRowBackground(Color.clear)
            Section("Engarces") {
                ForEach(obj.wrappedValue.engarces.indices, id: \.self) { i in
                    HStack(spacing: 8) {
                        IconoEngarce(texto: engarce(i).wrappedValue, lado: 26)
                        TextField("Engarce", text: engarce(i), axis: .vertical)
                    }
                }
                .onDelete { obj.wrappedValue.engarces.remove(atOffsets: $0) }
                NavigationLink("Elegir gema o runa") {
                    GemasVista(ranura: ranura, alElegir: { obj.wrappedValue.engarces.append($0.engarce(en: ranura, conEfecto: true)) }).environmentObject(datos)
                }
                Button("Escribir engarce a mano") { obj.wrappedValue.engarces.append("") }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle(obj.wrappedValue.nombre.isEmpty ? ranura.rawValue : obj.wrappedValue.nombre)
        .onAppear {
            // Las piezas guardadas antes de esta versión pasan a tener sus afijos línea a línea.
            if obj.wrappedValue.lineas == nil && !obj.wrappedValue.stats.isEmpty {
                obj.wrappedValue.lineas = obj.wrappedValue.afijos
            }
        }
        .toolbar { EditButton() }
    }
}

/// Edita el tablero de una build: nombre, glifo, nivel del glifo y atributos.
struct EditarTableroBuild: View {
    @EnvironmentObject var datos: Datos
    let buildID: UUID
    let indice: Int

    private func enlace<T>(_ ruta: WritableKeyPath<Tablero, T>, _ defecto: T) -> Binding<T> {
        Binding(
            get: {
                datos.builds.first { $0.id == buildID }?.paragon?.tableros[safe: indice]?[keyPath: ruta] ?? defecto
            },
            set: { nuevo in
                if let i = datos.builds.firstIndex(where: { $0.id == buildID }),
                   datos.builds[i].paragon?.tableros.indices.contains(indice) == true {
                    datos.builds[i].paragon?.tableros[indice][keyPath: ruta] = nuevo
                }
            })
    }

    var body: some View {
        List {
            Section("Tablero de la build") {
                TextField("Nombre", text: enlace(\.nombre, ""))
                TextField("Glifo", text: enlace(\.glifo, ""))
                LabeledContent("Nivel del glifo") {
                    TextField("—", value: enlace(\.glifoNivel, nil), format: .number)
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
            }.listRowBackground(Color.clear)
            Section("Atributos que suma") {
                ForEach(Tablero.atributos) { a in
                    LabeledContent(a.nombre) {
                        TextField("—", value: enlace(a.ruta, nil), format: .number)
                            .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                    }
                }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Editar tablero \(indice + 1)")
    }
}

extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}


/// Varias fotos de un mismo objeto (cuando no cabe todo en una): se preparan sin guardar nada
/// y se leen juntas como un solo objeto.
struct FotosDeUnObjeto: View {
    let alLeer: (Objeto) -> Void
    @State private var fotos: [UIImage] = []
    @State private var estado = ""

    var body: some View {
        BotonesImagen { imgs in
            fotos += imgs
            estado = ""
        }
        if !fotos.isEmpty {
            Text("\(fotos.count) foto(s) preparadas. No se guarda nada hasta que lo confirmes; puedes añadir más.")
                .font(.footnote)
            Button("Leer \(fotos.count) foto(s) como un solo objeto") { Task { await leer() } }
            Button("Vaciar las fotos", role: .destructive) { fotos = [] }
        }
        if !estado.isEmpty { Text(estado).font(.footnote).foregroundStyle(.secondary) }
    }

    @MainActor private func leer() async {
        estado = "Leyendo…"
        var tandas: [[Linea]] = []
        for f in fotos {
            if let l = try? await Lector.leer(f) { tandas.append(l) }
        }
        guard let o = Lector.interpretar(Lector.combinar(tandas)) else {
            estado = "No encuentro «poder de objeto» en las fotos. Añade otra donde salga la cabecera."
            return
        }
        estado = ""
        fotos = []
        alLeer(o)
    }
}
