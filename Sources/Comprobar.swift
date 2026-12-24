import SwiftUI

/// Dos objetos lado a lado, afijo a afijo, con números y diferencia.
/// `a` es lo que llevas (o el de referencia) y `b` el nuevo. Verde: el nuevo mejora. Rojo: empeora.
struct TablaObjetos: View {
    let a: Objeto?
    let b: Objeto
    var nombreA = "Puesto"
    var nombreB = "Nuevo"
    var icono = "❔"

    private var stats: [Stat] { Stat.allCases.filter { a?.stats[$0] != nil || b.stats[$0] != nil } }

    /// 1 mejora, -1 empeora, 0 igual.
    private func signo(_ s: Stat) -> Int {
        let va = a?.stats[s], vb = b.stats[s]
        switch (va, vb) {
        case (nil, nil): return 0
        case (nil, _): return 1
        case (_, nil): return -1
        case (let x?, let y?): return y > x ? 1 : (y < x ? -1 : 0)
        }
    }

    private func color(_ n: Int) -> Color { n > 0 ? Color.green : (n < 0 ? Color.red : Color.primary) }

    private func dif(_ s: Stat) -> String {
        guard let x = a?.stats[s], let y = b.stats[s] else { return a?.stats[s] == nil ? "nuevo" : "pierdes" }
        let d = y - x
        if d == 0 { return "=" }
        return (d > 0 ? "+" : "−") + formato(abs((d * 10).rounded() / 10))
    }

    private var difPoder: String {
        guard let x = a?.poder else { return "" }
        let d = b.poder - x
        if d == 0 { return "=" }
        return (d > 0 ? "+" : "−") + "\(abs(d))"
    }

    private func marcaMaestro(_ o: Objeto?, _ s: Stat) -> String {
        (o?.maestro.contains(s) ?? false) ? "★ " : ""
    }

    private func columna(_ o: Objeto?, _ nombre: String) -> some View {
        VStack(spacing: 4) {
            Baldosa(icono: icono, rareza: o?.rareza, tam: 52,
                     url: o.flatMap { x in Datos.ranuraDibujo(x).flatMap { Datos.dibujoCatalogo(x.nombre, ranura: $0) } },
                     silueta: o.flatMap { Datos.ranuraDibujo($0)?.silueta })
            Text(nombre).font(.caption.bold()).foregroundStyle(Color.orange)
            Text(o?.nombre ?? "—").font(.caption2).lineLimit(2).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    var body: some View {
        let mejores = stats.filter { signo($0) > 0 }.count
        let peores = stats.filter { signo($0) < 0 }.count
        Tarjeta {
            HStack(alignment: .top, spacing: 12) {
                columna(a, nombreA)
                columna(b, nombreB)
            }
            HStack {
                Text("Mejora \(mejores)").foregroundStyle(Color.green)
                Text("·")
                Text("Empeora \(peores)").foregroundStyle(Color.red)
            }
            .font(.subheadline.bold())
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                GridRow {
                    Text("")
                    Text(nombreA).font(.caption.bold()).foregroundStyle(Color.orange)
                    Text(nombreB).font(.caption.bold()).foregroundStyle(Color.orange)
                    Text("Cambio").font(.caption.bold()).foregroundStyle(Color.orange)
                }
                Divider().gridCellColumns(4)
                ForEach(stats) { s in
                    GridRow {
                        Text(s.rawValue).font(.footnote)
                        Text(a?.stats[s].map { marcaMaestro(a, s) + s.conUnidad($0) } ?? "—")
                            .font(.footnote)
                            .foregroundStyle(a?.maestro.contains(s) == true ? Color.orange : Color.primary)
                        Text(b.stats[s].map { marcaMaestro(b, s) + s.conUnidad($0) } ?? "—")
                            .font(.footnote.weight(.semibold)).foregroundStyle(color(signo(s)))
                        Text(dif(s)).font(.footnote.weight(.semibold)).foregroundStyle(color(signo(s)))
                    }
                }
                if a?.poder != nil || b.poder > 0 {
                    GridRow {
                        Text("Poder de objeto").font(.footnote)
                        Text(a.map { "\($0.poder)" } ?? "—").font(.footnote)
                        Text("\(b.poder)").font(.footnote.weight(.semibold))
                            .foregroundStyle(color(b.poder > (a?.poder ?? 0) ? 1 : (b.poder < (a?.poder ?? 0) ? -1 : 0)))
                        Text(difPoder).font(.footnote)
                    }
                }
                if let x = a?.dps, let y = b.dps, x > 0 {
                    let p = (y / x - 1) * 100
                    GridRow {
                        Text("DPS del arma").font(.footnote)
                        Text(formato(x)).font(.footnote)
                        Text(formato(y)).font(.footnote.weight(.semibold)).foregroundStyle(color(p > 0 ? 1 : (p < 0 ? -1 : 0)))
                        Text(Dano.porcentaje(p)).font(.footnote.weight(.semibold))
                            .foregroundStyle(color(p > 0 ? 1 : (p < 0 ? -1 : 0)))
                    }
                }
                if !(a?.engarces.isEmpty ?? true) || !b.engarces.isEmpty {
                    GridRow {
                        Text("Engarces").font(.footnote)
                        Text("\(a?.engarces.count ?? 0)").font(.footnote)
                        Text("\(b.engarces.count)").font(.footnote.weight(.semibold))
                        Text("").font(.footnote)
                    }
                }
            }
            textoPoder("Imprimido", a?.aspecto, b.aspecto)
            textoPoder("Poder único", a?.poderUnico, b.poderUnico)
            if !b.engarces.isEmpty || !(a?.engarces.isEmpty ?? true) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Engarces").font(.caption.bold()).foregroundStyle(Color.orange)
                    ForEach(Array((a?.engarces ?? []).enumerated()), id: \.offset) {
                        Text("\(nombreA): \($0.element)").font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(Array(b.engarces.enumerated()), id: \.offset) {
                        Text("\(nombreB): \($0.element)").font(.footnote)
                    }
                }
            }
        }
    }

    @ViewBuilder private func textoPoder(_ titulo: String, _ x: String?, _ y: String) -> some View {
        if !(x ?? "").isEmpty || !y.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.caption.bold()).foregroundStyle(Color.orange)
                Text("\(nombreA): \((x ?? "").isEmpty ? "—" : x!)").font(.footnote).foregroundStyle(.secondary)
                Text("\(nombreB): \(y.isEmpty ? "—" : y)").font(.footnote)
            }
        }
    }
}

/// Compara dos objetos a partir de fotos, sin guardar nada y sin necesitar builds.
struct ComprobarDos: View {
    @EnvironmentObject var datos: Datos
    @State private var a: Objeto?
    @State private var b: Objeto?
    @State private var aGuardado = false   // `a` es una pieza guardada, no una foto
    @State private var ranura: Ranura = .yelmo
    @State private var estado = ""

    private var icono: String {
        (b.flatMap { Lector.ranura(de: $0) } ?? a.flatMap { Lector.ranura(de: $0) } ?? ranura).icono
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Haz o elige las fotos de los dos objetos (puedes elegir las dos a la vez). El primero es el que llevas; el segundo, el que quieres comprobar. No se guarda nada.")
                    .font(.footnote).foregroundStyle(.secondary)
                BotonesImagen { imgs in Task { await leer(imgs) } }
                    .frame(height: 74)
                Menu {
                    ForEach(Ranura.allCases) { r in
                        if let o = datos.equipo[r] {
                            Button("\(r.rawValue): \(o.nombre)") {
                                // Si ya habías hecho la foto, esa pasa a ser el objeto nuevo.
                                if b == nil, let foto = a, !aGuardado { b = foto }
                                a = o; aGuardado = true; ranura = r
                            }
                        }
                    }
                } label: {
                    Label("Usar uno de los que tengo guardados como «puesto»", systemImage: "shield.lefthalf.filled")
                        .font(.subheadline.bold())
                }
                if !estado.isEmpty { Text(estado).font(.footnote).foregroundStyle(.orange) }
                if let n = b {
                    TablaObjetos(a: a, b: n, nombreA: "Puesto", nombreB: "Nuevo", icono: icono)
                    if let o = a, let c = datos.cambioReal(ranura: ranuraDe(o), nuevo: n, frente: o) {
                        Tarjeta {
                            Text("Daño con el nuevo").font(.headline)
                            Text("Golpe \(Dano.porcentaje(c.golpe)) · DPS \(Dano.porcentaje(c.dps))")
                                .foregroundStyle(c.golpe >= 0 ? Color.green : Color.red)
                            ForEach(c.notas, id: \.self) { Text($0).font(.footnote) }
                        }
                    }
                } else if let o = a {
                    Tarjeta {
                        Text("Falta el objeto a comprobar").font(.headline)
                        Text("Ya tengo «\(o.nombre)» como puesto. Haz la foto del otro.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                Button("Empezar de nuevo") { a = nil; b = nil; aGuardado = false; estado = "" }
                    .font(.subheadline)
            }
            .padding(16)
        }
        .fondoD4()
        .navigationTitle("Comprobar dos objetos")
    }

    /// La ranura donde se prueba el cambio de daño.
    private func ranuraDe(_ puesto: Objeto) -> Ranura {
        if aGuardado { return ranura }
        if let r = Lector.ranura(de: puesto) { return r.adaptada(a: datos.clase) }
        let posibles = Lector.ranurasPosibles(de: puesto)
        return posibles.first { datos.equipo[$0] != nil } ?? posibles.first ?? ranura
    }

    /// Dos imágenes de golpe: la primera es el puesto y la segunda el nuevo. Una sola rellena el siguiente hueco.
    @MainActor private func leer(_ imgs: [UIImage]) async {
        estado = "Leyendo…"
        var objetos: [Objeto] = []
        for img in imgs {
            if let o = Lector.interpretar((try? await Lector.leer(img)) ?? []) { objetos.append(o) }
        }
        if objetos.isEmpty {
            estado = "No encuentro «poder de objeto». Repite la foto con el recuadro entero."
            return
        }
        estado = objetos.count < imgs.count ? "Alguna imagen no se pudo leer." : ""
        if objetos.count >= 2 {
            a = objetos[0]; b = objetos[1]; aGuardado = false
        } else if a == nil {
            a = objetos[0]
        } else {
            b = objetos[0]
        }
    }
}
