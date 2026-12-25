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

/// La hoja de estadísticas, con los mismos apartados y el mismo orden que en el juego.
struct HojaVista: View {
    @EnvironmentObject var datos: Datos
    @State private var estado = ""
    @AppStorage("hoja_apartado") private var apartado = 0   // 0 = equipo, 1 = estadísticas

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
        Apartado(titulo: "Defensiva", campos: [.vidaMaxima, .pociones, .curacionRecibida, .armadura, .bonusFortificacion, .bonusBarrera, .esquivar]),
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

    /// Vacío mientras no haya dato, para no confundirlo con un cero real.
    private func valor(_ c: Campo) -> Binding<Double?> {
        Binding(get: { datos.dano.valores[c] }, set: { datos.dano.valores[c] = $0 })
    }

    private func nombre(_ c: Campo) -> String { c.rawValue.replacingOccurrences(of: " (%)", with: "") }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Apartado", selection: $apartado) {
                    Text("Equipo").tag(0)
                    Text("Estadísticas").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal).padding(.vertical, 8)
                if apartado == 0 {
                    PiezasVista()
                } else {
                    estadisticas
                }
            }
            .fondoD4()
            .navigationTitle("Personaje")
        }
    }

    private var estadisticas: some View {
            List {
                Section {
                    BotonesImagen { imgs in
                        Task {
                            estado = "Leyendo \(imgs.count) imagen(es)…"
                            estado = await datos.leerHoja(imgs)
                        }
                    }
                    if !estado.isEmpty { Text(estado).font(.footnote) }
                } footer: {
                    Text("Elige todas las capturas de la hoja a la vez. Puedes corregir cualquier número tocándolo.")
                }.listRowBackground(Color.clear)
                ForEach(Self.secciones) { s in
                    Section(s.titulo) {
                        ForEach(campos(s)) { c in
                            LabeledContent(nombre(c)) {
                                HStack(spacing: 2) {
                                    TextField("—", value: valor(c), format: .number)
                                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                                    if c.rawValue.hasSuffix("(%)") { Text("%").foregroundStyle(.secondary) }
                                }
                            }
                        }
                    }.listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
    }
}

/// El equipo puesto, colocado como en la pantalla de personaje del juego.
struct PiezasVista: View {
    @EnvironmentObject var datos: Datos
    @State private var abierta: Ranura?

    private var propias: [Ranura] { Ranura.visibles(datos.clase, ocupadas: Array(datos.equipo.keys)) }

    private func columna(_ rs: [Ranura]) -> some View {
        VStack(spacing: 10) {
            ForEach(rs.filter { propias.contains($0) }) { hueco($0) }
        }
    }

    private func hueco(_ r: Ranura) -> some View {
        let o = datos.equipo[r]
        return Button { if o != nil { abierta = r } } label: {
            VStack(spacing: 2) {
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
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(datos.miNombre).font(.headline)
                HStack(alignment: .top) {
                    columna([.yelmo, .peto, .guantes, .pantalones, .botas, .contundente2M])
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
                    columna([.amuleto, .anillo1, .anillo2, .distancia, .cortante2M])
                }
                HStack(spacing: 10) {
                    ForEach([Ranura.manoDerecha, .manoIzquierda].filter { propias.contains($0) }) { hueco($0) }
                }
                Text("Toca una pieza para verla, editarla o compararla. Las vacías se añaden desde la pestaña Objeto.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            .padding(.horizontal).padding(.bottom)
        }
        .sheet(item: $abierta) { r in
            PiezaHoja(ranura: r).environmentObject(datos)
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
