import SwiftUI

enum Capa: String, CaseIterable, Identifiable {
    case mia = "Mi tablero", build = "Build", comparar = "Comparar"
    var id: String { rawValue }
}

/// Dibuja un tablero del juego casilla a casilla con formas propias (no son imágenes del juego).
struct TableroLienzo: View {
    let plano: PlanoTablero
    let build: Set<Int>
    let mio: Set<Int>
    let capa: Capa
    let celda: CGFloat
    var seleccion: Int?
    var giro: Int = 0
    var glifo: String? = nil      // id del glifo (recurso gl_<id>.png) que lleva este tablero
    var glifoNombre: String = ""  // nombre del glifo, para el dibujo de respaldo si falta su imagen
    var radioGlifo: Int = 0       // radio del glifo; 0 = no se marca la zona
    @ObservedObject var sprites = Sprites.estado   // redibuja al llegar un icono descargado
    let alTocar: (Int) -> Void

    /// nil: nadie lo tiene. En «Comparar»: verde los dos, rojo solo la build, naranja solo tú.
    private func estado(_ i: Int) -> Estado? {
        let b = build.contains(i), m = mio.contains(i)
        switch capa {
        case .mia: return m ? .igual : nil
        case .build: return b ? .igual : nil
        case .comparar:
            if b && m { return .igual }
            if b { return .falta }
            if m { return .distinto }
            return nil
        }
    }

    private var vueltas: Int { ((giro % 4) + 4) % 4 }

    /// Gira una casilla `veces` cuartos de vuelta a la derecha dentro del tablero (solo cambia su posición).
    private func gira(_ c: Int, _ f: Int, _ veces: Int) -> (Int, Int) {
        var c = c, f = f
        for _ in 0..<veces { (c, f) = (plano.ancho - 1 - f, c) }
        return (c, f)
    }

    private func casilla(_ n: NodoPlano) -> CGRect {
        let (c, f) = gira(n.col, n.fila, vueltas)
        return CGRect(x: CGFloat(c) * celda, y: CGFloat(f) * celda, width: celda, height: celda)
    }

    private func centro(_ n: NodoPlano) -> CGPoint {
        let r = casilla(n)
        return CGPoint(x: r.midX, y: r.midY)
    }

    /// Símbolo para casillas mágicas o raras que no suman un atributo (Fuerza, Destreza…): según su bono.
    private func simboloBono(_ n: NodoPlano) -> String {
        let orden: [(String, String)] = [
            ("todo", "flame.fill"), ("elite", "crown.fill"), ("near", "scope"), ("crit", "target"),
            ("prob", "target"), ("vuln", "bolt.fill"), ("vesania", "bolt.heart.fill"), ("fort", "shield.fill"),
            ("fortificar", "shield.fill"), ("sobrepoder", "burst.fill"), ("sangrado", "drop.fill"),
            ("dot", "drop.fill"), ("fisico", "hammer.fill"), ("vel", "hare.fill"), ("velElite", "hare.fill"),
            ("vida", "heart.fill"), ("regen", "heart.fill"), ("curacion", "cross.fill"),
            ("armadura", "shield.lefthalf.filled"), ("resall", "circle.hexagongrid.fill"),
            ("ccr", "lock.fill"), ("esquiva", "figure.run"), ("recurso", "drop.circle.fill"),
            ("recursoMatar", "drop.circle.fill"), ("danoTolvanera", "tornado"), ("areaTolvanera", "tornado"),
            ("danoTerremoto", "waveform.path.ecg"), ("durTerremoto", "waveform.path.ecg"), ("sal", "heart.fill")]
        for (k, sym) in orden where n.efectos[k] != nil { return sym }
        return "star.fill"
    }

    private func rombo(_ c: CGPoint, _ r: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - r))
        p.addLine(to: CGPoint(x: c.x + r, y: c.y))
        p.addLine(to: CGPoint(x: c.x, y: c.y + r))
        p.addLine(to: CGPoint(x: c.x - r, y: c.y))
        p.closeSubpath()
        return p
    }

    /// Dibuja la casilla con las texturas del juego (Recursos/*.png). Devuelve false si faltan y hay que usar las formas vectoriales.
    private func dibujarSprite(_ ctx: inout GraphicsContext, _ n: NodoPlano, _ c: CGPoint, _ e: Estado?) -> Bool {
        let activo = e != nil
        let escala = celda * 0.95 / 135
        // Nodo normal: la insignia del atributo tal cual sale en el juego.
        // Fondo gris (normal), azul (mágico) o dorado (raro).
        let prefijo = n.tipo == .normal ? "attr_" : n.tipo == .magico ? "attr_m_" : n.tipo == .raro ? "attr_r_" : ""
        if !prefijo.isEmpty, let k = IconosAtributo.claveIcono(n, tablero: plano.id), let ins = Sprites.imagen(prefijo + k) {
            let w = celda * (n.tipo == .raro ? 1.02 : 0.95)
            var cc = ctx
            cc.opacity = activo ? 1 : 0.4
            cc.draw(cc.resolve(Image(uiImage: ins)), in: CGRect(x: c.x - w / 2, y: c.y - w / 2, width: w, height: w))
            if let e = e {
                let r = w / 2 + celda * 0.03
                ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                           with: .color(e.color), lineWidth: max(2, celda * 0.09))
            }
            return true
        }
        var capas: [(String, CGFloat, Double)] = []   // nombre, ancho en px del sprite, opacidad
        switch n.tipo {
        case .normal: capas = [(activo ? "normal_on" : "normal_off", 141, 1)]
        case .magico: capas = [(activo ? "magico_on" : "magico_off", 141, 1)]
        case .raro: capas = [(activo ? "raro_on" : "raro_off", 148, 1)]
        case .legendario: capas = [("leyenda", 184, activo ? 1 : 0.45)]
        case .hueco: capas = [(activo ? "hueco_on" : "hueco_off", 170, 1)]
        case .puerta: capas = [("hexagono", 116, 1), ("rastrillo", 62, activo ? 1 : 0.55)]
        case .inicio, .otro: return false
        }
        var lista: [(UIImage, CGFloat, Double)] = []
        for (nombre, ancho, op) in capas {
            guard let im = Sprites.imagen(nombre) else { return false }
            lista.append((im, ancho, op))
        }
        var cs = ctx
        cs.blendMode = .screen
        for (im, ancho, op) in lista {
            let w = ancho * escala
            let h = w * im.size.height / max(1, im.size.width)
            var cc = cs
            cc.opacity = op
            cc.draw(cc.resolve(Image(uiImage: im)), in: CGRect(x: c.x - w / 2, y: c.y - h / 2, width: w, height: h))
        }
        if let e = e {
            let r = celda * (n.tipo == .normal || n.tipo == .magico ? 0.50 : 0.56)
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                       with: .color(e.color), lineWidth: max(2, celda * 0.09))
        }
        if n.tipo == .legendario {
            let propio = "ico_\(ParagonES.tablero(plano.id)?.icono ?? 0)"   // se descarga de la web
            if let im = Sprites.imagen(propio) {
                let w = celda * 0.78
                var cc = ctx
                cc.opacity = activo ? 1 : 0.45
                cc.draw(cc.resolve(Image(uiImage: im)), in: CGRect(x: c.x - w / 2, y: c.y - w / 2, width: w, height: w))
            }
        }
        if celda >= 22, n.tipo == .magico || n.tipo == .raro, IconosAtributo.clave(n) == nil {
            let t = celda * (n.tipo == .raro ? 0.50 : 0.44)
            var im = ctx.resolve(Image(systemName: simboloBono(n)))
            im.shading = .color(Color.white.opacity(activo ? 0.95 : 0.45))
            ctx.draw(im, in: CGRect(x: c.x - t / 2, y: c.y - t / 2, width: t, height: t))
        }
        if celda >= 22, n.tipo == .normal || n.tipo == .magico || n.tipo == .raro, let k = IconosAtributo.clave(n) {
            let t = celda * (n.tipo == .raro ? 0.55 : 0.50)
            let marco = CGRect(x: c.x - t / 2, y: c.y - t / 2, width: t, height: t)
            if let gl = Sprites.imagen("glifo_" + k) {
                var cc = ctx
                cc.opacity = activo ? 1 : 0.5
                cc.draw(cc.resolve(Image(uiImage: gl)), in: marco)
            } else {
                let q = t * 0.75
                ctx.fill(IconosAtributo.camino(k, CGRect(x: c.x - q / 2, y: c.y - q / 2, width: q, height: q)),
                         with: .color(IconosAtributo.color(k).opacity(activo ? 1 : 0.5)))
            }
        }
        return true
    }

    private func dibujar(_ ctx: inout GraphicsContext) {
        let lado = CGFloat(plano.ancho) * celda
        // Fondo y cuadrícula tenue solo donde hay casillas.
        ctx.fill(Path(CGRect(x: 0, y: 0, width: lado, height: lado)), with: .color(Color(white: 0.05)))
        let hueco = (glifo != nil && radioGlifo > 0) ? plano.nodos.first(where: { $0.tipo == .hueco }) : nil
        for n in plano.nodos {
            let r = casilla(n)
            var dentro = false
            if let h = hueco { dentro = abs(n.col - h.col) + abs(n.fila - h.fila) <= radioGlifo }
            ctx.fill(Path(r), with: .color(dentro ? Color(red: 0.20, green: 0.13, blue: 0.30) : Color(white: 0.11)))
            ctx.stroke(Path(r), with: .color(dentro ? Color(red: 0.45, green: 0.32, blue: 0.65).opacity(0.8) : Color(white: 0.24)), lineWidth: 0.6)
        }
        // Conexiones entre casillas vecinas que están activas.
        for n in plano.nodos {
            guard let e = estado(n.id) else { continue }
            for vecino in [n.id + 1, n.id + plano.ancho] {
                if vecino == n.id + 1 && n.col == plano.ancho - 1 { continue }
                guard let v = plano.porIndice[vecino], estado(v.id) != nil else { continue }
                var l = Path()
                l.move(to: centro(n))
                l.addLine(to: centro(v))
                ctx.stroke(l, with: .color(e.color.opacity(0.8)), lineWidth: max(1.5, celda * 0.08))
            }
        }
        // Casillas.
        for n in plano.nodos {
            let c = centro(n)
            let e = estado(n.id)
            if n.tipo == .hueco, glifo != nil || !glifoNombre.isEmpty {
                let w = celda * 1.15
                GlifoDibujo.en(&ctx, id: glifo, nombre: glifoNombre, c: c, tam: w, activo: e != nil)
                if let e = e {
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - w / 2, y: c.y - w / 2, width: w, height: w)),
                               with: .color(e.color), lineWidth: max(2, celda * 0.09))
                }
                continue
            }
            if dibujarSprite(&ctx, n, c, e) { continue }
            let base = n.tipo == .normal ? n.statColor : n.tipo.color
            let color = e?.color ?? base.opacity(0.28)
            let radio: CGFloat
            switch n.tipo {
            case .normal: radio = celda * 0.26
            case .magico: radio = celda * 0.36
            case .raro: radio = celda * 0.41
            case .legendario: radio = celda * 0.44
            case .puerta, .hueco, .inicio, .otro: radio = celda * 0.44
            }
            switch n.tipo {
            case .puerta, .inicio, .hueco:
                let rb = rombo(c, radio)
                ctx.fill(rb, with: .color(color))
                ctx.stroke(rb, with: .color((e == nil ? base.opacity(0.5) : Color.white.opacity(0.85))), lineWidth: 1.5)
                if n.tipo == .hueco {
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - radio * 0.4, y: c.y - radio * 0.4,
                                                      width: radio * 0.8, height: radio * 0.8)),
                               with: .color(Color.white.opacity(0.8)), lineWidth: 1.2)
                }
            default:
                let rect = CGRect(x: c.x - radio, y: c.y - radio, width: radio * 2, height: radio * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(color))
                let anillo: Color = e == nil ? base.opacity(0.55) : Color.white.opacity(0.8)
                ctx.stroke(Path(ellipseIn: rect), with: .color(anillo), lineWidth: n.tipo == .normal ? 1 : 1.8)
                if n.tipo == .legendario {
                    for k in 0..<8 {
                        let a = Double(k) * .pi / 4
                        var p = Path()
                        p.move(to: CGPoint(x: c.x + CGFloat(cos(a)) * radio * 1.1, y: c.y + CGFloat(sin(a)) * radio * 1.1))
                        p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a)) * radio * 1.45, y: c.y + CGFloat(sin(a)) * radio * 1.45))
                        ctx.stroke(p, with: .color(color), lineWidth: 1.5)
                    }
                }
                if n.tipo == .raro {
                    let ri = radio * 0.55
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - ri, y: c.y - ri, width: ri * 2, height: ri * 2)),
                               with: .color(Color.black.opacity(0.45)), lineWidth: 1.2)
                }
            }
            if celda >= 30, n.tipo == .normal || n.tipo == .magico, !n.stat.isEmpty {
                ctx.draw(Text(n.stat.uppercased()).font(.system(size: celda * 0.26, weight: .bold))
                    .foregroundColor(.black.opacity(0.75)), at: c)
            }
        }
        if let s = seleccion, let n = plano.porIndice[s] {
            let rb = rombo(centro(n), celda * 0.62)
            ctx.stroke(rb, with: .color(.white), lineWidth: 2)
        }
    }

    var body: some View {
        let lado = CGFloat(plano.ancho) * celda
        Canvas { ctx, _ in dibujar(&ctx) }
            .frame(width: lado, height: lado)
            .contentShape(Rectangle())
            .onTapGesture { p in
                let c = Int(p.x / celda), f = Int(p.y / celda)
                guard c >= 0, f >= 0, c < plano.ancho, f < plano.ancho else { return }
                let (oc, orig) = gira(c, f, (4 - vueltas) % 4)
                alTocar(orig * plano.ancho + oc)
            }
    }
}

/// Pantalla de un tablero exacto: marca los nodos de su dueño (mi personaje o una build). Para comparar está «Comparar».
struct TableroExacto: View {
    @EnvironmentObject var datos: Datos
    let buildID: UUID?
    let indice: Int
    @State private var celda: CGFloat = 26      // zoom: se cambia pellizcando sobre el tablero
    @State private var celdaBase: CGFloat = 26
    @State private var seleccion: Int?

    private var plano: PlanoTablero? { datos.planoActual(buildID: buildID, indice: indice) }

    /// Tableros que se pueden elegir: en los míos no se repiten; en los de la build, todos.
    private var planosElegibles: [PlanoTablero] {
        guard buildID == nil else { return Planos.de(datos.claseDe(id: buildID)) }
        var lista = datos.planosLibres(para: indice)
        if let p = plano, !lista.contains(where: { $0.id == p.id }) { lista.append(p) }
        return lista
    }
    private var esMio: Bool { buildID == nil }
    private var capa: Capa { esMio ? .mia : .build }
    private var marcados: Set<Int> { datos.marcas(mios: esMio, buildID: buildID, indice: indice) }

    /// Tablero cuyo glifo se dibuja y se calcula.
    private var tabGlifo: Tablero? {
        esMio ? datos.miParagon.tableros[safe: indice] : datos.tableroDeBuild(buildID, indice)
    }
    private var glifoInfo: GlifoInfo? {
        tabGlifo.flatMap { GlifoCalculo.glifo(de: $0, clase: datos.clase) }
    }
    private var glifoNombreDibujo: String {
        if let g = glifoInfo { return g.nombre }
        return tabGlifo?.glifoNombreFoto ?? tabGlifo?.glifo ?? ""
    }
    /// Id del dibujo del glifo (PNG local los del Bárbaro; icono web el resto).
    private var glifoId: String? { glifoInfo?.id }
    private var glifoRadioDibujo: Int {
        guard let t = tabGlifo, glifoId != nil else { return 0 }
        return GlifoCalculo.radio(nivel: t.glifoNivel, manual: t.glifoRadio)
    }

    var body: some View {
        List {
            if let p = plano {
                Section {
                    if indice > 0 {
                        Button {
                            if esMio { datos.girarMio(indice) } else { datos.girarBuild(buildID, indice) }
                        } label: {
                            Label("Girar el tablero", systemImage: "rotate.right")
                        }
                    }
                    Text("Toca las casillas para marcar o desmarcar las que tiene este tablero. Pellizca para acercar o alejar.")
                        .font(.footnote)
                }
                .listRowBackground(Color.clear)
                Section {
                    ScrollView([.horizontal, .vertical]) {
                        TableroLienzo(plano: p, build: esMio ? [] : marcados, mio: esMio ? marcados : [], capa: capa, celda: celda,
                                      seleccion: seleccion,
                                      giro: tabGlifo?.giro ?? 0,
                                      glifo: glifoId, glifoNombre: glifoNombreDibujo, radioGlifo: glifoRadioDibujo) { i in tocar(i, p) }
                            .padding(4)
                    }
                    .frame(height: 430)
                    .background(Color.black.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .simultaneousGesture(
                        MagnifyGesture()
                            .onChanged { celda = min(max(celdaBase * $0.magnification, 12), 60) }
                            .onEnded { _ in celdaBase = celda }
                    )
                }
                .listRowBackground(Color.clear)
                if !(GuiaNodos.legendario(p.id)?.texto ?? "").isEmpty {
                    Section("Nodo legendario del tablero") {
                        FichaLegendario(tablero: p.id)
                    }.listRowBackground(Color.clear)
                }
                if let r = GlifoCalculo.evaluar(plano: p, activos: marcados, tablero: tabGlifo) {
                    Section("Glifo del tablero") { ResumenGlifoVista(r: r) }.listRowBackground(Color.clear)
                }
                if let s = seleccion, let n = p.porIndice[s] {
                    Section("Casilla elegida") {
                        Text(descripcion(n, p)).font(.subheadline.bold())
                        detalleGuia(n, p)
                    }.listRowBackground(Color.clear)
                }
                resumen(p)
                Section("Herramientas") {
                    NavigationLink("Marcar desde una foto") {
                        MarcasDesdeFoto(plano: p, buildID: buildID, indice: indice).environmentObject(datos)
                    }
                    Button("Borrar las marcas de este tablero", role: .destructive) {
                        datos.modificarMarcas(mios: esMio, buildID: buildID, indice: indice, plano: p.id) { $0 = [] }
                    }
                }.listRowBackground(Color.clear)
            }
            Section("Tablero del juego") {
                Picker("Plano", selection: Binding(
                    get: { plano?.id ?? "" },
                    set: { if !$0.isEmpty { datos.fijarPlano($0, buildID: buildID, indice: indice) } })) {
                    if plano == nil { Text("Elige…").tag("") }
                    ForEach(planosElegibles) { Text($0.nombre).tag($0.id) }
                }
                if plano == nil {
                    Text("No he reconocido el tablero por su nombre. Elige cuál es.").font(.footnote)
                }
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle(plano?.nombre ?? "Tablero")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tocar(_ i: Int, _ p: PlanoTablero) {
        guard p.porIndice[i] != nil else { seleccion = nil; return }
        seleccion = i
        datos.modificarMarcas(mios: esMio, buildID: buildID, indice: indice, plano: p.id) { s in
            if s.contains(i) { s.remove(i) } else { s.insert(i) }
        }
    }

    /// Qué hace la casilla: bonos calculados y, si está en tu guía, el texto del raro o del legendario.
    @ViewBuilder private func detalleGuia(_ n: NodoPlano, _ p: PlanoTablero) -> some View {
        let ef = ParagonCalculo.efectoNodo(n)
        if !ef.isEmpty {
            Text("Da: " + ef.keys.sorted().map { k in
                "\(ParagonCalculo.nombres[k] ?? k) +\(String(format: "%g", ef[k] ?? 0))"
            }.joined(separator: " · ")).font(.footnote)
        }
        if !datos.clase.tieneGuiaCompleta, let w = ParagonES.nodo(p.id, n.id) {
            HStack(spacing: 10) {
                if let im = Sprites.imagen("ico_\(w.icono)") {
                    Image(uiImage: im).resizable().scaledToFit().frame(width: 40, height: 40)
                }
                Text(p.nombreEs(n)).font(.footnote.bold())
            }
        }
        switch n.tipo {
        case .raro:
            if let i = GuiaNodos.raro(p.id, n.nombre) {
                Text(i.es).font(.footnote.bold())
                Text("Base: " + i.base).font(.footnote)
                Text("Bono adicional: " + i.extra).font(.footnote)
            } else if let d = DatosES.nodoDescripcion(p.nombreEs(n)) {
                // fuera del Bárbaro no hay guía: el texto lo trae Wowhead en español.
                Text(d).font(.footnote).foregroundStyle(.secondary)
            }
            if let u = UmbralesClases.nodo(p.id, n.nombre) {
                // Cifras del juego para el hueco que ocupa este tablero.
                let bonos = u.bonos.map(\.texto).joined(separator: " · ")
                let pide = u.req.map { "\($0.minimo(posicion: indice)) de \($0.atributo)" }.joined(separator: " y ")
                Text("Bono adicional: \(bonos) · pide \(pide)").font(.footnote)
            }
        case .legendario:
            FichaLegendario(tablero: p.id)
            if GuiaNodos.legendario(p.id) == nil, let d = DatosES.nodoDescripcion(p.nombreEs(n)) {
                Text(d).font(.footnote).foregroundStyle(.secondary)
            }
        case .magico:
            Text("Mágico: da la mitad que el nodo raro al que acompaña.").font(.footnote)
        default:
            EmptyView()
        }
    }

    private func descripcion(_ n: NodoPlano, _ p: PlanoTablero) -> String {
        var t = n.tipo.nombre
        if !n.statNombre.isEmpty { t += " · " + n.statNombre }
        if !n.nombre.isEmpty { t += " · " + p.nombreEs(n) }
        return t
    }

    @ViewBuilder private func resumen(_ p: PlanoTablero) -> some View {
        let c = p.cuenta(marcados)
        Section("Nodos marcados") {
            ForEach([TipoNodo.normal, .magico, .raro, .legendario, .hueco], id: \.rawValue) { t in
                LabeledContent(t.nombre, value: "\(c[t] ?? 0)")
            }
            LabeledContent("Total", value: "\(marcados.count)")
        }.listRowBackground(Color.clear)
    }
}
