import SwiftUI

/// Lo que solo se ve en combate: vesania, bonus de conjunto, gritos, definitiva y pericia (Bárbaro).
extension Datos {
    /// Piezas que llevas de un conjunto (dijes, contadores y equipo).
    func piezasConjunto(_ nombreEn: String, equipo otro: [Ranura: Objeto]? = nil) -> Int {
        ConjuntosTalisman.cuentas(dijes: misDijes, equipo: otro ?? equipo)
            .first { $0.info?.nombreEn == nombreEn }?.total ?? 0
    }

    private func habilidadActiva(_ nombre: String) -> EstadoHabilidad? {
        guard let h = dano.misHabilidades?[nombre], h.usa else { return nil }
        return h
    }

    func efectosCombate(equipo otro: [Ranura: Objeto]? = nil) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        guard clase == .barbaro else { return e }
        let d = dano
        func suma(_ origen: String, _ v: Double, _ motivo: String) {
            e.mult.append(v)
            e.lineas.append(LineaGlifoDano(glifo: origen, texto: "+\(formato(v))%[x]", simbolo: "✓", motivo: motivo))
        }
        let vesania = d.aplican.contains(.vesania)
        let crisol = piezasConjunto("Berserker's Crucible", equipo: otro)
        let sescheron = piezasConjunto("Sescheron's Fury", equipo: otro)
        let colera = habilidadActiva("Cólera de berserker")

        if vesania {
            // Bonus base de la vesania (25%), mejorado por Cólera (lo dobla) y por 2 piezas del Crisol (+50%).
            var veces = 1.0
            if let c = colera, c.modB == 1, d.sinGritos != true { veces += 1 }
            if crisol >= 2 { veces += 0.5 }
            suma("Vesania", 25 * veces, "activada en «Qué bonus cuentan»")
            if crisol >= 5 {
                suma("Crisol de vesania (\(crisol) piezas)", 200, "tras 5 s en vesania")
                if d.aplican.contains(.elite) { suma("Crisol de vesania · élites", 10, "tras 60 s en vesania") }
            }
        }
        if sescheron >= 2 && d.sinFuria != true {
            suma("Furia de Sescheron (\(sescheron) piezas)", 80, "con 100 o más de furia")
        }
        if d.sinGritos != true {
            if let g = habilidadActiva("Grito de guerra") {
                suma("Grito de guerra", g.variante == 0 ? 9 : 7.5, "grito activo")
                if g.modA == 0 { suma("Grito de guerra · El grito", 3, "con 10 enemigos amedrentados") }
            }
            if let g = habilidadActiva("Grito desafiante"), g.modA == 1 {
                suma("Grito desafiante", 20, "contra los enemigos provocados")
            }
            if colera != nil { suma("Cólera de berserker", 30, "definitiva activa") }
        }

        // Pericia seleccionada (cifras de rango 10).
        let prefijo = perfilBuild.map { $0.uuidString + "_" } ?? ""
        switch UserDefaults.standard.string(forKey: prefijo + "pericia_elegida") ?? "" {
        case "hacha2" where d.vulnerable: suma("Pericia · hacha a 2 manos", 10, "el enemigo está vulnerable")
        case "asta" where d.aplican.contains(.saludables): suma("Pericia · arma de asta", 15, "contra enemigos saludables")
        case "maza2" where vesania:
            e.factorCritico *= 1.15
            e.lineas.append(LineaGlifoDano(glifo: "Pericia · maza a 2 manos", texto: "+15%[x] crítico", simbolo: "✓", motivo: "en vesania"))
        default: break
        }
        return e
    }
}

struct CombateSeccion: View {
    @EnvironmentObject var datos: Datos

    private func activo(_ ruta: WritableKeyPath<DatosDano, Bool?>) -> Binding<Bool> {
        Binding(get: { datos.dano[keyPath: ruta] != true },
                set: { datos.dano[keyPath: ruta] = $0 ? nil : true })
    }

    var body: some View {
        if datos.clase == .barbaro {
            Section {
                Toggle("Gritos y Cólera de berserker activos", isOn: activo(\.sinGritos))
                Toggle("Tengo 100 o más de furia", isOn: activo(\.sinFuria))
                Toggle("Tengo cargas de arrollamiento", isOn: activo(\.sinArrollamiento))
                Toggle("Calcular daño en el tiempo (sangrado)", isOn: Binding(
                    get: { datos.dano.danoEnTiempo == true },
                    set: { datos.dano.danoEnTiempo = $0 ? true : nil }))
                ForEach(datos.efectosCombate().lineas) { l in
                    LabeledContent(l.glifo) {
                        VStack(alignment: .trailing) {
                            Text(l.texto).bold()
                            Text(l.motivo).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("En combate")
            } footer: {
                Text("La vesania se activa en «Qué bonus cuentan». Cuentan las habilidades marcadas «En la barra». Cifras de webs de la comunidad y de los textos de la app.")
            }.listRowBackground(Color.clear)
        } else {
            legendarios
        }
    }

    /// Los legendarios marcados en tus tableros (clases sin Bárbaro): los que piden algo se activan a mano.
    @ViewBuilder private var legendarios: some View {
        let lineas = datos.efectosLegendarios().lineas
        let casillas = datos.glifosConCondicion + datos.mecanicaConCondicion
        let todas = lineas + datos.efectosMecanica().lineas
        if !todas.isEmpty || !casillas.isEmpty {
            Section {
                ForEach(datos.legendariosConCondicion, id: \.tablero) { l in
                    Toggle("\(l.nombre): \(l.condicion)", isOn: cumple(l.tablero))
                }
                ForEach(casillas, id: \.clave) { g in
                    Toggle(g.titulo, isOn: cumple(g.clave))
                }
                ForEach(todas) { l in
                    LabeledContent(l.glifo) {
                        VStack(alignment: .trailing) {
                            Text("\(l.simbolo) \(l.texto)").bold()
                            Text(l.motivo).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("En combate")
            } footer: {
                Text("Los bonos con acumulaciones cuentan al máximo. Los que dependen de tu armadura, barrera, bloqueo u otros datos no se calculan.")
            }.listRowBackground(Color.clear)
        }
    }

    private func cumple(_ tablero: String) -> Binding<Bool> {
        Binding(get: { datos.dano.legendariosCumplidos?.contains(tablero) == true },
                set: { si in
                    var l = (datos.dano.legendariosCumplidos ?? []).filter { $0 != tablero }
                    if si { l.append(tablero) }
                    datos.dano.legendariosCumplidos = l.isEmpty ? nil : l
                })
    }
}
