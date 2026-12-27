import SwiftUI

/// Lo que te da el equipo que llevas guardado: conjuntos, poderes sueltos, engarces y suma de afijos.
struct ResumenEquipo: View {
    @EnvironmentObject var datos: Datos

    private struct Poder: Identifiable {
        let id: String
        let ranura: String
        let objeto: Objeto
    }

    /// Dijes del conjunto, «+N contador del conjunto» de dijes/sello y equipo, y piezas de equipo.
    /// Solo los conjuntos de tu clase y los genéricos (los de otra clase no cuentan).
    private var conjuntos: [CuentaConjunto] {
        ConjuntosTalisman.cuentas(dijes: datos.misDijes, equipo: datos.equipo, clase: datos.clase)
    }

    /// Dijes que no son de ningún conjunto conocido (los de un conjunto salen arriba, en su conjunto).
    private var dijesSueltos: [Nodo] {
        datos.misDijes.filter { !$0.esSello && ConjuntosTalisman.de($0) == nil }
    }

    /// Dijes de conjuntos de otra clase: no suman para la tuya.
    private var dijesDeOtraClase: [Nodo] {
        datos.misDijes.filter { d in
            guard !d.esSello, let c = ConjuntosTalisman.de(d) else { return false }
            return !c.sirve(para: datos.clase)
        }
    }

    private var poderes: [Poder] {
        Ranura.allCases.compactMap { r in
            guard let o = datos.equipo[r], !(o.aspecto.isEmpty && o.poderUnico.isEmpty) else { return nil }
            return Poder(id: r.rawValue, ranura: r.rawValue, objeto: o)
        }
    }

    private var conEngarces: [Poder] {
        Ranura.allCases.compactMap { r in
            guard let o = datos.equipo[r], !o.engarces.isEmpty else { return nil }
            return Poder(id: r.rawValue, ranura: r.rawValue, objeto: o)
        }
    }

    /// Afijos de cada dije, leídos de su texto (una línea por afijo).
    private var statsDijes: [[Stat: Double]] {
        datos.misDijes.map { d in
            var r: [Stat: Double] = [:]
            let lineas = d.texto.components(separatedBy: "\n").map { Lector.normaliza($0) }
            var k = 0
            while k < lineas.count {
                let sig = k + 1 < lineas.count ? lineas[k + 1] : ""
                if let h = Lector.estadistica(lineas[k], sig) {
                    r[h.stat, default: 0] += h.valor
                    if h.dosLineas { k += 1 }
                }
                k += 1
            }
            return r
        }
    }

    private func esMultiplicador(_ s: Stat) -> Bool {
        switch s {
        case .multCritico, .multVulnerable, .multTodo, .multFisico, .multFuego: return true
        default: return false
        }
    }

    /// Los afijos normales se suman; los multiplicadores (x%) se multiplican entre sí.
    private func total(_ s: Stat) -> Double? {
        let v = datos.equipo.values.compactMap { $0.stats[s] } + statsDijes.compactMap { $0[s] }
        if v.isEmpty { return nil }
        if esMultiplicador(s) {
            let t = (v.reduce(1.0) { $0 * (1 + $1 / 100) } - 1) * 100
            return (t * 10).rounded() / 10
        }
        return v.reduce(0, +)
    }

    var body: some View {
        List {
            Section("Conjuntos de talismán") {
                if conjuntos.isEmpty {
                    Text("Ningún conjunto. Añade tus dijes en la pestaña Dijes y fotografía las piezas con «+1 contador del conjunto».")
                        .font(.footnote)
                }
                ForEach(conjuntos) { c in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(c.nombre): \(c.total) piezas").bold()
                        Text("\(c.dijes) dije(s) + \(c.contadores) por contador + \(c.equipo) del equipo")
                            .font(.footnote).foregroundStyle(.secondary)
                        if let tramos = c.info?.tramos {
                            ForEach(tramos, id: \.piezas) { t in
                                Text("\(t.piezas) piezas: \(t.texto)").font(.footnote)
                                    .foregroundStyle(c.total >= t.piezas ? Color.green : Color.secondary)
                            }
                        } else {
                            ForEach(ConjuntosTalisman.tramosGenericos, id: \.self) { n in
                                Text("\(n) piezas: sin texto guardado de este conjunto")
                                    .font(.footnote)
                                    .foregroundStyle(c.total >= n ? Color.green : Color.secondary)
                            }
                        }
                    }
                }
                if !conjuntos.isEmpty {
                    Text("Verde = tramo activo. Textos de d4guides.gg en español (parche 3.3.0): los 5 conjuntos de tu clase y los 5 genéricos que sirven a todas. Los conjuntos de otra clase no cuentan. Algunos sellos reducen en 1 las piezas necesarias.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }.listRowBackground(Color.clear)
            if !dijesDeOtraClase.isEmpty {
                Section("Dijes de otra clase (no cuentan)") {
                    ForEach(dijesDeOtraClase) { d in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(TextoDije.nombre(d.nombre)).bold()
                            if let c = ConjuntosTalisman.de(d) {
                                let deQuien = c.clase.map { "es de \($0.nombre)" } ?? "es genérico"
                                Text("Conjunto: \(c.nombreEs) (\(deQuien); tu clase es \(datos.clase.nombre), así que no cuenta)")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                }.listRowBackground(Color.clear)
            }
            Section("Dijes sueltos (sin conjunto)") {
                if dijesSueltos.isEmpty { Text("Ninguno.").font(.footnote) }
                ForEach(dijesSueltos) { d in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(TextoDije.nombre(d.nombre)).bold()
                        if !d.texto.isEmpty { Text(d.texto).font(.footnote) }
                    }
                }
            }.listRowBackground(Color.clear)
            Section("Poderes sueltos (aspectos y únicos)") {
                if poderes.isEmpty { Text("Ninguno guardado.").font(.footnote) }
                ForEach(poderes) { p in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(p.ranura) · \(p.objeto.nombre)").bold()
                        if let c = p.objeto.conjuntoPrincipal {
                            Text("Pieza del conjunto \(c)").font(.footnote).foregroundStyle(.secondary)
                        }
                        if !p.objeto.poderUnico.isEmpty { Text(p.objeto.poderUnico).font(.footnote) }
                        if !p.objeto.aspecto.isEmpty { Text("Imprimido: \(p.objeto.aspecto)").font(.footnote) }
                    }
                }
            }.listRowBackground(Color.clear)
            Section("Engarces") {
                if conEngarces.isEmpty { Text("Ninguno guardado.").font(.footnote) }
                ForEach(conEngarces) { p in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(p.ranura).bold()
                        ForEach(Array(p.objeto.engarces.enumerated()), id: \.offset) { Text($0.element).font(.footnote) }
                    }
                }
            }.listRowBackground(Color.clear)
            Section("Suma de afijos del equipo y los dijes") {
                ForEach(Stat.allCases.filter { total($0) != nil }) { s in
                    LabeledContent(s.rawValue, value: s.conUnidad(total(s) ?? 0))
                }
                Text("Orientativo: los multiplicadores (x%) se multiplican entre sí. Incluye los afijos de tus dijes (también de los de otra clase: sus atributos sí van con ellos; lo que no cuenta es el bono de su conjunto). No incluye gemas, paragon ni aspectos.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Bonus del equipo")
    }
}
