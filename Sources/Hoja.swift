import SwiftUI

extension Datos {
    /// Lee capturas de la hoja del personaje y guarda lo que reconozca. Devuelve el mensaje para mostrar.
    @MainActor func leerHoja(_ imgs: [UIImage]) async -> String {
        var leidos: Set<Campo> = []
        for img in imgs {
            guard let lineas = try? await Lector.leer(img) else { continue }
            for (c, v) in LectorPersonaje.leer(lineas) { dano.valores[c] = v; leidos.insert(c) }
        }
        // Si había guardada una velocidad imposible, se quita.
        if let v = dano.valores[.velArma], !Dano.velocidadValida(v) { dano.valores[.velArma] = nil }
        return leidos.isEmpty
            ? "No he reconocido ningún dato. Haz la captura más cercana, con las etiquetas legibles."
            : "Leídos \(leidos.count) valores."
    }
}

/// La hoja de estadísticas, con los mismos apartados, nombres y formato que en el juego.
struct EstadisticasVista: View {
    @EnvironmentObject var datos: Datos
    @State private var estado = ""

    private struct Apartado: Identifiable {
        let titulo: String
        let campos: [Campo]
        var id: String { titulo }
    }

    private static let secciones: [Apartado] = [
        Apartado(titulo: "Estadísticas principales", campos: [.nivel, .fuerza, .inteligencia, .voluntad, .destreza]),
        Apartado(titulo: "Armadura y resistencias", campos: [.dureza, .armadura, .resFisica, .resFuego, .resRayos, .resFrio, .resVeneno, .resSombra]),
        Apartado(titulo: "Ofensiva", campos: [.armaContundente, .armaDoble, .armaCortante, .velArma, .velAtaque, .probCritico, .danoCritico,
                      .vulnerable, .todo, .fisico, .danoFuego, .danoRayos, .danoFrio, .danoSagrado, .danoVeneno, .danoSombra,
                      .cercanos, .elite, .saludables, .heridos, .estadoSaludable, .fortificado, .vesania, .espinas]),
        Apartado(titulo: "Defensiva", campos: [.vidaMaxima, .pociones, .curacionRecibida, .bonusFortificacion, .bonusBarrera, .esquivar]),
        Apartado(titulo: "Utilidad", campos: [.furiaMaxima, .reduccionCosteFuria, .regeneracionFuria, .generacionFuria, .furiaAsesinato,
                      .velMovimiento, .reduccionReutilizacion, .golpeSuerte, .perdidaControl, .experiencia, .tamanoTolvanera]),
        Apartado(titulo: "JcJ", campos: [.reduccionDanoJcJ]),
    ]

    /// Datos que el juego solo enseña a veces: salen al final de Ofensiva si tienen valor.
    private static let ocasionales: [Campo] = [.sangrado, .sobrepoder, .probSobrepoder]

    private func campos(_ s: Apartado) -> [Campo] {
        guard s.titulo == "Ofensiva" else { return s.campos }
        return s.campos + Self.ocasionales.filter { (datos.dano.valores[$0] ?? 0) != 0 }
    }

    private func nombre(_ c: Campo) -> String { c.rawValue.replacingOccurrences(of: " (%)", with: "") }

    private func esPorcentaje(_ c: Campo) -> Bool { c.rawValue.hasSuffix("(%)") }

    /// Formato español del juego: 2.902; en porcentajes, siempre un decimal (81,3 %; 7.625,0 %).
    private func estilo(_ c: Campo) -> FloatingPointFormatStyle<Double> {
        let base = FloatingPointFormatStyle<Double>.number
            .locale(Locale(identifier: "es_ES"))
            .grouping(.automatic)
        return esPorcentaje(c)
            ? base.precision(.fractionLength(1))
            : base.precision(.fractionLength(0...2))
    }

    var body: some View {
        NavigationStack {
            List {
                if datos.dano.valores.isEmpty {
                    Section {
                        Text("No hay datos de la hoja guardados.")
                            .foregroundStyle(.secondary)
                    } footer: {
                        Text("Los datos se añaden con las fotos o a mano desde sus pantallas de carga.")
                    }.listRowBackground(Color.clear)
                }
                ForEach(Self.secciones) { s in
                    Section(s.titulo) {
                        ForEach(campos(s)) { c in
                            LabeledContent(nombre(c)) {
                                HStack(spacing: 4) {
                                    if let v = datos.dano.valores[c] {
                                        Text(estilo(c).format(v))
                                            .monospacedDigit()
                                            .foregroundStyle(.primary)
                                    } else {
                                        Text("—").foregroundStyle(.secondary)
                                    }
                                    if esPorcentaje(c) { Text("%").foregroundStyle(.secondary) }
                                }
                            }
                        }
                    }.listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .fondoD4()
            .navigationTitle("Estadísticas")
        }
    }
}

/// La pantalla de objetos: el personaje en el centro (emblema de su clase) y cada pieza en su sitio.
struct ObjetosVista: View {
    @EnvironmentObject var datos: Datos
    @State private var comparando = false

    var body: some View {
        NavigationStack {
            PiezasVista()
                .fondoD4()
                .navigationTitle("Objetos")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { comparando = true } label: {
                            Label("Añadir o comparar objeto", systemImage: "camera")
                        }
                    }
                }
                .sheet(isPresented: $comparando) {
                    CompararVista(comoHoja: true).environmentObject(datos)
                }
        }
    }
}

/// El equipo puesto, colocado como en la pantalla de personaje del juego.
struct PiezasVista: View {
    @EnvironmentObject var datos: Datos

    private enum Hoja: Identifiable {
        case editar(Ranura)
        case anadir(Ranura)
        var id: String {
            switch self {
            case .editar(let r): return "editar-\(r.rawValue)"
            case .anadir(let r): return "anadir-\(r.rawValue)"
            }
        }
    }
    @State private var hoja: Hoja?

    private var propias: [Ranura] { Ranura.visibles(datos.clase, ocupadas: Array(datos.equipo.keys)) }

    /// Izquierda: armadura de cuerpo y la primera arma a dos manos.
    private var izquierda: [Ranura] {
        [.yelmo, .peto, .guantes, .pantalones, .botas, .contundente2M].filter { propias.contains($0) }
    }

    /// Derecha: amuleto y los dos anillos.
    private var derecha: [Ranura] {
        [.amuleto, .anillo1, .anillo2].filter { propias.contains($0) }
    }

    /// Abajo: armas de una mano y la otra arma a dos manos (o el arma a distancia del Pícaro).
    private var abajo: [Ranura] {
        [.manoDerecha, .manoIzquierda, .cortante2M, .distancia].filter { propias.contains($0) }
    }

    private func columna(_ rs: [Ranura]) -> some View {
        VStack(spacing: 10) {
            ForEach(rs) { hueco($0) }
        }
    }

    private func hueco(_ r: Ranura) -> some View {
        let o = datos.equipo[r]
        return Button { hoja = o == nil ? .anadir(r) : .editar(r) } label: {
            VStack(spacing: 3) {
                if let o, !o.nombre.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(o.nombre)
                        .font(.caption2.bold())
                        .foregroundStyle(o.rareza.color)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(width: 76, height: 30, alignment: .bottom)
                } else {
                    Text(r.rawValue)
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(width: 76, height: 30, alignment: .bottom)
                }
                Baldosa(icono: r.icono, rareza: o?.rareza, tam: 62,
                        url: o.flatMap { datos.iconoConocido($0, ranura: r) }, silueta: r.silueta,
                        engarces: o?.engarces ?? [])
                Text(r.rawValue).font(.caption2).foregroundStyle(.secondary)
                    .lineLimit(2).multilineTextAlignment(.center)
            }
            .frame(width: 76)
            .opacity(o == nil ? 0.45 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(o.map { "\(r.rawValue): \($0.nombre)" } ?? "\(r.rawValue): vacío")
        .accessibilityHint(o == nil ? "Toca para añadir una pieza" : "Toca para ver, editar o comparar la pieza")
    }

    /// Los datos de una pieza puesta: nombre, afijos y engarces.
    private func ficha(_ r: Ranura, _ o: Objeto) -> some View {
        Button { hoja = .editar(r) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(r.rawValue).font(.caption).foregroundStyle(.secondary)
                if !o.nombre.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text(o.nombre).font(.subheadline.bold()).foregroundStyle(o.rareza.color)
                }
                ForEach(o.afijos) { FilaAfijoColor(linea: $0).font(.footnote) }
                if o.afijos.isEmpty {
                    Text("Sin afijos guardados").font(.footnote).foregroundStyle(.secondary)
                }
                let engarces = o.engarces.filter { !$0.isEmpty }
                if !engarces.isEmpty {
                    Text("Engarces: " + engarces.joined(separator: ", "))
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(datos.nombrePerfil).font(.headline).multilineTextAlignment(.center)
                HStack(alignment: .top) {
                    columna(izquierda)
                    Spacer(minLength: 0)
                    VStack(spacing: 16) {
                        EmblemaClase(clase: datos.clase, lado: 110)
                        Text(datos.clase.nombre).font(.subheadline)
                        ForEach([Campo.fuerza, .inteligencia, .voluntad, .destreza]) { c in
                            if let v = datos.dano.valores[c] {
                                Text("\(c.rawValue) \(formato(v))").font(.caption)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    Spacer(minLength: 0)
                    columna(derecha)
                }
                if !abajo.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        ForEach(abajo) { hueco($0) }
                    }
                }
                Text("Toca una pieza para verla, editarla o compararla. Toca un hueco vacío para añadirlo.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                ForEach(izquierda + derecha + abajo) { r in
                    if let o = datos.equipo[r] { ficha(r, o) }
                }
            }
            .padding(.horizontal).padding(.bottom)
        }
        .sheet(item: $hoja) { h in
            switch h {
            case .editar(let r): PiezaHoja(ranura: r).environmentObject(datos)
            case .anadir(let r): PiezaNuevaHoja(ranura: r).environmentObject(datos)
            }
        }
    }
}

/// Hoja para añadir una pieza a un hueco vacío, con la barra para cerrarla.
private struct PiezaNuevaHoja: View {
    @Environment(\.dismiss) private var cerrar
    let ranura: Ranura

    var body: some View {
        NavigationStack {
            AnadirEquipo(ranura: ranura)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } }
                }
        }
    }
}

private struct PiezaHoja: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    let ranura: Ranura
    @State private var comparando = false

    var body: some View {
        NavigationStack {
            EditarObjeto(ranura: ranura)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } }
                    ToolbarItem(placement: .primaryAction) { Button("Comparar") { comparando = true } }
                }
        }
        .sheet(isPresented: $comparando) {
            CompararVista(inicial: ranura).environmentObject(datos)
        }
    }
}
