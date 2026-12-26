import SwiftUI
import WebKit

/// Daño real y DPS estimados con los datos de la hoja de estadísticas del personaje.
struct DanoVista: View {
    @AppStorage("dano_detalles") private var detalles = false
    @EnvironmentObject var datos: Datos
    @State private var estado = ""
    @State private var candidatos: [Candidato] = []
    @State private var yaDesplazado = false
    /// Campo que se quiere corregir al llegar desde un aviso (se abre «Ver detalles» y se resalta).
    var campoDestacado: Campo? = nil
    /// Si se llega desde un aviso de la habilidad, se abre y se resalta su sección.
    var enfasisHabilidad: Bool = false

    init(campoDestacado: Campo? = nil, enfasisHabilidad: Bool = false) {
        self.campoDestacado = campoDestacado
        self.enfasisHabilidad = enfasisHabilidad
    }

    private func valor(_ c: Campo) -> Binding<Double> {
        Binding(get: { datos.dano.valores[c] ?? 0 }, set: { datos.dano.valores[c] = $0 })
    }

    private func aplica(_ c: Campo) -> Binding<Bool> {
        Binding(
            get: { datos.dano.aplican.contains(c) },
            set: { if $0 { datos.dano.aplican.insert(c) } else { datos.dano.aplican.remove(c) } })
    }

    private func multiplicador(_ i: Int) -> Binding<Double> {
        Binding(
            get: { datos.dano.multiplicadores.indices.contains(i) ? datos.dano.multiplicadores[i] : 0 },
            set: { if datos.dano.multiplicadores.indices.contains(i) { datos.dano.multiplicadores[i] = $0 } })
    }

    private var destinoAviso: String? {
        if let c = campoDestacado { return "campo-\(c.rawValue)" }
        return enfasisHabilidad ? "seccionHabilidad" : nil
    }

    var body: some View {
        ScrollViewReader { proxy in
            List {
                AvisosDatosSeccion()
                resultado
                TolvanerasSeccion()
                CombateSeccion()
                Section {
                    BotonesImagen { imgs in Task { await leerPersonaje(imgs) } }
                    if !estado.isEmpty { Text(estado).font(.footnote) }
                } header: {
                    Text("1 · Hoja de estadísticas del personaje (fotos)")
                } footer: {
                    Text("Haz capturas de la hoja de personaje (Ofensiva, Utilidad…). Puedes elegir todas a la vez. La web no tiene estos datos: son de tu personaje.")
                }.listRowBackground(Color.clear)
                habilidad
                Section {
                    Toggle("Ver detalles y ajustes", isOn: $detalles)
                } footer: {
                    Text("Valores leídos de la hoja, qué bonus cuentan, glifos, gemas y ajustes de la fórmula.")
                }.listRowBackground(Color.clear)
                if detalles {
                    seccionAutomaticos
                    seccionValores
                    seccionBonus
                    glifosEnCalculo
                    seccionMultiplicadores
                    seccionAjustes
                }
                Section {
                    NavigationLink("Traducciones de nombres") { TraduccionesVista().environmentObject(datos) }
                    Button("Borrar todos los datos de daño", role: .destructive) { datos.dano = DatosDano() }
                }.listRowBackground(Color.clear)
            }
            .fondoD4()
            .navigationTitle("Daño")
            .onAppear {
                datos.autoAjustar()
                if campoDestacado != nil || enfasisHabilidad { detalles = true }
                if !yaDesplazado, let destino = destinoAviso {
                    yaDesplazado = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        withAnimation { proxy.scrollTo(destino, anchor: .center) }
                    }
                }
            }
        }
    }

    // MARK: Detalles (plegados)

    @ViewBuilder private var seccionAutomaticos: some View {
        let auto = datos.valoresAutomaticosUsados()
        let h = datos.habilidadParaCalculo
        let cambioHabilidad = Lector.normaliza(h.nombre) != Lector.normaliza(datos.dano.habilidad.nombre)
            || abs(h.porcentaje - datos.dano.habilidad.porcentaje) > 0.001
        Section {
            Toggle("Completar solos los datos que falten", isOn: Binding(
                get: { datos.dano.usaAutomaticos },
                set: { datos.dano.automatico = $0 }))
            if !auto.isEmpty {
                ForEach(Campo.allCases.filter { auto[$0] != nil }) { c in
                    LabeledContent(c.rawValue, value: "+" + formato(auto[c] ?? 0))
                        .font(.footnote)
                }
            }
            if let info = CatalogoHabilidades.buscar(h.nombre), datos.rangoTotal(info) > 0 {
                let usada = datos.completarDano(datos.dano).habilidad
                LabeledContent("Rango de \(h.nombre)", value: "\(datos.rangoTotal(info)) · \(formato(usada.porcentaje)) %")
                    .font(.footnote)
                Text("Puntos: \(datos.estadoHabilidad(info).puntos)").font(.footnote).foregroundStyle(.secondary)
                ForEach(Array(datos.fuentesRango(info).enumerated()), id: \.offset) { _, f in
                    Text("\(f.nombre): +\(f.rangos)").font(.footnote).foregroundStyle(.secondary)
                }
            }
            if cambioHabilidad {
                Text("Habilidad usada para el cálculo: «\(h.nombre)» · \(formato(h.porcentaje)) %")
                    .font(.footnote).foregroundStyle(.orange)
            }
            if !datos.dano.usaAutomaticos {
                Text("Datos automáticos desactivados: se usa solo lo que hay escrito en la hoja.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else if auto.isEmpty && !cambioHabilidad {
                Text("No falta ningún dato: se usa lo que tienes en la hoja.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        } header: {
            Text("Datos automáticos")
        } footer: {
            Text("Rellena lo que falte con los afijos de tu equipo, los nodos activos del Paragon, el arma que llevas puesta y el % de daño del árbol de habilidades. Lo que escribas a mano en la hoja siempre manda.")
        }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var seccionValores: some View {
                Section {
                    ForEach(Campo.allCases) { c in
                        LabeledContent(c.rawValue) {
                            TextField("0", value: valor(c), format: .number)
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                        }
                        .id("campo-\(c.rawValue)")
                        .listRowBackground(campoDestacado == c ? Color.orange.opacity(0.22) : Color.clear)
                    }
                } header: {
                    Text("Valores leídos")
                } footer: {
                    Text("Los números son los de la hoja del personaje. Para daño crítico, vulnerable y sobrepoder la guía recomienda el valor inferior del recuadro que sale al pasar el ratón; si difiere, escríbelo aquí.")
                }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var seccionBonus: some View {
                Section {
                    ForEach(Campo.aditivos) { c in Toggle(c.rawValue, isOn: aplica(c)) }
                    Toggle("El enemigo está vulnerable", isOn: $datos.dano.vulnerable)
                } header: {
                    Text("En tu situación")
                }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var seccionMultiplicadores: some View {
                Section {
                    ForEach(datos.dano.multiplicadores.indices, id: \.self) { i in
                        LabeledContent("Multiplicador x \(i + 1) (%)") {
                            TextField("0", value: multiplicador(i), format: .number)
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                        }
                    }
                    .onDelete { datos.dano.multiplicadores.remove(atOffsets: $0) }
                    Button("Añadir multiplicador [x]%") { datos.dano.multiplicadores.append(0) }
                } header: {
                    Text("Fuera de la hoja")
                } footer: {
                    Text("Los [x]% de aspectos, nodos legendarios del Paragon y glifos ya se suman solos. Aquí solo pon otros multiplicadores que no estén en tus piezas ni en tus tableros, para no contarlos dos veces.")
                }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var seccionAjustes: some View {
                Section("Modelo") {
                    Picker("Fórmula de daño", selection: Binding<ModeloDano>.init(
                        get: { datos.dano.modeloDano },
                        set: { datos.dano.modeloDano = $0 })) {
                        ForEach(ModeloDano.allCases) { modelo in
                            Text(modelo.rawValue).tag(modelo)
                        }
                    }
                    Text("La fórmula seleccionada se usará para todos los cálculos de daño.")
                        .font(.footnote)
                    Picker("Elemento de la habilidad", selection: Binding<Campo?>(
                        get: { datos.dano.habilidad.elemento },
                        set: { datos.dano.habilidad.elemento = $0 })) {
                        Text("Ninguno / físico").tag(Campo?.none)
                        ForEach(Campo.elementales) { c in Text(c.rawValue).tag(Optional(c)) }
                    }
                    LabeledContent("Daño por punto de Fuerza") {
                        TextField("0,001", value: $datos.dano.porPuntoFuerza, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Multiplicador base de crítico") {
                        TextField("1,5", value: $datos.dano.criticoBase, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Multiplicador base de vulnerable") {
                        TextField("1,2", value: $datos.dano.vulnerableBase, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    Text("Las fórmulas vienen de guías de las temporadas 4 a 2026 y pueden haber cambiado. Por eso hay calibración abajo.")
                        .font(.footnote)
                }.listRowBackground(Color.clear)
    }

    // MARK: Resultado

    @ViewBuilder private var resultado: some View {
        let g = Dano.golpe(datos.danoEfectivo)
        Section {
            if let v = datos.dano.valores[.velArma], !Dano.velocidadValida(v) {
                Text("La velocidad de arma guardada (\(formato(v))) no es posible: se ignora y se usa la del arma equipada o 1. Corrígela en «Valores leídos».")
                    .font(.footnote).foregroundStyle(.red)
                Button("Quitar esa velocidad") { datos.dano.valores[.velArma] = nil }
            }
            if g == 0 {
                NavigationLink {
                    DestinoAvisoVista(destino: (datos.dano.valores[datos.dano.habilidad.arma] ?? 0) == 0
                                      ? Datos.DestinoAviso.campo(datos.dano.habilidad.arma) : Datos.DestinoAviso.habilidad).environmentObject(datos)
                } label: {
                    Text(faltan).foregroundStyle(.secondary)
                }
            } else {
                LabeledContent("Golpe estimado", value: formato(g.rounded()))
                LabeledContent("DPS estimado", value: formato(Dano.dps(datos.danoEfectivo).rounded()))
                if datos.dano.factor == nil {
                    Text("Sin calibrar: sirve para comparar, no como número absoluto.").font(.footnote)
                }
            }
            if g > 0 {
                NavigationLink("Daño total (todo junto)") { DanoTotalVista().environmentObject(datos) }
                NavigationLink("Qué aporta cada pieza") { AporteVista().environmentObject(datos) }
                NavigationLink("Qué te conviene mejorar") { MejorasVista().environmentObject(datos) }
            }
            LabeledContent("Golpe que ves en el juego") {
                TextField("—", value: $datos.dano.golpeReal, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
            }
            Button("Calibrar con ese golpe") {
                var t = datos.danoEfectivo
                t.factor = nil
                let base = Dano.golpe(t)
                if let real = datos.dano.golpeReal, real > 0, base > 0 { datos.dano.factor = real / base }
            }
            .disabled((datos.dano.golpeReal ?? 0) <= 0 || Dano.golpe({ var t = datos.danoEfectivo; t.factor = nil; return t }()) == 0)
            if let f = datos.dano.factor {
                Text("Factor de calibración: \(formato((f * 1000).rounded() / 1000))").font(.footnote)
                Button("Quitar calibración") { datos.dano.factor = nil }
            }
        } header: {
            Text("Resultado")
        } footer: {
            Text("En «Objeto», al leer una pieza, se muestra cuánto cambia el daño al ponértela.")
        }.listRowBackground(Color.clear)
    }

    private var faltan: String {
        var f: [String] = []
        let d = datos.completarDano(datos.dano)
        if (d.valores[d.habilidad.arma] ?? 0) == 0 {
            f.append("el daño base del arma (\(d.habilidad.arma.rawValue))")
        }
        if d.habilidad.porcentaje == 0 { f.append("el % de daño de la habilidad (sin él se usa 100 %)") }
        return f.isEmpty ? "Añade los datos." : "Falta: " + f.joined(separator: ", ") + "."
    }

    // MARK: Habilidad

    @ViewBuilder private var habilidad: some View {
        let h = datos.habilidadParaCalculo
        let cambiada = Lector.normaliza(h.nombre) != Lector.normaliza(datos.dano.habilidad.nombre)
            || abs(h.porcentaje - datos.dano.habilidad.porcentaje) > 0.001
        Section {
            if enfasisHabilidad || cambiada {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Corrige aquí la habilidad")
                        .font(.footnote.bold()).foregroundStyle(.orange)
                    if cambiada {
                        Text("El cálculo usa «\(h.nombre)» (\(formato(h.porcentaje)) %) porque la habilidad de arriba no tiene % de daño o está vacía.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            TextField("Nombre de la habilidad", text: $datos.dano.habilidad.nombre)
                .id("seccionHabilidad")
            Picker("Tipo de arma que usa", selection: $datos.dano.habilidad.arma) {
                ForEach(Campo.allCases.filter(\.esArma)) { Text($0.rawValue).tag($0) }
            }
            LabeledContent("% de daño de arma por golpe") {
                TextField("0", value: $datos.dano.habilidad.porcentaje, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Rango de la habilidad") {
                TextField("0", value: $datos.dano.habilidad.rango, format: .number)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing)
            }
            LabeledContent("Golpes por ataque") {
                TextField("1", value: $datos.dano.habilidad.golpesPorAtaque, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
            }
            Toggle("Le afecta la velocidad de ataque", isOn: $datos.dano.habilidad.usaVelAtaque)
            BotonesImagen { imgs in Task { await leerHabilidad(imgs) } }
            NavigationLink("Leer de una web") { DanoWeb().environmentObject(datos) }
            NavigationLink("Mis habilidades (lista, puntos y equipo)") { SoloConHabilidades(titulo: "Mis habilidades") { HabilidadesVista() }.environmentObject(datos) }
            ForEach(candidatos) { c in
                Button {
                    datos.dano.habilidad.porcentaje = c.valor
                    candidatos = []
                } label: {
                    VStack(alignment: .leading) {
                        Text("\(formato(c.valor)) %").bold()
                        Text(c.texto).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("2 · Habilidad (foto del recuadro de la habilidad o web)")
        } footer: {
            Text("Foto del texto de la habilidad (Torbellino) con el ratón encima. Si hay varios porcentajes, toca el que corresponde.")
        }.listRowBackground(Color.clear)
    }

    // MARK: Glifos en el cálculo

    @ViewBuilder private var glifosEnCalculo: some View {
        let e = datos.efectosTodos()
        let armas = ArmasEnUso.de(datos)
        Section {
            LabeledContent("Arma de la habilidad") {
                Text(armas.isEmpty ? "ninguna puesta" : armas.map { "\($0.nombre) (\($0.dosManos ? "2 manos" : "1 mano"), \($0.tipo.nombre))" }.joined(separator: " + "))
                    .multilineTextAlignment(.trailing)
            }
            if e.lineas.isEmpty {
                Text("Elige un glifo, marca nodos en Paragon → Mi Paragon o pon el [x]% a tus piezas para que cuente aquí.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(e.lineas) { l in
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(l.simbolo) \(l.glifo): \(l.texto)").font(.footnote.bold())
                    Text(l.motivo).font(.caption2).foregroundStyle(.secondary)
                    if let m = l.marca {
                        Toggle("Se cumple", isOn: Binding(
                            get: { Elecciones.leer(datos, m) == "si" },
                            set: {
                                Elecciones.guardar(datos, m, $0 ? "si" : "")
                                datos.objectWillChange.send()
                            }))
                            .font(.footnote)
                    }
                }
            }
            if e.suma != 0 { LabeledContent("Suma a «Todo el daño»", value: "+" + formato(e.suma) + " %") }
            if e.probCritico != 0 { LabeledContent("Suma a la prob. de crítico", value: "+" + formato(e.probCritico) + " %") }
            if !e.mult.isEmpty { LabeledContent("Multiplicadores [x] (glifos, legendarios, equipo)", value: e.mult.map { formato($0) + " %" }.joined(separator: " · ")) }
        } header: {
            Text("En el cálculo")
        } footer: {
            Text("✓ entra en el daño · ✗ no se cumple la condición · ≡ ya va en tu hoja o no se calcula. El arma sale de lo que tienes puesto en «Mi equipo» según el tipo de arma de la habilidad. No se calculan los bonos de daño en el tiempo ni por cargas.")
        }.listRowBackground(Color.clear)
    }

    // MARK: Lectura

    @MainActor private func leerPersonaje(_ imgs: [UIImage]) async {
        estado = "Leyendo \(imgs.count) imagen(es)…"
        estado = await datos.leerHoja(imgs)
    }

    @MainActor private func leerHabilidad(_ imgs: [UIImage]) async {
        var texto = ""
        for img in imgs {
            if let l = try? await Lector.leer(img) {
                texto += l.sorted { $0.caja.midY > $1.caja.midY }.map(\.texto).joined(separator: " ") + " "
            }
        }
        candidatos = LectorHabilidad.candidatas(texto, espanol: true)
        if let r = LectorHabilidad.rango(texto) { datos.dano.habilidad.rango = r }
        if candidatos.count == 1 {
            datos.dano.habilidad.porcentaje = candidatos[0].valor
            candidatos = []
            estado = "Habilidad leída."
        } else if candidatos.isEmpty {
            estado = "No encuentro «% de daño» en esa imagen. Escríbelo a mano."
        } else {
            estado = "Hay varios porcentajes: elige el que corresponde."
        }
    }
}

/// Lee de una página web el % de daño de una habilidad.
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
