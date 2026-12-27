import SwiftUI

/// Lo que solo se ve en combate: vesania, bonos de los conjuntos de talismán de tu clase y genéricos,
/// y gritos, definitiva y pericia (Bárbaro).
extension Datos {
    /// Piezas que llevas de un conjunto de tu clase o genérico (dijes, contadores y equipo).
    func piezasConjunto(_ nombreEn: String, equipo otro: [Ranura: Objeto]? = nil) -> Int {
        ConjuntosTalisman.cuentas(dijes: misDijes, equipo: otro ?? equipo, clase: clase)
            .first { $0.info?.nombreEn == nombreEn }?.total ?? 0
    }

    private func habilidadActiva(_ nombre: String) -> EstadoHabilidad? {
        guard let h = dano.misHabilidades?[nombre], h.usa else { return nil }
        return h
    }

    /// Tramos activos de los conjuntos de talismán de tu clase y de los genéricos: lo que se puede calcular
    /// entra en el daño y lo demás sale como línea informativa («≡») o con su casilla en «En combate».
    private func aplicarConjuntos(_ e: inout EfectoGlifoDano, equipo otro: [Ranura: Objeto]?) {
        let d = dano
        let esBarbaro = clase == .barbaro
        let vesania = esBarbaro ? d.aplican.contains(.vesania) : d.vesaniaCombate == true
        let cuentas = ConjuntosTalisman.cuentas(dijes: misDijes, equipo: otro ?? equipo, clase: clase)
        for c in cuentas {
            // Los conjuntos de otra clase no cuentan para esta; los desconocidos (sin ficha) no tienen bonos.
            guard let info = c.info, info.sirve(para: clase) else { continue }
            for b in ConjuntosBonos.bonos(info) where c.total >= b.piezas {
                if let h = b.hasta, c.total >= h { continue }
                let ok: Bool
                var motivo: String
                var informativo = false
                switch b.cond {
                case .siempre:
                    ok = true
                    motivo = "siempre activo"
                case .vesania:
                    ok = vesania
                    motivo = vesania
                        ? (esBarbaro ? "activada en «Qué bonus cuentan»" : "marcada en «En combate»")
                        : (esBarbaro ? "activa «Vesania» en «Qué bonus cuentan»" : "marca «Tengo vesania activa en combate»")
                case .furia:
                    ok = d.sinFuria != true
                    motivo = ok ? "con 100 o más de furia" : "marca «Tengo 100 o más de furia»"
                case .elite:
                    ok = d.aplican.contains(.elite)
                    motivo = ok ? "activado en «Qué bonus cuentan»" : "activa «Daño contra élites» en «Qué bonus cuentan»"
                case .vesaniaElite:
                    ok = vesania && d.aplican.contains(.elite)
                    if !vesania {
                        motivo = esBarbaro ? "requiere vesania (actívala en «Qué bonus cuentan»)"
                                           : "requiere marcar «Tengo vesania activa en combate»"
                    } else if !d.aplican.contains(.elite) {
                        motivo = "activa «Daño contra élites» en «Qué bonus cuentan»"
                    } else {
                        motivo = "con vesania y daño contra élites activado"
                    }
                case .manual(let texto):
                    let clave = ConjuntosBonos.clave(info, texto)
                    ok = d.legendariosCumplidos?.contains(clave) == true
                    motivo = ok ? "marcado en «En combate»: \(texto)" : "márcalo en «En combate» si: \(texto)"
                case .info(let m):
                    ok = false
                    motivo = m
                    informativo = true
                }
                if ok, !informativo, let nota = b.nota { motivo += " · " + nota }
                e.lineas.append(LineaGlifoDano(glifo: "\(info.nombreEs) (\(b.piezas) piezas)", texto: b.texto,
                                               simbolo: informativo ? "≡" : (ok ? "✓" : "✗"), motivo: motivo))
                guard ok, !informativo else { continue }
                switch b.tipo {
                case .mult: e.mult.append(b.valor)
                case .suma: e.suma += b.valor
                case .critico: e.factorCritico *= 1 + b.valor / 100
                case .probCritico: e.probCritico += b.valor
                case .velAtaque: e.velAtaque += b.valor
                case .info: break
                }
            }
        }
    }

    /// Casillas que hay que marcar a mano para los bonos de conjunto activos (tramos alcanzados).
    var conjuntosConCondicion: [(clave: String, titulo: String)] {
        var res: [(clave: String, titulo: String)] = []
        for c in ConjuntosTalisman.cuentas(dijes: misDijes, equipo: equipo, clase: clase) {
            guard let info = c.info, info.sirve(para: clase) else { continue }
            for b in ConjuntosBonos.bonos(info) where c.total >= b.piezas {
                if let h = b.hasta, c.total >= h { continue }
                guard case .manual(let texto) = b.cond else { continue }
                let k = ConjuntosBonos.clave(info, texto)
                if !res.contains(where: { $0.clave == k }) {
                    res.append((k, "\(info.nombreEs) (\(b.piezas) piezas): \(texto)"))
                }
            }
        }
        return res
    }

    func efectosCombate(equipo otro: [Ranura: Objeto]? = nil) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let d = dano
        let esBarbaro = clase == .barbaro
        func suma(_ origen: String, _ v: Double, _ motivo: String) {
            e.mult.append(v)
            e.lineas.append(LineaGlifoDano(glifo: origen, texto: "+\(formato(v))%[x]", simbolo: "✓", motivo: motivo))
        }
        // La vesania: el Bárbaro la activa en «Qué bonus cuentan»; las demás clases, con «Tengo vesania» en «En combate».
        let vesania = esBarbaro ? d.aplican.contains(.vesania) : d.vesaniaCombate == true
        let colera = esBarbaro ? habilidadActiva("Cólera de berserker") : nil
        let crisol = esBarbaro ? piezasConjunto("Berserker's Crucible", equipo: otro) : 0

        if vesania {
            // Bonus base de la vesania (25%), mejorado por Cólera (lo dobla) y por las 2 piezas del Crisol (+50%).
            var veces = 1.0
            if let c = colera, c.modB == 1, d.sinGritos != true { veces += 1 }
            if crisol >= 2 { veces += 0.5 }
            suma("Vesania", 25 * veces, esBarbaro ? "activada en «Qué bonus cuentan»" : "marcada en «En combate»")
        }

        // Conjuntos de talismán: los de tu clase y los genéricos (los de otra clase no suman).
        aplicarConjuntos(&e, equipo: otro)

        // Gritos, Cólera de berserker y Pericia con armas: solo Bárbaro.
        guard esBarbaro else { return e }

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

    private var esBarbaro: Bool { datos.clase == .barbaro }

    private func activo(_ ruta: WritableKeyPath<DatosDano, Bool?>) -> Binding<Bool> {
        Binding(get: { datos.dano[keyPath: ruta] != true },
                set: { datos.dano[keyPath: ruta] = $0 ? nil : true })
    }

    var body: some View {
        // En las clases sin Bárbaro se suman aquí los legendarios y la mecánica de clase marcados.
        let lineas: [LineaGlifoDano] = datos.efectosCombate().lineas
            + (esBarbaro ? [] : datos.efectosLegendarios().lineas + datos.efectosMecanica().lineas)
            + datos.efectosMejorasArbol().lineas
        let casillas: [(clave: String, titulo: String)] = esBarbaro ? [] : datos.glifosConCondicion + datos.mecanicaConCondicion
        let conjuntos = datos.conjuntosConCondicion
        Section {
            if esBarbaro {
                Toggle("Gritos y Cólera de berserker activos", isOn: activo(\.sinGritos))
                Toggle("Tengo 100 o más de furia", isOn: activo(\.sinFuria))
                Toggle("Tengo cargas de arrollamiento", isOn: activo(\.sinArrollamiento))
                Toggle("Calcular daño en el tiempo (sangrado)", isOn: Binding(
                    get: { datos.dano.danoEnTiempo == true },
                    set: { datos.dano.danoEnTiempo = $0 ? true : nil }))
            } else {
                Toggle("Tengo vesania activa en combate", isOn: Binding(
                    get: { datos.dano.vesaniaCombate == true },
                    set: { datos.dano.vesaniaCombate = $0 ? true : nil }))
                ForEach(datos.legendariosConCondicion, id: \.clave) { l in
                    Toggle(l.titulo, isOn: cumple(l.clave))
                }
                ForEach(datos.legendariosConEntrada, id: \.clave) { l in
                    LabeledContent(l.titulo) {
                        TextField("0", value: cifra(l.clave), format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(maxWidth: 90)
                    }
                }
                ForEach(casillas, id: \.clave) { g in
                    Toggle(g.titulo, isOn: cumple(g.clave))
                }
            }
            // Mejoras del árbol que piden una condición.
            ForEach(datos.mejorasConCondicion, id: \.clave) { m in
                Toggle(m.titulo, isOn: cumple(m.clave))
            }
            // Bonos de conjunto que piden una condición (de los conjuntos de tu clase y los genéricos).
            ForEach(conjuntos, id: \.clave) { s in
                Toggle(s.titulo, isOn: cumple(s.clave))
            }
            ForEach(lineas) { l in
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
            Text(esBarbaro
                 ? "La vesania se activa en «Qué bonus cuentan». Cuentan las habilidades marcadas «En la barra», los conjuntos de tu clase y los genéricos. Marca las casillas de los bonos de conjunto que cumpla tu build. Cifras de webs de la comunidad y de los textos de la app."
                 : "Marca aquí la vesania si tu build la consigue (suma su 25%[x] base) y las condiciones de los conjuntos de tu clase y de los genéricos que cumpla tu build; los conjuntos de otra clase no cuentan. Los bonos con acumulaciones cuentan al máximo. En los legendarios que dependen de armadura, bloqueo, barrera o acumulaciones, escribe la cifra en su casilla.")
        }.listRowBackground(Color.clear)
    }

    private func cifra(_ clave: String) -> Binding<Double?> {
        Binding(get: { datos.dano.bonosLegendarios?[clave] },
                set: { v in
                    var b = datos.dano.bonosLegendarios ?? [:]
                    b[clave] = v
                    datos.dano.bonosLegendarios = b.isEmpty ? nil : b
                })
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
