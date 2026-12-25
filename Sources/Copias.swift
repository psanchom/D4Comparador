import SwiftUI
import UniformTypeIdentifiers

/// Pantalla de datos: exportar, importar y copias automáticas.
struct DatosVista: View {
    @EnvironmentObject var datos: Datos
    @State private var exportando = false
    @State private var importando = false
    @State private var pendiente: Data?
    @State private var aviso = ""
    @State private var listado: [URL] = []
    @State private var elegida: URL?
    @State private var aSobrescribir: URL?       // copia automática que se va a sobrescribir
    @State private var exportada: URL?           // copia exportada que se va a sobrescribir
    @State private var eligiendoDestino = false  // el selector de archivos es para sobrescribir, no para importar

    private var nombreArchivo: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return "D4Comparador-copia-\(f.string(from: Date()))"
    }

    var body: some View {
        List {
            Section("Lo que tienes guardado ahora") {
                Text(datos.copia().resumen).font(.footnote)
            }.listRowBackground(Color.clear)
            Section {
                Button("Exportar una copia (iCloud Drive, Archivos…)", systemImage: "square.and.arrow.up") {
                    exportando = true
                }
                Button("Importar una copia", systemImage: "square.and.arrow.down") {
                    eligiendoDestino = false
                    importando = true
                }
                Button("Sobrescribir una copia exportada", systemImage: "arrow.triangle.2.circlepath") {
                    eligiendoDestino = true
                    importando = true
                }
                if !aviso.isEmpty { Text(aviso).font(.footnote).foregroundStyle(.orange) }
            } header: {
                Text("Copia de seguridad")
            } footer: {
                Text("La app guarda sola todo cada pocos segundos, pero si borras la app o cambias de móvil se pierde. Exporta una copia de vez en cuando a iCloud Drive y recupérala con «Importar».")
            }.listRowBackground(Color.clear)
            Section {
                if listado.isEmpty { Text("Todavía no hay copias automáticas.").foregroundStyle(.secondary) }
                ForEach(listado, id: \.self) { u in
                    Button {
                        elegida = u
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(u.deletingPathExtension().lastPathComponent.replacingOccurrences(of: "copia-", with: "Copia del "))
                            if let c = Copias.leer(u) {
                                Text(c.resumen).font(.caption).foregroundStyle(.secondary)
                                Text("Guardada el \(c.fecha.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Copias automáticas (una por día, las 14 últimas)")
            } footer: {
                Text("Están en la app Archivos → En mi iPhone → D4 Comparador. Toca una para recuperarla o sobrescribirla.")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Mis datos")
        .onAppear { datos.volcarArchivo(); listado = Copias.lista() }
        .fileExporter(isPresented: $exportando, document: DocumentoCopia(datos: Copias.codificar(datos.copia()) ?? Data()),
                      contentType: .json, defaultFilename: nombreArchivo) { r in
            if case .success = r { aviso = "Copia exportada." } else { aviso = "No se pudo exportar." }
        }
        .fileImporter(isPresented: $importando, allowedContentTypes: [.json]) { r in
            guard case .success(let url) = r else { return }
            if eligiendoDestino {
                exportada = url
                return
            }
            let permiso = url.startAccessingSecurityScopedResource()
            defer { if permiso { url.stopAccessingSecurityScopedResource() } }
            if let d = try? Data(contentsOf: url) { pendiente = d } else { aviso = "No se pudo abrir el archivo." }
        }
        .confirmationDialog("¿Cómo importar la copia?", isPresented: Binding(
            get: { pendiente != nil }, set: { if !$0 { pendiente = nil } }), titleVisibility: .visible) {
            Button("Añadir lo que falta (no borra nada)") {
                if let d = pendiente { aviso = datos.restaurar(desde: d, reemplazar: false) }
                pendiente = nil
            }
            Button("Reemplazar todo por la copia", role: .destructive) {
                if let d = pendiente { aviso = datos.restaurar(desde: d, reemplazar: true) }
                pendiente = nil
            }
            Button("Cancelar", role: .cancel) { pendiente = nil }
        }
        .confirmationDialog("Recuperar esta copia", isPresented: Binding(
            get: { elegida != nil }, set: { if !$0 { elegida = nil } }), titleVisibility: .visible) {
            Button("Añadir lo que falta") {
                if let u = elegida, let c = Copias.leer(u) { aviso = datos.restaurar(c, reemplazar: false) }
                elegida = nil
            }
            Button("Reemplazar todo por esta copia", role: .destructive) {
                if let u = elegida, let c = Copias.leer(u) { aviso = datos.restaurar(c, reemplazar: true) }
                elegida = nil
            }
            Button("Sobrescribir con lo que tengo ahora", role: .destructive) {
                aSobrescribir = elegida
                elegida = nil
            }
            Button("Cancelar", role: .cancel) { elegida = nil }
        }
        .modifier(ConfirmarSobrescribir(url: $aSobrescribir, titulo: "¿Sobrescribir esta copia?", accion: sobrescribir))
        .modifier(ConfirmarSobrescribir(url: $exportada, titulo: "¿Sobrescribir el archivo elegido?", accion: sobrescribir))
    }

    private func sobrescribir(_ u: URL) {
        let permiso = u.startAccessingSecurityScopedResource()
        defer { if permiso { u.stopAccessingSecurityScopedResource() } }
        guard Copias.leer(u) != nil else {
            aviso = "Ese archivo no es una copia de D4 Comparador: no se ha tocado."
            return
        }
        guard let d = Copias.codificar(datos.copia()), (try? d.write(to: u)) != nil else {
            aviso = "No se pudo sobrescribir."
            return
        }
        aviso = "Copia sobrescrita."
        listado = Copias.lista()
    }
}

private struct ConfirmarSobrescribir: ViewModifier {
    @Binding var url: URL?
    let titulo: String
    let accion: (URL) -> Void

    private var visible: Binding<Bool> {
        Binding(get: { url != nil }, set: { if !$0 { url = nil } })
    }

    func body(content: Content) -> some View {
        content.alert(titulo, isPresented: visible) {
            Button("Sobrescribir", role: .destructive) {
                if let u = url { accion(u) }
                url = nil
            }
            Button("Cancelar", role: .cancel) { url = nil }
        } message: {
            Text("Lo que había se pierde y queda lo que tienes ahora: \(url?.lastPathComponent ?? "")")
        }
    }
}

/// Todo lo que guarda la app, en un solo archivo.
struct CopiaTotal: Codable {
    var version = 1
    var fecha = Date()
    var equipo: [Ranura: Objeto] = [:]
    var builds: [Build] = []
    var activa: UUID?
    var miParagon = Paragon()
    var misDijes: [Nodo] = []
    var dijesGuardados: [Nodo]?
    var dano = DatosDano()
    var traducciones: [String: String] = [:]
    var clase: Clase?
    var otrasClases: [Clase: DatosClase]?
    var personajes: [Personaje]?
    var personajeActivo: UUID?
    var ajustes: [String: String]?   // mecánica de clase y pericia con armas

    var resumen: String {
        let marcas = builds.compactMap { $0.paragon?.tableros.filter { !$0.activos.isEmpty }.count }.reduce(0, +)
            + miParagon.tableros.filter { !$0.activos.isEmpty }.count
        let guardados = dijesGuardados?.count ?? 0
        let extra = guardados == 0 ? "" : " (+\(guardados) guardados)"
        let quienes = (personajes ?? []).map { $0.nombreVisto }
        let lista = quienes.isEmpty ? "" : "\(quienes.count) personajes (\(quienes.joined(separator: ", "))) · "
        return lista + "\(equipo.count) objetos · \(builds.count) builds · \(miParagon.tableros.count) tableros (\(marcas) con nodos marcados) · \(misDijes.count) dijes\(extra) · \(traducciones.count) traducciones"
    }
}

struct DocumentoCopia: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var datos: Data
    init(datos: Data) { self.datos = datos }
    init(configuration: ReadConfiguration) throws { datos = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: datos)
    }
}

/// Archivos de la copia automática. Quedan en Documentos: se ven en la app Archivos → En mi iPhone → D4 Comparador.
enum Copias {
    static var carpeta: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    static var principal: URL { carpeta.appendingPathComponent("D4Comparador-datos.json") }
    static var carpetaCopias: URL { carpeta.appendingPathComponent("Copias", isDirectory: true) }

    static func codificar(_ c: CopiaTotal) -> Data? {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return try? e.encode(c)
    }

    static func decodificar(_ d: Data) -> CopiaTotal? {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        return try? dec.decode(CopiaTotal.self, from: d)
    }

    static func escribir(_ c: CopiaTotal) {
        guard let d = codificar(c) else { return }
        try? d.write(to: principal, options: .atomic)
        // Una copia por día, conservando las 14 últimas.
        let fm = FileManager.default
        try? fm.createDirectory(at: carpetaCopias, withIntermediateDirectories: true)
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        let hoy = carpetaCopias.appendingPathComponent("copia-\(f.string(from: Date())).json")
        try? d.write(to: hoy, options: .atomic)
        let todas = lista()
        if todas.count > 14 { for u in todas.dropFirst(14) { try? fm.removeItem(at: u) } }
    }

    /// De la más reciente a la más antigua.
    static func lista() -> [URL] {
        let u = (try? FileManager.default.contentsOfDirectory(at: carpetaCopias, includingPropertiesForKeys: nil)) ?? []
        return u.filter { $0.pathExtension == "json" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    static func leer(_ url: URL) -> CopiaTotal? {
        (try? Data(contentsOf: url)).flatMap { decodificar($0) }
    }
}

extension Datos {
    func copia() -> CopiaTotal {
        CopiaTotal(equipo: equipo, builds: builds, activa: activa, miParagon: miParagon,
                   misDijes: misDijes, dijesGuardados: dijesGuardados, dano: dano, traducciones: Traductor.tabla,
                   clase: clase, otrasClases: otrasClases, personajes: personajes, personajeActivo: personajeActivo,
                   ajustes: Elecciones.exportar())
    }

    /// `reemplazar`: lo que hay se sustituye. Si no, solo se añade lo que falta.
    func restaurar(_ c: CopiaTotal, reemplazar: Bool) -> String {
        if let a = c.ajustes { Elecciones.importar(a, reemplazar: reemplazar) }
        if reemplazar {
            equipo = c.equipo
            builds = c.builds
            activa = c.activa
            miParagon = c.miParagon
            misDijes = c.misDijes
            if let g = c.dijesGuardados { dijesGuardados = g }
            dano = c.dano
            clase = c.clase ?? .barbaro
            otrasClases = c.otrasClases ?? [:]
            Traductor.tabla = c.traducciones
            // Los personajes de la copia (con su clase fija) mandan sobre lo de arriba.
            let ps = (c.personajes ?? []).filter { !$0.esYoVacio }
            if ps.isEmpty && c.personajes != nil {
                personajeActivo = nil
                personajes = []
            } else if !ps.isEmpty {
                let id = c.personajeActivo.flatMap { x in ps.contains(where: { $0.id == x }) ? x : nil } ?? ps[0].id
                personajes = ps
                personajeActivo = id
                if let p = ps.first(where: { $0.id == id }) {
                    equipo = p.equipo
                    miParagon = p.paragon
                    misDijes = Self.asignarHuecos(p.dijes)
                    dijesGuardados = p.dijesGuardados
                    dano = p.dano
                    otrasClases = p.otrasClases
                    clase = p.clase
                    nombreYo = p.nombre
                }
            }
            return "Restaurado: " + c.resumen
        }
        // Personajes de la copia que aquí no están (o están vacíos).
        var recuperados = 0
        for p in c.personajes ?? [] where !p.esYoVacio {
            if let i = personajes.firstIndex(where: { $0.id == p.id }) {
                guard personajes[i].estaVacio && !p.estaVacio else { continue }
                if p.id == personajeActivo {
                    equipo = p.equipo
                    miParagon = p.paragon
                    misDijes = Self.asignarHuecos(p.dijes)
                    dijesGuardados = p.dijesGuardados
                    dano = p.dano
                    otrasClases = p.otrasClases
                    clase = p.clase
                    nombreYo = p.nombre
                } else {
                    personajes[i] = p
                }
            } else {
                personajes.append(p)
            }
            recuperados += 1
        }
        var nuevos: [String] = []
        // Lo suelto de la copia es del personaje que estaba activo en ella: solo se mezcla si es el mismo.
        let mismo = c.personajes?.isEmpty != false || c.personajeActivo == personajeActivo
        for (r, o) in c.equipo where mismo && equipo[r] == nil { equipo[r] = o; nuevos.append(r.rawValue) }
        let ids = Set(builds.map { $0.id })
        let nuevasBuilds = c.builds.filter { !ids.contains($0.id) }
        builds.append(contentsOf: nuevasBuilds)
        if mismo && miParagon.tableros.isEmpty && !c.miParagon.tableros.isEmpty { miParagon = c.miParagon }
        let claves = Set(misDijes.map { Comparador.clave($0.nombre) })
        let dijesNuevos = c.misDijes.filter { mismo && !claves.contains(Comparador.clave($0.nombre)) }
        misDijes.append(contentsOf: dijesNuevos)
        let enReserva = Set(dijesGuardados.map { Comparador.clave($0.nombre) })
        dijesGuardados.append(contentsOf: (mismo ? c.dijesGuardados ?? [] : []).filter {
            !enReserva.contains(Comparador.clave($0.nombre)) && !claves.contains(Comparador.clave($0.nombre))
        })
        if mismo && dano.valores.isEmpty && !c.dano.valores.isEmpty { dano = c.dano }
        var t = Traductor.tabla
        for (k, v) in c.traducciones where t[k] == nil { t[k] = v }
        Traductor.tabla = t
        return "Añadido: \(recuperados) personajes, \(nuevos.count) objetos, \(nuevasBuilds.count) builds, \(dijesNuevos.count) dijes."
    }

    func restaurar(desde datos: Data, reemplazar: Bool) -> String {
        guard let c = Copias.decodificar(datos) else { return "Ese archivo no es una copia de D4 Comparador." }
        return restaurar(c, reemplazar: reemplazar)
    }

    func volcarArchivo() { Copias.escribir(copia()) }
}

/// Pantalla de datos: exportar, importar y copias automáticas.
struct DatosVista: View {
    @EnvironmentObject var datos: Datos
    @State private var exportando = false
    @State private var importando = false
    @State private var pendiente: Data?
    @State private var aviso = ""
    @State private var listado: [URL] = []
    @State private var elegida: URL?
    @State private var aSobrescribir: URL?       // copia automática que se va a sobrescribir
    @State private var exportada: URL?           // copia exportada que se va a sobrescribir
    @State private var eligiendoDestino = false  // el selector de archivos es para sobrescribir, no para importar

    private var nombreArchivo: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return "D4Comparador-copia-\(f.string(from: Date()))"
    }

    var body: some View {
        List {
            Section("Lo que tienes guardado ahora") {
                Text(datos.copia().resumen).font(.footnote)
            }.listRowBackground(Color.clear)
            Section {
                Button("Exportar una copia (iCloud Drive, Archivos…)", systemImage: "square.and.arrow.up") {
                    exportando = true
                }
                Button("Importar una copia", systemImage: "square.and.arrow.down") {
                    eligiendoDestino = false
                    importando = true
                }
                Button("Sobrescribir una copia exportada", systemImage: "arrow.triangle.2.circlepath") {
                    eligiendoDestino = true
                    importando = true
                }
                if !aviso.isEmpty { Text(aviso).font(.footnote).foregroundStyle(.orange) }
            } header: {
                Text("Copia de seguridad")
            } footer: {
                Text("La app guarda sola todo cada pocos segundos, pero si borras la app o cambias de móvil se pierde. Exporta una copia de vez en cuando a iCloud Drive y recupérala con «Importar».")
            }.listRowBackground(Color.clear)
            Section {
                if listado.isEmpty { Text("Todavía no hay copias automáticas.").foregroundStyle(.secondary) }
                ForEach(listado, id: \.self) { u in
                    Button {
                        elegida = u
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(u.deletingPathExtension().lastPathComponent.replacingOccurrences(of: "copia-", with: "Copia del "))
                            if let c = Copias.leer(u) {
                                Text(c.resumen).font(.caption).foregroundStyle(.secondary)
                                Text("Guardada el \(c.fecha.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Copias automáticas (una por día, las 14 últimas)")
            } footer: {
                Text("Están en la app Archivos → En mi iPhone → D4 Comparador. Toca una para recuperarla o sobrescribirla.")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Mis datos")
        .onAppear { datos.volcarArchivo(); listado = Copias.lista() }
        .fileExporter(isPresented: $exportando, document: DocumentoCopia(datos: Copias.codificar(datos.copia()) ?? Data()),
                      contentType: .json, defaultFilename: nombreArchivo) { r in
            if case .success = r { aviso = "Copia exportada." } else { aviso = "No se pudo exportar." }
        }
        .fileImporter(isPresented: $importando, allowedContentTypes: [.json]) { r in
            guard case .success(let url) = r else { return }
            if eligiendoDestino {
                exportada = url
                return
            }
            let permiso = url.startAccessingSecurityScopedResource()
            defer { if permiso { url.stopAccessingSecurityScopedResource() } }
            if let d = try? Data(contentsOf: url) { pendiente = d } else { aviso = "No se pudo abrir el archivo." }
        }
        .confirmationDialog("¿Cómo importar la copia?", isPresented: Binding(
            get: { pendiente != nil }, set: { if !$0 { pendiente = nil } }), titleVisibility: .visible) {
            Button("Añadir lo que falta (no borra nada)") {
                if let d = pendiente { aviso = datos.restaurar(desde: d, reemplazar: false) }
                pendiente = nil
            }
            Button("Reemplazar todo por la copia", role: .destructive) {
                if let d = pendiente { aviso = datos.restaurar(desde: d, reemplazar: true) }
                pendiente = nil
            }
            Button("Cancelar", role: .cancel) { pendiente = nil }
        }
        .confirmationDialog("Recuperar esta copia", isPresented: Binding(
            get: { elegida != nil }, set: { if !$0 { elegida = nil } }), titleVisibility: .visible) {
            Button("Añadir lo que falta") {
                if let u = elegida, let c = Copias.leer(u) { aviso = datos.restaurar(c, reemplazar: false) }
                elegida = nil
            }
            Button("Reemplazar todo por esta copia", role: .destructive) {
                if let u = elegida, let c = Copias.leer(u) { aviso = datos.restaurar(c, reemplazar: true) }
                elegida = nil
            }
            Button("Sobrescribir con lo que tengo ahora", role: .destructive) {
                aSobrescribir = elegida
                elegida = nil
            }
            Button("Cancelar", role: .cancel) { elegida = nil }
        }
        .modifier(ConfirmarSobrescribir(url: $aSobrescribir, titulo: "¿Sobrescribir esta copia?", accion: sobrescribir))
        .modifier(ConfirmarSobrescribir(url: $exportada, titulo: "¿Sobrescribir el archivo elegido?", accion: sobrescribir))
    }

    private func sobrescribir(_ u: URL) {
        let permiso = u.startAccessingSecurityScopedResource()
        defer { if permiso { u.stopAccessingSecurityScopedResource() } }
        // Solo se escribe encima de archivos que ya son una copia de la app.
        guard Copias.leer(u) != nil else {
            aviso = "Ese archivo no es una copia de D4 Comparador: no se ha tocado."
            return
        }
        guard let d = Copias.codificar(datos.copia()), (try? d.write(to: u)) != nil else {
            aviso = "No se pudo sobrescribir."
            return
        }
        aviso = "Copia sobrescrita."
        listado = Copias.lista()
    }
}

/// Pregunta antes de escribir encima de una copia.
private struct ConfirmarSobrescribir: ViewModifier {
    @Binding var url: URL?
    let titulo: String
    let accion: (URL) -> Void

    private var visible: Binding<Bool> {
        Binding(get: { url != nil }, set: { if !$0 { url = nil } })
    }

    func body(content: Content) -> some View {
        content.alert(titulo, isPresented: visible) {
            Button("Sobrescribir", role: .destructive) {
                if let u = url { accion(u) }
                url = nil
            }
            Button("Cancelar", role: .cancel) { url = nil }
        } message: {
            Text("Lo que había se pierde y queda lo que tienes ahora: \(url?.lastPathComponent ?? "")")
        }
    }
}
