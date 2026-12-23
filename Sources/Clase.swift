import SwiftUI

/// Las ocho clases del juego. El valor es el nombre que usan los datos del juego («clase» en los JSON de tableros).
enum Clase: String, Codable, CaseIterable, Identifiable {
    case barbaro = "Barbarian"
    case druida = "Druid"
    case nigromante = "Necromancer"
    case hechicero = "Sorcerer"
    case picaro = "Rogue"
    case espiritista = "Spiritborn"
    case paladin = "Paladin"
    case brujo = "Warlock"

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .barbaro: return "Bárbaro"
        case .druida: return "Druida"
        case .nigromante: return "Nigromante"
        case .hechicero: return "Hechicero"
        case .picaro: return "Pícaro"
        case .espiritista: return "Espiritista"
        case .paladin: return "Paladín"
        case .brujo: return "Brujo"
        }
    }

    /// Texto JSON con los tableros del Paragon de la clase (Sources/TablerosDatos*.swift).
    var tablerosJSON: String {
        switch self {
        case .barbaro: return TablerosDatos.json
        case .druida: return TablerosDatosDruida.json
        case .nigromante: return TablerosDatosNigromante.json
        case .hechicero: return TablerosDatosHechicero.json
        case .picaro: return TablerosDatosPicaro.json
        case .espiritista: return TablerosDatosEspiritista.json
        case .paladin: return TablerosDatosPaladin.json
        case .brujo: return TablerosDatosBrujo.json
        }
    }

    /// Habilidades, glifos, guía de nodos y pericia con armas: por ahora solo están cargados del Bárbaro.
    /// Se irán activando clase a clase (basta con añadir la clase aquí cuando sus datos estén).
    var tieneGuiaCompleta: Bool { self == .barbaro }

    /// Lista de habilidades (puntos, barra y daño por habilidad): cargada para las 8 clases.
    /// El árbol con variantes y modificadores, los glifos y la guía de nodos llegan más adelante.
    var tieneListaHabilidades: Bool { true }

    /// Mecánica propia de cada clase (la fila que antes decía «Pericia con armas» solo para el Bárbaro).
    /// Los nombres son los del juego en español; los textos están en Recursos/mecanicas_clases.json.
    var mecanicaNombre: String {
        switch self {
        case .barbaro: return "Pericia con armas"
        case .druida: return "Favores de espíritu"
        case .nigromante: return "Libro de Muertos"
        case .hechicero: return "Encantamientos"
        case .picaro: return "Especialización"
        case .espiritista: return "Sala de los espíritus"
        case .paladin: return "Juramentos"
        case .brujo: return "Esquirlas de alma"
        }
    }

    /// Símbolo de la fila de la mecánica (SF Symbols).
    var mecanicaIcono: String {
        switch self {
        case .barbaro: return "scope"
        case .druida: return "leaf"
        case .nigromante: return "book.closed"
        case .hechicero: return "wand.and.stars"
        case .picaro: return "eye"
        case .espiritista: return "pawprint"
        case .paladin: return "shield.lefthalf.filled"
        case .brujo: return "flame"
        }
    }

    /// Reconoce la clase en un texto (enlace de una build, nombre de clase de op.gg o d4builds…).
    static func detectar(en texto: String) -> Clase? {
        let t = texto.lowercased()
            .folding(options: .diacriticInsensitive, locale: .current)
        let claves: [(Clase, [String])] = [
            (.barbaro, ["barbarian", "barbaro"]),
            (.druida, ["druid"]),
            (.nigromante, ["necromancer", "nigromante"]),
            (.hechicero, ["sorcerer", "hechicer"]),
            (.picaro, ["rogue", "picaro"]),
            (.espiritista, ["spiritborn", "espiritista"]),
            (.paladin, ["paladin"]),
            (.brujo, ["warlock", "brujo"]),
        ]
        for (c, palabras) in claves where palabras.contains(where: { t.contains($0) }) { return c }
        return nil
    }
}

/// Como SoloConGuia, pero para la lista de habilidades (las 8 clases).
struct SoloConHabilidades<Contenido: View>: View {
    @EnvironmentObject var datos: Datos
    let titulo: String
    @ViewBuilder let contenido: () -> Contenido

    var body: some View {
        if datos.clase.tieneListaHabilidades {
            contenido()
        } else {
            ContentUnavailableView(
                titulo,
                systemImage: "hourglass",
                description: Text("Aún no están cargadas las habilidades de \(datos.clase.nombre).")
            )
            .fondoD4()
            .navigationTitle(titulo)
        }
    }
}

/// Se usa donde una pantalla solo tiene datos del Bárbaro: con otra clase avisa en vez de enseñar datos que no son suyos.
struct SoloConGuia<Contenido: View>: View {
    @EnvironmentObject var datos: Datos
    let titulo: String
    @ViewBuilder let contenido: () -> Contenido

    var body: some View {
        if datos.clase.tieneGuiaCompleta {
            contenido()
        } else {
            ContentUnavailableView(
                titulo,
                systemImage: "hourglass",
                description: Text("Aún no están cargados los datos de \(datos.clase.nombre). Hoy solo están los del Bárbaro; los de cada clase se añaden uno a uno.")
            )
            .fondoD4()
            .navigationTitle(titulo)
        }
    }
}

/// Selector de clase del perfil (mi personaje o una build). Cada clase guarda su equipo, Paragon, dijes y daño;
/// cambiar de clase no borra nada. Las clases con datos llevan un punto.
struct SelectorClase: View {
    @EnvironmentObject var datos: Datos

    var body: some View {
        Picker("Clase", selection: Binding(
            get: { datos.clase },
            set: { datos.cambiarClase($0) })
        ) {
            ForEach(Clase.allCases) { c in
                Text(datos.tieneDatos(c) ? c.nombre + " ●" : c.nombre).tag(c)
            }
        }
        Text("Cada clase tiene su propio equipo, Paragon, dijes y daño en este perfil. Al cambiar de clase no se pierde nada.")
            .font(.footnote).foregroundStyle(.secondary)
        if datos.clase.tieneListaHabilidades && !datos.clase.tieneGuiaCompleta {
            Text("De \(datos.clase.nombre) están los tableros del Paragon con nombres en español, los glifos con sus efectos y el árbol de habilidades (mejoras en español, con descripción). La guía de nodos raros y legendarios llega más adelante.")
                .font(.footnote).foregroundStyle(.secondary)
        } else if !datos.clase.tieneGuiaCompleta {
            Text("De \(datos.clase.nombre) ya están los tableros del Paragon y los glifos con sus efectos. Las habilidades y la guía de nodos llegan clase a clase (ahora solo Bárbaro).")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}
