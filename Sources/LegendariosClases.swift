import Foundation

/// Lo que suma al daño el nodo legendario de cada tablero en las clases que no son el Bárbaro.
/// Cifras de las fórmulas del juego 3.3.1 (d4data, Power/Paragon_*_Legendary_*). Los textos en español
/// de Recursos/datos_es.json son anteriores al parche 3.3 y en varios nodos ya no coinciden.
enum LegendariosClases {
    enum Tipo { case mult, critico, probCritico, velAtaque }

    /// Valor que no es fijo: lo escribes tú o, si se puede, se estima con la hoja.
    struct Entrada {
        let pide: String                 // lo que hay que escribir
        var factor = 1.0                 // bonus por cada unidad escrita
        var tope: Double? = nil
        var hoja: (([Campo: Double]) -> Double)? = nil   // estimación con la hoja si no escribes nada
    }

    struct Regla {
        var valor = 0.0
        var tipo = Tipo.mult
        var condicion: String? = nil     // la marcas tú en «En combate»
        var vulnerable = false           // solo con «El enemigo está vulnerable»
        var elite = false                // solo con «Daño contra élites»
        var dobleElite = false           // se duplica con «Daño contra élites»
        var dobleSi: String? = nil       // se duplica si marcas esta otra casilla
        var categoria: String? = nil     // categoría que debe tener la habilidad
        var entrada: Entrada? = nil
        var info: String? = nil          // no se calcula
    }

    private static func si(_ valor: Double, _ condicion: String, _ tipo: Tipo = .mult) -> Regla {
        Regla(valor: valor, tipo: tipo, condicion: condicion)
    }

    private static let todas: [String: [Regla]] = [
        // Druida
        "Paragon_Druid_01": [si(70, "habilidad de tormenta u hombre lobo", .critico),
                             Regla(valor: 15, tipo: .probCritico)],
        "Paragon_Druid_02": [Regla(valor: 85, condicion: "habilidad de tierra u hombre oso", elite: true)],
        "Paragon_Druid_03": [si(50, "en forma de hombre oso (o 10 s después)")],
        "Paragon_Druid_04": [si(70, "en forma de hombre lobo contra un enemigo envenenado")],
        "Paragon_Druid_05": [si(35, "estás fortificado"),
                             Regla(condicion: "estás fortificado",
                                   entrada: Entrada(pide: "enemigos cercanos además del primero (máx. 10)", factor: 5, tope: 50))],
        "Paragon_Druid_06": [si(65, "habilidad de cambio de forma")],
        "Paragon_Druid_07": [Regla(info: "da veneno con golpe de suerte, no multiplica tu golpe")],
        "Paragon_Druid_08": [si(75, "principal o de cólera tras gastar 75 de espíritu")],
        "Paragon_Druid_10": [si(100, "daño de compañeros, 4 acumulaciones")],
        // Nigromante
        "Paragon_Necro_01": [Regla(condicion: "daño de tus esbirros",
                                   entrada: Entrada(pide: "bonus de velocidad de ataque de los esbirros (%)", factor: 2, tope: 200))],
        "Paragon_Necro_02": [si(100, "daño del gólem"), si(60, "gólem con sacrificio de guerreros o magos")],
        "Paragon_Necro_03": [si(70, "acabas de consumir un cadáver")],
        "Paragon_Necro_04": [Regla(valor: 60)],
        "Paragon_Necro_05": [si(70, "habilidad de hueso")],
        "Paragon_Necro_06": [si(75, "5 orbes de sangre recogidos")],
        "Paragon_Necro_07": [si(20, "tienes arrollamiento"), si(50, "acabas de ganar o perder arrollamiento")],
        "Paragon_Necro_08": [si(75, "daño de sombra o frío (media: 25 % de probabilidad de +300 %)")],
        "Paragon_Necro_10": [si(70, "el enemigo está maldito")],
        // Paladín
        "Paragon_Paladin_01": [Regla(entrada: Entrada(pide: "«Bonus actual» que muestra el nodo en el juego (%)", tope: 150))],
        "Paragon_Paladin_02": [Regla(entrada: Entrada(pide: "probabilidad de bloqueo (%)", factor: 1.1, tope: 110))],
        "Paragon_Paladin_03": [Regla(tipo: .critico, entrada: Entrada(pide: "acumulaciones de Fervor", factor: 35)),
                               Regla(tipo: .probCritico, entrada: Entrada(pide: "acumulaciones de Fervor", factor: 3))],
        "Paragon_Paladin_04": [si(15, "habilidad de zelote", .velAtaque),
                               Regla(condicion: "habilidad de zelote",
                                     entrada: Entrada(pide: "velocidad de ataque adicional total (%)", factor: 0.65,
                                                      hoja: { ($0[.velAtaque] ?? 0) + 15 }))],
        "Paragon_Paladin_05": [Regla(valor: 90, condicion: "en forma de árbitro", vulnerable: true)],
        "Paragon_Paladin_06": [si(80, "te estás moviendo (o hace menos de 2 s)")],
        "Paragon_Paladin_07": [si(90, "el enemigo está juzgado")],
        "Paragon_Paladin_08": [si(90, "estás fortificado")],
        "Paragon_Paladin_09": [si(90, "hay un aliado o mercenario en tus auras")],
        // Pícaro
        "Paragon_Rogue_01": [si(60, "daño de frío, veneno o sombra")],
        "Paragon_Rogue_02": [Regla(entrada: Entrada(pide: "tipos que golpean al enemigo (tirador, degollador, movilidad, trampa)",
                                                    factor: 20, tope: 80))],
        "Paragon_Rogue_03": [Regla(valor: 50, dobleSi: "enemigo afectado por control de masas")],
        "Paragon_Rogue_04": [si(60, "enemigo afectado por una trampa", .critico)],
        "Paragon_Rogue_05": [Regla(valor: 60, categoria: "Principal")],
        "Paragon_Rogue_06": [Regla(entrada: Entrada(pide: "«Bonus actual» que muestra el nodo en el juego (%)", tope: 60))],
        "Paragon_Rogue_07": [Regla(valor: 60, vulnerable: true)],
        "Paragon_Rogue_08": [Regla(info: "aumenta los bonos de puntos de combo")],
        "Paragon_Rogue_10": [si(60, "acabas de usar movilidad o subterfugio")],
        // Hechicero
        "Paragon_Sorc_01": [si(5, "habilidad de piromancia", .probCritico),
                            Regla(entrada: Entrada(pide: "«Bonus actual» que muestra el nodo en el juego (%)", tope: 70,
                                                   hoja: { 0.1 * ($0[.danoCritico] ?? 0) }))],
        "Paragon_Sorc_02": [Regla(valor: 60, vulnerable: true)],
        "Paragon_Sorc_03": [si(50, "8 golpes de electrocución en un segundo")],
        "Paragon_Sorc_04": [si(60, "evocación del mismo elemento recién lanzada")],
        "Paragon_Sorc_05": [si(90, "daño de quemadura")],
        "Paragon_Sorc_06": [si(60, "habilidad de escarcha"), si(15, "el enemigo está congelado o es un jefe")],
        "Paragon_Sorc_07": [si(45, "tienes cargas de energía crepitante")],
        "Paragon_Sorc_08": [si(60, "elemento de tus encantamientos, si son distintos"),
                            si(75, "elemento de tus encantamientos, si son iguales")],
        "Paragon_Sorc_10": [si(30, "quemadura, electrocución o hipotermia tras lanzar esa escuela")],
        // Espiritista
        "Paragon_Spirit_01": [si(70, "acabas de esquivar o bloquear"), si(20, "acabas de esquivar o bloquear", .velAtaque)],
        "Paragon_Spirit_02": [Regla(info: "da espinas, no multiplica tu golpe")],
        "Paragon_Spirit_03": [Regla(entrada: Entrada(pide: "barrera que tienes, en % de tu vida máxima"))],
        "Paragon_Spirit_04": [si(140, "daño de veneno tras curarte el 100 % de tu vida")],
        "Paragon_Spirit_05": [Regla(valor: 60, dobleSi: "enemigo afectado por control de masas")],
        "Paragon_Spirit_06": [Regla(entrada: Entrada(pide: "acumulaciones por desplazarte (máx. 20)", factor: 10, tope: 200))],
        "Paragon_Spirit_07": [Regla(entrada: Entrada(pide: "«Bonus actual» que muestra el nodo en el juego (%)", tope: 100,
                                                     hoja: { v in
                                                         let campos: [Campo] = [.fisico, .danoFuego, .danoRayos, .danoFrio, .danoVeneno, .danoSombra]
                                                         return 0.075 * campos.reduce(0) { $0 + (v[$1] ?? 0) }
                                                     }))],
        "Paragon_Spirit_08": [Regla(info: "sube rangos de habilidad y baja reutilizaciones")],
        "Paragon_Spirit_10": [si(100, "enjambres pestilentes o Tormentas de espíritus"), si(200, "plumas de tormenta")],
        // Brujo
        "Paragon_Warlock_01": [si(105, "7 demonios invocados en los últimos 20 s")],
        "Paragon_Warlock_02": [si(110, "demonología, acumulado al máximo")],
        "Paragon_Warlock_03": [Regla(condicion: "demonología en forma demoníaca",
                                     entrada: Entrada(pide: "puntos de Dominio que sueles tener", factor: 2)),
                               si(85, "habilidad de invocación fuera de forma demoníaca")],
        "Paragon_Warlock_04": [si(450, "fuego infernal contra enemigo saludable")],
        "Paragon_Warlock_05": [Regla(valor: 120, condicion: "abismo contra enemigo con control de masas", dobleElite: true)],
        "Paragon_Warlock_06": [si(75, "enemigo embrujado, vulnerable o debilitado")],
        "Paragon_Warlock_07": [si(90, "acabas de usar un sigilo")],
        "Paragon_Warlock_08": [si(100, "habilidad esotérica con arrollamiento")],
        "Paragon_Warlock_10": [si(80, "acabas de invocar gastando Dominio")],
    ]

    static func reglas(_ tablero: String) -> [Regla] { todas[tablero] ?? [] }

    /// Casillas de un tablero. La primera condición usa como clave el propio tablero (así se guardaba antes).
    static func casillas(_ tablero: String) -> [(clave: String, condicion: String)] {
        var textos: [String] = []
        for r in reglas(tablero) {
            for t in [r.condicion, r.dobleSi].compactMap({ $0 }) where !textos.contains(t) { textos.append(t) }
        }
        return textos.enumerated().map { (i, t) in (i == 0 ? tablero : "\(tablero)#\(i + 1)", t) }
    }

    /// Cifras que hay que escribir en un tablero (una casilla por cada cosa distinta que se pide).
    static func entradas(_ tablero: String) -> [(clave: String, pide: String)] {
        var textos: [String] = []
        for e in reglas(tablero).compactMap(\.entrada) where !textos.contains(e.pide) { textos.append(e.pide) }
        return textos.enumerated().map { (i, t) in ("\(tablero)#\(i)", t) }
    }

    static func efecto(tablero: String, nombre: String, d: DatosDano) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let glifo = "Nodo legendario · \(nombre)"
        func linea(_ texto: String, _ simbolo: String, _ motivo: String) {
            e.lineas.append(LineaGlifoDano(glifo: glifo, texto: texto, simbolo: simbolo, motivo: motivo))
        }
        let marcadas = d.legendariosCumplidos ?? []
        let pideMarcar = casillas(tablero)
        let pideCifra = entradas(tablero)
        func marcada(_ texto: String) -> Bool {
            pideMarcar.contains { $0.condicion == texto && marcadas.contains($0.clave) }
        }
        if reglas(tablero).isEmpty { linea("bono", "≡", "no se calcula") }
        for r in reglas(tablero) {
            if let i = r.info { linea("bono del nodo", "≡", "no se calcula: \(i)"); continue }
            var valor = r.valor
            var motivos: [String] = []
            var falta: String?
            if r.vulnerable {
                if d.vulnerable { motivos.append("el enemigo está vulnerable") }
                else { falta = "«El enemigo está vulnerable» está desactivado" }
            }
            if let c = r.categoria {
                if CatalogoHabilidades.buscar(d.habilidad.nombre)?.categoria == c { motivos.append("habilidad \(c.lowercased())") }
                else { falta = "«\(d.habilidad.nombre)» no es de la categoría \(c)" }
            }
            if let c = r.condicion {
                if marcada(c) { motivos.append("marcado: \(c)") }
                else { falta = "márcalo en Daño → En combate si: \(c)" }
            }
            if r.elite {
                if d.aplican.contains(.elite) { motivos.append("contra élites") }
                else { falta = "activa «Daño contra élites» en «Qué bonus cuentan»" }
            }
            if let en = r.entrada {
                let escrito = pideCifra.first { $0.pide == en.pide }.flatMap { d.bonosLegendarios?[$0.clave] }
                if let v = escrito {
                    valor = v * en.factor
                    motivos.append("con lo que has escrito")
                } else if let h = en.hoja {
                    valor = h(d.valores) * en.factor
                    motivos.append("estimado con tu hoja")
                } else {
                    valor = 0
                    falta = falta ?? "escribe en Daño → En combate: \(en.pide)"
                }
                if let t = en.tope { valor = min(valor, t) }
                valor = (max(valor, 0) * 10).rounded() / 10
            }
            if r.dobleElite, d.aplican.contains(.elite) { valor *= 2; motivos.append("doble contra élites") }
            if let c = r.dobleSi, marcada(c) { valor *= 2; motivos.append("doble: \(c)") }

            let cifra = valor > 0 ? "+\(formato(valor))" : "bono"
            let texto: String
            switch r.tipo {
            case .mult: texto = "\(cifra)%[x] de daño"
            case .critico: texto = "\(cifra)%[x] de daño crítico"
            case .probCritico: texto = "\(cifra) % de probabilidad de crítico"
            case .velAtaque: texto = "\(cifra) % de velocidad de ataque (solo DPS)"
            }
            if let f = falta { linea(texto, "✗", f); continue }
            linea(texto, "✓", motivos.isEmpty ? "sin condiciones" : motivos.joined(separator: " · "))
            guard valor > 0 else { continue }
            switch r.tipo {
            case .mult: e.mult.append(valor)
            case .critico: e.factorCritico *= 1 + valor / 100
            case .probCritico: e.probCritico += valor
            case .velAtaque: e.velAtaque += valor
            }
        }
        return e
    }
}

extension Datos {
    /// Tableros con su nodo legendario marcado.
    private var tablerosConLegendario: [(id: String, nombre: String)] {
        var vistos = Set<String>()
        return miParagon.tableros.indices.compactMap { i -> (id: String, nombre: String)? in
            guard let plano = planoActual(buildID: nil, indice: i),
                  plano.nodos.contains(where: { $0.tipo == .legendario && marcas(mios: true, buildID: nil, indice: i).contains($0.id) }),
                  vistos.insert(plano.id).inserted else { return nil }
            return (plano.id, ParagonES.tablero(plano.id)?.es ?? plano.nombre)
        }
    }

    /// Mis legendarios marcados que piden algo que hay que indicar a mano.
    var legendariosConCondicion: [(clave: String, titulo: String)] {
        tablerosConLegendario.flatMap { t in
            LegendariosClases.casillas(t.id).map { (clave: $0.clave, titulo: "\(t.nombre): \($0.condicion)") }
        }
    }

    /// Mis legendarios marcados que piden una cifra.
    var legendariosConEntrada: [(clave: String, titulo: String)] {
        tablerosConLegendario.flatMap { t in
            LegendariosClases.entradas(t.id).map { (clave: $0.clave, titulo: "\(t.nombre): \($0.pide)") }
        }
    }
}
