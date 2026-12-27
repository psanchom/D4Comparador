import SwiftUI

// MARK: - Cambio de daño «real»: con gemas, conjuntos, aspectos y todo lo de combate

extension Datos {
    /// Golpe y DPS si llevaras ese equipo. `ajuste` cambia los números de la hoja (lo que aportan los afijos).
    func calculo(con eq: [Ranura: Objeto], ajuste: (inout DatosDano) -> Void = { _ in }) -> (golpe: Double, dps: Double) {
        // Primero se completan los datos que falten con el equipo puesto; luego se aplican
        // las diferencias hacia el equipo propuesto para no perder los valores automáticos.
        var base = completarDano(dano)
        ajuste(&base)
        let x = aplicar(efectosTodos(equipo: eq), a: base, conEquipo: eq)
        return (Dano.golpe(x), Dano.dps(x))
    }

    private func afectaArma(_ r: Ranura) -> Bool {
        switch dano.habilidad.arma {
        case .armaCortante: return r == .cortante2M
        case .armaContundente: return r == .contundente2M
        case .armaDoble: return r == .manoDerecha || r == .manoIzquierda
        default: return false
        }
    }

    /// Los números de la hoja que tendrías con `eq` en vez de lo que llevas puesto.
    private func ajusteHoja(_ eq: [Ranura: Objeto]) -> (inout DatosDano) -> Void {
        return { d in
            // Solo lo que suma en la hoja; los multiplicadores [x] se calculan desde el propio equipo.
            let pares: [(Stat, Campo)] = [
                (.fuerza, .fuerza), (.todasEstadisticas, .fuerza), (.danoTodo, .todo), (.danoVulnerable, .vulnerable),
                (.probCritico, .probCritico), (.danoCritico, .danoCritico), (.velAtaque, .velAtaque),
            ]
            for r in Ranura.allCases {
                let viejo = self.equipo[r]
                let nuevo = eq[r]
                for (s, c) in pares {
                    let dif = (nuevo?.stats[s] ?? 0) - (viejo?.stats[s] ?? 0)
                    if dif != 0 { d.valores[c, default: 0] += dif }
                }
                if self.afectaArma(r) {
                    if let a = viejo?.dps, let b = nuevo?.dps, a > 0 {
                        d.valores[d.habilidad.arma, default: 0] *= b / a
                    }
                    // La velocidad de la hoja es la del arma equipada: al proponer otra, se ajusta a la suya.
                    let venia = (viejo?.dps ?? 0) > 0 || viejo?.velocidadArma != nil
                    if let n = nuevo, venia, (n.dps ?? 0) > 0,
                       let va = viejo.flatMap({ DanoAutomatico.velocidadDeArma($0) }), va > 0,
                       let vb = DanoAutomatico.velocidadDeArma(n) {
                        d.valores[.velArma] = (d.valores[.velArma] ?? va) * vb / va
                    } else if let n = nuevo, (n.dps ?? 0) > 0,
                              let vb = DanoAutomatico.velocidadDeArma(n), d.valores[.velArma] == nil {
                        d.valores[.velArma] = vb
                    }
                }
            }
        }
    }

    /// Cambio de daño al pasar del equipo `a` al `b` (nil si faltan datos de daño).
    func cambioEquipo(de a: [Ranura: Objeto], a b: [Ranura: Objeto]) -> CambioDano? {
        let antes = calculo(con: a, ajuste: ajusteHoja(a))
        guard antes.golpe > 0 else { return nil }
        let despues = calculo(con: b, ajuste: ajusteHoja(b))
        var notas: [String] = []
        // Conjuntos que cuentan para tu clase (y los genéricos) y que la app sabe calcular.
        let conjuntos = ConjuntosTalisman.para(clase).filter { !ConjuntosBonos.bonos($0).isEmpty }
        for c in conjuntos {
            let x = piezasConjunto(c.nombreEn, equipo: a), y = piezasConjunto(c.nombreEn, equipo: b)
            if x != y { notas.append("\(c.nombreEs): pasas de \(x) a \(y) piezas.") }
        }
        return CambioDano(golpe: (despues.golpe / antes.golpe - 1) * 100,
                          dps: antes.dps > 0 ? (despues.dps / antes.dps - 1) * 100 : 0, notas: notas)
    }

    /// Cuánto cambia el daño al poner `nuevo` en la ranura `r`, frente a lo puesto o a `frente`.
    func cambioReal(ranura r: Ranura, nuevo: Objeto, frente: Objeto? = nil) -> CambioDano? {
        var a = equipo
        if let f = frente { a[r] = f }
        var b = equipo
        b[r] = nuevo
        guard var c = cambioEquipo(de: a, a: b) else { return nil }
        // El objeto nuevo suele venir sin engarzar: se calcula también con tus gemas puestas.
        if nuevo.engarces.isEmpty, let v = a[r], !v.engarces.isEmpty {
            var conGemas = nuevo
            conGemas.engarces = v.engarces
            var b2 = equipo
            b2[r] = conGemas
            if let g = cambioEquipo(de: a, a: b2) {
                c.notas.append("Si le pones las gemas que llevas ahora: golpe \(Dano.porcentaje(g.golpe)).")
            }
        }
        if aspectoSinContar(nuevo) {
            c.notas.append("Su aspecto o poder no está contado: si da daño, pon su [x]% al editar la pieza.")
        }
        return c
    }

    // MARK: Avisos de datos mal leídos

    /// A dónde te lleva tocar un aviso.
    enum DestinoAviso {
        case campo(Campo)
        case habilidad
        case tablero(Int)
        case equipo(Ranura)
    }

    struct AvisoDato: Identifiable {
        let id = UUID()
        let texto: String
        let destino: DestinoAviso
        let icono: String
    }

    /// Cada aviso por separado, con el sitio al que lleva tocarlo.
    func avisosDetallados() -> [AvisoDato] {
        var r: [AvisoDato] = []
        let base = completarDano(dano)
        let v = base.valores
        if let x = dano.valores[.velArma], !Dano.velocidadValida(x) {
            r.append(AvisoDato(texto: "La velocidad de arma (\(formato(x))) no es posible. Toca para corregirla.",
                               destino: .campo(.velArma), icono: "gauge.with.dots.needle.67percent"))
        }
        if let x = v[.probCritico], x > 100 {
            r.append(AvisoDato(texto: "La probabilidad de crítico (\(formato(x)) %) pasa de 100. Toca para corregirla.",
                               destino: .campo(.probCritico), icono: "sparkles"))
        }
        if (v[.fuerza] ?? 0) == 0 {
            r.append(AvisoDato(texto: "Falta la Fuerza en la hoja. Toca para escribirla o revisar el equipo.",
                               destino: .campo(.fuerza), icono: "figure.strengthtraining.traditional"))
        }
        if (v[base.habilidad.arma] ?? 0) == 0 {
            r.append(AvisoDato(texto: "Falta: \(base.habilidad.arma.rawValue). Toca para corregirlo.",
                               destino: .campo(base.habilidad.arma), icono: "hammer"))
        }
        if base.habilidad.porcentaje <= 0 {
            r.append(AvisoDato(texto: "«\(base.habilidad.nombre)» no tiene % de daño: se está usando 100 %. Toca para revisar la habilidad.",
                               destino: .habilidad, icono: "bolt"))
        }
        for (i, t) in miParagon.tableros.enumerated() {
            if (t.activosLista ?? []).isEmpty {
                r.append(AvisoDato(texto: "Tablero \(i + 1): sin nodos marcados (no cuenta). Toca para abrirlo.",
                                   destino: .tablero(i), icono: "square.grid.3x3"))
            } else if !(t.glifoNombreFoto ?? "").isEmpty || !t.glifo.isEmpty, GlifoCalculo.glifo(de: t, clase: clase) == nil {
                r.append(AvisoDato(texto: "Tablero \(i + 1): no reconozco su glifo. Toca para elegirlo en la lista.",
                                   destino: .tablero(i), icono: "diamond"))
            }
        }
        if datos.clase == .barbaro && datos.misHabilidades?["Torbellino"]?.usa == true,
           !Lector.normaliza(base.habilidad.nombre).contains("torbellino") {
            r.append(AvisoDato(texto: "Usa Torbellino, pero el daño se calcula con «\(base.habilidad.nombre)». Toca para corregirlo.",
                               destino: .habilidad, icono: "exclamationmark.triangle"))
        }
        for ran in Ranura.de(clase) where equipo[ran] != nil {
            if equipo[ran]?.afijos.isEmpty == true {
                r.append(AvisoDato(texto: "\(ran.rawValue): no tiene ningún afijo leído. Toca para revisarlo.",
                                   destino: .equipo(ran), icono: "shield"))
            }
        }
        return r
    }

    func avisosDatos() -> [String] {
        avisosDetallados().map(\.texto)
    }
}

struct AvisosDatosSeccion: View {
    @EnvironmentObject var datos: Datos
    var body: some View {
        let avisos = datos.avisosDetallados()
        if !avisos.isEmpty {
            Section {
                DisclosureGroup("⚠️ Revisa \(avisos.count) dato(s)") {
                    ForEach(avisos) { a in
                        NavigationLink {
                            DestinoAvisoVista(destino: a.destino).environmentObject(datos)
                        } label: {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: a.icono).foregroundStyle(.orange).font(.footnote)
                                Text(a.texto).font(.footnote).multilineTextAlignment(.leading)
                            }
                        }
                    }
                }
            }.listRowBackground(Color.clear)
        }
    }
}

/// Lleva al sitio donde se corrige un aviso: la hoja de daño (con el campo o la habilidad resaltados),
/// el editor de un tablero o el de una pieza del equipo.
struct DestinoAvisoVista: View {
    @EnvironmentObject var datos: Datos
    let destino: Datos.DestinoAviso

    var body: some View {
        switch destino {
        case .campo(let c):
            DanoVista(campoDestacado: c).environmentObject(datos)
        case .habilidad:
            DanoVista(enfasisHabilidad: true).environmentObject(datos)
        case .tablero(let i):
            EditarTablero(indice: i, referencia: Tablero()).environmentObject(datos)
        case .equipo(let r):
            EditarObjeto(ranura: r).environmentObject(datos)
        }
    }
}

// MARK: - Qué te conviene mejorar

struct Idea: Identifiable {
    let id = UUID()
    let titulo: String
    let detalle: String
    let golpe: Double
}

enum Mejoras {
    private static func gema(_ texto: String) -> Double? {
        Lector.numeros(#"multiplicador de dano (?:de )?(?:fisico )?x ?([0-9][0-9.,]*)"#, en: Lector.normaliza(texto)).first
    }

    private static func pct(_ nuevo: Double, _ antes: Double) -> Double { (nuevo / antes - 1) * 100 }

    /// Gemas de arma más flojas que la mejor que ya llevas.
    static func gemas(_ datos: Datos) -> [Idea] {
        let antes = datos.calculo(con: datos.equipo).golpe
        let mejor = datos.equipo.values.flatMap { $0.engarces.compactMap { gema($0) } }.max() ?? 0
        guard antes > 0, mejor > 0 else { return [] }
        var res: [Idea] = []
        for r in Ranura.allCases {
            guard let o = datos.equipo[r] else { continue }
            for (i, g) in o.engarces.enumerated() {
                guard let v = gema(g), v < mejor else { continue }
                var eq = datos.equipo
                eq[r]?.engarces[i] = "Multiplicador de daño de físico x\(formato(mejor))%"
                res.append(Idea(titulo: "Gema de \(r.rawValue)", detalle: "De x\(formato(v)) % a x\(formato(mejor)) %",
                                golpe: pct(datos.calculo(con: eq).golpe, antes)))
            }
        }
        return res.sorted { $0.golpe > $1.golpe }
    }

    /// Mejoras de daño de Torbellino que no tienes elegidas en el árbol.
    static func habilidad(_ datos: Datos) -> [Idea] {
        guard datos.clase == .barbaro, let h = datos.dano.misHabilidades?["Torbellino"], h.usa || h.puntos > 0 else { return [] }
        let completo = datos.aplicar(datos.efectosTodos())
        let base = Dano.golpe(completo)
        guard base > 0 else { return [] }
        var res: [Idea] = []
        func idea(_ detalle: String, _ v: Double) {
            var x = completo
            x.multiplicadores.append(v)
            res.append(Idea(titulo: "Mejora de Torbellino", detalle: detalle, golpe: pct(Dano.golpe(x), base)))
        }
        if h.modA != 1 { idea("La de canalización (+25 % [x])", 25) }
        if h.modB != 0 { idea("La primera del segundo grupo (+40 % [x])", 40) }
        return res
    }

    /// Cuánto sube un afijo más del tamaño del mejor que ya tienes en alguna pieza.
    static func afijos(_ datos: Datos) -> [Idea] {
        let antes = datos.calculo(con: datos.equipo).golpe
        guard antes > 0 else { return [] }
        func mejor(_ s: Stat) -> Double { datos.equipo.values.compactMap { $0.stats[s] }.max() ?? 0 }
        var res: [Idea] = []
        let sumas: [(Stat, Campo)] = [(.fuerza, .fuerza), (.probCritico, .probCritico), (.danoCritico, .danoCritico),
                                      (.danoVulnerable, .vulnerable), (.danoTodo, .todo)]
        for (s, c) in sumas {
            let v = mejor(s)
            guard v > 0 else { continue }
            let g = datos.calculo(con: datos.equipo) { $0.valores[c, default: 0] += v }.golpe
            res.append(Idea(titulo: s.rawValue, detalle: "+\(formato(v)) más", golpe: pct(g, antes)))
        }
        // Multiplicadores [x]: se aplican sobre el cálculo ya completo.
        let completo = datos.aplicar(datos.efectosTodos())
        let base = Dano.golpe(completo)
        for s in [Stat.multCritico, .multTodo, .multFisico, .multVulnerable] {
            let v = mejor(s)
            guard v > 0, base > 0 else { continue }
            var x = completo
            if s == .multCritico { x.mCrit = ((1 + (x.mCrit ?? 0) / 100) * (1 + v / 100) - 1) * 100 }
            else { x.multiplicadores.append(v) }
            res.append(Idea(titulo: s.rawValue, detalle: "x\(formato(v)) % más", golpe: pct(Dano.golpe(x), base)))
        }
        return res.sorted { $0.golpe > $1.golpe }
    }
}

struct MejorasVista: View {
    @EnvironmentObject var datos: Datos

    private func filas(_ ideas: [Idea]) -> some View {
        ForEach(ideas) { i in
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(i.titulo).font(.subheadline.bold())
                    Text(i.detalle).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer()
                Text(Dano.porcentaje(i.golpe)).bold()
            }
        }
    }

    private var piezas: [Idea] {
        Ranura.allCases.compactMap { r -> Idea? in
            guard let o = datos.equipo[r] else { return nil }
            let antes = datos.calculo(con: datos.equipo).golpe
            let vacio = Objeto(nombre: "—", tipo: o.tipo, poder: 0, stats: [:], texto: "")
            guard antes > 0, let c = datos.cambioReal(ranura: r, nuevo: vacio) else { return nil }
            let sinContar = datos.aspectoSinContar(o)
            return Idea(titulo: r.rawValue, detalle: o.nombre + (sinContar ? " · aspecto sin [x]% puesto" : ""), golpe: -c.golpe)
        }.sorted { $0.golpe < $1.golpe }
    }

    var body: some View {
        let gemas = Mejoras.gemas(datos)
        let afijos = Mejoras.afijos(datos)
        let tableros = Aporte.tableros(datos)
        let mejorasHabilidad = Mejoras.habilidad(datos)
        List {
            AvisosDatosSeccion()
            if datos.calculo(con: datos.equipo).golpe <= 0 {
                Section {
                    Text("Faltan datos en Daño (hoja y habilidad).").foregroundStyle(.secondary)
                }.listRowBackground(Color.clear)
            } else {
                Section {
                    if afijos.isEmpty { Text("No hay afijos de daño que probar.").font(.footnote) }
                    filas(afijos)
                } header: {
                    Text("Qué afijo te sube más")
                } footer: {
                    Text("Cuánto subiría el golpe con un afijo más, del tamaño del mejor que ya llevas. Úsalo para elegir al templar o cambiar piezas.")
                }.listRowBackground(Color.clear)
                if !mejorasHabilidad.isEmpty {
                    Section {
                        filas(mejorasHabilidad)
                    } header: {
                        Text("En el árbol de habilidades")
                    }.listRowBackground(Color.clear)
                }
                Section {
                    if gemas.isEmpty { Text("Tus gemas de daño ya son como la mejor que llevas.").font(.footnote) }
                    filas(gemas)
                } header: {
                    Text("Gemas que puedes mejorar")
                }.listRowBackground(Color.clear)
                Section {
                    filas(piezas)
                } header: {
                    Text("Piezas: la que menos daño te da, primero")
                } footer: {
                    Text("Es lo que pegas de más gracias a cada pieza. Las primeras son candidatas a cambiar, pero mira también su defensa y su utilidad, que aquí no cuentan.")
                }.listRowBackground(Color.clear)
                Section {
                    if tableros.isEmpty { Text("Marca nodos en tus tableros.").font(.footnote) }
                    ForEach(tableros) { t in
                        LabeledContent(t.nombre, value: Dano.porcentaje(-t.golpe))
                    }
                } header: {
                    Text("Lo que te da cada tablero")
                }.listRowBackground(Color.clear)
            }
        }
        .fondoD4()
        .navigationTitle("Qué mejorar")
    }
}
