import SwiftUI

extension Datos {
    func modificarTablero(_ e: Entidad, _ i: Int, _ cambio: (inout Tablero) -> Void) {
        switch e {
        case .yo:
            guard miParagon.tableros.indices.contains(i) else { return }
            cambio(&miParagon.tableros[i])
        case .build(let id):
            guard let bi = builds.firstIndex(where: { $0.id == id }),
                  builds[bi].paragon?.tableros.indices.contains(i) == true else { return }
            cambio(&builds[bi].paragon!.tableros[i])
        }
    }

    /// Tableros del juego que se pueden elegir para mi tablero `indice`: el 1 solo puede ser el inicial,
    /// los demás cualquiera menos el inicial y menos los que ya uso en otro tablero (no se repiten).
    func planosLibres(para indice: Int) -> [PlanoTablero] {
        guard let inicial = Planos.de(clase).first else { return [] }
        if indice == 0 { return [inicial] }
        var usados = Set<String>()
        for j in miParagon.tableros.indices where j != indice {
            if let id = planoDe(.yo, j)?.id { usados.insert(id) }
        }
        return Planos.de(clase).filter { $0.id != inicial.id && !usados.contains($0.id) }
    }

    /// Fija el tablero del juego de mi tablero `indice`. Si cambia, se borran los nodos marcados del anterior.
    func elegirTablero(_ id: String, indice: Int) {
        guard let p = Planos.porID(id) else { return }
        asegurarTableros(indice + 1)
        var t = miParagon.tableros[indice]
        if t.planoID != p.id { t.activosLista = nil; t.giro = 0 }
        t.planoID = p.id
        t.nombre = p.nombre
        miParagon.tableros[indice] = t
    }

    /// Quita mi tablero `i` y todos los siguientes (si quitas el 3, se quitan también el 4 y el 5):
    /// quedan como nuevos y sin sitio en el mapa.
    func quitarTablero(_ i: Int) {
        guard i > 0 else { return }
        for j in miParagon.tableros.indices where j >= i {
            var nuevo = Tablero()
            nuevo.id = miParagon.tableros[j].id
            miParagon.tableros[j] = nuevo
        }
    }

    /// Quita todos los nodos puestos en mi tablero `i` (marcados y a mano). El tablero elegido y su sitio se quedan.
    func vaciarNodos(_ i: Int) {
        guard miParagon.tableros.indices.contains(i) else { return }
        miParagon.tableros[i].activosLista = nil
        miParagon.tableros[i].nodos = []
        miParagon.tableros[i].puntos = nil
    }

    func girarMio(_ i: Int) {
        guard i > 0 else { return }       // el tablero inicial no se gira
        asegurarTableros(i + 1)
        modificarTablero(.yo, i) { $0.giro = (($0.giro ?? 0) + 1) % 4 }
    }

    func girarBuild(_ id: UUID?, _ i: Int) {
        guard let id, i > 0 else { return }
        modificarTablero(.build(id), i) { $0.giro = (($0.giro ?? 0) + 1) % 4 }
    }
}

/// Colocación de los tableros en el mapa (la usan el mapa de un perfil y el de «Comparar»).
extension Datos {
    private func giroDe(_ e: Entidad, _ i: Int) -> Int { (tableroDe(e, i)?.giro ?? 0) % 4 }

    private func posicionEnMapa(_ e: Entidad, _ i: Int) -> (Int, Int)? {
        guard let t = tableroDe(e, i), let x = t.mapaX, let y = t.mapaY else { return nil }
        return (x, y)
    }

    /// Lados con puerta de un tablero, ya girado. El inicial solo tiene una (arriba); los demás, cuatro.
    func puertas(_ e: Entidad, _ i: Int) -> Set<Lado> {
        var base: Set<Lado> = Set(Lado.allCases)
        if let pl = planoDe(e, i) {
            var l: Set<Lado> = []
            for n in pl.nodos where n.tipo == .puerta {
                if n.fila == 0 { l.insert(.norte) }
                if n.fila == pl.ancho - 1 { l.insert(.sur) }
                if n.col == 0 { l.insert(.oeste) }
                if n.col == pl.ancho - 1 { l.insert(.este) }
            }
            if !l.isEmpty { base = l }
        } else if i == 0 {
            base = [.norte]
        }
        return Set(base.compactMap { Lado(rawValue: ($0.rawValue + giroDe(e, i)) % 4) })
    }

    /// Lados (ya girados) por los que el tablero `i` tiene una puerta marcada como activa.
    private func puertasActivas(_ e: Entidad, _ i: Int) -> [Lado] {
        guard let pl = planoDe(e, i) else { return [] }
        let activos = marcasDe(e, i)
        var r: [Lado] = []
        for n in pl.nodos where n.tipo == .puerta && activos.contains(n.id) {
            var l: Lado?
            if n.fila == 0 { l = .norte }
            else if n.fila == pl.ancho - 1 { l = .sur }
            else if n.col == 0 { l = .oeste }
            else if n.col == pl.ancho - 1 { l = .este }
            if let l, let g = Lado(rawValue: (l.rawValue + giroDe(e, i)) % 4), !r.contains(g) { r.append(g) }
        }
        return r
    }

    /// Dónde pega «Pegar tablero N»: junto a la última puerta activa (la del tablero más reciente que tenga
    /// una puerta marcada con la casilla de al lado libre). Si no hay ninguna, no se puede pegar el siguiente.
    func sitioPreferido(_ e: Entidad, _ i: Int) -> (x: Int, y: Int)? {
        let colocados = (0..<5).filter { posicionEnMapa(e, $0) != nil }
        for j in colocados.filter({ $0 < i }).sorted(by: >) {
            let p = posicionEnMapa(e, j)!
            for l in puertasActivas(e, j) {
                let x = p.0 + l.vector.0, y = p.1 + l.vector.1
                if !colocados.contains(where: { $0 != i && posicionEnMapa(e, $0)! == (x, y) }) { return (x, y) }
            }
        }
        return nil
    }

    func prepararMapa(_ e: Entidad) {
        if e == .yo { asegurarTableros(5) }
        guard tableroDe(e, 0) != nil else { return }
        modificarTablero(e, 0) { t in
            if t.mapaX == nil || t.mapaY == nil { t.mapaX = 0; t.mapaY = 0 }
            let c = claseDe(entidad: e)
            if t.planoID == nil && (Planos.buscar(t.nombre, clase: c) == nil) { t.planoID = Planos.de(c).first?.id }
            t.giro = 0     // el inicial no se gira
        }
        pegarSolos(e)
    }

    /// Las builds importadas traen los nodos marcados pero a veces no el sitio de cada tablero: se pegan
    /// en orden junto a la puerta activa del anterior. Solo se colocan los que no tienen sitio y tienen nodos.
    private func pegarSolos(_ e: Entidad) {
        for i in 1..<5 where tableroDe(e, i) != nil && posicionEnMapa(e, i) == nil {
            guard !marcasDe(e, i).isEmpty, let s = sitioPreferido(e, i) else { break }
            modificarTablero(e, i) { $0.mapaX = s.x; $0.mapaY = s.y }
        }
    }
}

/// Lado de un tablero por el que tiene puerta (0 norte, 1 este, 2 sur, 3 oeste).
enum Lado: Int, CaseIterable {
    case norte = 0, este, sur, oeste
    var vector: (Int, Int) {
        switch self {
        case .norte: return (0, -1)
        case .este: return (1, 0)
        case .sur: return (0, 1)
        case .oeste: return (-1, 0)
        }
    }
    var nombre: String { ["norte", "este", "sur", "oeste"][rawValue] }
    var opuesto: Lado { Lado(rawValue: (rawValue + 2) % 4)! }
}

/// Mapa del Paragon: hasta 5 tableros numerados. El 1 es el inicial y va fijo; cada siguiente se coloca
/// pegado a la puerta libre de uno ya colocado, con puerta contra puerta.
struct MapaParagon: View {
    @EnvironmentObject var datos: Datos
    let entidad: Entidad
    @State private var elegido: Int?
    @State private var abierto: Int?

    @State private var lado: CGFloat = 5          // tamaño de casilla en el mapa (se cambia pellizcando)
    @State private var ladoBase: CGFloat = 5
    @State private var quitando: Int?
    @State private var vaciando: Int?
    private var ancho: CGFloat { 21 * lado + 6 }
    private let maximo = 5

    private var cuantos: Int {
        switch entidad {
        case .yo: return max(datos.miParagon.tableros.count, 1)
        case .build(let id): return datos.builds.first { $0.id == id }?.paragon?.tableros.count ?? 0
        }
    }
    private var total: Int { min(max(cuantos, maximo), maximo) }

    private func pos(_ i: Int) -> (Int, Int)? {
        guard let t = datos.tableroDe(entidad, i), let x = t.mapaX, let y = t.mapaY else { return nil }
        return (x, y)
    }

    private var colocados: [Int] { (0..<total).filter { pos($0) != nil } }
    private var siguiente: Int? { (0..<total).first { datos.tableroDe(entidad, $0) != nil && pos($0) == nil } }

    private func giro(_ i: Int) -> Int { (datos.tableroDe(entidad, i)?.giro ?? 0) % 4 }

    private func puertas(_ i: Int) -> Set<Lado> { datos.puertas(entidad, i) }

    private func ocupada(_ x: Int, _ y: Int, salvo: Int? = nil) -> Bool {
        colocados.contains { $0 != salvo && pos($0)! == (x, y) }
    }

    /// Sitios donde puede ir el tablero `i`: pegado a la puerta libre de otro anterior, puerta contra puerta.
    private func sitios(_ i: Int) -> [(vecino: Int, lado: Lado, x: Int, y: Int)] {
        var r: [(vecino: Int, lado: Lado, x: Int, y: Int)] = []
        for j in colocados where j < i {
            let p = pos(j)!
            for l in Lado.allCases where puertas(j).contains(l) {
                let x = p.0 + l.vector.0, y = p.1 + l.vector.1
                if !ocupada(x, y, salvo: i) { r.append((j, l, x, y)) }
            }
        }
        return r
    }

    private func sitioPreferido(_ i: Int) -> (x: Int, y: Int)? { datos.sitioPreferido(entidad, i) }

    private func nombre(_ i: Int) -> String {
        let n = datos.tableroDe(entidad, i)?.nombre ?? ""
        return "Tablero \(i + 1)" + (n.isEmpty ? "" : " · " + n)
    }

    private func preparar() { datos.prepararMapa(entidad) }

    private func colocar(_ i: Int, _ x: Int, _ y: Int) {
        datos.modificarTablero(entidad, i) { $0.mapaX = x; $0.mapaY = y }
        elegido = i
    }

    private func mover(_ e: Int, _ l: Lado) {
        // Solo el último colocado se puede mover, y solo a otro sitio válido junto a una puerta.
        guard let p = pos(e) else { return }
        let x = p.0 + l.vector.0, y = p.1 + l.vector.1
        if sitios(e).contains(where: { $0.x == x && $0.y == y }) { colocar(e, x, y) }
    }

    var body: some View {
        let xs = colocados.map { pos($0)!.0 }, ys = colocados.map { pos($0)!.1 }
        let minX = xs.min() ?? 0, minY = ys.min() ?? 0
        let nx = (xs.max() ?? 0) - minX + 1, ny = (ys.max() ?? 0) - minY + 1
        List {
            Section {
                if colocados.isEmpty {
                    Text("Todavía no hay tableros. Crea los de tu Paragon y vuelve aquí.").font(.footnote)
                } else {
                    ScrollView([.horizontal, .vertical]) {
                        ZStack(alignment: .topLeading) {
                            ForEach(colocados, id: \.self) { i in
                                let p = pos(i)!
                                celdaTablero(i)
                                    .offset(x: CGFloat(p.0 - minX) * ancho, y: CGFloat(p.1 - minY) * ancho)
                            }
                        }
                        .frame(width: CGFloat(nx) * ancho, height: CGFloat(ny) * ancho, alignment: .topLeading)
                        .padding(8)
                    }
                    .frame(height: 360)
                    .background(Color.black.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .simultaneousGesture(
                        MagnifyGesture()
                            .onChanged { lado = min(max(ladoBase * $0.magnification, 3), 16) }
                            .onEnded { _ in ladoBase = lado }
                    )
                }
            }
            .listRowBackground(Color.clear)

            if !colocados.isEmpty {
                Section {
                    ForEach(0..<total, id: \.self) { i in
                        filaTablero(i)
                    }
                } header: {
                    Text("Tableros")
                } footer: {
                    Text("Un toque selecciona el tablero y dos toques lo abren. «Pegar tablero N» lo coloca junto a la última puerta activa (si no hay ninguna marcada, no se puede pegar);.")
                }.listRowBackground(Color.clear)
            }

            if let e = elegido, pos(e) != nil {
                Section(nombre(e)) {
                    if e > 0 && datos.planoDe(entidad, e) != nil {
                        Button {
                            datos.modificarTablero(entidad, e) { $0.giro = (($0.giro ?? 0) + 1) % 4 }
                        } label: {
                            Label("Girar (ahora \(giro(e) * 90)°)", systemImage: "rotate.right")
                        }
                    } else if e > 0 {
                        Text("Para girarlo, primero elige el tablero (Invocaguerras, Fuerza de la naturaleza…) dentro de este tablero.")
                            .font(.footnote)
                    } else {
                        Text("El tablero 1 es el inicial: va fijo y no se gira.").font(.footnote)
                    }
                    Button { abierto = e } label: { Label("Abrir este tablero", systemImage: "square.grid.3x3") }
                    if entidad == .yo {
                        Button("Vaciar tablero (quita sus nodos)", role: .destructive) { vaciando = e }
                        if e > 0 {
                            Button("Quitar tablero", role: .destructive) { quitando = e }
                        }
                    }
                }.listRowBackground(Color.clear)
            }
            Section {
                Text("Los tableros van numerados del 1 al 5. El 1 es el inicial. Cada uno nuevo se pega a la última puerta activa del tablero anterior. Toca un tablero una vez para elegirlo y dos veces para abrirlo. Pellizca para acercar o alejar el mapa. «Quitar tablero» quita ese tablero y los siguientes. «Vaciar tablero» solo quita sus nodos. El giro es solo visual: no cambia los nodos marcados.")
                    .font(.footnote)
            }.listRowBackground(Color.clear)
        }
        .confirmationDialog("¿Vaciar el tablero?", isPresented: Binding(
            get: { vaciando != nil }, set: { if !$0 { vaciando = nil } }), titleVisibility: .visible) {
            Button("Vaciar tablero", role: .destructive) {
                if let v = vaciando { datos.vaciarNodos(v) }
                vaciando = nil
            }
            Button("Cancelar", role: .cancel) { vaciando = nil }
        } message: {
            Text("Se quitan todos los nodos puestos en este tablero.")
        }
        .confirmationDialog("¿Quitar el tablero?", isPresented: Binding(
            get: { quitando != nil }, set: { if !$0 { quitando = nil } }), titleVisibility: .visible) {
            Button("Quitar tablero", role: .destructive) {
                if let q = quitando { datos.quitarTablero(q); elegido = nil }
                quitando = nil
            }
            Button("Cancelar", role: .cancel) { quitando = nil }
        } message: {
            Text(quitando.map { $0 + 1 < 5 ? "Se quitan el tablero \($0 + 1) y todos los siguientes, con sus nodos y datos." : "Se quita el tablero \($0 + 1) con sus nodos y datos." } ?? "")
        }
        .fondoD4()
        .navigationTitle("Mapa de tableros")
        .onAppear { preparar() }
        .navigationDestination(item: $abierto) { i in
            TableroExacto(buildID: buildID, indice: i).environmentObject(datos)
        }
    }

    private var buildID: UUID? {
        if case .build(let id) = entidad { return id }
        return nil
    }

    @ViewBuilder private func celdaTablero(_ i: Int) -> some View {
        let t = datos.tableroDe(entidad, i)
        ZStack {
            if let p = datos.planoDe(entidad, i) {
                TableroLienzo(plano: p, build: [], mio: t?.activos ?? [], capa: .mia, celda: lado,
                              giro: t?.giro ?? 0) { _ in }
                    .allowsHitTesting(false)
            } else {
                Rectangle().fill(Color(white: 0.15))
            }
            Text("\(i + 1)").font(.title2.bold()).foregroundStyle(Color.white.opacity(0.7))
        }
        .frame(width: 21 * lado, height: 21 * lado)
        .overlay(Rectangle().stroke(elegido == i ? Color.orange : Color(white: 0.3), lineWidth: elegido == i ? 3 : 1))
        .padding(3)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { elegido = i; abierto = i }
        .onTapGesture { elegido = i }
    }

    /// Una fila por tablero: los colocados se seleccionan (1 toque) o se abren (2 toques);
    /// el siguiente tiene su botón «Pegar tablero N»; los demás esperan.
    @ViewBuilder private func filaTablero(_ i: Int) -> some View {
        if pos(i) != nil {
            HStack {
                Text(nombre(i)).font(.subheadline.bold())
                    .foregroundColor(elegido == i ? Color.orange : Color.primary)
                Spacer()
                if elegido == i { Image(systemName: "checkmark.circle.fill").foregroundColor(Color.orange) }
            }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { elegido = i; abierto = i }
            .onTapGesture { elegido = i }
        } else if i == siguiente {
            Button {
                if let s = sitioPreferido(i) { colocar(i, s.x, s.y) }
            } label: {
                Label("Pegar tablero \(i + 1)", systemImage: "arrow.right.to.line")
            }
            .disabled(sitioPreferido(i) == nil)
        } else {
            Label("Pegar tablero \(i + 1)", systemImage: "arrow.right.to.line")
                .foregroundColor(Color.secondary)
        }
    }
}
