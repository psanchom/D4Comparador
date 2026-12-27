import SwiftUI

enum HojaDije: String, Identifiable {
    case mio, selloMio, cambiar
    var id: String { rawValue }
}

private enum PestanaDijes: String, CaseIterable, Identifiable {
    case equipados = "Equipados"
    case guardados = "Guardados"
    var id: String { rawValue }
}

/// Lo que había antes de quitar algo del talismán, para poder deshacerlo.
private struct Deshacer {
    let texto: String
    let dijes: [Nodo]
    let guardados: [Nodo]
}

/// Sello horádrico y dijes: los que llevas puestos y los que tienes guardados.
/// Sirve igual para mi personaje y para una build (la build llega con su propio `Datos`).
struct DijesVista: View {
    @EnvironmentObject var datos: Datos
    @State private var hoja: HojaDije?
    @State private var editandoMio: Nodo?
    @State private var huecoObjetivo: Int?     // hueco en el que se va a añadir o cambiar un dije
    @State private var pestana = PestanaDijes.equipados
    @State private var deshacer: Deshacer?

    /// Huecos que da el sello puesto (sin sello, ninguno: todos con candado).
    private var huecos: Int { datos.huecosDelSello }

    private var miSello: Nodo? { datos.misDijes.first { $0.esSello } }
    private var misDijesSueltos: [Nodo] { datos.misDijes.filter { !$0.esSello } }
    private func dije(en k: Int) -> Nodo? { misDijesSueltos.first { $0.hueco == k } }
    private var huecosLibres: [Int] { (0..<min(huecos, 6)).filter { dije(en: $0) == nil } }
    /// Huecos que se dibujan en la lista: siempre los seis (los que no da el sello, con candado).
    private let huecosVisibles = 6

    /// Cuenta los conjuntos de tu clase (y los genéricos) con los dijes y el sello: dijes del conjunto,
    /// «+N contador del conjunto» de dijes/sello y equipo. Los de otra clase no cuentan.
    private var conjuntos: [CuentaConjunto] {
        ConjuntosTalisman.cuentas(dijes: datos.misDijes, equipo: datos.equipo, clase: datos.clase)
    }

    /// Dijes y sellos guardados que ahora no están puestos.
    private var guardadosDijes: [Nodo] { datos.guardadosLibres(sello: false) }
    private var guardadosSellos: [Nodo] { datos.guardadosLibres(sello: true) }

    // MARK: Acciones

    /// Quita del talismán (queda en Guardados) y deja el aviso con «Deshacer».
    private func quitar(_ d: Nodo) {
        let antes = Deshacer(texto: "«\(d.nombre)» quitado: queda en Guardados.",
                             dijes: datos.misDijes, guardados: datos.dijesGuardados)
        datos.quitarMio(d)
        deshacer = antes
    }

    private func ponerEn(_ g: Nodo, hueco k: Int) {
        deshacer = nil
        _ = datos.ponerGuardado(g, enHueco: k)
    }

    private func ponerSello(_ g: Nodo) {
        deshacer = nil
        datos.ponerSello(g)
    }

    private func deshacerQuitar() {
        guard let d = deshacer else { return }
        datos.misDijes = d.dijes
        datos.dijesGuardados = d.guardados
        deshacer = nil
    }

    // MARK: Opciones de los desplegables del panel

    private var opcionesSello: [OpcionTalisman] {
        var l = guardadosSellos.map { g in
            OpcionTalisman(titulo: TextoDije.nombre(g.nombre), simbolo: "tray.full") { ponerSello(g) }
        }
        l.append(OpcionTalisman(titulo: "Añadir uno nuevo (foto)", simbolo: "camera") { hoja = .selloMio })
        return l
    }

    private func opcionesHueco(_ k: Int) -> [OpcionTalisman] {
        var l = guardadosDijes.map { g in
            OpcionTalisman(titulo: TextoDije.nombre(g.nombre), simbolo: "tray.full") { ponerEn(g, hueco: k) }
        }
        l.append(OpcionTalisman(titulo: "Añadir uno nuevo (foto)", simbolo: "camera") {
            huecoObjetivo = k
            hoja = .mio
        })
        return l
    }

    @ViewBuilder private var botonesSellosGuardados: some View {
        ForEach(guardadosSellos) { g in
            Button(TextoDije.nombre(g.nombre)) { ponerSello(g) }
        }
    }

    @ViewBuilder private func botonesDijesGuardados(hueco k: Int) -> some View {
        ForEach(guardadosDijes) { g in
            Button(TextoDije.nombre(g.nombre)) { ponerEn(g, hueco: k) }
        }
    }

    // MARK: Fichas

    /// El dije como en el juego: nombre arriba, un afijo por línea y el conjunto al que pertenece.
    /// La lista de piezas y los tramos de bonificación no salen aquí: van en el apartado Bonificación.
    private func fichaDije(_ d: Nodo) -> some View {
        let cuerpo = ConjuntosTalisman.sinBonificacion(d.texto)
        return VStack(alignment: .leading, spacing: 3) {
            Text(TextoDije.nombre(d.nombre)).font(.headline)
                .foregroundStyle(Color(red: 0.93, green: 0.72, blue: 0.25))
            ForEach(Array(cuerpo.components(separatedBy: "\n").filter { !$0.isEmpty }.enumerated()), id: \.offset) { _, l in
                Text("◆ " + TextoDije.linea(l)).font(.footnote)
            }
            if let c = ConjuntosTalisman.de(d) {
                if c.sirve(para: datos.clase) {
                    Text("Conjunto: \(c.nombreEs)").font(.footnote.bold()).foregroundStyle(Color.green)
                } else {
                    Text("Conjunto: \(c.nombreEs) (es de \(c.clase?.nombre ?? "otra clase"), no de \(datos.clase.nombre): no cuenta)")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }

    /// Un dije o sello guardado: nombre y afijos, con su botón para volver a ponerlo y otro para borrarlo del todo.
    @ViewBuilder private func filaGuardado(_ g: Nodo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                fichaDije(g).frame(maxWidth: .infinity, alignment: .leading)
                Button(role: .destructive) { datos.descartarGuardado(g) } label: {
                    Image(systemName: "trash").frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Borrar \(g.nombre) de guardados")
            }
            if g.esSello {
                Button("Poner como sello", systemImage: "seal") { ponerSello(g) }
                    .buttonStyle(.bordered)
            } else if huecos == 0 {
                Text("Sin huecos: pon primero un sello horádrico.").font(.caption).foregroundStyle(.secondary)
            } else {
                Menu {
                    ForEach(0..<min(huecos, 6), id: \.self) { k in
                        if let ocupado = dije(en: k) {
                            Button("Hueco \(k + 1) · cambia «\(ocupado.nombre)»") { ponerEn(g, hueco: k) }
                        } else {
                            Button("Hueco \(k + 1) · libre") { ponerEn(g, hueco: k) }
                        }
                    }
                } label: {
                    Label("Poner en un hueco", systemImage: "plus.circle")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 2)
        .swipeActions { Button("Borrar", role: .destructive) { datos.descartarGuardado(g) } }
    }

    /// Un hueco del sello: el dije que lleva, un espacio vacío o un candado.
    @ViewBuilder private func hueco(_ k: Int) -> some View {
        if let d = dije(en: k) {
            HStack(alignment: .top, spacing: 8) {
                Button { editandoMio = d } label: {
                    fichaDije(d).frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                Menu {
                    Button("Corregir nombre y texto", systemImage: "pencil") { editandoMio = d }
                    Button("Cambiar por otro (foto)", systemImage: "arrow.triangle.2.circlepath") {
                        huecoObjetivo = k
                        hoja = .cambiar
                    }
                    if !guardadosDijes.isEmpty {
                        Menu("Cambiar por uno guardado", systemImage: "tray.full") {
                            botonesDijesGuardados(hueco: k)
                        }
                    }
                    Button("Quitar (queda guardado)", systemImage: "tray.and.arrow.down", role: .destructive) { quitar(d) }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .frame(width: 32, height: 32)
                }
                .accessibilityLabel("Opciones del hueco \(k + 1)")
            }
            .swipeActions { Button("Vaciar", role: .destructive) { quitar(d) } }
        } else if k < huecos {
            Menu {
                Button("Añadir con foto", systemImage: "camera") {
                    huecoObjetivo = k
                    hoja = .mio
                }
                if !guardadosDijes.isEmpty {
                    Section("Guardados (no equipados)") {
                        botonesDijesGuardados(hueco: k)
                    }.listRowBackground(Color.clear)
                }
            } label: {
                Label(guardadosDijes.isEmpty
                      ? "Hueco \(k + 1) vacío · toca para añadir un dije (foto)"
                      : "Hueco \(k + 1) vacío · toca para elegir un dije guardado o añadir uno (foto)",
                      systemImage: "plus.circle.dashed")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        } else {
            Label(miSello == nil ? "Hueco \(k + 1) bloqueado: pon un sello"
                                 : "Hueco \(k + 1) bloqueado: tu sello no lo da", systemImage: "lock")
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Validación: solo se puede añadir lo que corresponde a cada sitio

    private func validarSello(_ n: Nodo) -> String? {
        guard n.pareceSello else {
            return "Eso no es un sello. Si es un dije, añádelo en un hueco de dije."
        }
        return nil
    }

    /// `reemplazando`: hueco cuyo dije se va a cambiar (ese no cuenta como repetido ni ocupa sitio).
    private func validarDije(_ n: Nodo, reemplazando: Int? = nil) -> String? {
        guard n.pareceDije else {
            return n.pareceSello ? "Eso es un sello: va en el apartado Sello." : "Eso no parece un dije."
        }
        let otros = misDijesSueltos.filter { $0.hueco != reemplazando || reemplazando == nil }
        if otros.contains(where: { Comparador.clave($0.nombre) == Comparador.clave(n.nombre) }) {
            return "Ya tienes ese dije."
        }
        if reemplazando == nil && huecosLibres.isEmpty {
            return huecos == 0 ? "No tienes sello: sin él todos los huecos están bloqueados."
                               : "No quedan huecos libres: tu sello da \(huecos). Cambia o vacía uno."
        }
        return nil
    }

    // MARK: Pestañas

    /// Una pieza tiene bonificación si su conjunto (o el que nombra con «contador del conjunto») ya llega al primer tramo.
    private func conBonus(_ d: Nodo) -> Bool {
        let activos = Set(conjuntos.filter { $0.total >= ($0.info?.tramos.first?.piezas ?? 2) }.map { $0.id })
        if activos.isEmpty { return false }
        var claves: [String] = []
        if !d.esSello, let c = ConjuntosTalisman.de(d) { claves.append(c.clave) }
        for ctr in ConjuntosTalisman.contadores(en: d.texto) {
            claves.append(ctr.conjunto?.clave ?? ConjuntosTalisman.canonica(ctr.nombre))
        }
        return claves.contains { activos.contains($0) }
    }

    @ViewBuilder private var pestanaEquipados: some View {
        Section {
            TalismanDiseno(sello: miSello, dijes: (0..<6).map { dije(en: $0) }, huecos: huecos,
                           alSello: { if let s = miSello { quitar(s) } },
                           alHueco: { k in if let d = dije(en: k) { quitar(d) } },
                           opcionesSello: opcionesSello,
                           opcionesHueco: { k in opcionesHueco(k) },
                           conBonus: { d in conBonus(d) })
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            if let d = deshacer {
                HStack {
                    Text(d.texto).font(.footnote)
                    Spacer()
                    Button("Deshacer") { deshacerQuitar() }
                        .buttonStyle(.bordered)
                }
            }
        } footer: {
            Text("Toca el sello o un dije puesto para quitarlo (queda en Guardados). Toca un hueco vacío para elegir uno guardado o añadir uno con foto. Si cambias de sello, los huecos que el nuevo no dé se cierran (con candado) y sus dijes pasan a Guardados; si da más, se destapan.")
        }.listRowBackground(Color.clear)
        Section("Sello") {
            if let s = miSello {
                HStack(alignment: .top, spacing: 8) {
                    Button { editandoMio = s } label: {
                        fichaDije(s).frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    Menu {
                        Button("Corregir nombre y texto", systemImage: "pencil") { editandoMio = s }
                        Button("Cambiar por otro (foto)", systemImage: "camera") { hoja = .selloMio }
                        if !guardadosSellos.isEmpty {
                            Menu("Cambiar por uno guardado", systemImage: "tray.full") {
                                botonesSellosGuardados
                            }
                        }
                        Button("Quitar (queda guardado)", systemImage: "tray.and.arrow.down", role: .destructive) { quitar(s) }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .frame(width: 32, height: 32)
                    }
                    .accessibilityLabel("Opciones del sello")
                }
                .swipeActions { Button("Quitar", role: .destructive) { quitar(s) } }
            } else if guardadosSellos.isEmpty {
                Button { hoja = .selloMio } label: {
                    Label("Sin sello · toca para añadirlo (foto)", systemImage: "plus.circle.dashed")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
            } else {
                Menu {
                    Button("Añadir con foto", systemImage: "camera") { hoja = .selloMio }
                    Section("Guardados (no equipados)") { botonesSellosGuardados }
                } label: {
                    Label("Sin sello · toca para elegir uno guardado o añadir uno (foto)", systemImage: "plus.circle.dashed")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
            }
        }.listRowBackground(Color.clear)
        Section {
            ForEach(0..<huecosVisibles, id: \.self) { hueco($0) }
        } header: {
            Text("Dijes · \(misDijesSueltos.count) de \(huecos) (\(huecosLibres.count) libres)")
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if let s = miSello {
                    if s.huecosQueDa != nil {
                        Text("Huecos que da tu sello: \(huecos) (leído del texto del sello)").font(.footnote)
                    } else {
                        Stepper("Huecos que da tu sello: \(huecos)", value: Binding(
                            get: { huecos },
                            set: { v in
                                guard var x = miSello else { return }
                                x.huecosManual = v
                                datos.cambiarDijeMio(x)
                            }), in: 0...6)
                        Text("El texto del sello no dice cuántos huecos da: ponlo a mano.").font(.footnote)
                    }
                } else {
                    Text("Sin sello no hay huecos: pon un sello horádrico para desbloquearlos.").font(.footnote)
                }
                if misDijesSueltos.count > huecos {
                    Text("Llevas más dijes de los que caben.").foregroundStyle(.red)
                }
            }
        }.listRowBackground(Color.clear)
        Section {
            if conjuntos.isEmpty {
                Text("Ningún conjunto activo. Añade dijes de un conjunto en los huecos.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(conjuntos) { c in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(c.nombre): \(c.total) pieza(s)").bold()
                    Text("\(c.dijes) dije(s) + \(c.contadores) por contador + \(c.equipo) del equipo")
                        .font(.footnote).foregroundStyle(.secondary)
                    if let tramos = c.info?.tramos {
                        ForEach(tramos, id: \.piezas) { t in
                            Text("\(t.piezas) piezas: \(t.texto)").font(.footnote)
                                .foregroundStyle(c.total >= t.piezas ? Color.green : Color.secondary)
                        }
                    } else {
                        ForEach(ConjuntosTalisman.tramosGenericos, id: \.self) { n in
                            Text("\(n) piezas: sin texto guardado de este conjunto").font(.footnote)
                                .foregroundStyle(c.total >= n ? Color.green : Color.secondary)
                        }
                    }
                }
            }
        } header: {
            Text("Bonificación")
        } footer: {
            if !conjuntos.isEmpty {
                Text("Verde = tramo activo. La bonificación del conjunto se muestra aquí, no en la ficha de cada dije. Solo cuentan los conjuntos de \(datos.clase.nombre) y los genéricos.")
            }
        }.listRowBackground(Color.clear)
        Section {
            Text("Toca un dije de la lista para corregirlo. Se comparan por nombre: si el de la build sale en inglés, ponle el nombre del juego y deja marcado «Recordar»; la próxima vez saldrá ya en español.")
                .font(.footnote)
        }.listRowBackground(Color.clear)
    }

    @ViewBuilder private var pestanaGuardados: some View {
        Section {
            if guardadosSellos.isEmpty {
                Text("No hay sellos guardados. Cuando quites o cambies un sello, queda aquí.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(guardadosSellos) { filaGuardado($0) }
        } header: {
            Text("Sellos horádricos (\(guardadosSellos.count))")
        }.listRowBackground(Color.clear)
        Section {
            if guardadosDijes.isEmpty {
                Text("No hay dijes guardados. Cuando quites o cambies un dije, queda aquí.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(guardadosDijes) { filaGuardado($0) }
        } header: {
            Text("Dijes (\(guardadosDijes.count))")
        } footer: {
            Text("Sellos y dijes que ya leíste con foto y has quitado o cambiado. «Poner» los vuelve a equipar sin otra foto; la papelera los borra del todo. No salen aquí los que llevas puestos.")
        }.listRowBackground(Color.clear)
    }

    var body: some View {
        List {
            Section {
                Picker("Ver", selection: $pestana) {
                    Text("Equipados").tag(PestanaDijes.equipados)
                    Text("Guardados (\(guardadosSellos.count + guardadosDijes.count))").tag(PestanaDijes.guardados)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
            }.listRowBackground(Color.clear)
            if pestana == .equipados { pestanaEquipados } else { pestanaGuardados }
        }
        .fondoD4()
        .navigationTitle("Sellos y dijes")
        .onAppear { datos.ordenarHuecos() }
        .sheet(item: $editandoMio) { n in
            EditarNodoHoja(n.limpiandoBonificacion(), conConjunto: true, clase: datos.clase, alEliminar: {
                quitar(n)
            }) { datos.cambiarDijeMio($0.limpiandoBonificacion()) }
        }
        .sheet(item: $hoja) { h in
            if h == .selloMio {
                AnadirNodo(titulo: miSello == nil ? "Añadir mi sello" : "Cambiar mi sello", varios: false,
                           validar: { validarSello($0) }) {
                    deshacer = nil
                    datos.ponerSello($0.limpiandoBonificacion())
                }
            } else if h == .cambiar, let k = huecoObjetivo {
                AnadirNodo(titulo: "Cambiar el dije del hueco \(k + 1)", varios: false,
                           validar: { validarDije($0, reemplazando: k) }) {
                    deshacer = nil
                    datos.reemplazarDije($0.limpiandoBonificacion(), enHueco: k)
                }
            } else {
                AnadirNodo(titulo: "Añadir dijes míos", validar: { validarDije($0) }) {
                    deshacer = nil
                    datos.colocarDije($0.limpiandoBonificacion(), en: huecoObjetivo)
                    huecoObjetivo = nil
                }
            }
        }
    }
}
