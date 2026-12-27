import SwiftUI
import PhotosUI
import WebKit
import UniformTypeIdentifiers

@main
struct D4App: App {
    @StateObject private var datos = Datos()

    init() {
        // Más memoria y disco para guardar los dibujos que se cargan de la web.
        URLCache.shared = URLCache(memoryCapacity: 30_000_000, diskCapacity: 400_000_000)
        BarraTeclado.activar()
        AparienciaD4.activar()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
            FondoD4()
            TabView {
                PerfilesVista().tabItem { Label("Personajes", systemImage: "person.2") }
                BuildsTabVista().tabItem { Label("Builds", systemImage: "list.bullet.rectangle") }
                ComparaVista().tabItem { Label("Comparar", systemImage: "rectangle.split.3x1") }
                CompararVista().tabItem { Label("Objeto", systemImage: "camera") }
            }
            }
            .environmentObject(datos)
            .tint(.orange)
            .preferredColorScheme(.dark)
        }
    }
}

func formato(_ v: Double) -> String { v.formatted(.number.locale(Locale(identifier: "es_ES"))) }

/// Pestaña general de builds: las guardadas por separado de las fuentes disponibles.
struct BuildsTabVista: View {
    @EnvironmentObject var datos: Datos
    @State private var pagina = 0
    @State private var destino: UUID?
    @State private var nuevaConFotos = false
    @State private var desdeEnlace = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Página", selection: $pagina) {
                    Text("Mis builds").tag(0)
                    Text("Wowhead").tag(1)
                    Text("D4Builds").tag(2)
                    Text("Maxroll").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal).padding(.vertical, 8)

                switch pagina {
                case 0:
                    misBuilds
                case 1:
                    BuildsWowheadVista { id in
                        destino = id
                    }
                    .environmentObject(datos)
                case 2:
                    CatalogoWebVista(fuente: "D4Builds.gg")
                        .environmentObject(datos)
                default:
                    CatalogoWebVista(fuente: "Maxroll.gg")
                        .environmentObject(datos)
                }
            }
            .fondoD4()
            .navigationTitle("Builds")
            .navigationDestination(item: $destino) { id in
                BuildDetalle(id: id).environmentObject(datos)
            }
            .navigationDestination(isPresented: $nuevaConFotos) {
                NuevaBuildConFotos { id in
                    nuevaConFotos = false
                    destino = id
                }.environmentObject(datos)
            }
            .navigationDestination(isPresented: $desdeEnlace) {
                BuildVista().environmentObject(datos)
            }
        }
    }

    private var misBuilds: some View {
        List {
            Section {
                Button {
                    destino = datos.crearBuildVacia()
                } label: {
                    Label("Crear build vacía", systemImage: "plus.circle")
                }
                Button { nuevaConFotos = true } label: {
                    Label("Crear build con fotos", systemImage: "camera")
                }
                Button { desdeEnlace = true } label: {
                    Label("Crear desde un enlace", systemImage: "link")
                }
            }.listRowBackground(Color.clear)

            Section("Guardadas") {
                if datos.builds.isEmpty {
                    Text("No hay builds guardadas.").foregroundStyle(.secondary)
                }
                ForEach(datos.builds) { b in
                    Button {
                        destino = b.id
                    } label: {
                        Label(b.nombre, systemImage: "list.bullet.rectangle")
                    }
                }
                .onDelete { datos.builds.remove(atOffsets: $0) }
            }.listRowBackground(Color.clear)

            if datos.builds.count >= 2 {
                Section("Herramientas") {
                    NavigationLink("Comparar dos builds") { CompararBuilds().environmentObject(datos) }
                    NavigationLink("Crear build mixta") { MezclarBuilds().environmentObject(datos) }
                }.listRowBackground(Color.clear)
            }

            Section("Datos") {
                NavigationLink("Mis datos") { DatosVista().environmentObject(datos) }
            }.listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)
    }
}

/// Catálogo de builds externas por fuente: al tocar una abre su página/importador.
struct CatalogoWebVista: View {
    @EnvironmentObject var datos: Datos
    let fuente: String
    @State private var buscando = ""
    @State private var clase: Clase?
    @State private var soloRob2628 = false
    @State private var soloFavoritas = false
    @AppStorage("builds_web_favoritas") private var favoritasJSON = "[]"

    private var favoritas: Set<String> {
        let v = (try? JSONDecoder().decode([String].self, from: Data(favoritasJSON.utf8))) ?? []
        return Set(v)
    }

    private func cambiarFavorita(_ url: String) {
        var ids = favoritas
        if ids.contains(url) { ids.remove(url) } else { ids.insert(url) }
        favoritasJSON = String(data: (try? JSONEncoder().encode(ids.sorted())) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
    }

    private var lista: [(nombre: String, url: String)] {
        let elementos = Self.catalogo.filter { entrada in
            guard entrada.fuente == fuente else { return false }
            if soloFavoritas && !favoritas.contains(entrada.url) { return false }
            if soloRob2628 && entrada.autor != "Rob2628" { return false }
            if let clase {
                let nombre = entrada.nombre.lowercased()
                let esNombre = nombre.contains(clase.rawValue.lowercased())
                let esTraduccion = nombre.contains(clase.nombre.folding(options: .diacriticInsensitive, locale: .current).lowercased())
                if !esNombre && !esTraduccion { return false }
            }
            return true
        }
        let q = buscando.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        return elementos.filter {
            q.isEmpty || $0.nombre.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).contains(q)
        }.map { ($0.nombre, $0.url) }
    }

    private struct Entrada: Identifiable {
        let id: String
        let fuente: String
        let nombre: String
        let url: String
        let autor: String?
    }

    private static let catalogo: [Entrada] = {
        guard let u = Bundle.main.url(forResource: "builds_catalogo", withExtension: "json"),
              let d = try? Data(contentsOf: u),
              let doc = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
              let builds = doc["builds"] as? [[String: Any]] else { return [] }
        return builds.compactMap { b in
            guard let f = b["fuente"] as? String,
                  let n = b["nombre"] as? String,
                  let u = b["url"] as? String else { return nil }
            let autor = b["autor"] as? String
            return Entrada(id: u, fuente: f, nombre: NombreBuild.es(n), url: u, autor: autor)
        }
    }()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Clase", selection: $clase) {
                        Text("Todas").tag(Optional<Clase>.none)
                        ForEach(Clase.allCases) { c in
                            Text(c.nombre).tag(Optional(c))
                        }
                    }
                    Toggle("Solo favoritas", isOn: $soloFavoritas)
                    if fuente == "D4Builds.gg" {
                        Toggle("Solo Rob2628", isOn: $soloRob2628)
                    }
                }.listRowBackground(Color.clear)

                if lista.isEmpty {
                    Section {
                        Text("No hay builds cargadas de esta fuente.").foregroundStyle(.secondary)
                    }.listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(lista, id: \.url) { e in
                            HStack(spacing: 8) {
                                NavigationLink {
                                    BuildDesdeWeb(urlInicial: e.url).environmentObject(datos)
                                } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(e.nombre).lineLimit(2)
                                        if e.url.contains("rob2628") || (fuente == "D4Builds.gg" && soloRob2628) {
                                            Text("Rob2628").font(.caption2).foregroundStyle(.yellow)
                                        }
                                        Text(e.url).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                    }
                                }
                                Spacer()
                                Button {
                                    cambiarFavorita(e.url)
                                } label: {
                                    Image(systemName: favoritas.contains(e.url) ? "star.fill" : "star")
                                        .foregroundStyle(.yellow)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(favoritas.contains(e.url) ? "Quitar de favoritas" : "Añadir a favoritas")
                            }
                        }
                    }.listRowBackground(Color.clear)
                }
            }
            .searchable(text: $buscando, prompt: "Buscar build")
            .fondoD4()
            .navigationTitle(fuente)
        }
    }
}

/// Vista reutilizable para abrir una página externa concreta dentro de la app.
struct BuildDesdeWeb: View {
    @EnvironmentObject var datos: Datos
    let urlInicial: String
    @State private var aviso = ""
    @State private var texto = ""
    @State private var importando = false
    @State private var web: WKWebView

    init(urlInicial: String) {
        self.urlInicial = urlInicial
        _web = State(initialValue: WKWebView())
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Button("Recargar") { if let u = URL(string: urlInicial) { web.load(URLRequest(url: u)) } }
                Button(importando ? "Importando…" : "Crear build") {
                    Task { await crearBuild() }
                }
                .disabled(importando)
                if !texto.isEmpty { ShareLink("Compartir", item: texto) }
            }
            .buttonStyle(.bordered)
            if !aviso.isEmpty {
                Text(aviso)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            NavegadorVista(web: web)
        }
        .padding(.horizontal)
        .fondoD4()
        .navigationTitle("Desde \(CatalogoWebVistaNombre(url: urlInicial))")
        .onAppear { if let u = URL(string: urlInicial) { web.load(URLRequest(url: u)) } }
    }

    /// Lee la página que está viendo el navegador y crea la build con el importador que corresponda.
    @MainActor
    private func crearBuild() async {
        guard !importando else { return }
        importando = true
        aviso = "Importando…"
        defer { importando = false }
        let pagina = await leerPagina(web, "document.documentElement.outerHTML")
        // La dirección que muestra el navegador: puede haber redirigido (guía → planner…).
        aviso = await importarPagina(datos: datos, web: web,
                                     direccion: web.url?.absoluteString ?? urlInicial,
                                     pagina: pagina)
    }
}

/// Crea la build desde la página que el navegador tiene cargada: primero mira si es op.gg, luego si
/// la fuente tiene importador propio (D4Builds, Maxroll) y, si no, sigue con el texto de la página.
@MainActor
func importarPagina(datos: Datos, web: WKWebView, direccion: String, pagina: String) async -> String {
    if ImportadorOPGG.esDeOPGG(pagina) { return datos.importarOPGG(pagina) }
    let r = await ImportadorWeb.importar(url: direccion, html: pagina)
    if let b = r.build {
        var mensaje = datos.importarBuild(b)
        if let avisos = b.avisos, !avisos.isEmpty {
            mensaje += "\n" + avisos.joined(separator: "\n")
        }
        return mensaje
    }
    if r.reconocida {
        return r.error ?? "No he podido leer esa build. Espera a que cargue del todo y repite."
    }
    let cuerpo = await leerPagina(web, "document.body.innerText")
    return cuerpo.isEmpty
        ? "No se pudo leer el contenido de la página. Espera a que cargue del todo."
        : datos.importar(cuerpo)
}

@MainActor
func leerPagina(_ web: WKWebView, _ js: String) async -> String {
    await withCheckedContinuation { cont in
        web.evaluateJavaScript(js) { r, _ in
            cont.resume(returning: r as? String ?? "")
        }
    }
}

private func CatalogoWebVistaNombre(url: String) -> String {
    if url.contains("d4builds.gg") { return "D4Builds" }
    if url.contains("maxroll.gg") { return "Maxroll" }
    return "web"
}

struct CompararVista: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    @State private var cola: [UIImage] = []  // imágenes elegidas que faltan por leer
    @State private var objeto: Objeto? = nil
    @State private var ranura: Ranura = .yelmo
    @State private var estado = ""
    /// Objeto elegido como referencia («puesto»). Si es nil se usa lo guardado en la ranura del objeto nuevo.
    @State private var base: Objeto? = nil
    @State private var baseRanura: Ranura? = nil
    @State private var eligiendo = false

    /// Con lo que se compara el objeto nuevo.
    private func referencia(_ r: Ranura) -> Objeto? { base ?? datos.equipo[r] }

    /// Ranura que viene ya elegida (al pulsar «Comparar» desde la pantalla de Equipo).
    private let inicial: Ranura?
    /// Si se abre como hoja desde la pantalla de Objetos, lleva botón para cerrarla.
    private let comoHoja: Bool
    init(inicial: Ranura? = nil, comoHoja: Bool = false) {
        self.inicial = inicial
        self.comoHoja = comoHoja
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button { eligiendo = true } label: {
                        EnlaceGrande(simbolo: "shield.lefthalf.filled",
                                     titulo: base == nil ? "1. Elegir mi objeto" : "Objeto elegido: \(base!.nombre)",
                                     detalle: base == nil ? "Uno de los que llevas guardados" : "Toca para cambiarlo")
                    }
                    .buttonStyle(.plain)
                    .sheet(isPresented: $eligiendo) {
                        ElegirPuesto { r, o in
                            base = o; baseRanura = r; ranura = r
                            estado = "Ahora haz o elige la foto del objeto que quieres comprobar."
                        }
                        .environmentObject(datos)
                    }
                    if datos.equipo.isEmpty && base == nil {
                        Text("Aún no tienes objetos guardados. Lee uno con foto, y luego pulsa «Usar este como objeto con el que comparar», o usa «Comprobar dos objetos».")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    if base != nil {
                        Button("Quitar el objeto elegido", role: .destructive) {
                            base = nil; baseRanura = nil; objeto = nil; estado = ""
                        }
                        .font(.footnote)
                    }
                } header: {
                    Text("Con qué comparar")
                } footer: {
                    Text(base == nil
                         ? "Elige primero tu objeto y luego haz la foto del otro. Si no eliges ninguno, se compara con lo que tengas guardado en la misma ranura."
                         : "Haz la foto del objeto nuevo y se compara con el elegido.")
                }.listRowBackground(Color.clear)
                Section {
                    BotonesImagen { imgs in
                        guard !imgs.isEmpty else { return }
                        var resto = imgs
                        let primera = resto.removeFirst()
                        cola = resto
                        Task { await procesar(primera) }
                    }
                    if !cola.isEmpty {
                        Button("Siguiente imagen (quedan \(cola.count))", systemImage: "forward") {
                            let img = cola.removeFirst()
                            Task { await procesar(img) }
                        }
                    }
                    if !estado.isEmpty { Text(estado).foregroundStyle(.secondary) }
                }.listRowBackground(Color.clear)
                Section {
                    FotosDeUnObjeto { o in
                        objeto = o
                        estado = colocar(o)
                    }
                } header: {
                    Text("Varias fotos de un mismo objeto")
                } footer: {
                    Text("Para cuando la información no cabe en una foto. No se guarda nada.")
                }.listRowBackground(Color.clear)
                Section {
                    NavigationLink { ComprobarDos() } label: {
                        EnlaceGrande(simbolo: "arrow.left.arrow.right", titulo: "Comprobar dos objetos",
                                     detalle: "Dos fotos, lado a lado. No guarda nada")
                    }
                    .listRowBackground(Color.clear)
                }.listRowBackground(Color.clear)
                if let o = objeto { resultado(o) }
            }
            .fondoD4()
            .navigationTitle("Objeto")
            .toolbar {
                if comoHoja {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cerrar") { cerrar() }
                    }
                }
            }
            .onAppear {
                datos.autoAjustar()
                if base == nil, let r = inicial, let o = datos.equipo[r] {
                    base = o; baseRanura = r; ranura = r
                    estado = "Ahora haz o elige la foto del objeto que quieres comprobar."
                }
            }
        }
    }

    /// Pone en `ranura` la que corresponde al objeto leído y devuelve el aviso para mostrar.
    private func colocar(_ o: Objeto) -> String {
        if let r = Lector.ranura(de: o) {
            ranura = r.adaptada(a: datos.clase)
            return ""
        }
        // Anillos y armas de una mano caben en dos sitios: primero el del objeto elegido, luego el que tenga pieza.
        let posibles = Lector.ranurasPosibles(de: o)
        guard !posibles.isEmpty else { return "Elige la ranura abajo." }
        if let b = baseRanura, posibles.contains(b) {
            ranura = b
        } else {
            ranura = posibles.first { datos.equipo[$0] != nil } ?? posibles[0]
        }
        return "Comparando en \(ranura.rawValue). Puedes cambiar la ranura abajo."
    }

    /// Con un objeto elegido se compara en su ranura, para no contarlo dos veces.
    private var ranuraComparada: Ranura { base == nil ? ranura : (baseRanura ?? ranura) }

    /// Frente a lo puesto o frente al objeto elegido en el paso 1, con gemas y conjuntos.
    private func cambioDano(_ o: Objeto) -> CambioDano? {
        datos.cambioReal(ranura: ranuraComparada, nuevo: o, frente: base)
    }

    private func equipoCon(_ o: Objeto) -> [Ranura: Objeto] {
        var eq = datos.equipo
        eq[ranuraComparada] = o
        return eq
    }

    @ViewBuilder private func resultado(_ o: Objeto) -> some View {
        Section("Leído (comprueba los números)") {
            HStack(spacing: 12) {
                Baldosa(icono: ranura.icono, rareza: o.rareza, tam: 54,
                         url: datos.iconoConocido(o, ranura: ranura), silueta: ranura.silueta, engarces: o.engarces)
                VStack(alignment: .leading, spacing: 2) {
                    Text(o.nombre).bold()
                    Text("\(o.tipo) · \(o.poder)").font(.footnote).foregroundStyle(.secondary)
                }
            }
            FichaObjeto(objeto: o)
            Picker("Ranura", selection: $ranura) {
                ForEach(Ranura.visibles(datos.clase, ocupadas: [ranura])) { Text($0.rawValue).tag($0) }
            }
        }.listRowBackground(Color.clear)
        Section(base == nil ? "Frente a lo que llevas puesto" : "Frente al objeto elegido") {
            if let puesto = referencia(ranura) {
                TablaObjetos(a: puesto, b: o, nombreA: "Puesto", nombreB: "Nuevo", icono: ranura.icono)
                    .listRowBackground(Color.clear)
            } else {
                Text("No tienes nada guardado en \(ranura.rawValue). Elige arriba un objeto con el que comparar, o usa «Comprobar dos objetos».")
                    .font(.footnote)
            }
        }.listRowBackground(Color.clear)
        if referencia(ranura) != nil {
            ForEach(datos.builds) { b in
                if let v = Comparador.comparar(nuevo: o, ranura: ranura, equipo: equipoConReferencia(ranura),
                                               meta: datos.meta(ranura, en: b), clase: datos.clase) {
                    Section("Según \(b.nombre)") {
                        Text(v.titulo).font(.title2.bold())
                            .foregroundStyle(v.titulo == "CÁMBIALO" ? .green : (v.titulo == "DUDOSO" ? .orange : .red))
                        DisclosureGroup("Ganas (\(v.ganas.count))") {
                            ForEach(v.ganas, id: \.self) { Text($0).foregroundStyle(.green) }
                        }
                        DisclosureGroup("Pierdes (\(v.pierdes.count))") {
                            ForEach(v.pierdes, id: \.self) { Text($0).foregroundStyle(.red) }
                        }
                        ForEach(v.notas, id: \.self) { Text($0).font(.footnote) }
                    }.listRowBackground(Color.clear)
                }
            }
        }
        if let c = cambioDano(o) {
            Section("Daño estimado al ponértelo") {
                LabeledContent("Golpe", value: Dano.porcentaje(c.golpe))
                    .foregroundStyle(c.golpe >= 0 ? Color.green : Color.red)
                LabeledContent("DPS", value: Dano.porcentaje(c.dps))
                    .foregroundStyle(c.dps >= 0 ? Color.green : Color.red)
                ForEach(c.notas, id: \.self) { Text($0).font(.footnote) }
            }.listRowBackground(Color.clear)
        }
        if referencia(ranura) != nil {
            DefensaSeccion(antes: equipoConReferencia(ranuraComparada), despues: equipoCon(o))
        }
        Section {
            Button("Usar este como objeto con el que comparar", systemImage: "arrow.uturn.left") {
                base = o; baseRanura = ranura
                objeto = nil
                estado = "Elegido «\(o.nombre)». Haz la foto del otro objeto."
            }
            Button("Guardar como equipado en \(ranura.rawValue)") {
                datos.equipo[ranura] = o
                estado = "Guardado en \(ranura.rawValue)."
                objeto = nil
            }
            Menu("Usar como objetivo de una build") {
                ForEach(datos.builds) { b in
                    Button(b.nombre) {
                        datos.usar(o, en: ranura, build: b.id)
                        estado = "Añadido a \(b.nombre)."
                    }
                }
            }
        }.listRowBackground(Color.clear)
        Section {
            DisclosureGroup("Texto leído") { Text(o.texto).font(.footnote).textSelection(.enabled) }
        }.listRowBackground(Color.clear)
    }

    /// El equipo guardado, con el objeto elegido en lugar del de esa ranura.
    private func equipoConReferencia(_ r: Ranura) -> [Ranura: Objeto] {
        var eq = datos.equipo
        if let b = base { eq[r] = b }
        return eq
    }

    @MainActor private func procesar(_ img: UIImage) async {
        estado = "Leyendo…"
        objeto = nil
        do {
            guard let o = Lector.interpretar(try await Lector.leer(img)) else {
                estado = "No encuentro «poder de objeto». Repite la foto con el recuadro entero."
                return
            }
            objeto = o
            estado = colocar(o)
        } catch {
            estado = "Error al leer: \(error.localizedDescription)"
        }
    }
}

/// Lista de los objetos equipados del personaje para elegir uno con el que comparar (se muestra como hoja).
struct ElegirPuesto: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    let alElegir: (Ranura, Objeto) -> Void

    private var ranuras: [Ranura] {
        Ranura.allCases.filter { datos.equipo[$0] != nil }
    }

    var body: some View {
        NavigationStack {
            List {
                if ranuras.isEmpty {
                    Section {
                        Text("No tienes objetos equipados guardados. Ve a «Mis datos → Equipo», añade una pieza con foto o a mano y vuelve aquí.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }.listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(ranuras, id: \.self) { r in
                            if let o = datos.equipo[r] {
                                Button {
                                    alElegir(r, o)
                                    cerrar()
                                } label: {
                                    HStack(spacing: 12) {
                                        Baldosa(icono: r.icono, rareza: o.rareza,
                                                url: datos.iconoConocido(o, ranura: r),
                                                silueta: r.silueta, engarces: o.engarces)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(o.nombre).font(.subheadline.bold())
                                                .foregroundStyle(o.rareza.color).lineLimit(2)
                                            Text("\(r.rawValue) · \(o.poder) de poder").font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right").font(.caption.bold())
                                            .foregroundStyle(Color.oroD4)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } header: {
                        Text("Toca el objeto equipado que quieres usar como referencia")
                    } footer: {
                        Text("Después harás la foto del objeto nuevo y se comparará contra el que elijas aquí.")
                    }.listRowBackground(Color.clear)
                }
            }
            .fondoD4()
            .navigationTitle("Elegir objeto equipado")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } }
            }
        }
    }
}

struct FichaObjeto: View {
    let objeto: Objeto
    var body: some View {
        ForEach(objeto.afijos) { l in
            FilaAfijoColor(linea: l)
        }
        if let b = objeto.base, !b.isEmpty {
            Text("Base: " + b.joined(separator: " · ") + " · \(objeto.poder) de poder").font(.footnote).foregroundStyle(.secondary)
        }
        if !objeto.aspecto.isEmpty { Text("Imprimido: \(objeto.aspecto)").font(.footnote) }
        if !objeto.poderUnico.isEmpty { Text("Poder: \(objeto.poderUnico)").font(.footnote) }
        ForEach(objeto.conjuntos, id: \.self) { Text("Conjunto: \($0) \(objeto.bonusConjunto)").font(.footnote) }
        ForEach(Array(objeto.engarces.enumerated()), id: \.offset) { e in
            HStack(spacing: 6) {
                IconoEngarce(texto: e.element, lado: 22)
                Text("Engarce: \(e.element)").font(.footnote)
            }
        }
    }
}

/// Añade una pieza a una ranura concreta, con foto o a mano.
struct AnadirEquipo: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    let ranura: Ranura
    @State private var objeto: Objeto?
    @State private var estado = ""

    var body: some View {
        List {
            Section {
                FotosDeUnObjeto { o in objeto = o; estado = "" }
                if !estado.isEmpty { Text(estado).font(.footnote).foregroundStyle(.secondary) }
            } header: {
                Text("Fotos del objeto")
            } footer: {
                Text("Si no cabe todo en una foto, haz varias: se leen juntas y no se guarda nada hasta que pulses Guardar.")
            }.listRowBackground(Color.clear)
            if let o = objeto {
                Section("Leído (comprueba los números)") {
                    Text(o.nombre).bold()
                    FichaObjeto(objeto: o)
                }.listRowBackground(Color.clear)
                Section {
                    Button("Guardar en \(ranura.rawValue)") {
                        datos.equipo[ranura] = o
                        cerrar()
                    }
                }.listRowBackground(Color.clear)
            }
            Section {
                Button("Crear a mano") {
                    datos.equipo[ranura] = Objeto(nombre: ranura.rawValue, tipo: "", poder: 0, stats: [:], texto: "")
                    cerrar()
                }
            } footer: {
                Text("Se crea vacío y lo rellenas con «Editar».")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle(ranura.rawValue)
    }

    @MainActor private func leer(_ img: UIImage) async {
        estado = "Leyendo…"
        objeto = nil
        do {
            guard let o = Lector.interpretar(try await Lector.leer(img)) else {
                estado = "No encuentro «poder de objeto». Repite la foto con el recuadro entero."
                return
            }
            objeto = o
            estado = ""
        } catch {
            estado = "Error al leer: \(error.localizedDescription)"
        }
    }
}

struct EquipoVista: View {
    @EnvironmentObject var datos: Datos

    private var esBuild: Bool { datos.perfilBuild != nil }

    /// Nombre de la build, o el de mi personaje si es el mío.
    private var nombrePerfil: String {
        if let id = datos.perfilBuild,
           let n = datos.padre?.builds.first(where: { $0.id == id })?.nombre,
           !n.trimmingCharacters(in: .whitespaces).isEmpty { return n }
        return datos.miNombre
    }

    var body: some View {
        List {
            if esBuild {
                // Leer varias piezas de la build a la vez con fotos (una foto por pieza).
                EquipoDesdeFotos { piezas in
                    for p in piezas { datos.equipo[p.ranura] = p.objeto }
                }
            }
            Section {
                ForEach(Ranura.visibles(datos.clase, ocupadas: ocupadas)) { r in fila(r) }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Equipo (\(nombrePerfil))")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { NavigationLink("Bonus") { ResumenEquipo().environmentObject(datos) } } }
    }

    /// Ranuras con pieza puesta o con algo que pide la build.
    private var ocupadas: [Ranura] {
        let pide = datos.padre?.builds.first(where: { $0.id == datos.perfilBuild })?.metas ?? [:]
        return Array(datos.equipo.keys) + pide.filter { !$0.value.poder.isEmpty || !$0.value.prioridades.isEmpty }.map { $0.key }
    }

    /// Lo que la build «pide» en esa ranura, frente a mi pieza (la pantalla de siempre de las builds).
    @ViewBuilder private func pideLaBuild(_ r: Ranura) -> some View {
        if let padre = datos.padre, let id = datos.perfilBuild {
            NavigationLink {
                MetaVista(id: id, ranura: r).environmentObject(padre)
            } label: {
                Label("Lo que pide la build frente a mi pieza", systemImage: "list.bullet.rectangle")
            }
        }
    }

    @ViewBuilder private func fila(_ r: Ranura) -> some View {
        if let o = datos.equipo[r] {
            DisclosureGroup {
                FichaObjeto(objeto: o)
                NavigationLink("Editar") { EditarObjeto(ranura: r).environmentObject(datos) }
                pideLaBuild(r)
                Button("Quitar", role: .destructive) { datos.equipo[r] = nil }
            } label: {
                HStack(spacing: 12) {
                    Baldosa(icono: r.icono, rareza: o.rareza, url: datos.iconoConocido(o, ranura: r), silueta: r.silueta, engarces: o.engarces)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NombrePieza.titulo(o.nombre, r)).font(.subheadline.bold()).lineLimit(2).foregroundColor(o.rareza.color)
                        Text(NombrePieza.debajo(o, r)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        } else if esBuild {
            // Una build importada de una web solo trae lo que pide (afijos y poder), no la pieza completa.
            let miBuild = datos.padre?.builds.first(where: { $0.id == datos.perfilBuild })
            let m: Meta? = miBuild?.metas[r]
            let titulo: String = {
                if let n = m?.nombre, !n.isEmpty { return n }
                if let p = m?.poder, !p.isEmpty { return p }
                return r.rawValue
            }()
            DisclosureGroup {
                NavigationLink { AnadirEquipo(ranura: r).environmentObject(datos) } label: {
                    Label("Añadir la pieza con foto", systemImage: "camera")
                }
                pideLaBuild(r)
            } label: {
                HStack(spacing: 12) {
                    Baldosa(icono: r.icono,
                            rareza: m.flatMap { Datos.rarezaBuild($0) },
                            url: m.flatMap { Datos.dibujo($0, ranura: r) }, silueta: r.silueta, engarces: m?.engarces ?? [])
                    VStack(alignment: .leading, spacing: 2) {
                        Text(NombrePieza.titulo(titulo, r)).font(.subheadline.bold()).lineLimit(2)
                            .foregroundColor(m.flatMap { Datos.rarezaBuild($0) }?.color ?? Color.primary)
                        Text(m == nil ? "\(r.rawValue) · vacío" : NombrePieza.subtitulo(m.flatMap { NombrePieza.esRasgo($0.poder) ? $0.poder : nil } ?? titulo, r))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        } else {
            NavigationLink { AnadirEquipo(ranura: r).environmentObject(datos) } label: {
                HStack(spacing: 12) {
                    Baldosa(icono: r.icono, rareza: nil, silueta: r.silueta)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.rawValue).font(.subheadline.bold())
                        Text("Vacío · toca para añadirlo con una foto").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

/// Las filas de «Mi personaje» y «Daño». Son las mismas para mi personaje y para cada build
/// (la build llega con su propio `Datos`, así que todas las pantallas trabajan con sus datos).
struct FilasPerfil: View {
    @EnvironmentObject var datos: Datos
    var body: some View {
        Section("Clase") {
            if datos.perfilBuild == nil {
                // En un personaje la clase es fija: se eligió al crearlo y de ella depende todo lo de abajo.
                HStack {
                    Text("Clase").foregroundStyle(.secondary)
                    Spacer()
                    EmblemaClase(clase: datos.clase, lado: 36)
                    Text(datos.clase.nombre).bold()
                }
                Text("La clase del personaje se eligió al crearlo y no se cambia. Cada personaje tiene su equipo, Paragon, dijes y daño.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                SelectorClase().environmentObject(datos)
            }
        }.listRowBackground(Color.clear)
        Section(datos.perfilBuild == nil ? "Mi personaje" : "Personaje de la build") {
            NavigationLink { ObjetosVista().environmentObject(datos) } label: { Label("Objetos", systemImage: "shield") }
            NavigationLink { EstadisticasVista().environmentObject(datos) } label: { Label("Estadísticas", systemImage: "chart.bar.xaxis") }
            NavigationLink { EquipoVista().environmentObject(datos) } label: { Label("Equipo (lista)", systemImage: "list.bullet") }
            NavigationLink { ParagonVista().environmentObject(datos) } label: { Label("Paragon", systemImage: "square.grid.3x3") }
            NavigationLink { DijesVista().environmentObject(datos) } label: { Label("Sellos y dijes", systemImage: "seal") }
            if datos.clase == .barbaro {
                NavigationLink { SoloConGuia(titulo: "Pericia con armas") { PericiaVista() }.environmentObject(datos) } label: { Label("Pericia con armas", systemImage: "scope") }
            } else {
                NavigationLink { MecanicaVista().environmentObject(datos) } label: { Label(datos.clase.mecanicaNombre, systemImage: datos.clase.mecanicaIcono) }
            }
            NavigationLink {
                ArbolHabilidadesVista().environmentObject(datos)
            } label: { Label("Árbol de habilidades", systemImage: "arrow.triangle.branch") }
        }.listRowBackground(Color.clear)
        Section("Daño") {
            NavigationLink { DanoVista().environmentObject(datos) } label: { Label("Hoja de personaje y daño", systemImage: "flame") }
            NavigationLink { AporteVista().environmentObject(datos) } label: { Label("Qué aporta cada pieza", systemImage: "chart.bar") }
            NavigationLink { MejorasVista().environmentObject(datos) } label: { Label("Qué te conviene mejorar", systemImage: "arrow.up.circle") }
            NavigationLink { SiguienteNodoVista().environmentObject(datos) } label: { Label("Siguiente nodo del Paragon", systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
            NavigationLink { EquiposVista().environmentObject(datos) } label: { Label("Comparar equipos", systemImage: "arrow.left.arrow.right") }
        }.listRowBackground(Color.clear)
    }
}

/// Mi personaje: todo lo mío en un sitio.
struct PerfilYo: View {
    @EnvironmentObject var datos: Datos
    var body: some View {
        List {
            Section {
                TextField("Yo", text: $datos.nombreYo)
            } header: {
                Text("Nombre de mi personaje")
            } footer: {
                Text("Es el nombre que sale en Comparar y en Perfiles. Vacío = «Yo».")
            }.listRowBackground(Color.clear)
            FilasPerfil()
        }
        .fondoD4()
        .navigationTitle(datos.miNombre)
    }
}

struct PerfilesVista: View {
    @EnvironmentObject var datos: Datos
    /// A dónde se navega desde esta pantalla: una build, un personaje o el formulario de personaje nuevo.
    private enum Destino: Hashable {
        case personaje
        case nuevoPersonaje
    }
    @State private var destino: Destino?
    @State private var abiertas: Set<Clase> = []

    var body: some View {
        NavigationStack {
            List {
                    Section {
                        ForEach(Clase.allCases) { c in
                            let lista = datos.personajes.filter { $0.clase == c }
                            if !lista.isEmpty {
                                Button {
                                    withAnimation {
                                        if abiertas.contains(c) { abiertas.remove(c) } else { abiertas.insert(c) }
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: abiertas.contains(c) ? "chevron.down" : "chevron.right")
                                            .font(.caption).foregroundStyle(.secondary)
                                        EmblemaClase(clase: c, lado: 34)
                                        Text(c.nombre).font(.headline)
                                        Spacer()
                                        Text("\(lista.count)").font(.caption).foregroundStyle(.secondary)
                                    }
                                }.listRowBackground(Color.clear)
                                if abiertas.contains(c) {
                                    ForEach(lista) { p in
                                        Button {
                                            datos.seleccionarPersonaje(p.id)
                                            destino = .personaje
                                        } label: {
                                            HStack {
                                                EmblemaClase(clase: c, lado: 28)
                                                Text(p.nombreVisto)
                                                Spacer()
                                                if datos.personajeActivo == p.id {
                                                    Text("en uso").font(.caption).foregroundStyle(.secondary)
                                                }
                                            }
                                        }.listRowBackground(Color.clear)
                                    }
                                    .onDelete { indices in
                                        for i in indices where i < lista.count { datos.borrarPersonaje(lista[i].id) }
                                    }
                                }
                            }
                        }
                        Button { destino = .nuevoPersonaje } label: {
                            Label("Añadir personaje", systemImage: "plus.circle").centradoD4()
                        }.listRowBackground(Color.clear)
                    } header: { RotuloD4(texto: "Tus personajes") } footer: {
                        Text("Desliza un nombre hacia la izquierda para borrarlo. La app no crea personajes por su cuenta.")
                    }.listRowBackground(Color.clear)
                Section("Herramientas") {
                    NavigationLink { GemasVista() } label: { Text("Gemas").centradoD4() }
                        .listRowBackground(Color.clear)
                    NavigationLink { RunasVista() } label: { Text("Runas").centradoD4() }
                        .listRowBackground(Color.clear)
                    NavigationLink { TraduccionesVista() } label: { Text("Traducciones de nombres").centradoD4() }
                        .listRowBackground(Color.clear)
                }.listRowBackground(Color.clear)
            }
            .fondoD4()
            .navigationTitle("Perfiles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { DatosVista() } label: { Label("Mis datos", systemImage: "externaldrive") }
                }
            }
            .navigationDestination(item: $destino) { d in
                switch d {
                case .personaje: PerfilYo()
                case .nuevoPersonaje: NuevoPersonaje()
                }
            }
        }
    }
}

/// Crear un personaje: nombre y clase, que ya no se podrán cambiar después.
struct NuevoPersonaje: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var dismiss
    @State private var nombre = ""
    @State private var clase: Clase = .barbaro

    var body: some View {
        Form {
            Section {
                TextField("Nombre del personaje", text: $nombre)
            } header: {
                Text("Nombre")
            } footer: {
                Text("Vacío = «Personaje 1», «Personaje 2»…")
            }
            Section {
                Picker("Clase", selection: $clase) {
                    ForEach(Clase.allCases) { c in
                        Text(c.nombre).tag(c)
                    }
                }
            } header: {
                Text("Clase")
            } footer: {
                Text("La clase se elige aquí y ya no se cambia: cada personaje tiene el suyo, con su equipo, Paragon, dijes y daño.")
            }
            Section {
                Button("Crear personaje") {
                    datos.crearPersonaje(nombre: nombre, clase: clase)
                    dismiss()
                }
            } footer: {
                Text("El personaje que estabas usando se queda guardado tal y como está; el nuevo empieza vacío.")
            }
        }
        .fondoD4()
        .navigationTitle("Nuevo personaje")
    }
}

/// Crear una build con fotos: primero se hacen las fotos o se eligen los archivos de las piezas,
/// y solo al guardar se crea la build (vacía de todo lo demás) y se abre su menú.
struct NuevaBuildConFotos: View {
    @EnvironmentObject var datos: Datos
    let alCrear: (UUID) -> Void

    private func crear(_ piezas: [PiezaLeida]) {
        var b = Build(nombre: "Build \(datos.builds.count + 1)")
        b.clase = datos.clase
        var eq: [Ranura: Objeto] = [:]
        for p in piezas {
            eq[p.ranura] = p.objeto
            b.metas[p.ranura] = Datos.meta(de: p.objeto)
        }
        b.equipo = eq.isEmpty ? nil : eq
        datos.builds.append(b)
        alCrear(b.id)
    }

    var body: some View {
        List {
            EquipoDesdeFotos { crear($0) }
            Section {
                Button("Crear la build sin fotos") {
                    let id = datos.crearBuildVacia()
                    alCrear(id)
                }
            } footer: {
                Text("Nada se crea hasta que guardes las piezas o pulses este botón. Después te sale el menú de la build.")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Build con fotos")
    }
}

/// Una build, con las mismas opciones que «Yo»: equipo, Paragon, sellos y dijes, pericia y daño.
struct BuildDetalle: View {
    @EnvironmentObject var datos: Datos
    let id: UUID
    @State private var perfil: Datos?     // los datos de la build, con las mismas pantallas que mi personaje

    var body: some View {
        if let i = datos.builds.firstIndex(where: { $0.id == id }) {
            List {
                Section("Nombre") { TextField("Nombre", text: $datos.builds[i].nombre) }.listRowBackground(Color.clear)
                if let perfil {
                    FilasPerfil().environmentObject(perfil)
                }
                if let avisos = datos.builds[i].avisos, !avisos.isEmpty {
                    Section("Notas de la build") {
                        ForEach(avisos, id: \.self) { Text($0).font(.footnote) }
                    }.listRowBackground(Color.clear)
                }
            }
            .fondoD4()
            .navigationTitle(datos.builds[i].nombre)
            .onAppear {
                if perfil?.perfilBuild != id { perfil = Datos(build: id, padre: datos) }
            }
        }
    }
}

/// Valores que tiene el objeto para una estadística: el afijo o, si no, las gemas.
func valores(_ s: Stat, en o: Objeto?) -> [Double] {
    guard let o else { return [] }
    if let v = o.stats[s] { return [v] }
    let patron = #"^[^0-9a-z+]*(?:\+ ?)?"# + s.patron
    return o.engarces.flatMap { Lector.numeros(patron, en: Lector.normaliza($0)) }
}

extension Stat {
    func conUnidad(_ v: Double) -> String {
        switch self {
        case .multCritico, .multVulnerable, .multTodo, .multFisico, .multFuego:
            return "x\(formato(v))%"
        case .probCritico, .danoCritico, .velAtaque, .velMovimiento, .reutilizacion, .costeRecursos,
             .genRecursos, .barrera, .fortificacion:
            return "\(formato(v))%"
        default:
            return "+\(formato(v))"
        }
    }
}

/// Verde si lo tienes (con tu número), rojo si te falta. El color no compara cantidades.
struct FilaAfijo: View {
    let stat: Stat
    let objeto: Objeto?

    var body: some View {
        LabeledContent(stat.rawValue, value: detalle)
            .foregroundStyle(color)
    }
    private var detalle: String {
        if objeto == nil { return "" }
        let v = valores(stat, en: objeto)
        if v.isEmpty { return "Falta" }
        return v.map { stat.conUnidad($0) }.joined(separator: " + ")
    }
    private var color: Color {
        if objeto == nil { return Color.primary }
        return valores(stat, en: objeto).isEmpty ? Color.red : Color.green
    }
}

struct MetaVista: View {
    @EnvironmentObject var datos: Datos
    let id: UUID
    let ranura: Ranura

    private var meta: Binding<Meta> {
        Binding {
            datos.meta(ranura, en: datos.builds.first { $0.id == id })
        } set: { nueva in
            if let i = datos.builds.firstIndex(where: { $0.id == id }) { datos.builds[i].metas[ranura] = nueva }
        }
    }

    /// Número de la build para un afijo (nil = sin dato).
    private func valorBuild(_ s: Stat) -> Binding<Double?> {
        Binding {
            meta.wrappedValue.valores?[s]
        } set: { v in
            var m = meta.wrappedValue
            var d = m.valores ?? [:]
            if let v { d[s] = v } else { d.removeValue(forKey: s) }
            m.valores = d.isEmpty ? nil : d
            meta.wrappedValue = m
        }
    }

    var body: some View {
        let lista = meta.wrappedValue.prioridades
        let mio = datos.equipo[ranura]
        List {
            Section {
                if mio == nil {
                    Text("No tienes ningún objeto guardado en esta ranura.").font(.footnote)
                }
                ForEach(lista) { s in FilaAfijo(stat: s, objeto: mio) }
                .onMove { meta.wrappedValue.prioridades.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { meta.wrappedValue.prioridades.remove(atOffsets: $0) }
            } header: {
                Text(mio.map { "La build pide · \($0.nombre)" } ?? "La build pide")
            }.listRowBackground(Color.clear)
            if let o = mio {
                let sobran = Stat.allCases.filter { o.stats[$0] != nil && !lista.contains($0) }
                if !sobran.isEmpty {
                    Section("Tienes y la build no pide") {
                        ForEach(sobran) { s in
                            LabeledContent(s.rawValue, value: s.conUnidad(o.stats[s]!)).foregroundStyle(.secondary)
                        }
                    }.listRowBackground(Color.clear)
                }
            }
            if !lista.isEmpty {
                Section {
                    ForEach(lista) { s in
                        LabeledContent(s.rawValue) {
                            TextField("—", value: valorBuild(s), format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 120)
                        }
                    }
                } header: {
                    Text("Números de la build")
                } footer: {
                    Text("Salen solos si añades la pieza con foto. Aquí puedes escribirlos o corregirlos para que la comparación los muestre igual que los tuyos. Déjalo vacío si no los sabes.")
                }.listRowBackground(Color.clear)
            }
            if let libres = meta.wrappedValue.afijosLibres, !libres.isEmpty {
                Section {
                    ForEach(libres) { l in
                        HStack(alignment: .firstTextBaseline) {
                            Text(l.nombre ?? l.stat.rawValue).font(.footnote)
                            Spacer(minLength: 12)
                            Text(l.valorTexto ?? "—")
                                .font(.footnote).monospacedDigit()
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                } header: {
                    Text("Afijos que trae la web")
                } footer: {
                    Text("Tal y como los trae la fuente, sin tocar. Si la web no da el número, sale «—». Para que cuadre con tus afijos, escríbelo a mano en «La build pide».")
                }.listRowBackground(Color.clear)
            }
            Section("Aspecto o único que quiero") {
                if let ingles = meta.wrappedValue.poderIngles {
                    Text("En la web: \(NombresOficiales.es(ingles) ?? ingles)")
                }
                if let t = meta.wrappedValue.poderTexto, !t.isEmpty {
                    Text(t).font(.footnote)
                }
                TextField("Nombre o texto", text: meta.poder, axis: .vertical)
                if let o = datos.equipo[ranura], !meta.wrappedValue.poder.isEmpty {
                    let puesto = Comparador.tienePoder(o, meta.wrappedValue.poder)
                    Text(puesto ? "Lo llevas puesto" : "Te falta").foregroundStyle(puesto ? Color.green : Color.red)
                }
            }.listRowBackground(Color.clear)
            Section {
                NavigationLink("Añadir gema o runa a la build") {
                    GemasVista(ranura: ranura, alElegir: { meta.wrappedValue.engarces.append($0.engarce(en: ranura, conEfecto: false)) })
                }
            }.listRowBackground(Color.clear)
            if !meta.wrappedValue.engarces.isEmpty {
                Section("Engarces de la build") {
                    ForEach(Array(meta.wrappedValue.engarces.enumerated()), id: \.offset) { e in
                        HStack(spacing: 8) {
                            IconoEngarce(texto: e.element, lado: 24)
                            Text(e.element)
                        }
                    }
                        .onDelete { meta.wrappedValue.engarces.remove(atOffsets: $0) }
                }.listRowBackground(Color.clear)
            }
            Section("Añadir") {
                ForEach(Stat.allCases.filter { !lista.contains($0) }) { s in
                    Button(s.rawValue) { meta.wrappedValue.prioridades.append(s) }
                }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle(ranura.rawValue)
        .toolbar { EditButton() }
    }
}

struct MezclarBuilds: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    @State private var elegidas: [UUID] = []

    var body: some View {
        List {
            Section("Toca en orden de preferencia: la primera desempata") {
                ForEach(datos.builds) { b in
                    Button {
                        if let i = elegidas.firstIndex(of: b.id) { elegidas.remove(at: i) } else { elegidas.append(b.id) }
                    } label: {
                        LabeledContent(b.nombre, value: elegidas.firstIndex(of: b.id).map { "\($0 + 1)º" } ?? "")
                    }
                }
            }.listRowBackground(Color.clear)
            Button("Crear mixta") {
                datos.mezclar(elegidas.compactMap { id in datos.builds.first { $0.id == id } })
                cerrar()
            }
            .disabled(elegidas.count < 2)
            .listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Build mixta")
    }
}

struct CompararBuilds: View {
    @EnvironmentObject var datos: Datos
    @State private var a = 0
    @State private var b = 1
    private var ranurasComparadas: [Ranura] {
        let dos = [a, b].filter { datos.builds.indices.contains($0) }.map { datos.builds[$0] }
        let propias = dos.flatMap { Ranura.de($0.clase ?? .barbaro) }
        let pedidas = dos.flatMap { $0.metas.filter { !$0.value.poder.isEmpty || !$0.value.prioridades.isEmpty }.map { $0.key } }
        return Ranura.allCases.filter { propias.contains($0) || pedidas.contains($0) }
    }
    var body: some View {
        List {
            Picker("Build A", selection: $a) { opciones }.listRowBackground(Color.clear)
            Picker("Build B", selection: $b) { opciones }.listRowBackground(Color.clear)
            if datos.builds.indices.contains(a), datos.builds.indices.contains(b) {
                ForEach(ranurasComparadas) { r in diferencias(r) }
            }
        }
        .fondoD4()
        .navigationTitle("A frente a B")
    }
    @ViewBuilder private func diferencias(_ r: Ranura) -> some View {
        let ma = datos.meta(r, en: datos.builds[a]), mb = datos.meta(r, en: datos.builds[b])
        let soloA = ma.prioridades.filter { !mb.prioridades.contains($0) }
        let soloB = mb.prioridades.filter { !ma.prioridades.contains($0) }
        if !soloA.isEmpty || !soloB.isEmpty || ma.poder != mb.poder || ma.engarces != mb.engarces {
            Section(r.rawValue) {
                ForEach(soloA) { Text("Solo A: \($0.rawValue)") }
                ForEach(soloB) { Text("Solo B: \($0.rawValue)") }
                if ma.poder != mb.poder {
                    Text("Poder A: \(ma.poder.isEmpty ? "—" : ma.poder)")
                    Text("Poder B: \(mb.poder.isEmpty ? "—" : mb.poder)")
                }
                if ma.engarces != mb.engarces {
                    Text("Engarces A: \(ma.engarces.joined(separator: "; "))")
                    Text("Engarces B: \(mb.engarces.joined(separator: "; "))")
                }
            }.listRowBackground(Color.clear)
        }
    }
    private var opciones: some View {
        ForEach(datos.builds.indices, id: \.self) { Text(datos.builds[$0].nombre).tag($0) }
    }
}

/// Prueba para saber qué texto entrega la web de la build dentro del iPhone.
struct BuildVista: View {
    @EnvironmentObject var datos: Datos
    @State private var aviso = ""
    @AppStorage("enlace") private var enlace = "https://d4builds.gg/builds/whirlwind-barbarian-endgame/?var=1"
    @State private var web = WKWebView()
    @State private var texto = ""
    @State private var importando = false

    var body: some View {
        VStack {
                TextField("Enlace de la build", text: $enlace)
                    .textFieldStyle(.roundedBorder).textInputAutocapitalization(.never).autocorrectionDisabled()
                HStack {
                    Button("Cargar") { if let u = URL(string: enlace) { texto = ""; web.load(URLRequest(url: u)) } }
                    Button(importando ? "Importando…" : "Crear build") {
                        Task { await crearBuild() }
                    }
                    .disabled(importando)
                    Button("Extraer texto") {
                        web.evaluateJavaScript("document.body.innerText") { r, _ in texto = r as? String ?? "" }
                    }
                    Button("Extraer HTML") {
                        web.evaluateJavaScript("document.documentElement.outerHTML") { r, _ in texto = r as? String ?? "" }
                    }
                    if !texto.isEmpty { ShareLink("Compartir", item: texto) }
                }
                .buttonStyle(.bordered)
                if !aviso.isEmpty {
                    Text(aviso)
                        .font(.footnote)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                NavegadorVista(web: web)
            }
        .padding(.horizontal)
        .fondoD4()
        .navigationTitle("Desde enlace")
    }

    /// Crea la build con la página que esté cargada (o con el enlace escrito si aún no se ha abierto).
    @MainActor
    private func crearBuild() async {
        guard !importando else { return }
        importando = true
        aviso = "Importando…"
        defer { importando = false }
        let pagina = await leerPagina(web, "document.documentElement.outerHTML")
        aviso = await importarPagina(datos: datos, web: web,
                                     direccion: web.url?.absoluteString ?? enlace,
                                     pagina: pagina)
    }
}

struct NavegadorVista: UIViewRepresentable {
    let web: WKWebView
    func makeUIView(context: Context) -> WKWebView { web }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct Camara: UIViewControllerRepresentable {
    let alCapturar: (UIImage) -> Void
    @Environment(\.dismiss) private var cerrar

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        p.delegate = context.coordinator
        return p
    }
    func updateUIViewController(_ c: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinador { Coordinador(self) }

    final class Coordinador: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let vista: Camara
        init(_ v: Camara) { vista = v }
        func imagePickerController(_ p: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { vista.alCapturar(img) }
            vista.cerrar()
        }
        func imagePickerControllerDidCancel(_ p: UIImagePickerController) { vista.cerrar() }
    }
}
