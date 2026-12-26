import SwiftUI

/// Un personaje: nombre y clase fija (se eligen al crearlo) con todo lo suyo —equipo, Paragon, dijes,
/// daño y lo que hubiera de otras clases—. Un perfil (la pantalla «Perfiles») guarda varios;
/// el seleccionado es el que se ve en el resto de la app.
struct Personaje: Codable, Identifiable {
    var id: UUID = UUID()
    var nombre: String
    var clase: Clase
    var equipo: [Ranura: Objeto] = [:]
    var paragon: Paragon = Paragon()
    var dijes: [Nodo] = []
    var dijesGuardados: [Nodo] = []
    var dano: DatosDano = DatosDano()
    var otrasClases: [Clase: DatosClase] = [:]

    var estaVacio: Bool {
        equipo.isEmpty && paragon.tableros.isEmpty && dijes.isEmpty && dijesGuardados.isEmpty
            && dano.valores.isEmpty && otrasClases.isEmpty
    }

    /// El «Yo» sin nada que la app creaba sola.
    var esYoVacio: Bool {
        estaVacio && ["", "yo"].contains(nombre.trimmingCharacters(in: .whitespaces).lowercased())
    }

    /// Nombre para enseñar en la lista (vacío = «Yo», como en el resto de la app).
    var nombreVisto: String {
        let n = nombre.trimmingCharacters(in: .whitespaces)
        return n.isEmpty ? "Yo" : n
    }
}

final class Datos: ObservableObject {
    @Published var equipo: [Ranura: Objeto] { didSet { guardar(equipo, "equipo2"); sincronizarPersonaje() } }
    @Published var builds: [Build] { didSet { guardar(builds, "builds") } }
    @Published var activa: UUID? { didSet { guardar(activa, "activa") } }
    @Published var miParagon: Paragon { didSet { guardar(miParagon, "paragon"); sincronizarPersonaje() } }
    @Published var misDijes: [Nodo] { didSet { guardar(misDijes, "dijes"); sincronizarPersonaje() } }
    /// Dijes y sellos que ya leíste con foto y has quitado del talismán: se quedan aquí para volver a ponerlos sin otra foto.
    @Published var dijesGuardados: [Nodo] { didSet { guardar(dijesGuardados, "dijesGuardados"); sincronizarPersonaje() } }
    @Published var dano: DatosDano { didSet { guardar(dano, "dano"); sincronizarPersonaje() } }
    /// Clase de este perfil (mi personaje o una build). Las pantallas leen de aquí los datos de la clase elegida.
    @Published var clase: Clase { didSet { guardar(clase, "clase"); sincronizarPersonaje() } }
    /// Lo de las demás clases del perfil. Lo de la clase activa está en `equipo`, `miParagon`, `misDijes`, `dijesGuardados` y `dano`.
    @Published var otrasClases: [Clase: DatosClase] { didSet { guardar(otrasClases, "otrasClases"); sincronizarPersonaje() } }
    /// Todos los personajes de este perfil, cada uno con su clase fija. El seleccionado es el que se ve en la app.
    @Published var personajes: [Personaje] { didSet { guardar(personajes, "personajes") } }
    /// Id del personaje seleccionado. Al cambiarlo se cargan sus datos en `equipo`, `miParagon`…
    @Published var personajeActivo: UUID? { didSet { guardar(personajeActivo, "personajeActivo") } }
    /// True mientras se carga otro personaje, para no volcar lo de antes encima del que se acaba de guardar.
    private var cargandoPersonaje = false
    /// True mientras se intercambian los datos de dos clases (una build no debe tomarlos por piezas nuevas).
    private(set) var cambiandoClase = false
    /// Nombre de mi personaje en toda la app (por defecto «Yo»).
    @Published var nombreYo: String {
        didSet { if perfilBuild == nil { UserDefaults.standard.set(nombreYo, forKey: "nombreYo"); sincronizarPersonaje() } }
    }
    var miNombre: String {
        let n = nombreYo.trimmingCharacters(in: .whitespaces)
        return n.isEmpty ? "Yo" : n
    }
    /// Título de las pantallas de equipo: el nombre de la build si esto es la vista de una, o el de mi personaje.
    var nombrePerfil: String {
        guard let id = perfilBuild, let b = padre?.builds.first(where: { $0.id == id }) else { return miNombre }
        return b.nombre
    }
    private var tareaVolcado: DispatchWorkItem?

    /// Si no es nil, este `Datos` es la vista de UNA build: sus pantallas (equipo, Paragon, dijes, daño…)
    /// trabajan con los datos de esa build como si fueran «los míos», y los cambios se vuelcan en `padre`.
    private(set) var perfilBuild: UUID?
    private(set) var padre: Datos?

    /// Vista de una build con las mismas pantallas que mi personaje.
    init(build id: UUID, padre: Datos) {
        let b = padre.builds.first { $0.id == id }
        perfilBuild = id
        self.padre = padre
        equipo = b?.equipo ?? [:]
        builds = padre.builds
        activa = nil
        miParagon = b?.paragon ?? Paragon()
        misDijes = Self.asignarHuecos(b?.dijes ?? [])
        dijesGuardados = b?.dijesGuardados ?? []
        dano = b?.dano ?? DatosDano()
        clase = b?.clase ?? .barbaro
        otrasClases = b?.otrasClases ?? [:]
        nombreYo = padre.nombreYo
        personajes = padre.personajes
        personajeActivo = padre.personajeActivo
    }

    init() {
        equipo = Self.cargar("equipo2") ?? [:]
        builds = (Self.cargar("builds") ?? [Build(nombre: "Mi Torbellino")]).map { $0.enCastellano() }
        activa = Self.cargar("activa")
        miParagon = Self.cargar("paragon") ?? Paragon()
        misDijes = Self.asignarHuecos(Self.cargar("dijes") ?? [])
        dijesGuardados = Self.cargar("dijesGuardados") ?? []
        dano = Self.cargar("dano") ?? DatosDano()
        clase = Self.cargar("clase") ?? .barbaro
        otrasClases = Self.cargar("otrasClases") ?? [:]
        nombreYo = UserDefaults.standard.string(forKey: "nombreYo") ?? "Yo"
        personajes = Self.cargar("personajes") ?? []
        personajeActivo = Self.cargar("personajeActivo")
        // Instalación nueva con una copia automática en Documentos: se recupera sola.
        let vacio = UserDefaults.standard.data(forKey: "builds") == nil && UserDefaults.standard.data(forKey: "equipo2") == nil
        if vacio, let c = Copias.leer(Copias.principal),
           !c.builds.isEmpty || !c.equipo.isEmpty || (c.personajes ?? []).contains(where: { !$0.estaVacio }) {
            _ = restaurar(c, reemplazar: true)
        }
        // Una sola vez: se quita el «Yo» vacío que se creaba solo y, si había cosas guardadas sin
        // personaje (versiones antiguas), pasan a uno. Nunca se crea un personaje vacío.
        if !UserDefaults.standard.bool(forKey: "personajesLimpios") {
            personajes.removeAll { $0.esYoVacio }
            if personajes.isEmpty {
                let p = Personaje(nombre: nombreYo, clase: clase, equipo: equipo, paragon: miParagon,
                                  dijes: misDijes, dijesGuardados: dijesGuardados, dano: dano, otrasClases: otrasClases)
                if !p.estaVacio {
                    personajes = [p]
                    personajeActivo = p.id
                }
            }
            UserDefaults.standard.set(true, forKey: "personajesLimpios")
        }
        if !personajes.contains(where: { $0.id == personajeActivo }) {
            personajeActivo = personajes.first?.id
        }
        // Dentro de `init` no saltan los `didSet`: se guarda aquí.
        UserDefaults.standard.set(try? JSONEncoder().encode(personajes), forKey: "personajes")
        UserDefaults.standard.set(try? JSONEncoder().encode(personajeActivo), forKey: "personajeActivo")
        // Lo que se ve en la app es el personaje seleccionado.
        if let p = personajes.first(where: { $0.id == personajeActivo }) {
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

    /// Clase de una build (nil = la de este perfil). Una build sin clase guardada es Bárbaro, como antes del selector.
    func claseDe(id: UUID?) -> Clase {
        guard let id else { return clase }
        return builds.first { $0.id == id }?.clase ?? .barbaro
    }

    func claseDe(entidad e: Entidad) -> Clase {
        switch e {
        case .yo: return clase
        case .build(let id): return claseDe(id: id)
        }
    }

    /// Cambia de clase dentro del mismo perfil. Lo de la clase que se deja (equipo, Paragon, dijes, daño) se guarda
    /// y se carga lo que hubiera de la nueva; si es la primera vez, empieza vacía. No se pierde nada.
    func cambiarClase(_ nueva: Clase) {
        guard nueva != clase else { return }
        cambiandoClase = true
        defer { cambiandoClase = false }
        var guardadas = otrasClases
        guardadas[clase] = DatosClase(equipo: equipo, paragon: miParagon, dijes: misDijes,
                                      dijesGuardados: dijesGuardados, dano: dano)
        let n = guardadas.removeValue(forKey: nueva) ?? DatosClase()
        otrasClases = guardadas
        equipo = n.equipo
        miParagon = n.paragon
        misDijes = Self.asignarHuecos(n.dijes)
        dijesGuardados = n.dijesGuardados
        dano = n.dano
        clase = nueva
    }

    /// Clases del perfil que ya tienen algo guardado, además de la activa.
    func tieneDatos(_ c: Clase) -> Bool { c == clase || otrasClases[c] != nil }

    // MARK: Personajes (clase fija, varios por perfil)

    /// Vuelca en el personaje seleccionado lo que hay ahora mismo en la caché (equipo, Paragon, dijes,
    /// daño, clase y nombre). Se llama tras cada cambio; no hace nada en la vista de una build ni
    /// mientras se está cargando otro personaje.
    private func sincronizarPersonaje() {
        guard perfilBuild == nil, !cargandoPersonaje,
              let id = personajeActivo,
              let i = personajes.firstIndex(where: { $0.id == id }) else { return }
        var p = personajes[i]
        p.nombre = nombreYo
        p.clase = clase
        p.equipo = equipo
        p.paragon = miParagon
        p.dijes = misDijes
        p.dijesGuardados = dijesGuardados
        p.dano = dano
        p.otrasClases = otrasClases
        personajes[i] = p
    }

    /// Crea un personaje con el nombre y la clase elegidos y lo deja seleccionado.
    /// Lo del anterior ya estaba guardado; el nuevo empieza vacío.
    @discardableResult
    func crearPersonaje(nombre: String, clase c: Clase) -> UUID {
        sincronizarPersonaje()
        let n = nombre.trimmingCharacters(in: .whitespaces)
        var p = Personaje(nombre: n.isEmpty ? "Personaje \(personajes.count + 1)" : n, clase: c)
        // Si aún no había ningún personaje, lo que hubieras guardado suelto pasa al primero.
        if personajes.isEmpty {
            if c == clase {
                p.equipo = equipo
                p.paragon = miParagon
                p.dijes = misDijes
                p.dijesGuardados = dijesGuardados
                p.dano = dano
                p.otrasClases = otrasClases
            } else if !equipo.isEmpty || !misDijes.isEmpty || !miParagon.tableros.isEmpty {
                p.otrasClases = otrasClases
                p.otrasClases[clase] = DatosClase(equipo: equipo, paragon: miParagon, dijes: misDijes,
                                                  dijesGuardados: dijesGuardados, dano: dano)
            }
        }
        personajes.append(p)
        cargandoPersonaje = true
        equipo = p.equipo
        miParagon = p.paragon
        misDijes = p.dijes
        dijesGuardados = p.dijesGuardados
        dano = p.dano
        otrasClases = p.otrasClases
        clase = c
        nombreYo = p.nombre
        personajeActivo = p.id
        cargandoPersonaje = false
        return p.id
    }

    /// Pasa a ver otro personaje: guarda el actual y carga el elegido. Su clase es la suya.
    func seleccionarPersonaje(_ id: UUID) {
        guard perfilBuild == nil, id != personajeActivo,
              let nuevo = personajes.first(where: { $0.id == id }) else { return }
        sincronizarPersonaje()
        cargandoPersonaje = true
        equipo = nuevo.equipo
        miParagon = nuevo.paragon
        misDijes = Self.asignarHuecos(nuevo.dijes)
        dijesGuardados = nuevo.dijesGuardados
        dano = nuevo.dano
        otrasClases = nuevo.otrasClases
        clase = nuevo.clase
        nombreYo = nuevo.nombre
        personajeActivo = id
        cargandoPersonaje = false
    }

    /// Borra un personaje (también el último). Si era el seleccionado se pasa a ver otro, si queda.
    func borrarPersonaje(_ id: UUID) {
        guard perfilBuild == nil,
              let i = personajes.firstIndex(where: { $0.id == id }) else { return }
        let eraElActivo = personajeActivo == id
        personajes.remove(at: i)
        guard eraElActivo else { return }
        if let otro = personajes.first {
            seleccionarPersonaje(otro.id)
        } else {
            cargandoPersonaje = true
            personajeActivo = nil
            equipo = [:]
            miParagon = Paragon()
            misDijes = []
            dijesGuardados = []
            dano = DatosDano()
            otrasClases = [:]
            nombreYo = "Yo"
            cargandoPersonaje = false
        }
    }

    var buildActiva: Build? { builds.first { $0.id == activa } ?? builds.first }

    func meta(_ r: Ranura, en b: Build?) -> Meta {
        if let m = b?.metas[r] { return m }
        // Una build sin nada en esa ranura no pide nada: no se le inventan afijos genéricos.
        return Meta()
    }

    /// Punto de partida genérico para Torbellino. No está sacado de ninguna build.
    static func genericas(_ r: Ranura) -> [Stat] {
        switch r {
        case .yelmo: return [.reutilizacion, .fuerza, .vida, .costeRecursos, .genRecursos]
        case .peto, .pantalones: return [.vida, .fuerza, .armadura, .costeRecursos, .regenFuria]
        case .guantes: return [.torbellino, .multCritico, .probCritico, .fuerza, .danoCritico]
        case .botas: return [.velMovimiento, .fuerza, .vida, .regenFuria]
        case .amuleto: return [.reutilizacion, .velAtaque, .velMovimiento, .fuerza, .danoCritico]
        case .anillo1, .anillo2: return [.probCritico, .danoCritico, .multVulnerable, .fuerza, .reutilizacion, .vida]
        default: return [.multCritico, .multTodo, .danoArma, .fuerza, .vida, .probCritico]
        }
    }

    /// Convierte un objeto leído en lo que la build pide para esa ranura.
    static func meta(de o: Objeto) -> Meta {
        // El golpe maestro primero: es lo que más se ha querido potenciar.
        let orden = Stat.allCases.filter { o.stats[$0] != nil }
        let prioridades = o.maestro + orden.filter { !o.maestro.contains($0) }
        let texto = (o.esUnico ? o.poderUnico : o.aspecto).trimmingCharacters(in: .whitespacesAndNewlines)
        // Los afijos que vienen de una web se guardan aparte: no entran en `stats` (no siempre traen número).
        let libres = o.lineas?.filter { $0.esLibre } ?? []
        return Meta(prioridades: prioridades, poder: o.esUnico ? o.nombre : o.aspecto, engarces: o.engarces,
                    valores: o.stats.isEmpty ? nil : o.stats, nombre: o.nombre,
                    poderTexto: texto.isEmpty ? nil : texto, tipo: o.tipo,
                    afijosLibres: libres.isEmpty ? nil : libres)
    }

    /// Build nueva y vacía de verdad: sin piezas, sin afijos, sin Paragon, sin dijes y sin hoja de daño.
    @discardableResult
    func crearBuildVacia() -> UUID {
        var b = Build(nombre: "Build \(builds.count + 1)", metas: [:], avisos: nil, paragon: nil,
                      dijes: nil, dijesGuardados: nil, equipo: nil, dano: nil)
        b.clase = clase
        builds.append(b)
        return b.id
    }

    func crearDesdeEquipo() {
        var b = Build(nombre: "Build \(builds.count + 1)")
        for (r, o) in equipo { b.metas[r] = Self.meta(de: o) }
        builds.append(b)
    }

    func usar(_ o: Objeto, en ranura: Ranura, build id: UUID) {
        guard let i = builds.firstIndex(where: { $0.id == id }) else { return }
        builds[i].metas[ranura] = Self.meta(de: o)
    }

    /// Mezcla varias builds. El orden de `fuentes` desempata: manda la primera.
    /// No simula daño: elige lo que más se repite y lo que antes aparece en las listas.
    func mezclar(_ fuentes: [Build]) {
        var mixta = Build(nombre: "Mixta \(builds.count + 1)")
        var avisos: [String] = []
        var usados: Set<String> = []  // un mismo aspecto no se acumula en dos ranuras

        for r in Ranura.allCases {
            let metas = fuentes.map { meta(r, en: $0) }

            var puntos: [Stat: Int] = [:]
            for m in metas {
                for (i, s) in m.prioridades.enumerated() { puntos[s, default: 0] += max(10 - i, 1) }
            }
            let orden = Stat.allCases.filter { puntos[$0] != nil }.sorted { puntos[$0]! > puntos[$1]! }

            var votos: [String: Int] = [:]
            for m in metas where !m.poder.isEmpty { votos[Comparador.clave(m.poder), default: 0] += 1 }
            let candidatos = metas.enumerated()
                .filter { !$0.element.poder.isEmpty }
                .sorted {
                    let a = votos[Comparador.clave($0.element.poder)]!, b = votos[Comparador.clave($1.element.poder)]!
                    return a != b ? a > b : $0.offset < $1.offset
                }
                .map(\.element)
            let elegido = candidatos.first { !usados.contains(Comparador.clave($0.poder)) }
            if let e = elegido { usados.insert(Comparador.clave(e.poder)) }
            if votos.count > 1 {
                let otros = Set(candidatos.map(\.poder)).subtracting([elegido?.poder ?? ""])
                avisos.append("\(r.rawValue): elegido «\(elegido?.poder ?? "ninguno")». Descartado: \(otros.sorted().joined(separator: " / "))")
            }

            let engarces = elegido?.engarces ?? metas.first { !$0.engarces.isEmpty }?.engarces ?? []
            mixta.metas[r] = Meta(prioridades: Array(orden.prefix(5)), poder: elegido?.poder ?? "", engarces: engarces)
        }
        mixta.avisos = avisos
        builds.append(mixta)
        activa = mixta.id
    }

    /// Importa el texto de una página de D4Builds (equipo y/o paragon) y lo guarda en la build del mismo nombre.
    /// Para otras fuentes usa un importador específico si reconoce la estructura; nunca inventa datos.
    func importar(_ texto: String) -> String {
        if let jsonD4 = Importador.crearD4BuildsNormalizado(texto) {
            return importarBuild(jsonD4)
        }

        let equipo = Importador.crear(texto) ?? Importador.crearMaxroll(texto)
        let paragon = Importador.paragon(texto)
        guard equipo != nil || paragon != nil else {
            return "No veo ni equipo ni paragon. Espera a que cargue del todo y repite."
        }
        let nombre: String
        if let n = equipo?.nombre, !n.isEmpty, n != "Build de D4Builds", n != "Build de Maxroll" {
            nombre = n
        } else if texto.localizedCaseInsensitiveContains("Maxroll") {
            nombre = Importador.titulo(texto) ?? "Build de Maxroll"
        } else {
            nombre = equipo?.nombre ?? Importador.titulo(texto) ?? "Build de D4Builds"
        }
        var b = Build(nombre: nombre)
        if let e = equipo {
            b.metas = e.metas
            var avisos = e.avisos ?? []
            let extras = Importador.extrasMaxroll(texto)
            for clave in ["objetos", "afijos", "habilidades", "modificadores", "paragon", "glifos", "runas", "talismanes"] {
                if let valores = extras[clave], !valores.isEmpty {
                    avisos.append("\(clave.capitalized): " + valores.joined(separator: " · "))
                }
            }
            b.avisos = avisos.isEmpty ? nil : avisos
            b.clase = e.clase
        }
        if let p = paragon { b.paragon = p }
        return importarBuild(b)
    }

    /// Guarda una build ya convertida por un importador de web (D4Builds, Maxroll…).
    /// Si ya existe otra con el mismo nombre se sobrescribe de verdad (conservando su `id`, para no
    /// perder la referencia): equipo, lo que pide cada ranura, Paragon, daño y avisos. Solo se
    /// conserva lo que la fuente no trae; nunca se inventa ni se borra un dato que la web no da.
    @discardableResult
    func importarBuild(_ nueva: Build) -> String {
        var b = nueva
        var creada = true
        if let i = builds.firstIndex(where: { $0.nombre == b.nombre }) {
            let vieja = builds[i]
            b.id = vieja.id
            creada = false
            if b.equipo == nil { b.equipo = vieja.equipo }
            if b.metas.isEmpty { b.metas = vieja.metas }
            if b.paragon == nil { b.paragon = vieja.paragon }
            if b.dano == nil { b.dano = vieja.dano }
            if b.dijes == nil { b.dijes = vieja.dijes }
            if b.dijesGuardados == nil { b.dijesGuardados = vieja.dijesGuardados }
            if b.avisos == nil { b.avisos = vieja.avisos }
            if b.clase == nil { b.clase = vieja.clase }
            builds[i] = b
        } else {
            builds.append(b)
        }
        activa = b.id

        // Corrige automáticamente el Paragon importado: resuelve nombres ES/EN,
        // fija planoID y coloca los tableros/nodos sin que el usuario haga nada.
        normalizarParagonBuild(id: b.id, clase: b.clase ?? .barbaro)
        if let i = builds.firstIndex(where: { $0.id == b.id }) {
            b = builds[i]
        }
        _ = traducirTodo()

        let piezas = b.equipo?.count ?? b.metas.count
        let libresEquipo = (b.equipo?.values.flatMap { $0.lineas ?? [] } ?? []).filter { $0.esLibre }.count
        let libresMetas = b.metas.values.compactMap { $0.afijosLibres }.flatMap { $0 }.count
        let libres = libresEquipo + libresMetas
        let habilidades = b.dano?.misHabilidades?.count ?? 0
        let tableros = b.paragon?.tableros.count ?? 0
        var partes: [String] = ["\(piezas) piezas"]
        if libres > 0 { partes.append("\(libres) afijos de la web") }
        if habilidades > 0 { partes.append("\(habilidades) habilidades") }
        if tableros > 0 { partes.append("\(tableros) tableros de Paragon") }
        return "\(creada ? "Creada" : "Actualizada"): \(b.nombre), con \(partes.joined(separator: ", ")). Está en Builds."
    }

    /// Importa una build desde el HTML de op.gg.
    func importarOPGG(_ html: String) -> String {
        guard let e = ImportadorOPGG.crear(html) else {
            return "No encuentro el equipo en esa página de op.gg. Espera a que cargue del todo y repite."
        }
        let i = builds.firstIndex { $0.nombre == e.nombre }
        var b = i.map { builds[$0] } ?? Build(nombre: e.nombre)
        b.metas = e.metas
        b.avisos = e.avisos
        if let i { builds[i] = b } else { builds.append(b) }
        activa = b.id
        return "\(i == nil ? "Creada" : "Actualizada"): \(e.nombre), con \(e.metas.count) piezas. Está en Builds."
    }

    /// Dibujo del juego para una ranura vacía: el de una pieza de esa ranura de alguna build importada.
    func iconoRanura(_ r: Ranura) -> String? {
        for b in builds { if let u = b.metas[r]?.iconoURL { return u } }
        return nil
    }

    func anadirNodoBuild(_ n: Nodo, buildID: UUID, indice: Int) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }),
              let p = builds[i].paragon, p.tableros.indices.contains(indice) else { return }
        builds[i].paragon?.tableros[indice].nodos.append(n)
    }

    func quitarNodosBuild(buildID: UUID, indice: Int, en posiciones: IndexSet) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }),
              let p = builds[i].paragon, p.tableros.indices.contains(indice) else { return }
        builds[i].paragon?.tableros[indice].nodos.remove(atOffsets: posiciones)
    }

    func anadirDijeBuild(_ n: Nodo, buildID: UUID) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }) else { return }
        builds[i].dijes = (builds[i].dijes ?? []) + [n]
    }

    func quitarDijesBuild(buildID: UUID, en posiciones: IndexSet) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }) else { return }
        var l = builds[i].dijes ?? []
        l.remove(atOffsets: posiciones)
        builds[i].dijes = l
    }

    func guardarGlifoBuild(_ n: Nodo, buildID: UUID, indice: Int) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }),
              let p = builds[i].paragon, p.tableros.indices.contains(indice) else { return }
        builds[i].paragon?.tableros[indice].aplicarGlifo(n)
    }

    func guardarGlifoMio(_ n: Nodo, indice: Int) {
        guard tableroConGlifo(n.nombre, salvo: indice) == nil else { return }   // no se repiten
        asegurarTableros(indice + 1)
        miParagon.tableros[indice].aplicarGlifo(n)
    }

    func anadirNodoMio(_ n: Nodo, indice: Int) {
        asegurarTableros(indice + 1)
        miParagon.tableros[indice].nodos.append(n)
    }

    func quitarNodosMios(indice: Int, en posiciones: IndexSet) {
        guard miParagon.tableros.indices.contains(indice) else { return }
        miParagon.tableros[indice].nodos.remove(atOffsets: posiciones)
    }

    func asegurarTableros(_ n: Int) {
        while miParagon.tableros.count < n { miParagon.tableros.append(Tablero()) }
    }

    /// Las builds también tienen 5 tableros fijos.
    func asegurarTablerosBuild(_ id: UUID, _ n: Int) {
        guard let i = builds.firstIndex(where: { $0.id == id }) else { return }
        if builds[i].paragon == nil { builds[i].paragon = Paragon() }
        while (builds[i].paragon?.tableros.count ?? 0) < n { builds[i].paragon?.tableros.append(Tablero()) }
    }

    /// Normaliza un Paragon recién importado sin intervención del usuario:
    /// - resuelve tablero/glifo/nodo por nombre EN o ES;
    /// - fija planoID y cinco posiciones reales;
    /// - conserva y valida las casillas activas;
    /// - coloca automáticamente los tableros según posiciones o puertas activas.
    func normalizarParagonBuild(id: UUID, clase: Clase) {
        guard let bi = builds.firstIndex(where: { $0.id == id }),
              var paragon = builds[bi].paragon else { return }

        var gastados = 0
        for i in paragon.tableros.indices {
            var t = paragon.tableros[i]

            var plano: PlanoTablero?
            if let idPlano = t.planoID, !idPlano.isEmpty {
                plano = Planos.porID(idPlano)
            }
            if plano == nil, !t.nombre.isEmpty {
                plano = Planos.buscar(t.nombre, clase: clase)
            }

            if let p = plano {
                t.planoID = p.id
                if t.nombre.isEmpty { t.nombre = p.nombre }

                if i == 0, t.mapaX == nil || t.mapaY == nil {
                    t.mapaX = 0; t.mapaY = 0
                }

                if let activos = t.activosLista {
                    t.activosLista = activos.filter { p.porIndice[$0] != nil }.sorted()
                    gastados += t.activosLista?.count ?? 0
                }

                if !t.glifo.isEmpty {
                    if let es = CatalogoMaxroll.glifoES(t.glifo, clase: clase)
                        ?? ParagonES.glifo(t.glifo, clase: clase)?.es {
                        t.glifo = es
                    } else if let g = ParagonES.glifos(de: clase).first(where: {
                        Comparador.clave($0.es) == Comparador.clave(t.glifo)
                    }) {
                        t.glifo = g.es
                    }
                }

                if t.nodosLista == nil {
                    t.nodosLista = (t.activosLista ?? []).compactMap { casilla -> Nodo? in
                        guard let n = p.porIndice[casilla], n.tipo != .normal,
                              n.tipo != .puerta, n.tipo != .hueco else { return nil }
                        var nombre = p.nombreEs(n)
                        if n.tipo == .raro, let raro = GuiaNodos.raro(p.id, n.nombre) {
                            nombre = raro.es
                        } else if n.tipo == .legendario, let legendario = GuiaNodos.legendario(p.id) {
                            nombre = legendario.nombre
                        }
                        let oficial = Traductor.es(n.nombre)
                        if oficial != n.nombre { nombre = oficial }
                        if nombre.isEmpty { return nil }
                        var nodo = Nodo()
                        nodo.nombre = nombre
                        nodo.texto = n.nombre
                        return nodo
                    }
                }
            }

            paragon.tableros[i] = t
        }

        paragon.gastados = gastados > 0 ? gastados : paragon.gastados
        // Completa solo la estructura fija de cinco tableros. Los tableros sin datos
        // siguen visibles como «vacíos», pero nunca se inventan nombres, nodos ni glifos.
        while paragon.tableros.count < 5 { paragon.tableros.append(Tablero()) }
        builds[bi].paragon = paragon

        colocarTablerosImportadosBuild(id: id, clase: clase)
    }

    /// Coloca el tablero inicial y los siguientes automáticamente basándose en las puertas activas.
    func colocarTablerosImportadosBuild(id: UUID, clase: Clase) {
        guard let bi = builds.firstIndex(where: { $0.id == id }),
              var paragon = builds[bi].paragon else { return }

        var ocupadas: [(Int, Int)] = []
        if var primero = paragon.tableros.first {
            primero.mapaX = 0
            primero.mapaY = 0
            primero.giro = 0
            paragon.tableros[0] = primero
            ocupadas.append((0, 0))
        }

        for i in 1..<paragon.tableros.count {
            var t = paragon.tableros[i]
            if let x = t.mapaX, let y = t.mapaY, !ocupadas.contains(where: { $0 == (x, y) }) {
                ocupadas.append((x, y)); paragon.tableros[i] = t; continue
            }

            guard t.planoID.flatMap({ Planos.porID($0) }) != nil
                    || Planos.buscar(t.nombre, clase: clase) != nil else { continue }

            var puesto = false
            for j in (0..<i).reversed() {
                let base = paragon.tableros[j]
                guard let bx = base.mapaX, let by = base.mapaY else { continue }
                let activos = Set(base.activosLista ?? [])
                let planoBase = base.planoID.flatMap({ Planos.porID($0) })
                    ?? Planos.buscar(base.nombre, clase: clase)
                guard let planoBase else { continue }

                for lado in Lado.allCases {
                    let vector = lado.vector
                    let x = bx + vector.0
                    let y = by + vector.1
                    if ocupadas.contains(where: { $0 == (x, y) }) { continue }
                    let tienePuertaActiva = planoBase.nodos.contains { n in
                        n.tipo == .puerta && activos.contains(n.id)
                    }
                    if tienePuertaActiva {
                        t.mapaX = x; t.mapaY = y
                        paragon.tableros[i] = t
                        ocupadas.append((x, y))
                        puesto = true
                        break
                    }
                }
                if puesto { break }
            }

        }

        builds[bi].paragon = paragon
    }

    /// Pasa a un tablero lo leído de una foto o de una web, sin tocar su posición ni sus nodos marcados.
    func aplicarLectura(_ t: Tablero, en indice: Int) {
        asegurarTableros(indice + 1)
        var m = miParagon.tableros[indice]
        if !t.nombre.isEmpty { m.nombre = t.nombre }
        if !t.glifo.isEmpty && m.glifoNombreFoto == nil && tableroConGlifo(t.glifo, salvo: indice) == nil { m.glifo = t.glifo }
        if let g = t.glifoNombreFoto, tableroConGlifo(g, salvo: indice) == nil { m.glifoNombreFoto = g }
        if t.puntos != nil { m.puntos = t.puntos }
        for a in Tablero.atributos where t[keyPath: a.ruta] != nil { m[keyPath: a.ruta] = t[keyPath: a.ruta] }
        miParagon.tableros[indice] = m
    }

    func copiarNombres(de p: Paragon) {
        asegurarTableros(p.tableros.count)
        for (i, t) in p.tableros.enumerated() where miParagon.tableros[i].nombre.isEmpty {
            miParagon.tableros[i].nombre = t.nombre
        }
    }

    // MARK: Editar lo ya guardado

    func cambiarNodoBuild(_ n: Nodo, buildID: UUID, indice: Int) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }),
              let p = builds[i].paragon, p.tableros.indices.contains(indice),
              let j = p.tableros[indice].nodos.firstIndex(where: { $0.id == n.id }) else { return }
        builds[i].paragon?.tableros[indice].nodos[j] = n
    }

    func cambiarNodoMio(_ n: Nodo, indice: Int) {
        guard miParagon.tableros.indices.contains(indice),
              let j = miParagon.tableros[indice].nodos.firstIndex(where: { $0.id == n.id }) else { return }
        miParagon.tableros[indice].nodos[j] = n
    }

    func cambiarDijeBuild(_ n: Nodo, buildID: UUID) {
        guard let i = builds.firstIndex(where: { $0.id == buildID }),
              let j = builds[i].dijes?.firstIndex(where: { $0.id == n.id }) else { return }
        builds[i].dijes?[j] = n
    }

    // MARK: Huecos del talismán (cada dije tiene su hueco fijo)

    /// Da un hueco (0…5) a cada dije que no lo tenga o lo tenga repetido, respetando los que ya lo tienen.
    static func asignarHuecos(_ l: [Nodo]) -> [Nodo] {
        var r = l
        var usados = Set<Int>()
        for i in r.indices where !r[i].esSello {
            if let h = r[i].hueco, (0..<6).contains(h), !usados.contains(h) { usados.insert(h) } else { r[i].hueco = nil }
        }
        for i in r.indices where !r[i].esSello && r[i].hueco == nil {
            if let h = (0..<6).first(where: { !usados.contains($0) }) { r[i].hueco = h; usados.insert(h) }
        }
        return r
    }

    /// Repara los huecos (copias antiguas, restauraciones…). No hace nada si ya están bien.
    func ordenarHuecos() {
        let n = Self.asignarHuecos(misDijes)
        if n.map(\.hueco) != misDijes.map(\.hueco) { misDijes = n }
    }

    /// Huecos de dije que da el sello puesto. Sin sello no hay ninguno: todos quedan con candado.
    var huecosDelSello: Int {
        guard let s = misDijes.first(where: { $0.esSello }) else { return 0 }
        return s.huecosTotales
    }

    /// Cierra los huecos que el sello actual no da: el dije que llevaban pasa a guardados.
    /// Si el sello nuevo da más huecos no hace falta nada: se destapan solos.
    func ajustarHuecos() {
        let n = huecosDelSello
        let sobran = misDijes.filter { !$0.esSello && ($0.hueco ?? 0) >= n }
        guard !sobran.isEmpty else { return }
        for d in sobran { guardarEnReserva(d) }
        misDijes.removeAll { !$0.esSello && ($0.hueco ?? 0) >= n }
    }

    /// Pone un dije en el hueco `k` si está libre y abierto; si no, en el primer hueco libre de los que da el sello.
    @discardableResult
    func colocarDije(_ n: Nodo, en k: Int?) -> Bool {
        let abiertos = min(huecosDelSello, 6)
        let ocupados = Set(misDijes.filter { !$0.esSello }.compactMap(\.hueco))
        var destino: Int?
        if let k, (0..<abiertos).contains(k), !ocupados.contains(k) { destino = k }
        else { destino = (0..<abiertos).first { !ocupados.contains($0) } }
        guard let h = destino else { return false }
        var d = n
        d.sello = nil
        d.hueco = h
        misDijes.append(d)
        sacarDeReserva(d)
        return true
    }

    /// Cambia el dije de un hueco por otro, sin tocar los demás huecos. El que estaba se queda guardado.
    func reemplazarDije(_ n: Nodo, enHueco k: Int) {
        if let viejo = misDijes.first(where: { !$0.esSello && $0.hueco == k }) { guardarEnReserva(viejo) }
        misDijes.removeAll { !$0.esSello && $0.hueco == k }
        var d = n
        d.sello = nil
        d.hueco = k
        misDijes.append(d)
        sacarDeReserva(d)
    }

    // MARK: Dijes y sellos guardados (quitados del talismán pero sin perder la foto)

    private func guardarEnReserva(_ n: Nodo) {
        var d = n
        d.hueco = nil
        let c = Comparador.clave(d.nombre)
        dijesGuardados.removeAll { Comparador.clave($0.nombre) == c }
        dijesGuardados.append(d)
    }

    private func sacarDeReserva(_ n: Nodo) {
        let c = Comparador.clave(n.nombre)
        if dijesGuardados.contains(where: { Comparador.clave($0.nombre) == c }) {
            dijesGuardados.removeAll { Comparador.clave($0.nombre) == c }
        }
    }

    /// Quita un dije o el sello del talismán, pero lo deja guardado.
    /// Si es el sello, los huecos que daba se cierran y sus dijes también pasan a guardados.
    func quitarMio(_ n: Nodo) {
        guard let j = misDijes.firstIndex(where: { $0.id == n.id }) else { return }
        let d = misDijes.remove(at: j)
        guardarEnReserva(d)
        if d.esSello { ajustarHuecos() }
    }

    /// Borra de verdad un dije guardado.
    func descartarGuardado(_ n: Nodo) {
        dijesGuardados.removeAll { $0.id == n.id }
    }

    /// Guardados que no están puestos ahora: sellos o dijes.
    func guardadosLibres(sello: Bool) -> [Nodo] {
        let puestos = Set(misDijes.map { Comparador.clave($0.nombre) })
        return dijesGuardados.filter { $0.esSello == sello && !puestos.contains(Comparador.clave($0.nombre)) }
    }

    /// Pone un dije guardado en el hueco `k` (si había otro, ese pasa a guardados). Falso si el hueco no está abierto.
    @discardableResult
    func ponerGuardado(_ n: Nodo, enHueco k: Int) -> Bool {
        guard (0..<min(huecosDelSello, 6)).contains(k) else { return false }
        if misDijes.contains(where: { !$0.esSello && $0.hueco == k }) {
            reemplazarDije(n, enHueco: k)
            return true
        }
        return colocarDije(n, en: k)
    }

    /// Cambia el sello. El anterior se queda guardado. Si el nuevo da menos huecos, los que sobran
    /// se cierran y sus dijes pasan a guardados; si da más, se destapan.
    func ponerSello(_ n: Nodo) {
        if let viejo = misDijes.first(where: { $0.esSello }) { guardarEnReserva(viejo) }
        misDijes.removeAll { $0.esSello }
        var s = n
        s.sello = true
        s.hueco = nil
        misDijes.insert(s, at: 0)
        sacarDeReserva(s)
        ajustarHuecos()
    }

    func cambiarDijeMio(_ n: Nodo) {
        guard let j = misDijes.firstIndex(where: { $0.id == n.id }) else { return }
        misDijes[j] = n
        if n.esSello { ajustarHuecos() }   // corregir el texto del sello puede cambiar sus huecos
    }

    // MARK: Vista de una build (ver `init(build:padre:)`)

    /// Vuelca en la build lo que se ha cambiado en su vista. `clave` dice qué parte cambió.
    func actualizarBuild(_ id: UUID, desde p: Datos, clave: String) {
        guard let i = builds.firstIndex(where: { $0.id == id }) else { return }
        switch clave {
        case "equipo2":
            if p.cambiandoClase { builds[i].equipo = p.equipo.isEmpty ? nil : p.equipo; return }
            // Las piezas cambiadas pasan también a lo que la build «pide» (para comparar), sin perder su dibujo.
            let antes = builds[i].equipo ?? [:]
            for r in Ranura.allCases {
                guard let nueva = p.equipo[r], !(antes[r]?.mismaPieza(nueva) ?? false) else { continue }
                var m = Self.meta(de: nueva)
                if let viejo = builds[i].metas[r] {
                    m.iconoURL = viejo.iconoURL
                    m.poderIngles = viejo.poderIngles
                }
                builds[i].metas[r] = m
            }
            builds[i].equipo = p.equipo.isEmpty ? nil : p.equipo
        case "paragon":
            builds[i].paragon = p.miParagon
        case "dijes":
            builds[i].dijes = p.misDijes
        case "dijesGuardados":
            builds[i].dijesGuardados = p.dijesGuardados.isEmpty ? nil : p.dijesGuardados
        case "dano":
            builds[i].dano = p.dano
        case "otrasClases":
            builds[i].otrasClases = p.otrasClases.isEmpty ? nil : p.otrasClases
        case "clase":
            // Lo que la build pide en cada ranura es de la clase que se deja: se guarda y se carga el de la nueva.
            let vieja = builds[i].clase ?? .barbaro
            var guardadas = builds[i].metasOtras ?? [:]
            guardadas[vieja] = builds[i].metas
            builds[i].metas = guardadas.removeValue(forKey: p.clase) ?? [:]
            builds[i].metasOtras = guardadas.isEmpty ? nil : guardadas
            builds[i].clase = p.clase
        default:
            break
        }
    }

    /// Pasa por la tabla de traducciones los nombres de tableros, glifos, nodos y dijes. Devuelve cuántos cambió.
    func traducirTodo() -> Int {
        var cambios = 0
        func tr(_ s: String) -> String {
            let n = Traductor.es(s)
            if n != s { cambios += 1 }
            return n
        }
        func lista(_ l: [Nodo]) -> [Nodo] {
            l.map { var n = $0; n.nombre = tr(n.nombre); return n }
        }
        func tab(_ x: Tablero) -> Tablero {
            var y = x
            y.nombre = tr(y.nombre)
            y.glifo = tr(y.glifo)
            y.glifoNombreFoto = y.glifoNombreFoto.map { tr($0) }
            y.nodos = lista(y.nodos)
            return y
        }
        for i in builds.indices {
            if var p = builds[i].paragon {
                p.tableros = p.tableros.map { tab($0) }
                builds[i].paragon = p
            }
            if let d = builds[i].dijes { builds[i].dijes = lista(d) }
        }
        miParagon.tableros = miParagon.tableros.map { tab($0) }
        misDijes = lista(misDijes)
        dijesGuardados = lista(dijesGuardados)
        return cambios
    }

    private func guardar<T: Encodable>(_ v: T, _ clave: String) {
        if let id = perfilBuild {
            // Vista de una build: nada va a UserDefaults, se vuelca en la build del padre.
            if clave != "builds" && clave != "activa" { padre?.actualizarBuild(id, desde: self, clave: clave) }
            return
        }
        UserDefaults.standard.set(try? JSONEncoder().encode(v), forKey: clave)
        programarVolcado()
    }

    /// Escribe el archivo de copia 2 segundos después del último cambio.
    private func programarVolcado() {
        tareaVolcado?.cancel()
        let t = DispatchWorkItem { [weak self] in self?.volcarArchivo() }
        tareaVolcado = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: t)
    }
    private static func cargar<T: Decodable>(_ clave: String) -> T? {
        UserDefaults.standard.data(forKey: clave).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }
}

// MARK: Cada glifo, en un solo tablero

extension Datos {
    /// Mi tablero (0 = el 1), distinto de `salvo`, que ya lleva ese glifo. nil si está libre.
    func tableroConGlifo(_ nombre: String, salvo: Int) -> Int? {
        func clave(_ s: String) -> String {
            Glifos.buscar(s, clase: clase)?.id ?? Comparador.clave(Traductor.es(s))
        }
        let buscado = clave(nombre)
        guard !buscado.isEmpty else { return nil }
        return miParagon.tableros.indices.first { i in
            guard i != salvo else { return false }
            let t = miParagon.tableros[i]
            if let g = GlifoCalculo.glifo(de: t, clase: clase) { return g.id == buscado }
            return clave(t.glifoNombreFoto ?? t.glifo) == buscado
        }
    }
}
