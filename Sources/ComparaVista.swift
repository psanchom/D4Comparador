import SwiftUI

/// Quién entra en la comparación: tu personaje o una build.
enum Entidad: Hashable, Identifiable {
    case yo
    case build(UUID)
    var id: String {
        switch self {
        case .yo: return "yo"
        case .build(let u): return u.uuidString
        }
    }
}

/// Lo comparable de cada uno, ya puesto en el mismo formato.
struct Ficha {
    var nombre: String
    var estadisticas: [Ranura: Set<Stat>]
    var valores: [Ranura: [Stat: Double]]   // tus objetos, y las piezas de una build leídas con foto o escritas a mano
    var objetos: [Ranura: String]            // nombre de la pieza
    var rarezas: [Ranura: Rareza]
    var poderes: [Ranura: String]
    var dijes: [String: Nodo]                // clave → dije
    var paragon: Paragon?
    var esYo = false
    var iconos: [Ranura: String] = [:]       // dirección del dibujo de cada pieza, si se conoce
    var textosPoder: [Ranura: String] = [:]  // lo que dice el aspecto o el poder único
    var engarces: [Ranura: [String]] = [:]   // gemas y runas de cada pieza
}

extension Datos {
    /// Dibujo de una pieza tuya: el del catálogo por su nombre o, si no está, el de una build que tenga
    /// esa misma pieza. Nunca se toma el de otra pieza de la misma ranura.
    func iconoConocido(_ o: Objeto, ranura r: Ranura) -> String? {
        if let u = Self.dibujoCatalogo(o.nombre, ranura: r) { return u }
        let mio = Comparador.clave(o.nombre)
        for b in builds {
            if let m = b.metas[r], let u = m.iconoURL, let n = m.nombre, Comparador.clave(n) == mio { return u }
        }
        return Self.dibujoGenerico(r)
    }

    /// Rareza de una pieza de build a partir del tipo que se leyó en la foto (igual que `Objeto.rareza`).
    static func rareza(tipo: String, poder: String) -> Rareza {
        Rareza.detectar(tipo: tipo, tienePoder: !poder.isEmpty)
    }

    func nombre(_ e: Entidad) -> String {
        switch e {
        case .yo: return miNombre
        case .build(let id): return builds.first { $0.id == id }?.nombre ?? "—"
        }
    }

    func ficha(_ e: Entidad) -> Ficha? {
        switch e {
        case .yo:
            var est: [Ranura: Set<Stat>] = [:]
            var val: [Ranura: [Stat: Double]] = [:]
            var obj: [Ranura: String] = [:]
            var rar: [Ranura: Rareza] = [:]
            var pod: [Ranura: String] = [:]
            var ico: [Ranura: String] = [:]
            var txt: [Ranura: String] = [:]
            var eng: [Ranura: [String]] = [:]
            for (r, o) in equipo {
                eng[r] = o.engarces
                if let u = iconoConocido(o, ranura: r) { ico[r] = u }
                est[r] = Set(o.stats.keys)
                val[r] = o.stats
                obj[r] = o.nombre
                rar[r] = o.rareza
                pod[r] = o.esUnico ? o.nombre : o.aspecto
                let t = (o.esUnico ? o.poderUnico : o.aspecto).trimmingCharacters(in: .whitespacesAndNewlines)
                if !t.isEmpty { txt[r] = t }
            }
            var dj: [String: Nodo] = [:]
            for d in misDijes { dj[Comparador.clave(d.nombre)] = d }
            return Ficha(nombre: miNombre, estadisticas: est, valores: val, objetos: obj, rarezas: rar,
                         poderes: pod, dijes: dj,
                         paragon: miParagon.tableros.isEmpty ? nil : miParagon, esYo: true, iconos: ico,
                         textosPoder: txt, engarces: eng)
        case .build(let id):
            guard let b = builds.first(where: { $0.id == id }) else { return nil }
            var est: [Ranura: Set<Stat>] = [:]
            var rar: [Ranura: Rareza] = [:]
            var pod: [Ranura: String] = [:]
            var obj: [Ranura: String] = [:]
            var ico: [Ranura: String] = [:]
            var val: [Ranura: [Stat: Double]] = [:]
            var txt: [Ranura: String] = [:]
            var eng: [Ranura: [String]] = [:]
            for (r, m) in b.metas {
                eng[r] = m.engarces
                if let t = m.poderTexto, !t.isEmpty { txt[r] = t }
                if let n = m.nombre, !n.isEmpty { obj[r] = n } else if !m.poder.isEmpty { obj[r] = m.poder }
                if let u = Self.dibujo(m, ranura: r) { ico[r] = u }
                est[r] = Set(m.prioridades)
                if let v = m.valores {
                    let propios = v.filter { m.prioridades.contains($0.key) }
                    if !propios.isEmpty { val[r] = propios }
                }
                pod[r] = m.poder
                rar[r] = Self.rarezaBuild(m) ?? .comun
            }
            var dj: [String: Nodo] = [:]
            for d in b.dijes ?? [] { dj[Comparador.clave(d.nombre)] = d }
            return Ficha(nombre: b.nombre, estadisticas: est, valores: val, objetos: obj, rarezas: rar,
                         poderes: pod, dijes: dj, paragon: b.paragon, iconos: ico, textosPoder: txt, engarces: eng)
        }
    }
}

/// Cuánto de lo que tiene la referencia tiene también el otro.
struct Puntuacion {
    var coinciden = 0
    var total = 0
    var fraccion: Double? { total == 0 ? nil : Double(coinciden) / Double(total) }
    var texto: String {
        guard let f = fraccion else { return "sin datos" }
        return "\(coinciden)/\(total) · \(Int((f * 100).rounded())) %"
    }
    var color: Color {
        guard let f = fraccion else { return Color.secondary }
        return f >= 0.9 ? Color.green : (f >= 0.5 ? Color.orange : Color.red)
    }
}

enum Comparacion {
    static func equipo(_ ref: Ficha, _ otra: Ficha) -> Puntuacion {
        var p = Puntuacion()
        for r in Ranura.allCases {
            let a = ref.estadisticas[r] ?? []
            if a.isEmpty { continue }
            p.total += a.count
            p.coinciden += a.intersection(otra.estadisticas[r] ?? []).count
        }
        return p
    }

    static func paragon(_ ref: Ficha, _ otra: Ficha) -> Puntuacion {
        var p = Puntuacion()
        guard let a = ref.paragon?.tableros, !a.isEmpty else { return p }
        p.total = a.count
        guard let b = otra.paragon?.tableros else { return p }
        for i in a.indices {
            let mio: Tablero? = b.indices.contains(i) ? b[i] : nil
            if Comparacion.mismoTablero(a[i], mio) { p.coinciden += 1 }
        }
        return p
    }

    /// Iguales solo si en la misma posición están el mismo tablero y el mismo glifo.
    static func mismoTablero(_ a: Tablero?, _ b: Tablero?) -> Bool {
        guard let a, let b, !a.nombre.isEmpty else { return false }
        func k(_ s: String) -> String { Comparador.clave(Traductor.es(s)) }
        return k(a.nombre) == k(b.nombre) && k(a.glifoNombreFoto ?? a.glifo) == k(b.glifoNombreFoto ?? b.glifo)
    }

    static func dijes(_ ref: Ficha, _ otra: Ficha) -> Puntuacion {
        var p = Puntuacion()
        p.total = ref.dijes.count
        p.coinciden = ref.dijes.keys.filter { otra.dijes[$0] != nil }.count
        return p
    }

    static func mismoPoder(_ a: String?, _ b: String?) -> Bool? {
        guard let a, let b, !a.isEmpty, !b.isEmpty else { return nil }
        let x = Comparador.clave(a), y = Comparador.clave(b)
        return x.contains(y) || y.contains(x)
    }
}

/// Texto de una celda pintado según su estado respecto a la referencia.
struct Celda: View {
    let texto: String
    let estado: Estado
    var body: some View {
        Text(texto).font(.footnote.weight(.medium)).foregroundStyle(estado.color).lineLimit(3)
    }
}

/// Cuadrícula con una columna por persona o build. La primera es la referencia.
struct Cuadricula<Contenido: View>: View {
    let fichas: [Ficha]
    @ViewBuilder let contenido: () -> Contenido

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
            GridRow {
                Text("")
                ForEach(fichas.indices, id: \.self) { i in
                    Text(i == 0 ? "★ \(fichas[i].nombre)" : fichas[i].nombre)
                        .font(.caption.bold()).foregroundStyle(Color.orange).lineLimit(2)
                }
            }
            Divider().gridCellColumns(fichas.count + 1)
            contenido()
        }
    }
}

struct ComparaVista: View {
    @EnvironmentObject var datos: Datos
    @State private var elegidas: [Entidad] = []

    /// Sin personaje ni piezas sueltas no hay un «yo» que comparar.
    private var hayYo: Bool { !datos.personajes.isEmpty || !datos.equipo.isEmpty }
    private var todas: [Entidad] { (hayYo ? [.yo] : []) + datos.builds.map { Entidad.build($0.id) } }
    private var fichas: [Ficha] { elegidas.compactMap { datos.ficha($0) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Toca en orden lo que quieres comparar. La ★ es la referencia: las demás se miden contra ella.")
                        .font(.footnote).foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(todas) { e in
                                Button { alternar(e) } label: {
                                    Pildora(texto: datos.nombre(e),
                                            orden: elegidas.firstIndex(of: e).map { $0 + 1 })
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if fichas.count >= 2, clasesMezcladas {
                        tarjetaSoloDano
                    } else if fichas.count >= 2, let ref = fichas.first {
                        ForEach(Array(fichas.dropFirst()).indices, id: \.self) { k in
                            resumen(ref: ref, otra: fichas[k + 1])
                        }
                        danoTarjeta
                        NavigationLink { EquipoComparado(fichas: fichas) } label: {
                            EnlaceGrande(simbolo: "shield.lefthalf.filled", titulo: "Equipo",
                                         detalle: "Pieza a pieza, con los números")
                        }
                        .buttonStyle(.plain)
                        NavigationLink {
                            ParagonComparado(fichas: fichas, entidades: elegidas.filter { datos.ficha($0) != nil })
                                .environmentObject(datos)
                        } label: {
                            EnlaceGrande(simbolo: "square.grid.3x3", titulo: "Paragon",
                                         detalle: "Tablero a tablero, con puntos y atributos")
                        }
                        .buttonStyle(.plain)
                        NavigationLink { TableroDos(a: elegidas[0], b: elegidas[1]) } label: {
                            EnlaceGrande(simbolo: "square.grid.3x3.topleft.filled", titulo: "Tablero superpuesto",
                                         detalle: "Los dos en el mismo tablero, con colores")
                        }
                        .buttonStyle(.plain)
                        NavigationLink { DijesComparado(fichas: fichas) } label: {
                            EnlaceGrande(simbolo: "seal", titulo: "Dijes",
                                         detalle: "Uno a uno, con su texto")
                        }
                        .buttonStyle(.plain)
                        Text("Verde: igual que la referencia · Rojo: le falta · Naranja: distinto o de más · Gris: sin datos")
                            .font(.footnote).foregroundStyle(.secondary)
                    } else {
                        Tarjeta { Text("Elige al menos dos para compararlos.").foregroundStyle(.secondary) }
                    }
                }
                .padding(16)
                Text("Versión \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?")")
                    .font(.caption2).foregroundStyle(.secondary).padding(.bottom, 12)
            }
            .fondoD4()
            .navigationTitle("Comparar")
            .onAppear {
                if elegidas.isEmpty {
                    elegidas = (hayYo ? [.yo] : []) + (datos.buildActiva.map { [Entidad.build($0.id)] } ?? [])
                }
            }
        }
    }

    private func resumen(ref: Ficha, otra: Ficha) -> some View {
        Tarjeta {
            Text("\(otra.nombre)  frente a  \(ref.nombre)").font(.headline)
            FilaProgreso(titulo: "Equipo (afijos)", simbolo: "shield.lefthalf.filled", punt: Comparacion.equipo(ref, otra))
            FilaProgreso(titulo: "Paragon (tableros)", simbolo: "square.grid.3x3", punt: Comparacion.paragon(ref, otra))
            FilaProgreso(titulo: "Dijes", simbolo: "seal", punt: Comparacion.dijes(ref, otra))
        }
    }

    /// True si entre lo elegido hay perfiles de clases distintas.
    private var clasesMezcladas: Bool { Set(elegidas.map { datos.claseDe(entidad: $0) }).count > 1 }

    /// Golpe y DPS de un perfil con su hoja de daño (los de una build salen de los datos de esa build).
    private func danoDe(_ e: Entidad) -> (golpe: Double, dps: Double) {
        let d: Datos
        switch e {
        case .yo: d = datos
        case .build(let id): d = Datos(build: id, padre: datos)
        }
        let x = d.danoEfectivo
        return (Dano.golpe(x), Dano.dps(x))
    }

    /// Con clases distintas solo se compara el daño: equipo, Paragon, glifos y dijes no son comparables.
    @ViewBuilder private var tarjetaSoloDano: some View {
        let ref = elegidas.first.map { danoDe($0) }
        Tarjeta {
            Label("Daño estimado", systemImage: "flame").font(.headline)
            Text("Son clases distintas, así que solo se compara el daño. El equipo, el Paragon, los glifos y los dijes no se comparan.")
                .font(.footnote).foregroundStyle(.secondary)
            ForEach(Array(elegidas.enumerated()), id: \.offset) { i, e in
                filaDano(i, e, ref: ref)
            }
        }
    }

    private func filaDano(_ i: Int, _ e: Entidad, ref: (golpe: Double, dps: Double)?) -> some View {
        let d = danoDe(e)
        let titulo = (i == 0 ? "★ " : "") + datos.nombre(e) + " · " + datos.claseDe(entidad: e).nombre
        return VStack(alignment: .leading, spacing: 4) {
            Text(titulo).font(.subheadline.bold())
            if d.golpe == 0 {
                Text("Sin datos de daño: sube las fotos de su hoja de personaje en Daño.")
                    .font(.footnote).foregroundStyle(.secondary)
            } else {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Golpe").font(.caption).foregroundStyle(.secondary)
                        Text(formato(d.golpe.rounded())).font(.title3.bold()).foregroundStyle(Color.orange)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("DPS").font(.caption).foregroundStyle(.secondary)
                        Text(formato(d.dps.rounded())).font(.title3.bold()).foregroundStyle(Color.orange)
                    }
                }
                if i > 0, let r = ref, r.golpe > 0 {
                    let dif = (d.golpe / r.golpe - 1) * 100
                    Text(String(format: "%+.1f %% de golpe frente a la ★", dif))
                        .font(.footnote).foregroundStyle(dif >= 0 ? Color.green : Color.red)
                }
            }
        }
    }

    @ViewBuilder private var danoTarjeta: some View {
        let g = Dano.golpe(datos.danoEfectivo)
        if elegidas.contains(.yo) {
            Tarjeta {
                Label("Mi daño estimado", systemImage: "flame").font(.headline)
                if g == 0 {
                    Text("Sin datos. Sube las fotos de tu hoja de personaje en Perfiles → Tus personajes → tu personaje → Daño.")
                        .font(.footnote).foregroundStyle(.secondary)
                } else {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Golpe").font(.caption).foregroundStyle(.secondary)
                            Text(formato(g.rounded())).font(.title2.bold()).foregroundStyle(Color.orange)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("DPS").font(.caption).foregroundStyle(.secondary)
                            Text(formato(Dano.dps(datos.danoEfectivo).rounded())).font(.title2.bold()).foregroundStyle(Color.orange)
                        }
                    }
                    Text("Las builds de la web no traen números de daño: lo que cambia tu daño al ponerte una pieza sale en la pestaña Objeto.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func alternar(_ e: Entidad) {
        if let i = elegidas.firstIndex(of: e) { elegidas.remove(at: i) } else { elegidas.append(e) }
    }
}

// MARK: Detalles

struct EquipoComparado: View {
    let fichas: [Ficha]

    /// Con números en los dos lados: verde si llega a la referencia, rojo si se queda por debajo.
    private func estadoNumero(_ r: Ranura, _ s: Stat, _ i: Int, _ base: Estado) -> Estado {
        guard i > 0, base == .igual,
              let v = fichas[i].valores[r]?[s], let r0 = fichas[0].valores[r]?[s] else { return base }
        return v >= r0 - 0.0001 ? .igual : .falta
    }

    private func estado(_ tiene: Bool, _ ref: Bool, _ esRef: Bool) -> Estado {
        if esRef { return tiene ? .igual : .sinDatos }
        if tiene && ref { return .igual }
        if !tiene && ref { return .falta }
        if tiene && !ref { return .distinto }
        return .sinDatos
    }

    private func marca(_ tiene: Bool, _ ref: Bool, _ esRef: Bool) -> String {
        if tiene { return (esRef || ref) ? "✓" : "+" }
        return ref && !esRef ? "✗" : "–"
    }

    private func texto(_ r: Ranura, _ s: Stat, _ i: Int, _ tiene: Bool, _ ref: Bool) -> String {
        let m = marca(tiene, ref, i == 0)
        guard tiene, let v = fichas[i].valores[r]?[s] else {
            // Si otro de la comparación sí tiene el número, se dice que a este le falta (no se deja un simple ✓).
            let otroTiene = fichas.contains { $0.valores[r]?[s] != nil }
            return tiene && otroTiene ? "\(m) sin número" : m
        }
        var t = "\(m) \(s.conUnidad(v))"
        // Si los dos traen número, se ve cuánto cambia frente a la referencia.
        if i > 0, let r0 = fichas[0].valores[r]?[s] {
            let d = v - r0
            if abs(d) > 0.0001 { t += " (\(d > 0 ? "+" : "−")\(formato(abs(d))))" }
        }
        return t
    }

    private func statsUsadas(en r: Ranura) -> [Stat] {
        var res: [Stat] = []
        for s in Stat.allCases {
            var esta = false
            for f in fichas {
                if let set = f.estadisticas[r], set.contains(s) { esta = true; break }
            }
            if esta { res.append(s) }
        }
        return res
    }

    /// Marca si la pieza no es la misma que la de la referencia.
    private func diferencia(_ r: Ranura, _ i: Int) -> (String, Color)? {
        guard let a = fichas[0].objetos[r], !a.isEmpty else { return nil }
        guard let b = fichas[i].objetos[r], !b.isEmpty else { return ("✗ Le falta", Color.red) }
        return Comparador.clave(a) == Comparador.clave(b) ? ("✓ Igual", Color.green) : ("≠ Distinto", Color.orange)
    }

    private func hayPoderes(en r: Ranura) -> Bool {
        for f in fichas {
            let t: String = f.poderes[r] ?? ""
            if !t.isEmpty { return true }
        }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(Ranura.allCases) { r in
                    let usadas = statsUsadas(en: r)
                    let hayPoder = hayPoderes(en: r)
                    if !usadas.isEmpty || hayPoder {
                        Tarjeta {
                            Text(r.rawValue).font(.headline)
                            HStack(alignment: .top, spacing: 12) {
                                ForEach(fichas.indices, id: \.self) { i in
                                    VStack(spacing: 4) {
                                        Baldosa(icono: r.icono, rareza: fichas[i].rarezas[r], url: fichas[i].iconos[r], silueta: r.silueta, engarces: fichas[i].engarces[r] ?? [])
                                        // Nombre con el color de su categoría, como en el equipo.
                                        Text(fichas[i].objetos[r].map { NombrePieza.titulo($0, r) } ?? "—").font(.caption2).lineLimit(2)
                                            .multilineTextAlignment(.center)
                                            .foregroundStyle(fichas[i].rarezas[r]?.color ?? Color.primary)
                                        if let n = fichas[i].objetos[r], NombrePieza.esRasgo(n) {
                                            Text(n).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                                        }
                                        if i > 0, let marca = diferencia(r, i) {
                                            Text(marca.0).font(.caption2.bold()).foregroundStyle(marca.1)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            Cuadricula(fichas: fichas) {
                                ForEach(usadas) { s in
                                    let ref = fichas[0].estadisticas[r]?.contains(s) == true
                                    GridRow {
                                        Text(s.rawValue).font(.footnote)
                                        ForEach(fichas.indices, id: \.self) { i in
                                            let t = fichas[i].estadisticas[r]?.contains(s) == true
                                            Celda(texto: texto(r, s, i, t, ref), estado: estadoNumero(r, s, i, estado(t, ref, i == 0)))
                                        }
                                    }
                                }
                                if fichas.contains(where: { !($0.engarces[r] ?? []).isEmpty }) {
                                    GridRow {
                                        Text("Engarces").font(.footnote)
                                        ForEach(fichas.indices, id: \.self) { i in
                                            let e = fichas[i].engarces[r] ?? []
                                            let base = (fichas[0].engarces[r] ?? []).map { Comparador.clave($0) }.sorted()
                                            let est: Estado = i == 0 ? .sinDatos
                                                : (e.map { Comparador.clave($0) }.sorted() == base ? .igual : (e.isEmpty ? .falta : .distinto))
                                            Celda(texto: e.isEmpty ? "—" : e.joined(separator: ", "), estado: est)
                                        }
                                    }
                                }
                                if hayPoder {
                                    GridRow {
                                        Text("Poder").font(.footnote)
                                        ForEach(fichas.indices, id: \.self) { i in
                                            let propio = fichas[i].poderes[r] ?? ""
                                            let igual = Comparacion.mismoPoder(fichas[0].poderes[r], propio)
                                            let est: Estado = i == 0 ? .sinDatos : (igual == nil ? .sinDatos : (igual! ? .igual : .distinto))
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(propio.isEmpty ? "—" : propio)
                                                    .font(.footnote.weight(.semibold)).foregroundStyle(est.color)
                                                if let t = fichas[i].textosPoder[r], Comparador.clave(t) != Comparador.clave(propio) {
                                                    Text(t).font(.caption2).foregroundStyle(est.color)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                Text("Los números salen de las piezas leídas con foto (las tuyas o las de una build) o escritas a mano. Entre paréntesis, la diferencia con la ★. Una build importada de la web solo dice qué afijos lleva: ahí solo sale ✓ hasta que le pongas los números (Perfiles → la build → su ranura).")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .fondoD4()
        .navigationTitle("Equipo")
    }
}

/// Lo que da un tablero: cuánto golpe se pierde sin él y sus bonos de daño.
struct DanoTablero {
    var golpe: Double?          // nil = ese perfil no tiene hoja de daño
    var bonos: String
    var extras: String = ""     // nodo legendario y bonos por umbral de los raros
}

struct ParagonComparado: View {
    let fichas: [Ficha]
    let entidades: [Entidad]
    @EnvironmentObject var datos: Datos

    /// Orden en que salen los bonos: atributos, daño y luego el resto.
    private static let ordenBonos = ["Str", "Dex", "Int", "Will", "todo", "vuln", "elite", "near", "crit", "fort",
                                     "vel", "prob", "sal", "vesania", "fisico", "sangrado", "dot", "sobrepoder",
                                     "danoTerremoto", "danoTolvanera", "vida", "armadura", "resall", "curacion",
                                     "fortificar", "regen"]
    /// Los que van en unidades, no en porcentaje.
    private static let sinPorciento: Set<String> = ["Str", "Dex", "Int", "Will", "recurso", "recursoMatar", "recursoMax", "espinas",
                                                    "regen", "velEliteDur", "durTerremoto"]

    /// Todo lo que da el tablero, una línea por bono.
    private func textoBonos(_ total: [String: Double]) -> String {
        let resto = total.keys.filter { !Self.ordenBonos.contains($0) }.sorted()
        return (Self.ordenBonos + resto).compactMap { k -> String? in
            guard let v = total[k], v != 0 else { return nil }
            return "\(ParagonCalculo.nombres[k] ?? k): +\(formato(v))" + (Self.sinPorciento.contains(k) ? "" : " %")
        }.joined(separator: "\n")
    }

    private func danos(_ e: Entidad) -> [Int: DanoTablero] {
        let d: Datos
        switch e {
        case .yo: d = datos
        case .build(let id): d = Datos(build: id, padre: datos)
        }
        // La misma cuenta que «Qué aporta cada pieza», para que salga la misma cifra.
        var res: [Int: DanoTablero] = [:]
        let conHoja = Dano.golpe(d.danoEfectivo) > 0
        for t in Aporte.tableros(d) {
            let extras = d.lineasLegendario(t.indice) + d.bonosUmbral(t.indice).map(\.linea)
            res[t.indice] = DanoTablero(golpe: conHoja ? t.golpe : nil, bonos: textoBonos(t.total),
                                        extras: extras.joined(separator: "\n"))
        }
        return res
    }

    private func tableros(_ f: Ficha) -> [Tablero] { f.paragon?.tableros ?? [] }
    private func clave(_ s: String) -> String { Comparador.clave(Traductor.es(s)) }
    private func glifo(_ t: Tablero) -> String { t.glifoNombreFoto ?? t.glifo }

    private var clase: Clase { entidades.first.map { datos.claseDe(entidad: $0) } ?? datos.clase }

    private func idTablero(_ t: Tablero) -> String? {
        if let id = t.planoID ?? Planos.buscar(t.nombre, clase: clase)?.id { return id }
        return t.nombre.isEmpty ? nil : clave(t.nombre)
    }

    private func idGlifo(_ t: Tablero) -> String? {
        if let g = GlifoCalculo.glifo(de: t, clase: clase) { return g.id }
        return glifo(t).isEmpty ? nil : clave(glifo(t))
    }

    /// Verde: el otro lo lleva en la misma posición; naranja: lo lleva en otra (se dice cuál); rojo: no lo lleva.
    private func situacion(_ n: Int, _ t: Tablero, en otros: [Tablero],
                           _ id: (Tablero) -> String?) -> (color: Color, otra: Int?) {
        guard let mio = id(t) else { return (Color.secondary, nil) }
        if otros.isEmpty { return (Color.primary, nil) }
        if otros.indices.contains(n), id(otros[n]) == mio { return (Color.green, nil) }
        if let j = otros.firstIndex(where: { id($0) == mio }) { return (Color.orange, j) }
        return (Color.red, nil)
    }

    /// Lista de tableros de un lado. El tablero y el glifo se colorean cada uno por su cuenta.
    private func columna(_ f: Ficha, frente otra: Ficha, esRef: Bool, dano: [Int: DanoTablero]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text((esRef ? "★ " : "") + f.nombre).font(.caption.bold()).foregroundStyle(Color.orange).lineLimit(3)
            if tableros(f).isEmpty { Text("Sin tableros").font(.footnote).foregroundStyle(.secondary) }
            ForEach(Array(tableros(f).enumerated()), id: \.offset) { n, t in
                let st = situacion(n, t, en: tableros(otra), idTablero)
                let sg = situacion(n, t, en: tableros(otra), idGlifo)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tablero \(n + 1) · " + (t.nombre.isEmpty ? "Sin nombre" : Traductor.es(t.nombre)))
                        .font(.footnote.bold())
                        .foregroundStyle(st.color)
                    if let j = st.otra {
                        Text("Este tablero es el \(j + 1) en el otro").font(.caption2).foregroundStyle(Color.orange)
                    }
                    Text("\(t.nodos.count) nodos marcados").font(.caption2).foregroundStyle(.secondary)
                    Text("Glifo: " + (glifo(t).isEmpty ? "—" : Traductor.es(glifo(t))))
                        .font(.caption)
                        .foregroundStyle(sg.color)
                    if let j = sg.otra {
                        Text("Este glifo está en el \(j + 1) del otro").font(.caption2).foregroundStyle(Color.orange)
                    }
                    if let g = dano[n]?.golpe {
                        Text("Si lo quitas: " + Dano.porcentaje(g)).font(.caption.bold())
                    } else {
                        Text(dano[n] == nil ? "Si lo quitas: —" : "Daño: sin hoja de daño")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            Text("Suma: \(tableros(f).reduce(0) { $0 + $1.nodos.count }) nodos").font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    var body: some View {
        let maximo = fichas.map { tableros($0).count }.max() ?? 0
        let dano = entidades.map { danos($0) }
        ScrollView {
            VStack(spacing: 12) {
                if maximo == 0 {
                    Tarjeta { Text("Ninguno tiene tableros todavía.").foregroundStyle(.secondary) }
                } else {
                    ForEach(fichas.indices.dropFirst(), id: \.self) { k in
                        Tarjeta {
                            HStack(alignment: .top, spacing: 12) {
                                columna(fichas[0], frente: fichas[k], esRef: true, dano: dano.first ?? [:])
                                columna(fichas[k], frente: fichas[0], esRef: false,
                                        dano: dano.indices.contains(k) ? dano[k] : [:])
                            }
                            Text("Tablero y glifo van cada uno con su color. Verde: en la misma posición · Naranja: en otra posición · Rojo: el otro no lo lleva.")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                ForEach(0..<maximo, id: \.self) { i in
                    let ref: Tablero? = tableros(fichas[0]).indices.contains(i) ? tableros(fichas[0])[i] : nil
                    Tarjeta {
                        Text("Tablero \(i + 1)").font(.headline)
                        ForEach(fichas.indices.dropFirst(), id: \.self) { k in
                            let otro: Tablero? = tableros(fichas[k]).indices.contains(i) ? tableros(fichas[k])[i] : nil
                            if let ref, let otro, !ref.nodos.isEmpty, !otro.nodos.isEmpty {
                                let falta = CompararParagon.faltantes(build: ref, mio: otro)
                                if !falta.isEmpty {
                                    Text("A \(fichas[k].nombre) le faltan: " + falta.map(\.nombre).joined(separator: ", "))
                                        .font(.footnote).foregroundStyle(Color.red)
                                }
                            }
                        }
                        // El daño de cada uno en esta posición.
                        HStack(alignment: .top, spacing: 12) {
                            ForEach(fichas.indices, id: \.self) { k in
                                let x: DanoTablero? = dano.indices.contains(k) ? dano[k][i] : nil
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(fichas[k].nombre).font(.caption2.bold()).foregroundStyle(Color.orange).lineLimit(2)
                                    if tableros(fichas[k]).indices.contains(i) {
                                        let t = tableros(fichas[k])[i]
                                        Text(t.nombre.isEmpty ? "Sin nombre" : Traductor.es(t.nombre)).font(.footnote.bold())
                                        Text("Glifo: " + (glifo(t).isEmpty ? "—" : Traductor.es(glifo(t)))).font(.caption)
                                    }
                                    if let g = x?.golpe {
                                        Text("Si lo quitas: " + Dano.porcentaje(g)).font(.footnote.bold())
                                    } else {
                                        Text("Golpe: sin hoja de daño").font(.caption2).foregroundStyle(.secondary)
                                    }
                                    let bonos = x?.bonos ?? ""
                                    Text(bonos.isEmpty ? "Sin nodos marcados" : bonos).font(.caption2)
                                    if let extras = x?.extras, !extras.isEmpty {
                                        Text("Legendario y raros").font(.caption2.bold()).padding(.top, 4)
                                        Text(extras).font(.caption2)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .topLeading)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .fondoD4()
        .navigationTitle("Paragon")
    }
}

struct DijesComparado: View {
    let fichas: [Ficha]

    /// Primero los de la referencia, luego los que solo tienen los demás.
    private var claves: [String] {
        var c = fichas[0].dijes.keys.sorted()
        for f in fichas.dropFirst() {
            for k in f.dijes.keys.sorted() where !c.contains(k) { c.append(k) }
        }
        return c
    }

    private func dije(_ k: String) -> Nodo? { fichas.compactMap { $0.dijes[k] }.first }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if claves.isEmpty {
                    Tarjeta { Text("Ninguno tiene dijes todavía.").foregroundStyle(.secondary) }
                }
                ForEach(claves, id: \.self) { k in
                    let ref = fichas[0].dijes[k] != nil
                    Tarjeta {
                        HStack(alignment: .top, spacing: 12) {
                            Baldosa(icono: "📿", rareza: .legendario, tam: 42,
                                     url: dije(k).flatMap { CatalogoObjetos.icono(nombre: $0.nombre, casilla: "Dije") })
                            VStack(alignment: .leading, spacing: 3) {
                                Text(TextoDije.nombre(dije(k)?.nombre ?? k)).font(.subheadline.bold())
                                if let t = dije(k)?.texto, !t.isEmpty {
                                    Text(TextoDije.texto(t)).font(.footnote).foregroundStyle(.secondary)
                                }
                                ForEach(fichas.indices.dropFirst(), id: \.self) { i in
                                    if let a = fichas[0].dijes[k], let b = fichas[i].dijes[k],
                                       Comparador.clave(a.texto) != Comparador.clave(b.texto) || a.texto.filter(\.isNumber) != b.texto.filter(\.isNumber) {
                                        Text("≠ En \(fichas[i].nombre):\n" + (b.texto.isEmpty ? "sin afijos" : TextoDije.texto(b.texto)))
                                            .font(.footnote).foregroundStyle(Color.orange)
                                    }
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            ForEach(fichas.indices, id: \.self) { i in
                                let t = fichas[i].dijes[k] != nil
                                let e: Estado = i == 0 ? (t ? .igual : .sinDatos)
                                    : (t && ref ? .igual : (!t && ref ? .falta : (t ? .distinto : .sinDatos)))
                                let s = t ? (i == 0 || ref ? "✓" : "+") : (ref && i != 0 ? "✗" : "–")
                                Text("\(s) \(fichas[i].nombre)")
                                    .font(.caption.bold()).foregroundStyle(e.color)
                                    .padding(.horizontal, 10).padding(.vertical, 5)
                                    .background(Capsule().fill(e.color.opacity(0.16)))
                            }
                        }
                    }
                }
                Text("✓ lo tiene · ✗ le falta · + lo tiene y la referencia no. Se comparan por nombre: si uno está en inglés, corrígelo en la pestaña Dijes.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .fondoD4()
        .navigationTitle("Dijes")
    }
}
