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

    private let lado: CGFloat = 5          // tamaño de casilla en el mapa
    private let ancho: CGFloat = 21 * 5 + 6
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

    /// Lados con puerta de un tablero, ya girado. El inicial solo tiene una (arriba); los demás, cuatro.
    private func puertas(_ i: Int) -> Set<Lado> {
        var base: Set<Lado> = Set(Lado.allCases)
        if let pl = datos.planoDe(entidad, i) {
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
        return Set(base.compactMap { Lado(rawValue: ($0.rawValue + giro(i)) % 4) })
    }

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

    private func nombre(_ i: Int) -> String {
        let n = datos.tableroDe(entidad, i)?.nombre ?? ""
        return "Tablero \(i + 1)" + (n.isEmpty ? "" : " · " + n)
    }

    private func preparar() {
        if entidad == .yo { datos.asegurarTableros(maximo) }
        guard datos.tableroDe(entidad, 0) != nil else { return }
        datos.modificarTablero(entidad, 0) { t in
            if t.mapaX == nil || t.mapaY == nil { t.mapaX = 0; t.mapaY = 0 }
            if t.planoID == nil && (Planos.buscar(t.nombre) == nil) { t.planoID = "Paragon_Barb_00" }
            t.giro = 0     // el inicial no se gira
        }
    }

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
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .listRowBackground(Color.clear)

            if let n = siguiente, !colocados.isEmpty {
                Section {
                    let s = sitios(n)
                    if s.isEmpty {
                        Text("No hay ninguna puerta libre donde pegarlo.").font(.footnote)
                    }
                    ForEach(s.indices, id: \.self) { k in
                        Button {
                            colocar(n, s[k].x, s[k].y)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Label("Pegar \(nombre(n))", systemImage: "arrow.right.to.line")
                                if s.count > 1 {
                                    Text("a la puerta \(s[k].lado.nombre) del tablero \(s[k].vecino + 1)")
                                        .font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Siguiente: \(nombre(n))")
                } footer: {
                    Text("Va puerta contra puerta: solo se ofrecen las puertas libres de los tableros ya colocados. Hasta que no pongas este, no puedes continuar con el siguiente.")
                }
            }

            if let e = elegido, pos(e) != nil {
                Section(nombre(e)) {
                    if e == colocados.max() && e > 0 {
                        HStack {
                            Spacer()
                            VStack(spacing: 6) {
                                Button { mover(e, .norte) } label: { Image(systemName: "arrow.up") }
                                HStack(spacing: 30) {
                                    Button { mover(e, .oeste) } label: { Image(systemName: "arrow.left") }
                                    Button { mover(e, .este) } label: { Image(systemName: "arrow.right") }
                                }
                                Button { mover(e, .sur) } label: { Image(systemName: "arrow.down") }
                            }
                            .buttonStyle(.bordered)
                            Spacer()
                        }
                    }
                    if e > 0 {
                        Button {
                            datos.modificarTablero(entidad, e) { $0.giro = (($0.giro ?? 0) + 1) % 4 }
                        } label: {
                            Label("Girar (ahora \(giro(e) * 90)°)", systemImage: "rotate.right")
                        }
                    } else {
                        Text("El tablero 1 es el inicial: va fijo y no se gira.").font(.footnote)
                    }
                    NavigationLink("Abrir este tablero") {
                        TableroExacto(buildID: buildID, indice: e)
                    }
                    if e == colocados.max() && e > 0 {
                        Button("Quitar del mapa", role: .destructive) {
                            datos.modificarTablero(entidad, e) { $0.mapaX = nil; $0.mapaY = nil }
                            elegido = nil
                        }
                    }
                }
            }
            Section {
                Text("Los tableros van numerados del 1 al 5. El 1 es el inicial. Cada uno nuevo se pega a una puerta libre de otro ya puesto. Toca un tablero del mapa para elegirlo. Solo el último se puede mover o quitar, para no romper el camino. El giro es solo visual: no cambia los nodos marcados.")
                    .font(.footnote)
            }
        }
        .navigationTitle("Mapa de tableros")
        .onAppear { preparar() }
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
        .onTapGesture { elegido = i }
    }
}
