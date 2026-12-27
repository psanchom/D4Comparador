import SwiftUI

enum TipoArma: String {
    case espada, hacha, maza, mangual, asta, otra
    var nombre: String { self == .asta ? "arma de asta" : rawValue }
}

struct ArmaEnUso {
    let nombre: String
    let tipo: TipoArma
    let dosManos: Bool
}

/// Las armas que usa la habilidad elegida en Daño: cortante 2M, contundente 2M o las dos de una mano.
enum ArmasEnUso {
    private static func tipo(_ s: String) -> TipoArma? {
        if s.contains("espada") { return .espada }
        if s.contains("hacha") { return .hacha }
        if s.contains("mangual") { return .mangual }
        if s.contains("maza") { return .maza }
        if s.contains("asta") { return .asta }
        return nil
    }

    static func de(_ datos: Datos) -> [ArmaEnUso] {
        let ranuras: [Ranura]
        switch datos.dano.habilidad.arma {
        case .armaCortante: ranuras = [.cortante2M]
        case .armaContundente: ranuras = [.contundente2M]
        default: ranuras = [.manoDerecha, .manoIzquierda]
        }
        var res: [ArmaEnUso] = []
        for r in ranuras {
            guard let o = datos.equipo[r] else { continue }
            let t = Lector.normaliza(o.tipo)
            let dos = r == .cortante2M || r == .contundente2M || t.contains("dos manos")
            let tp = tipo(t) ?? tipo(Lector.normaliza(o.nombre)) ?? TipoArma.otra
            res.append(ArmaEnUso(nombre: o.nombre, tipo: tp, dosManos: dos))
        }
        return res
    }
}

struct LineaGlifoDano: Identifiable {
    let id = UUID()
    let glifo: String
    let texto: String
    let simbolo: String     // ✓ cuenta · ✗ no cuenta · ≡ ya va en tu hoja o no se calcula
    let motivo: String
    var marca: String? = nil  // clave de Elecciones para la casilla «Se cumple» (si la línea la admite)
}

/// Lo que los glifos añaden al daño y NO sale en la hoja de estadísticas del juego.
struct EfectoGlifoDano {
    var suma = 0.0                  // se suma a «Todo el daño»
    var mult: [Double] = []         // [x]% que multiplican
    var factorCritico = 1.0         // [x]% solo sobre el daño de golpe crítico
    var probCritico = 0.0           // se suma a la probabilidad de crítico
    var velAtaque = 0.0             // se suma a la velocidad de ataque (solo cambia el DPS)
    var danoCritico = 0.0           // se suma al daño de golpe crítico
    var lineas: [LineaGlifoDano] = []

    mutating func unir(_ o: EfectoGlifoDano) {
        suma += o.suma
        mult += o.mult
        factorCritico *= o.factorCritico
        probCritico += o.probCritico
        velAtaque += o.velAtaque
        danoCritico += o.danoCritico
        lineas += o.lineas
    }
}

struct ReglaGlifo {
    enum Origen: String { case adicional, legendario }
    enum Tipo { case mult, multCritico }
    enum Cond {
        case siempre, unaMano, dosManos
        case arma([TipoArma])
        case situacion(Campo)
        case categoria(String)
        case nada(String)
        case cualquiera([Campo])
        case manual(clave: String, texto: String)   // lo marcas tú en «En combate»
    }
    let origen: Origen
    let valor: Double
    let tipo: Tipo
    let cond: Cond
}

enum GlifoDano {
    private static func adi(_ v: Double, _ c: ReglaGlifo.Cond, _ t: ReglaGlifo.Tipo = .mult) -> ReglaGlifo {
        ReglaGlifo(origen: .adicional, valor: v, tipo: t, cond: c)
    }
    private static func leg(_ v: Double, _ c: ReglaGlifo.Cond = .siempre, _ t: ReglaGlifo.Tipo = .mult) -> ReglaGlifo {
        ReglaGlifo(origen: .legendario, valor: v, tipo: t, cond: c)
    }

    /// Bonos [x] de cada glifo con su condición. Lo que no está aquí (daño en el tiempo, cargas, tolvaneras…) no se calcula.
    static func reglas(_ id: String) -> [ReglaGlifo] {
        switch id {
        case "ambidiestro": return [adi(15, .unaMano), leg(10.4)]
        case "atraccion_mortal", "desentranar", "dominar", "hirviente", "impavido", "mariscal", "venganza", "triturador":
            return [leg(10.4)]
        case "bebedor": return [leg(12.2, .situacion(.estadoSaludable))]
        case "colera": return [leg(14.2, .siempre, .multCritico)]
        case "contendiente": return [adi(18, .situacion(.elite)), leg(14.2, .situacion(.elite))]
        case "explotar": return [leg(10.4, .situacion(.vulnerable))]
        case "ira": return [leg(12.2, .situacion(.cercanos))]
        case "maestro_de_armas": return [leg(14.2, .categoria("Dominio de las armas"))]
        case "pelear": return [adi(25, .categoria("Refriega")), leg(18, .categoria("Refriega"))]
        case "poderio": return [adi(8, .dosManos), leg(20, .situacion(.saludables))]
        case "tajador": return [adi(12, .arma([.hacha]), .multCritico), leg(10.4)]
        case "territorial": return [leg(10.4, .situacion(.vulnerable))]
        case "verdugo": return [adi(15, .arma([.asta])), leg(10.4)]
        case "zampasangre": return [adi(10, .situacion(.sangrado)), leg(10.4)]
        case "remolino": return [adi(13, .nada("depende de crear Tolvaneras: no se calcula"))]
        default: return GlifosDanoClases.reglas(id)
        }
    }

    /// Glifos cuyo bono base por cada 5 puntos depende del arma: id → tipos de arma.
    static func armaBase(_ id: String) -> [TipoArma]? {
        switch id {
        case "hirviente": return [.espada]
        case "tajador": return [.hacha]
        case "triturador": return [.maza, .mangual]
        case "verdugo": return [.asta]
        default: return nil
        }
    }

    /// Bonos base por cada 5 puntos que dependen de una situación: ya salen en la hoja del juego.
    private static let baseEnHoja: Set<String> = ["bebedor", "colera", "explotar", "impavido", "ira", "territorial", "zampasangre"]

    private static func cumple(_ c: ReglaGlifo.Cond, armas: [ArmaEnUso], d: DatosDano, categoria: String?) -> (Bool, String) {
        switch c {
        case .siempre:
            return (true, "sin condiciones")
        case .unaMano, .dosManos:
            if armas.isEmpty { return (false, "no hay arma puesta para esta habilidad") }
            var pide2 = false
            if case .dosManos = c { pide2 = true }
            let ok = armas.contains { $0.dosManos == pide2 }
            let pide = pide2 ? "dos manos" : "una mano"
            return (ok, ok ? "la habilidad usa un arma de \(pide)" : "la habilidad no usa un arma de \(pide)")
        case .arma(let tipos):
            if armas.isEmpty { return (false, "no hay arma puesta para esta habilidad") }
            let pide = tipos.map { $0.nombre }.joined(separator: " o ")
            let ok = armas.contains { tipos.contains($0.tipo) }
            let tienes = armas.map { $0.tipo.nombre }.joined(separator: " + ")
            return (ok, ok ? "usas \(pide)" : "tu arma es \(tienes), no \(pide)")
        case .situacion(let campo):
            let ok = campo == .vulnerable ? d.vulnerable : d.aplican.contains(campo)
            return (ok, ok ? "activado en «Qué bonus cuentan»" : "desactivado en «Qué bonus cuentan» (\(campo.rawValue))")
        case .categoria(let cat):
            guard let c0 = categoria else {
                return (false, "«\(d.habilidad.nombre)» no está en la lista de habilidades")
            }
            return (c0 == cat, c0 == cat ? "la habilidad es de \(cat)" : "«\(d.habilidad.nombre)» es \(c0), no \(cat)")
        case .nada(let motivo):
            return (false, motivo)
        case .cualquiera(let campos):
            let ok = campos.contains { d.aplican.contains($0) }
            return (ok, ok ? "activado en «Qué bonus cuentan»" : "desactivado en «Qué bonus cuentan»")
        case .manual(let clave, let texto):
            let ok = d.legendariosCumplidos?.contains(clave) == true
            return (ok, ok ? "marcado en «En combate»: \(texto)" : "márcalo en Daño → En combate si: \(texto)")
        }
    }

    static func efecto(_ r: GlifoResultado, armas: [ArmaEnUso], dano d: DatosDano, categoria: String?) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let g = r.glifo
        let f = GlifoCalculo.f

        // Bono base por cada 5 puntos
        if case .porCinco(_, let que) = g.base {
            if let tipos = armaBase(g.id) {
                let veces = (r.puntos / 5).rounded(.down)
                let total = veces * r.valorBase
                let (ok, motivo) = cumple(.arma(tipos), armas: armas, d: d, categoria: categoria)
                if ok { e.suma += total }
                e.lineas.append(LineaGlifoDano(
                    glifo: g.nombre,
                    texto: "+\(f(total))% \(que) (\(Int(veces)) × \(f(r.valorBase))%)",
                    simbolo: ok ? "✓" : "✗", motivo: motivo))
            } else if let clase = GlifosDanoClases.base(g.id), clase != "hoja", clase != "no" {
                // Otras clases: el bono por cada 5 puntos que no sale en la hoja suma a «Todo el daño».
                let veces = (r.puntos / 5).rounded(.down)
                let total = veces * r.valorBase
                let cond: ReglaGlifo.Cond = clase == "siempre" ? .siempre : .manual(clave: "gl:\(g.id):base", texto: clase)
                let (ok, motivo) = cumple(cond, armas: armas, d: d, categoria: categoria)
                if ok { e.suma += total }
                e.lineas.append(LineaGlifoDano(
                    glifo: g.nombre,
                    texto: "+\(f(total))% \(que) (\(Int(veces)) × \(f(r.valorBase))%)",
                    simbolo: ok ? "✓" : "✗", motivo: motivo))
            } else if baseEnHoja.contains(g.id) || GlifosDanoClases.base(g.id) == "hoja" {
                e.lineas.append(LineaGlifoDano(
                    glifo: g.nombre, texto: "bono base: \(que)", simbolo: "≡",
                    motivo: "se supone ya incluido en los valores de tu hoja"))
            } else {
                e.lineas.append(LineaGlifoDano(
                    glifo: g.nombre, texto: "bono base: \(que)", simbolo: "≡",
                    motivo: "no afecta al golpe de esta habilidad: no se calcula"))
            }
        }

        // Bonus adicional y legendario ([x])
        for regla in reglas(g.id) {
            let activo = regla.origen == .adicional ? r.adicionalActivo : (r.legendarioActivo == true)
            let quien = regla.origen == .adicional ? "adicional" : "legendario"
            let texto = "+\(f(regla.valor))%[x] \(regla.tipo == .multCritico ? "daño crítico" : "daño") (\(quien))"
            if !activo {
                let motivo: String
                if regla.origen == .adicional {
                    motivo = "no llegas al umbral (\(Int(r.puntos)) de \(g.umbral))"
                } else {
                    motivo = r.legendarioActivo == nil ? "pon el nivel del glifo" : "hace falta nivel 51"
                }
                e.lineas.append(LineaGlifoDano(glifo: g.nombre, texto: texto, simbolo: "✗", motivo: motivo))
                continue
            }
            let (ok, motivo) = cumple(regla.cond, armas: armas, d: d, categoria: categoria)
            if ok {
                switch regla.tipo {
                case .mult: e.mult.append(regla.valor)
                case .multCritico: e.factorCritico *= 1 + regla.valor / 100
                }
            }
            e.lineas.append(LineaGlifoDano(glifo: g.nombre, texto: texto, simbolo: ok ? "✓" : "✗", motivo: motivo))
        }
        return e
    }
}

extension Datos {
    /// Glifos de mis tableros ya evaluados con los nodos marcados.
    func glifosMios() -> [(indice: Int, resultado: GlifoResultado)] {
        var res: [(indice: Int, resultado: GlifoResultado)] = []
        for i in miParagon.tableros.indices {
            guard let plano = planoActual(buildID: nil, indice: i),
                  let r = GlifoCalculo.evaluar(plano: plano, activos: marcas(mios: true, buildID: nil, indice: i),
                                               tablero: miParagon.tableros[i]) else { continue }
            res.append((indice: i, resultado: r))
        }
        return res
    }

    func efectosGlifos(excepto: Int? = nil) -> EfectoGlifoDano {
        var total = EfectoGlifoDano()
        let armas = ArmasEnUso.de(self)
        let base = danoParaEfectos
        let cat = CatalogoHabilidades.buscar(base.habilidad.nombre)?.categoria
        for g in glifosMios() where g.indice != excepto {
            total.unir(GlifoDano.efecto(g.resultado, armas: armas, dano: base, categoria: cat))
        }
        return total
    }

    func aplicar(_ e: EfectoGlifoDano, a otro: DatosDano? = nil, conEquipo eq: [Ranura: Objeto]? = nil) -> DatosDano {
        var x = completarDano(otro ?? dano, conEquipo: eq)
        x.valores[.todo, default: 0] += e.suma
        x.valores[.probCritico, default: 0] += e.probCritico
        x.valores[.velAtaque, default: 0] += e.velAtaque
        x.valores[.danoCritico, default: 0] += e.danoCritico
        x.multiplicadores += e.mult
        if e.factorCritico != 1 { x.mCrit = (e.factorCritico - 1) * 100 }
        if let h = CatalogoHabilidades.buscar(x.habilidad.nombre) {
            let r = rangoTotal(h, equipo: eq)
            if r > 0 { x.habilidad.rango = r }
        }
        return x
    }

    /// Los datos de daño con lo que suman glifos, nodos legendarios y multiplicadores [x] del equipo.
    var danoEfectivo: DatosDano { aplicar(efectosTodos()) }

    /// Igual, pero sin lo que aporta el glifo del tablero `i` (para medir ese tablero).
    func danoEfectivo(sinTablero i: Int) -> DatosDano { aplicar(efectosTodos(excepto: i)) }
}
