import SwiftUI

/// Lo que suman al daño total, además de los glifos: los [x]% de los nodos legendarios del Paragon
/// y los multiplicadores [x] del equipo (aspectos, poderes únicos y afijos «multiplicador»).
/// Ninguno de los dos sale en la hoja de estadísticas del juego, por eso se añaden aquí.

private struct ReglaLegendario {
    let texto: String
    let valor: Double
    let critico: Bool
    let cumple: (DatosDano) -> (Bool, String)
    var campo: Campo? = nil     // si no es [x]: suma a la prob. de crítico o a la velocidad de ataque
}

enum DanoExtra {
    private static func situacion(_ c: Campo) -> (DatosDano) -> (Bool, String) {
        { d in
            let ok = d.aplican.contains(c)
            return (ok, ok ? "activado en «Qué bonus cuentan»" : "desactivado en «Qué bonus cuentan» (\(c.rawValue))")
        }
    }
    private static let siempre: (DatosDano) -> (Bool, String) = { _ in (true, "sin condiciones") }

    private static let conCargas: (DatosDano) -> (Bool, String) = { d in
        let ok = d.sinArrollamiento != true
        return (ok, ok ? "con cargas de arrollamiento" : "«Tengo cargas de arrollamiento» está desactivado")
    }

    /// Bonos de cada nodo legendario con su condición.
    private static func reglas(_ tablero: String) -> [ReglaLegendario] {
        switch tablero {
        case "Paragon_Barb_01":
            return [ReglaLegendario(texto: "+60%[x] al daño en el tiempo sobre vulnerables", valor: 60, critico: false, cumple: { d in
                if d.danoEnTiempo != true { return (false, "activa «Calcular daño en el tiempo» en Daño → En combate") }
                return (d.vulnerable, d.vulnerable ? "el enemigo está vulnerable" : "«El enemigo está vulnerable» está desactivado")
            })]
        case "Paragon_Barb_02":
            return [ReglaLegendario(texto: "+45%[x] de daño con vesania", valor: 45, critico: false, cumple: situacion(.vesania))]
        case "Paragon_Barb_03":
            return [ReglaLegendario(texto: "+45%[x] de daño físico y de fuego", valor: 45, critico: false, cumple: siempre),
                    ReglaLegendario(texto: "+15% de velocidad de ataque (solo DPS)", valor: 15, critico: false,
                                    cumple: situacion(.vesania), campo: .velAtaque)]
        case "Paragon_Barb_04":
            return [ReglaLegendario(texto: "+25%[x] de daño a vulnerables", valor: 25, critico: false, cumple: { d in
                (d.vulnerable, d.vulnerable ? "el enemigo está vulnerable" : "«El enemigo está vulnerable» está desactivado")
            }),
                    ReglaLegendario(texto: "+25%[x] con cargas de arrollamiento", valor: 25, critico: false, cumple: conCargas)]
        case "Paragon_Barb_05":
            return [ReglaLegendario(texto: "+80%[x] de daño de definitivas", valor: 80, critico: false, cumple: { d in
                if CatalogoHabilidades.buscar(d.habilidad.nombre)?.categoria != "Definitiva" {
                    return (false, "«\(d.habilidad.nombre)» no es una definitiva")
                }
                return conCargas(d)
            })]
        case "Paragon_Barb_06":
            return [ReglaLegendario(texto: "+45%[x] de daño crítico", valor: 45, critico: true, cumple: siempre),
                    ReglaLegendario(texto: "+5% de probabilidad de crítico", valor: 5, critico: false,
                                    cumple: siempre, campo: .probCritico)]
        case "Paragon_Barb_07":
            return [ReglaLegendario(texto: "+45%[x] de daño con fortificación", valor: 45, critico: false, cumple: situacion(.fortificado))]
        case "Paragon_Barb_08":
            return [ReglaLegendario(texto: "+75%[x] de daño a heridos y saludables", valor: 75, critico: false, cumple: { d in
                let ok = d.aplican.contains(.heridos) || d.aplican.contains(.saludables)
                return (ok, ok ? "activado en «Qué bonus cuentan»" : "desactivado en «Qué bonus cuentan» (heridos / saludables)")
            })]
        case "Paragon_Barb_10":
            return [ReglaLegendario(texto: "+45%[x] de daño de terremoto y tolvanera", valor: 45, critico: false, cumple: { d in
                let n = Lector.normaliza(d.habilidad.nombre)
                let ok = n.contains("terremoto") || n.contains("tolvanera")
                return (ok, ok ? "la habilidad es de terremoto o tolvanera" : "«\(d.habilidad.nombre)» no es de terremoto ni tolvanera")
            })]
        default:
            return LegendariosClases.reglas(tablero).map { regla($0, tablero: tablero) }
        }
    }

    private static func regla(_ r: LegendariosClases.Regla, tablero: String) -> ReglaLegendario {
        let campo: Campo? = r.tipo == .probCritico ? .probCritico : (r.tipo == .velAtaque ? .velAtaque : nil)
        return ReglaLegendario(texto: r.texto, valor: r.valor, critico: r.tipo == .critico, cumple: { d in
            if r.vulnerable && !d.vulnerable { return (false, "«El enemigo está vulnerable» está desactivado") }
            if let c = r.categoria, CatalogoHabilidades.buscar(d.habilidad.nombre)?.categoria != c {
                return (false, "«\(d.habilidad.nombre)» no es de la categoría \(c)")
            }
            if let c = r.condicion {
                let ok = d.legendariosCumplidos?.contains(tablero) == true
                return (ok, ok ? "marcado en «En combate»: \(c)" : "márcalo en Daño → En combate si: \(c)")
            }
            return (true, r.vulnerable ? "el enemigo está vulnerable" : (r.categoria.map { "habilidad de la categoría \($0)" } ?? "sin condiciones"))
        }, campo: campo)
    }

    static func efectoLegendario(tablero: String, d: DatosDano) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        // El nombre del legendario: el de la guía (Bárbaro) o el del tablero, que se llama igual.
        guard let nombre = GuiaNodos.legendario(tablero)?.nombre ?? ParagonES.tablero(tablero)?.es else { return e }
        let reg = reglas(tablero)
        if reg.isEmpty {
            e.lineas.append(LineaGlifoDano(glifo: "Nodo legendario · \(nombre)", texto: "bono [x]",
                                           simbolo: "≡", motivo: "no se calcula (daño en el tiempo, cargas o sin bono de daño directo)"))
            return e
        }
        for r in reg {
            let (ok, motivo) = r.cumple(d)
            if ok {
                if r.campo == .probCritico { e.probCritico += r.valor }
                else if r.campo == .velAtaque { e.velAtaque += r.valor }
                else if r.critico { e.factorCritico *= 1 + r.valor / 100 }
                else { e.mult.append(r.valor) }
            }
            e.lineas.append(LineaGlifoDano(glifo: "Nodo legendario · \(nombre)", texto: r.texto,
                                           simbolo: ok ? "✓" : "✗", motivo: motivo))
        }
        return e
    }
}

extension Datos {
    /// Nodos legendarios que tienes marcados como activos en tus tableros.
    func efectosLegendarios(excepto: Int? = nil) -> EfectoGlifoDano {
        var total = EfectoGlifoDano()
        for i in miParagon.tableros.indices where i != excepto {
            guard let plano = planoActual(buildID: nil, indice: i) else { continue }
            let activos = marcas(mios: true, buildID: nil, indice: i)
            guard plano.nodos.contains(where: { $0.tipo == .legendario && activos.contains($0.id) }) else { continue }
            total.unir(DanoExtra.efectoLegendario(tablero: plano.id, d: danoParaEfectos))
        }
        return total
    }

    /// [x] del equipo: aspecto o poder único (el [x]% que pusiste al editar la pieza) y afijos de multiplicador.
    func efectosAspectos(equipo otro: [Ranura: Objeto]? = nil) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let d = dano
        for r in Ranura.allCases {
            guard let o = (otro ?? equipo)[r] else { continue }
            let quien = "\(r.rawValue) · \(o.nombre)"
            if let m = o.multPoder, m != 0 {
                e.mult.append(m)
                e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(m))%[x] aspecto / poder", simbolo: "✓", motivo: "siempre activo"))
            }
            for (s, v) in o.stats.sorted(by: { $0.key.rawValue < $1.key.rawValue }) where v != 0 {
                switch s {
                case .multTodo, .multFisico:
                    e.mult.append(v)
                    e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(v))%[x] \(s.rawValue.lowercased())", simbolo: "✓", motivo: "afijo multiplicador"))
                case .multVulnerable:
                    if d.vulnerable { e.mult.append(v) }
                    e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(v))%[x] vulnerable", simbolo: d.vulnerable ? "✓" : "✗",
                                                   motivo: d.vulnerable ? "el enemigo está vulnerable" : "«El enemigo está vulnerable» está desactivado"))
                case .multCritico:
                    e.factorCritico *= 1 + v / 100
                    e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(v))%[x] crítico", simbolo: "✓", motivo: "afijo multiplicador del daño crítico"))
                default: break
                }
            }
        }
        return e
    }

    private var usaTorbellino: Bool { Lector.normaliza(habilidadParaCalculo.nombre).contains("torbellino") }

    /// Gemas con multiplicador y aspectos de canalización: se leen solos de las piezas puestas.
    func efectosGemas(equipo otro: [Ranura: Objeto]? = nil) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        for r in Ranura.allCases {
            guard let o = (otro ?? equipo)[r] else { continue }
            let quien = "\(r.rawValue) · \(o.nombre)"
            for g in o.engarces {
                let t = Lector.normaliza(g)
                for v in Lector.numeros(#"multiplicador de dano (?:de )?(?:fisico )?x ?([0-9][0-9.,]*)"#, en: t) {
                    e.mult.append(v)
                    e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(v))%[x] de gema", simbolo: "✓", motivo: "leído del engarce"))
                }
            }
            // Si ya pusiste el [x]% a mano en la pieza, no se cuenta dos veces.
            guard usaTorbellino, (o.multPoder ?? 0) == 0 else { continue }
            let aspecto = Lector.normaliza(o.aspecto + " " + o.poderUnico).replacingOccurrences(of: "\n", with: " ")
            for v in Lector.numeros(#"mientras canalizas[^.]*?todo el dano aumenta un ([0-9][0-9.,]*)\s*%"#, en: aspecto) {
                e.mult.append(v)
                e.lineas.append(LineaGlifoDano(glifo: quien, texto: "+\(formato(v))%[x] al canalizar", simbolo: "✓", motivo: "Torbellino se canaliza"))
            }
        }
        return e
    }

    /// Mejoras de daño que tienes elegidas en el árbol para Torbellino (no afectan a las tolvaneras).
    func efectosMejorasTorbellino() -> EfectoGlifoDano {
        guard clase == .barbaro else { return EfectoGlifoDano() }
        var e = EfectoGlifoDano()
        guard usaTorbellino, let h = dano.misHabilidades?["Torbellino"],
              h.usa || h.puntos > 0 else { return e }
        if h.modA == 1 {
            e.mult.append(25)
            e.lineas.append(LineaGlifoDano(glifo: "Torbellino · canalización", texto: "+25%[x]", simbolo: "✓", motivo: "con las 25 acumulaciones"))
        }
        if h.modB == 0 {
            e.mult.append(40)
            e.lineas.append(LineaGlifoDano(glifo: "Torbellino · daño de coste", texto: "+40%[x]", simbolo: "✓", motivo: "mejora elegida en el árbol"))
        }
        return e
    }

    /// Todo lo que se suma al cálculo además de la hoja: glifos, nodos legendarios, equipo, gemas y mejoras.
    func efectosTodos(excepto: Int? = nil, conMejoras: Bool = true, equipo otro: [Ranura: Objeto]? = nil) -> EfectoGlifoDano {
        var t = efectosGlifos(excepto: excepto)
        t.unir(efectosLegendarios(excepto: excepto))
        t.unir(efectosAspectos(equipo: otro))
        t.unir(efectosGemas(equipo: otro))
        t.unir(efectosTextoAspectos(equipo: otro, conHabilidad: conMejoras))
        t.unir(efectosCombate(equipo: otro))
        t.unir(efectosMecanica())
        if conMejoras { t.unir(efectosMejorasTorbellino()) }
        return t
    }
}
