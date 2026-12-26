import SwiftUI

/// Mapa de tableros desde «Comparar»: los tableros tal cual están colocados, de los dos o de uno solo.
/// La primera entidad es la referencia (★).
struct MapaComparado: View {
    @EnvironmentObject var datos: Datos
    let entidades: [Entidad]

    @State private var modo = 0                 // 0 = los dos, 1 = la referencia, 2 = el otro
    @State private var otro = 1                 // con quién se compara, si hay más de dos elegidos
    @State private var lado: CGFloat = 5        // tamaño de casilla (se cambia pellizcando)
    @State private var ladoBase: CGFloat = 5
    @State private var abierto: String?         // plano del tablero abierto

    private var a: Entidad { entidades[0] }
    private var b: Entidad { entidades[min(max(otro, 1), entidades.count - 1)] }
    private var ancho: CGFloat { 21 * lado + 6 }

    var body: some View {
        List {
            Section {
                if entidades.count > 2 {
                    Picker("Comparar con", selection: $otro) {
                        ForEach(1..<entidades.count, id: \.self) { Text(datos.nombre(entidades[$0])).tag($0) }
                    }
                }
                Picker("Ver", selection: $modo) {
                    Text("Los dos").tag(0)
                    Text(datos.nombre(a)).tag(1)
                    Text(datos.nombre(b)).tag(2)
                }
                .pickerStyle(.segmented)
                Text(modo == 0
                     ? "Verde: lo tienen los dos · Rojo: solo \(datos.nombre(a)) · Naranja: solo \(datos.nombre(b)). Toca un tablero para verlo en grande."
                     : "Toca un tablero para verlo en grande. Pellizca para acercar o alejar el mapa.")
                    .font(.footnote)
            }.listRowBackground(Color.clear)
            if modo != 2 { mapa(a, frente: b) }
            if modo != 1 { mapa(b, frente: a) }
        }
        .fondoD4()
        .navigationTitle("Mapa de tableros")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { entidades.forEach { datos.prepararMapa($0) } }
        .navigationDestination(item: $abierto) { id in
            TableroEnGrande(a: a, b: b, planoID: id, modo: modo).environmentObject(datos)
        }
    }

    /// El mapa de un perfil, con sus tableros donde los tiene puestos.
    @ViewBuilder private func mapa(_ e: Entidad, frente f: Entidad) -> some View {
        let indices = (0..<5).filter { datos.tableroDe(e, $0) != nil }
        let colocados = indices.filter { posicion(e, $0) != nil }
        let sueltos = indices.filter { posicion(e, $0) == nil && !datos.marcasDe(e, $0).isEmpty }
        let xs = colocados.map { posicion(e, $0)!.0 }, ys = colocados.map { posicion(e, $0)!.1 }
        let minX = xs.min() ?? 0, minY = ys.min() ?? 0
        let nx = (xs.max() ?? 0) - minX + 1, ny = (ys.max() ?? 0) - minY + 1
        Section((e == a ? "★ " : "") + datos.nombre(e)) {
            if colocados.isEmpty {
                Text("Todavía no tiene tableros en el mapa.").font(.footnote)
            } else {
                ScrollView([.horizontal, .vertical]) {
                    ZStack(alignment: .topLeading) {
                        ForEach(colocados, id: \.self) { i in
                            let p = posicion(e, i)!
                            celda(e, i, frente: f)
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
            ForEach(sueltos, id: \.self) { i in
                Button("Tablero \(i + 1) (sin colocar en el mapa)") { abierto = datos.planoDe(e, i)?.id }
                    .buttonStyle(.borderless)
            }
        }.listRowBackground(Color.clear)
    }

    private func posicion(_ e: Entidad, _ i: Int) -> (Int, Int)? {
        guard let t = datos.tableroDe(e, i), let x = t.mapaX, let y = t.mapaY else { return nil }
        return (x, y)
    }

    /// Marcas del mismo tablero del juego en otro perfil, esté en la posición que esté.
    private func marcas(_ e: Entidad, plano: String) -> Set<Int> {
        guard let i = (0..<5).first(where: { datos.planoDe(e, $0)?.id == plano }) else { return [] }
        return datos.marcasDe(e, i)
    }

    @ViewBuilder private func celda(_ e: Entidad, _ i: Int, frente f: Entidad) -> some View {
        let t = datos.tableroDe(e, i)
        ZStack {
            if let p = datos.planoDe(e, i) {
                let propias = datos.marcasDe(e, i)
                let comunes = propias.intersection(marcas(f, plano: p.id))
                TableroLienzo(plano: p,
                              build: modo != 0 ? [] : (e == a ? propias : comunes),
                              mio: modo != 0 ? propias : (e == a ? comunes : propias),
                              capa: modo == 0 ? .comparar : .mia,
                              celda: lado, giro: t?.giro ?? 0) { _ in }
                    .allowsHitTesting(false)
            } else {
                Rectangle().fill(Color(white: 0.15))
            }
            Text("\(i + 1)").font(.title2.bold()).foregroundStyle(Color.white.opacity(0.7))
        }
        .frame(width: 21 * lado, height: 21 * lado)
        .overlay(Rectangle().stroke(Color(white: 0.3), lineWidth: 1))
        .padding(3)
        .contentShape(Rectangle())
        .onTapGesture { abierto = datos.planoDe(e, i)?.id }
    }
}

/// Un tablero del mapa en grande (solo para mirar): los dos superpuestos, o uno u otro.
struct TableroEnGrande: View {
    @EnvironmentObject var datos: Datos
    let a: Entidad
    let b: Entidad
    let planoID: String
    @State var modo: Int
    @State private var celda: CGFloat = 26
    @State private var celdaBase: CGFloat = 26
    @State private var seleccion: Int?

    private var plano: PlanoTablero? { Planos.porID(planoID) }

    private func indice(_ e: Entidad) -> Int? {
        (0..<5).first { datos.planoDe(e, $0)?.id == planoID }
    }
    private func tablero(_ e: Entidad) -> Tablero? { indice(e).flatMap { datos.tableroDe(e, $0) } }
    private func marcas(_ e: Entidad) -> Set<Int> { tablero(e)?.activos ?? [] }

    var body: some View {
        let ma = marcas(a), mb = marcas(b)
        let visto = modo == 2 ? b : a
        let t = modo == 0 ? (tablero(a) ?? tablero(b)) : tablero(visto)
        let glifo = t.flatMap { GlifoCalculo.glifo(de: $0, clase: datos.claseDe(entidad: visto)) }
        List {
            Section {
                Picker("Ver", selection: $modo) {
                    Text("Los dos").tag(0)
                    Text(datos.nombre(a)).tag(1)
                    Text(datos.nombre(b)).tag(2)
                }
                .pickerStyle(.segmented)
                if modo == 0 {
                    Text("Verde: lo tienen los dos · Rojo: solo \(datos.nombre(a)) · Naranja: solo \(datos.nombre(b)).")
                        .font(.footnote)
                }
                ForEach(modo == 0 ? [a, b] : [visto]) { e in
                    if tablero(e) == nil {
                        Text("\(datos.nombre(e)) no lleva este tablero.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }.listRowBackground(Color.clear)
            if let p = plano {
                Section {
                    ScrollView([.horizontal, .vertical]) {
                        TableroLienzo(plano: p,
                                      build: modo == 0 ? ma : [],
                                      mio: modo == 0 ? mb : marcas(visto),
                                      capa: modo == 0 ? .comparar : .mia,
                                      celda: celda, seleccion: seleccion,
                                      giro: t?.giro ?? 0,
                                      glifo: glifo?.id,
                                      glifoNombre: glifo?.nombre ?? "",
                                      radioGlifo: glifo == nil ? 0 : GlifoCalculo.radio(nivel: t?.glifoNivel, manual: t?.glifoRadio)) { i in
                            seleccion = p.porIndice[i] == nil ? nil : i
                        }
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
                }.listRowBackground(Color.clear)
                if let s = seleccion, let n = p.porIndice[s] {
                    Section("Casilla elegida") {
                        Text(n.tipo.nombre + (n.nombre.isEmpty ? "" : " · " + p.nombreEs(n))).font(.subheadline.bold())
                        if modo == 0 {
                            Text(ma.contains(s) && mb.contains(s) ? "Lo tienen los dos."
                                 : ma.contains(s) ? "Solo \(datos.nombre(a))."
                                 : mb.contains(s) ? "Solo \(datos.nombre(b))." : "Ninguno lo tiene marcado.")
                                .font(.footnote)
                        }
                    }.listRowBackground(Color.clear)
                }
            }
        }
        .fondoD4()
        .navigationTitle(plano?.nombre ?? "Tablero")
        .navigationBarTitleDisplayMode(.inline)
    }
}
