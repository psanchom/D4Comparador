import SwiftUI
import PhotosAPI
import WebKit
import UniformTypeIdentifiers

@main
struct D4App: App {
    @StateObject private var datos = Datos()

    // Vista para elegir la ranura/puesto al comparar objetos
    struct ElegirPuesto: View {
        @EnvironmentObject var datos: Datos
        let ranura: Ranura
        @Environment(\.dismiss) private var cerrar
        @State private var aviso = ""

        var body: some View {
            NavigationView {
                VStack {
                    Text("Elige un objeto para la ranura \(ranura.rawValue)").font(.headline)
                    BotonPersonalizado(titulo: "Leer objeto") {
                        // Placeholder: procesaría la imagen en la práctica
                    }
                    if !aviso.isEmpty { Text(aviso).font(.footnote).foregroundStyle(.orange) }
                    BotonPersonalizado(titulo: "Guardar") {
                        // Placeholder: guardar el objeto
                    }
                }
                .fondoD4()
                .navigationTitle("Elegir objeto para \(ranura.rawValue)")
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } } }
            }
        }
    }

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
                PerfilesVista().tabItem { Label("Perfiles", systemImage: "person.2") }
                ComparaVista().tabItem { Label("Comparar", systemImage: "rectangle.split.3x1") }
                CompararVista().tabItem { Label("Objeto", systemImage: "camera") }
                HojaVista().tabItem { Label("Personaje", systemImage: "figure.stand") }
                NavigationStack { DatosVista() }.tabItem { Label("Mis datos", systemImage: "externaldrive") }
            }
            }
            .environmentObject(datos)
            .tint(.orange)
            .preferredColorScheme(.dark)
        }
    }
}

func formato(_ v: Double) -> String { v.formatted(.number.locale(Locale(identifier: "es_ES"))) }

struct CompararVista: View {
    @EnvironmentObject var datos: Datos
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
    init(inicial: Ranura? = nil) { self.inicial = inicial }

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
            .onAppear {
                datos.autoAjustar()
                if base == nil, let r = inicial, let o = datos.equipo[r] {
                    base = o; baseRanura = r; ranura = r
                    estado = "Ahora haz o elige la foto del objeto que quieres comparar."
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
                                               meta: datos.meta(ranura, en: b)) {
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
                        Text(o.nombre).font(.subheadline.bold()).lineLimit(2).foregroundColor(o.rareza.color)
                        Text(r.rawValue).font(.caption).foregroundStyle(.secondary)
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
                            rareza: m.map { Datos.rareza(tipo: $0.tipo ?? "", poder: $0.poder) },
                            url: m.flatMap { Datos.dibujo($0, ranura: r) }, silueta: r.silueta, engarces: m?.engarces ?? [])
                    VStack(alignment: .leading, spacing: 2) {
                        Text(titulo).font(.subheadline.bold()).lineLimit(2)
                        Text(m == nil ? "\(r.rawValue) · vacío" : "\(r.rawValue) · solo lo que pide la build")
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
            NavigationLink { EquipoVista().environmentObject(datos) } label: { Label("Equipo", systemImage: "shield") }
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
        case build(UUID)
        case personaje
        case nuevoPersonaje
    }
    @State private var destino: Destino?
    @State private var nuevaConFotos = false
    @State private var verWowhead = false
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
                Section {
                    ForEach(datos.builds) { b in
                        NavigationLink { BuildDetalle(id: b.id) } label: { Label(b.nombre, systemImage: "list.bullet.rectangle").centradoD4() }
                            .listRowBackground(Color.clear)
                    }
                    .onDelete { datos.builds.remove(atOffsets: $0) }
                } header: { RotuloD4(texto: "Builds") }.listRowBackground(Color.clear)
                Section {
                    // Vacía de verdad y abierta al crearla, para ver que no trae nada de lo que llevas puesto.
                    Button { destino = .build(datos.crearBuildVacia()) } label: { Label("Crear perfil nuevo vacío", systemImage: "plus.circle").centradoD4() }
                        .listRowBackground(Color.clear)
                    Button { nuevaConFotos = true } label: { Label("Crear build con fotos", systemImage: "camera").centradoD4() }
                        .listRowBackground(Color.clear)
                    if datos.builds.count >= 2 {
                        NavigationLink { CompararBuilds() } label: { Text("Comparar dos builds").centradoD4() }
                            .listRowBackground(Color.clear)
                        NavigationLink { MezclarBuilds() } label: { Text("Crear build mixta").centradoD4() }
                            .listRowBackground(Color.clear)
                    }
                    Button { verWowhead = true } label: { Label("Builds de Wowhead", systemImage: "books.vertical").centradoD4() }
                        .listRowBackground(Color.clear)
                    NavigationLink { BuildVista() } label: { Text("Crear desde un enlace").centradoD4() }
                        .listRowBackground(Color.clear)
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
            .navigationDestination(item: $destino) { d in
                switch d {
                case .build(let id): BuildDetalle(id: id)
                case .personaje: PerfilYo()
                case .nuevoPersonaje: NuevoPersonaje()
                }
            }
            .navigationDestination(isPresented: $verWowhead) {
                BuildsWowheadVista { id in
                    verWowhead = false
                    DispatchQueue.main.async { destino = .build(id) }
                }
            }
            .navigationDestination(isPresented: $nuevaConFotos) {
                NuevaBuildConFotos { id in
                    nuevaConFotos = false
                    DispatchQueue.main.async { destino = .build(id) }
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

/// Valores que tiene el objeto para una estadística: el afijo o, si no, las gemas.
func valores(_ s: Stat, en o: Objeto?) -> [Double] {
    guard let o else { return [] }
    if let v = o.stats[s] { return [v] }
    let patron = #"^[^0-9a-z+]*(?:\+ ?)?"# + s.patron
    return o.engarces.flatMap { Lector.numeros(patron, en: Lector.normaliza($0)) }
}

/// Las filas de «Mi personaje» y «Daño». Son las mismas para mi personaje y para cada build
/// (la build llega con su propio `Datos`, así que todas las pantallas trabajan con sus datos).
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

/// Ver valores de una habilidad estática.
struct DanoWeb: View {
    @EnvironmentObject var datos: Datos
    @AppStorage("enlaceDano") private var enlace = ""
    @State private var web = WKWebView()
    @State private var candidatos: [Candidato] = []
    @State private var aviso = ""
    @State private var espanol = false
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        VStack(alignment: .leading) {
            TextField("Enlace de la página (guía, habilidad…)", text: $enlace)
                .textFieldStyle(.roundedBorder).textInputAutocapitalization(.never).autocorrectionDisabled()
            Toggle("La página está en español", isOn: $espanol)
            HStack {
                Button("Cargar") {
                    if let u = URL(string: enlace) { candidatos = []; web.load(URLRequest(url: u)) }
                }
                Button("Buscar «\(datos.dano.habilidad.nombre)»") {
                    web.evaluateJavaScript("document.body.innerText") { r, _ in
                        let t = r as? String ?? ""
                        candidatos = LectorHabilidad.candidatas(t, espanol: espanol, nombre: datos.dano.habilidad.nombre)
                        aviso = candidatos.isEmpty ? "No encuentro porcentajes de daño en la página cargada." : "Toca el correcto."
                    }
                }
            }
            .buttonStyle(.bordered)
            if !aviso.isEmpty { Text(aviso).font(.footnote) }
            ScrollView {
                ForEach(candidatos) { c in
                    Button {
                        datos.dano.habilidad.porcentaje = c.valor
                        cerrar()
                    } label: {
                        VStack(alignment: .leading) {
                            Text("\(formato(c.valor)) %").bold()
                            Text(c.texto).font(.footnote).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Divider()
                }
            }
            .frame(maxHeight: 190)
            NavegadorVista(web: web)
        }
        .padding(.horizontal)
        .fondoD4()
        .navigationTitle("Habilidad desde web")
    }
}

/// Las filas de «Mi personaje» y «Daño». Son las mismas para mi personaje y para cada build
/// (la build llega con su propio `Datos`, así que todas las pantallas trabajan con sus datos).
struct AporteVista: View {
    @EnvironmentObject var datos: Datos
    var body: some View {
        List {
            Section {
                ForEach(Stat.allCases.filter { $0.esEstadistica }) { s in
                    LabeledContent(s.rawValue) {
                        HStack {
                            Text(datos.dano.valores[s]?.formatted(.number) ?? "0")
                                .foregroundStyle(datos.dano.aplican.contains(s) ? Color.green : Color.red)
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { datos.dano.aplican.contains(s) },
                                set: { if $0 { datos.dano.aplican.insert(s) } else { datos.dano.aplican.remove(s) } }))
                        }
                    }
                }
            } header: {
                Text("Valores actuales en la hoja de daño")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Qué aporta cada pieza")
    }
}

struct ResumenEquipo: View {
    @EnvironmentObject var datos: Datos
    var body: some View {
        List {
            Section("Objetos equipados") {
                ForEach(datos.equipo.sorted { $0.key.rawValue < $1.key.rawValue }, id: \.key) { r, o in
                    HStack {
                        Baldosa(icono: r.icono, rareza: o.rareza, url: datos.iconoConocido(o, ranura: r), silueta: r.silueta, engarces: o.engarces)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(o.nombre).font(.subheadline.bold()).lineLimit(1)
                            Text("\(r.rawValue): \(o.poder) de poder").font(.caption)
                        }
                    }
                }
            }
            Section("Paragon") {
                Text("\(datos.miParagon.tableros.count) tableros")
            }
            Section("Dano") {
                Text("Golpe: \(datos.dano.valores.values.formatted(.number.joined(separator: ", ")))")
            }
        }
        .fondoD4()
        .navigationTitle("Resumen del equipo")
    }
}

struct BuildsWowheadVista: View {
    @EnvironmentObject var datos: Datos
    let alImportar: (UUID) -> Void
    @State private var mostrando = false

    var body: some View {
        VStack {
            TextField("Enlace de la build de Wowhead", text: .constant("https://d4builds.gg/builds/whirlwind-barbarian-endgame/?var=1"))
                .textFieldStyle(.roundedBorder)
            Button("Importar") {
                if let u = URL(string: "https://d4builds.gg/builds/whirlwind-barbarian-endgame/?var=1") {
                    let html = try? String(contentsOf: u)
                    alImportar(datos.importarOPGG(html ?? ""))
                    mostrando = false
                }
            }
        }
        .padding()
        .fondoD4()
        .navigationTitle("Builds de Wowhead")
    }
}

struct BuildVista: View {
    @EnvironmentObject var datos: Datos
    @State private var aviso = ""
    @AppStorage("enlace") private var enlace = "https://d4builds.gg/builds/whirlwind-barbarian-endgame/?var=1"
    @State private var web = WKWebView()
    @State private var texto = ""

    var body: some View {
        VStack {
                TextField("Enlace de la build", text: $enlace)
                    .textFieldStyle(.roundedBorder).textInputAutocapitalization(.never).autocorrectionDisabled()
                HStack {
                    Button("Cargar") { if let u = URL(string: enlace) { texto = ""; web.load(URLRequest(url: u)) } }
                    Button("Crear build") {
                        web.evaluateJavaScript("document.documentElement.outerHTML") { h, _ in
                            let html = h as? String ?? ""
                            if ImportadorOPGG.esDeOPGG(html) {
                                aviso = datos.importarOPGG(html)
                            } else {
                                web.evaluateJavaScript("document.body.innerText") { r, _ in
                                    aviso = datos.importar(r as? String ?? "")
                                }
                            }
                        }
                    }
                    Button("Extraer texto") {
                        web.evaluateJavaScript("document.body.innerText") { r, _ in texto = r as? String ?? "" }
                    }
                    Button("Extraer HTML") {
                        web.evaluateJavaScript("document.documentElement.outerHTML") { r, _ in texto = r as? String ?? "" }
                    }
                    if !texto.isEmpty { ShareLink("Compartir", item: texto) }
                }
                .buttonStyle(.bordered)
                if !aviso.isEmpty { Text(aviso).font(.footnote) }
                NavegadorVista(web: web)
            }
        .padding(.horizontal)
        .fondoD4()
        .navigationTitle("Desde enlace")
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