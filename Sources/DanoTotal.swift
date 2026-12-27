import SwiftUI

// MARK: - Daño total: todo junto, con lo que cuenta cada fuente

/// Una fuente de daño en el resumen: qué es, cuánto sube el golpe y si la app la calcula.
struct FuenteDano: Identifiable {
    let id = UUID()
    let nombre: String
    let detalle: String
    let porcentaje: Double?   // % que sube el golpe por esta fuente (nil = no calculable)
    let calculada: Bool
}

enum DanoTotal {
    /// Golpe y DPS con todo lo que la app sabe contar (hoja + glifos + [x] + Paragon en la hoja).
    static func totales(_ datos: Datos) -> (golpe: Double, dps: Double) {
        let d = datos.danoEfectivo
        return (Dano.golpe(d), Dano.dps(d))
    }

    /// Cuánto sube el golpe con una fuente concreta de [x] / bonos (sola, sobre la hoja).
    private static func pct(_ datos: Datos, _ e: EfectoGlifoDano) -> Double? {
        let sin = Dano.golpe(datos.dano)
        guard sin > 0, !(e.suma == 0 && e.mult.isEmpty && e.factorCritico == 1 && e.probCritico == 0) else { return nil }
        return (Dano.golpe(datos.aplicar(e)) / sin - 1) * 100
    }

    /// Cuánto sube el golpe gracias a los glifos de tus tableros.
    static func pctGlifos(_ datos: Datos) -> Double? { pct(datos, datos.efectosGlifos()) }

    /// Cuánto sube el golpe gracias a los nodos legendarios activos.
    static func pctLegendarios(_ datos: Datos) -> Double? { pct(datos, datos.efectosLegendarios()) }

    /// Cuánto sube el golpe gracias a los [x] del equipo (aspectos, únicos y multiplicadores).
    static func pctAspectos(_ datos: Datos) -> Double? { pct(datos, datos.efectosAspectos()) }

    /// Cuánto bajaría el golpe sin ningún tablero marcado (suma de los efectos, solo orientativo).
    static func pctParagon(_ datos: Datos) -> Double? {
        let tabs = Aporte.tableros(datos)
        if tabs.isEmpty { return nil }
        var total = 0.0
        for t in tabs { total += -t.golpe }
        return total
    }

    /// Lo mismo con las piezas de equipo (cada una quitada por separado).
    static func pctEquipo(_ datos: Datos) -> Double? {
        let filas = Aporte.desglose(datos)
        if filas.isEmpty { return nil }
        var total = 0.0
        for f in filas { total += -f.golpe }
        return total
    }

    static func fuentes(_ datos: Datos) -> [FuenteDano] {
        var res: [FuenteDano] = []
        let hayDatos = Dano.golpe(datos.dano) > 0
        res.append(FuenteDano(nombre: "Hoja de personaje",
                              detalle: hayDatos ? "Arma, fuerza, crítico y los daños de tu hoja" : "Faltan datos en Daño → Hoja de estadísticas",
                              porcentaje: nil, calculada: hayDatos))
        let eq = pctEquipo(datos)
        res.append(FuenteDano(nombre: "Equipo",
                              detalle: eq == nil ? "Pon piezas en «Mi equipo»" : "Suma de lo que pierdes quitando cada pieza (orientativo)",
                              porcentaje: eq, calculada: eq != nil))
        let pg = pctParagon(datos)
        res.append(FuenteDano(nombre: "Paragon (tableros)",
                              detalle: pg == nil ? "Marca nodos en tus tableros" : "Suma de lo que pierdes quitando cada tablero (orientativo)",
                              porcentaje: pg, calculada: pg != nil))
        let gl = pctGlifos(datos)
        res.append(FuenteDano(nombre: "Glifos",
                              detalle: gl == nil ? "Elige un glifo y marca nodos" : "Bono base y adicional con tus nodos, y [x] del nivel 51",
                              porcentaje: gl, calculada: gl != nil))
        let lg = pctLegendarios(datos)
        res.append(FuenteDano(nombre: "Nodos legendarios",
                              detalle: lg == nil ? "Marca un nodo legendario activo en tus tableros" : "[x]% de los legendarios activos que cumples en Daño",
                              porcentaje: lg, calculada: lg != nil))
        let asp = pctAspectos(datos)
        res.append(FuenteDano(nombre: "Aspectos y multiplicadores del equipo",
                              detalle: asp == nil ? "Pon el [x]% al editar tus piezas" : "[x]% de aspectos, únicos y afijos multiplicador",
                              porcentaje: asp, calculada: asp != nil))
        let gm = pct(datos, datos.efectosGemas())
        res.append(FuenteDano(nombre: "Gemas y canalización",
                              detalle: gm == nil ? "Sin gemas de multiplicador en tus piezas" : "Gemas [x] y aspecto de canalizar, leídos de tus piezas",
                              porcentaje: gm, calculada: gm != nil))
        let mt = pct(datos, datos.efectosMejorasArbol())
        if let mt {
            res.append(FuenteDano(nombre: "Mejoras del árbol",
                                  detalle: "Las de daño que tienes elegidas para la habilidad calculada",
                                  porcentaje: mt, calculada: true))
        }
        let cb = pct(datos, datos.efectosCombate())
        let detalleCombate = datos.clase == .barbaro
            ? "Vesania, conjuntos de tu clase y genéricos, gritos, definitiva y pericia seleccionada"
            : "Vesania, conjuntos de tu clase y genéricos, y condiciones marcadas en «En combate»"
        res.append(FuenteDano(nombre: "En combate",
                              detalle: detalleCombate,
                              porcentaje: cb, calculada: cb != nil))
        res.append(FuenteDano(nombre: "Dijes y sello",
                              detalle: "Sus atributos ya van en tu hoja; los bonos de tus conjuntos se cuentan en «En combate»",
                              porcentaje: nil, calculada: true))
        res.append(FuenteDano(nombre: "Habilidades",
                              detalle: "De la elegida cuentan el % y, en Torbellino, sus mejoras; las demás, si son gritos o Cólera",
                              porcentaje: nil, calculada: false))
        return res
    }
}

struct DanoTotalVista: View {
    @EnvironmentObject var datos: Datos

    var body: some View {
        let t = DanoTotal.totales(datos)
        let fuentes = DanoTotal.fuentes(datos)
        List {
            Section {
                if t.golpe == 0 {
                    Text("Faltan datos de tu personaje y de la habilidad en Daño.").foregroundColor(Color.secondary)
                } else {
                    LabeledContent("Golpe estimado", value: formato(t.golpe.rounded()))
                    LabeledContent("DPS estimado", value: formato(t.dps.rounded()))
                }
            } header: {
                Text("Todo junto")
            } footer: {
                Text("Es una estimación para comparar antes / después, no un número absoluto. Calibra con un golpe real en Daño.")
            }.listRowBackground(Color.clear)
            Section("De dónde sale") {
                ForEach(fuentes) { f in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(f.nombre).font(.subheadline.bold())
                            Text(f.detalle).font(.footnote).foregroundColor(Color.secondary)
                        }
                        Spacer()
                        if let p = f.porcentaje {
                            Text(Dano.porcentaje(p)).bold()
                        } else {
                            Text(f.calculada ? "incluido" : "no cuenta")
                                .font(.caption).foregroundColor(Color.secondary)
                        }
                    }
                }
            }.listRowBackground(Color.clear)
            Section {
                NavigationLink("Detalle por pieza y por tablero") { AporteVista().environmentObject(datos) }
            } footer: {
                Text("Los porcentajes no suman 100 % porque los multiplicadores se componen entre sí.")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Daño total")
    }
}
