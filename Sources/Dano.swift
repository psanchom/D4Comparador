import Foundation

/// Cada dato de la hoja de estadísticas del personaje que usa el cálculo de daño.
/// El orden importa: al leer una captura se usa el primero cuya etiqueta coincide.
enum Campo: String, Codable, CaseIterable, Identifiable {
    case fuerza = "Fuerza"
    case armaContundente = "Daño base de arma contundente"
    case armaCortante = "Daño base de arma cortante"
    case armaDoble = "Daño base de doble empuñadura"
    case velArma = "Velocidad de arma"
    case velAtaque = "Bonus de velocidad de ataque (%)"
    case probCritico = "Prob. de golpe crítico (%)"
    case danoCritico = "Daño de golpe crítico (%)"
    case vulnerable = "Daño por vulnerabilidad (%)"
    case todo = "Todo el daño (%)"
    case fisico = "Daño físico (%)"
    case cercanos = "Daño contra enemigos cercanos (%)"
    case elite = "Daño contra élites (%)"
    case saludables = "Daño contra enemigos saludables (%)"
    case heridos = "Daño contra enemigos heridos (%)"
    case sangrado = "Daño contra enemigos con sangrado (%)"
    case estadoSaludable = "Daño en estado saludable (%)"
    case fortificado = "Daño con fortificación (%)"
    case vesania = "Daño mientras tienes vesanía (%)"
    case sobrepoder = "Daño de sobrepoder (%)"
    case probSobrepoder = "Prob. de sobrepoder (%)"
    // Solo informativos (se leen de la hoja, no entran en el cálculo de daño).
    case nivel = "Nivel"
    case inteligencia = "Inteligencia"
    case voluntad = "Voluntad"
    case destreza = "Destreza"
    case dureza = "Dureza"
    case armadura = "Armadura"
    case resFisica = "Resistencia física"
    case resFuego = "Resistencia al fuego"
    case resRayos = "Resistencia a los rayos"
    case resFrio = "Resistencia al frío"
    case resVeneno = "Resistencia al veneno"
    case resSombra = "Resistencia a la sombra"
    case danoFuego = "Daño con fuego (%)"
    case danoRayos = "Daño con rayos (%)"
    case danoFrio = "Daño con frío (%)"
    case danoSagrado = "Daño sagrado (%)"
    case danoVeneno = "Daño con veneno (%)"
    case danoSombra = "Daño con sombra (%)"
    case espinas = "Espinas"
    case vidaMaxima = "Vida máxima"
    case pociones = "Capacidad de pociones"
    case curacionRecibida = "Curación recibida (%)"
    case bonusFortificacion = "Bonus de fortificación (%)"
    case bonusBarrera = "Bonus de barrera (%)"
    case esquivar = "Prob. de esquivar (%)"
    case furiaMaxima = "Máximo de Furia"
    case reduccionCosteFuria = "Reducción de coste de Furia (%)"
    case regeneracionFuria = "Regeneración de furia"
    case generacionFuria = "Generación de furia (%)"
    case furiaAsesinato = "Furia por asesinato"
    case velMovimiento = "Velocidad de movimiento (%)"
    case reduccionReutilizacion = "Reducción de tiempo de reutilización (%)"
    case golpeSuerte = "Bonus de probabilidad de golpe de suerte (%)"
    case perdidaControl = "Reducción de pérdida de control (%)"
    case experiencia = "Bonus de experiencia (%)"
    case tamanoTolvanera = "Tamaño del efecto de Tolvanera (%)"
    case reduccionDanoJcJ = "Reducción de daño JcJ (%)"
    var id: String { rawValue }

    /// Etiqueta tal y como sale en el juego, en minúsculas y sin tildes.
    var etiqueta: String {
        switch self {
        case .fuerza: return #"^fuerza\b"#
        case .armaContundente: return #"dano base de arma contundente"#
        case .armaCortante: return #"dano base de arma cortante"#
        case .armaDoble: return #"dano base de armas? de doble"#
        case .velArma: return #"^velocidad de arma"#
        case .velAtaque: return #"bonus de velocidad de ataque"#
        case .probCritico: return #"^prob.*golpe critico"#
        case .danoCritico: return #"^dano de golpe critico"#
        case .vulnerable: return #"^dano por vulnerabilidad"#
        case .todo: return #"^todo el dano"#
        case .fisico: return #"^dano (?:de )?fisico"#
        case .cercanos: return #"^dano.*cercanos"#
        case .elite: return #"^dano.*elite"#
        case .saludables: return #"^dano.*contra.*saludable"#
        case .heridos: return #"^dano.*heridos"#
        case .sangrado: return #"^dano.*sangrado"#
        case .estadoSaludable: return #"^dano.*(?:estado saludable|mientras.*saludable)"#
        case .fortificado: return #"^dano.*fortificacion"#
        case .vesania: return #"^dano.*vesania"#
        case .sobrepoder: return #"^dano.*sobrepoder"#
        case .probSobrepoder: return #"^prob.*sobrepoder"#
        case .nivel: return #"^nivel$"#
        case .inteligencia: return #"^inteligencia$"#
        case .voluntad: return #"^voluntad$"#
        case .destreza: return #"^destreza$"#
        case .dureza: return #"^dureza$"#
        case .armadura: return #"^armadura$"#
        case .resFisica: return #"^resistencia fisica"#
        case .resFuego: return #"^resistencia al fuego"#
        case .resRayos: return #"^resistencia a los rayos"#
        case .resFrio: return #"^resistencia al frio"#
        case .resVeneno: return #"^resistencia al veneno"#
        case .resSombra: return #"^resistencia a la sombra"#
        case .danoFuego: return #"^dano con fuego"#
        case .danoRayos: return #"^dano con rayos"#
        case .danoFrio: return #"^dano con frio"#
        case .danoSagrado: return #"^dano sagrado"#
        case .danoVeneno: return #"^dano con veneno"#
        case .danoSombra: return #"^dano con sombra"#
        case .espinas: return #"^espinas"#
        case .vidaMaxima: return #"^vida maxima"#
        case .pociones: return #"^capacidad de pociones"#
        case .curacionRecibida: return #"^curacion recibida"#
        case .bonusFortificacion: return #"^bonus de fortificacion"#
        case .bonusBarrera: return #"^bonus de barrera"#
        case .esquivar: return #"^probabilidad de esquivar"#
        case .furiaMaxima: return #"^maximo de furia"#
        case .reduccionCosteFuria: return #"^reduccion de coste de furia"#
        case .regeneracionFuria: return #"^regeneracion de furia"#
        case .generacionFuria: return #"^generacion de furia"#
        case .furiaAsesinato: return #"^furia por asesinato"#
        case .velMovimiento: return #"^velocidad de movimiento"#
        case .reduccionReutilizacion: return #"^reduccion de tiempo de reutilizacion"#
        case .golpeSuerte: return #"^bonus de probabilidad de golpe de suerte"#
        case .perdidaControl: return #"^reduccion de perdida de control"#
        case .experiencia: return #"^bonus de experiencia"#
        case .tamanoTolvanera: return #"^tamano del efecto de tolvanera"#
        case .reduccionDanoJcJ: return #"^reduccion de dano"#
        }
    }

    var esArma: Bool { self == .armaContundente || self == .armaCortante || self == .armaDoble }

    /// Los que suman en el mismo grupo aditivo (se pueden activar o no según la situación).
    static let aditivos: [Campo] = [
        .vulnerable, .todo, .fisico, .cercanos, .elite, .saludables, .heridos, .sangrado,
        .estadoSaludable, .fortificado, .vesania, .sobrepoder,
    ]
    static let porDefecto: Set<Campo> = [.vulnerable, .todo, .fisico, .cercanos, .elite, .vesania]
    /// Daños elementales: en la fórmula de la guía son una zona multiplicativa propia (B3).
    static let elementales: [Campo] = [.danoFuego, .danoRayos, .danoFrio, .danoSagrado, .danoVeneno, .danoSombra]
}

struct Habilidad: Codable {
    var nombre = "Torbellino"
    var arma = Campo.armaCortante      // con qué tipo de arma pega
    var porcentaje = 0.0               // % de daño de arma por golpe (de la descripción de la habilidad)
    var rango = 0
    var golpesPorAtaque = 1.0
    var usaVelAtaque = false           // las habilidades canalizadas no suelen aprovecharla
    var elemento: Campo?               // elemento de la habilidad (zona B3 de la fórmula de la guía); nil = físico/ninguno
}

/// Modelo de fórmula de daño a utilizar.
enum ModeloDano: String, CaseIterable, Identifiable, Codable {
    case copilot = "Copilot (experimental)"
    case infinity = "InfinityBuilds (guía)"
    case clasica = "Clásica (antigua)"
    var id: String { rawValue }
}

struct DatosDano: Codable {
    var valores: [Campo: Double] = [:]
    var aplican: Set<Campo> = Campo.porDefecto
    var multiplicadores: [Double] = []   // [x]% que no salen en el equipo (aspectos, paragon, glifos…)
    var habilidad = Habilidad()
    var vulnerable = true                // el enemigo está vulnerable
    var porPuntoFuerza = 0.001           // 1 punto FUERZA = 0,1 % de daño de habilidad
    var criticoBase = 1.5
    var vulnerableBase = 1.2
    var golpeReal: Double?               // golpe que ves en el juego, para calibrar
    var factor: Double?                  // calibración: real / estimado
    var misHabilidades: [String: EstadoHabilidad]?   // puntos y uso de cada habilidad (Habilidades.swift)
    var mCrit: Double?                   // [x]% solo sobre el daño crítico (lo pone el cálculo de glifos)
    
    /// Modelo de fórmula de daño seleccionado (por defecto: InfinityBuilds guía)
    var modeloDano: ModeloDano = .infinity // selección por defecto: fórmula de la guía
    /// Almacenado para compatibilidad Codable con builds guardadas antiguas.
    /// Se usa para decodificar/encoding builds guardadas; `usaFormulaGuia` es la vista computada.
    var formulaGuia: Bool = false
    var sinGritos: Bool?        // true = calcular sin gritos ni Cólera activos
    var sinFuria: Bool?         // true = calcular sin llegar a 100 de furia
    var sinArrollamiento: Bool? // true = calcular sin cargas de arrollamiento
    var danoEnTiempo: Bool?     // true = el daño que se calcula es en el tiempo (sangrado…)
    var vesaniaCombate: Bool?   // clases sin Bárbaro: true = tiene vesania activa en combate (se marca en «En combate»)
    var legendariosCumplidos: [String]?   // condiciones marcadas en «En combate» (legendarios, glifos, mecánica y bonos de conjunto)
    var bonosLegendarios: [String: Double]?   // cifras escritas para los legendarios que no son fijos
    var automatico: Bool?       // nil = sí: completar solos los valores que falten en la hoja
    /// Verdadero si se usa la fórmula de la guía (InfinityBuilds), falso si la antigua.
    var usaFormulaGuia: Bool { modeloDano == .infinity }
    var usaAutomaticos: Bool { automatico ?? true }
    
    /// Rango total de Paragon (puntos totales desbloqueados). Se usa para calcular
    /// el bono de daño de habilidades como Torbellino: cada rango = 0,1 % de daño.
    var rangoParagon: Double = 0 {
        didSet { guardarEnValores() }
    }
    
    /// Porcentaje de daño total de Torbellino considerando: rango (puntos de Paragon),
    /// equipo, sello y dijes. Suma al `porcentaje` de la habilidad.
    var danoTorbellinoPct: Double {
        // 1. Daño base de la habilidad (% que ya viene descrito)
        let base = habilidad.porcentaje > 0 ? habilidad.porcentaje : 100
        
        // 2. Bono por rango de Paragon (1 rango = 0,1 % de daño de habilidad)
        let paragonBonus = rangoParagon * porPuntoFuerza * 100
        
        // 3. Bono de equipo (afijos [x]% de daño que no aparecen en el cálculo base)
        let equipoBonus = multiplicadores.reduce(0) { $0 + $1 }
        
        // 4. Bono de sello + dijes (se leen del texto o se calculan aparte)
        // Por defecto 0; se completará al importar los datos del sello/dije
        let selloBonus: Double = 0
        
        // Total: base + paragon + equipo + sello/dijes
        return base + paragonBonus + equipoBonus + selloBonus
    }
    
    private mutating func guardarEnValores() {
        // Mantener compatibilidad: el rango de Paragon se mapea a la clave .fuerza
        // para que los cálculos existentes no se rompan
        if rangoParagon > 0 {
            valores[.fuerza] = rangoParagon
        }
    }
}

struct CambioDano {
    var golpe: Double   // % de cambio
    var dps: Double
    var notas: [String]
}

enum Dano {
    /// Daño de un golpe. Es una estimación: sirve sobre todo para comparar (antes / después).
    static func golpe(_ d: DatosDano) -> Double {
        func v(_ c: Campo) -> Double { d.valores[c] ?? 0 }
        let arma = v(d.habilidad.arma)
        guard arma > 0 else { return 0 }
        let porc = d.habilidad.porcentaje > 0 ? d.habilidad.porcentaje : 100
        let fuerza = 1 + v(.fuerza) * d.porPuntoFuerza
        let prob = min(max(v(.probCritico) / 100, 0), 1)
        let csd = v(.danoCritico) / 100
        let cm = 1 + (d.mCrit ?? 0) / 100
        let mult = d.multiplicadores.reduce(1.0) { $0 * (1 + $1 / 100) }

        // Seleccionar fórmula según el modelo elegido
        switch d.modeloDano {
        case .infinity:
            // Fórmula de la guía de InfinityBuilds (Lord of Hatred):
            // arma × habilidad × atributo × A × B1 × B2 × B3 × D
            //   A  = 1 + suma de los % de daño (sin crítico, vulnerable ni elemental)
            //   B1 = 1 + daño crítico (solo en golpes críticos)       B2 = 1 + daño vulnerable (si el enemigo lo está)
            //   B3 = 1 + daño del elemento de la habilidad             D  = cada [x]% por separado, ×1,5 crítico, ×1,2 vulnerable
            var a = 0.0
            for c in Campo.aditivos where c != .vulnerable && d.aplican.contains(c) { a += v(c) / 100 }
            let b2 = (d.vulnerable && d.aplican.contains(.vulnerable)) ? 1 + v(.vulnerable) / 100 : 1
            let b3 = d.habilidad.elemento.map { 1 + v($0) / 100 } ?? 1
            let critico = (1 - prob) + prob * (1 + csd) * d.criticoBase * cm
            let vul = d.vulnerable ? d.vulnerableBase : 1
            return arma * porc / 100 * fuerza * (1 + a) * critico * b2 * b3 * mult * vul * (d.factor ?? 1)

        case .clasica:
            // Fórmula antigua: todo en un solo grupo aditivo
            var aditivo = 0.0
            for c in Campo.aditivos where d.aplican.contains(c) {
                if c == .vulnerable && !d.vulnerable { continue }
                aditivo += v(c) / 100
            }
            let esperado = (1 - prob) * (1 + aditivo) + prob * (1 + aditivo + csd) * d.criticoBase * cm
            let vul = d.vulnerable ? d.vulnerableBase : 1
            return arma * porc / 100 * fuerza * esperado * mult * vul * (d.factor ?? 1)

        case .copilot:
            // Fórmula experimental Copilot
            func v2(_ c: Campo) -> Double { d.valores[c] ?? 0 }
            let arma2 = v2(d.habilidad.arma)
            let habilidad2 = d.habilidad.porcentaje
            guard arma2.isFinite, habilidad2.isFinite, arma2 > 0, habilidad2 > 0 else { return 0 }
            let atributo = 1 + max(0, v2(.fuerza)) / 900
            let prob2 = min(1, max(0, v2(.probCritico) / 100))
            var aditivos = 0.0
            for campo in Campo.aditivos where d.aplican.contains(campo) {
                if campo == .vulnerable || campo == .sobrepoder { continue }
                aditivos += v2(campo) / 100
            }
            let critico2 = (1 - prob2) + prob2 * max(0, d.criticoBase) *
                (1 + max(0, v2(.danoCritico)) / 100) * (1 + max(0, d.mCrit ?? 0) / 100)
            let elemental = d.habilidad.elemento.map { 1 + v2($0) / 100 } ?? 1
            let extras = d.multiplicadores.reduce(1.0) { $0 * max(0, 1 + $1 / 100) }
            let resultado = arma2 * habilidad2 / 100 * atributo * max(0, 1 + aditivos) *
                critico2 * elemental * extras * max(0, d.factor ?? 1)
            return resultado.isFinite ? resultado : 0
        }
    }

    /// Ataques por segundo que puede tener un arma.
    static func velocidadValida(_ v: Double) -> Bool { v >= 0.1 && v <= 5 }

    static func dps(_ d: DatosDano) -> Double {
        let h = d.habilidad
        // Una velocidad imposible (p. ej. la Dureza leída en su casilla) no se usa.
        let leida = d.valores[.velArma] ?? 1
        let velArma = velocidadValida(leida) ? leida : 1
        let ataque = h.usaVelAtaque ? 1 + (d.valores[.velAtaque] ?? 0) / 100 : 1
        return golpe(d) * max(h.golpesPorAtaque, 0.0001) * velArma * ataque
    }

    /// Cuánto cambia el daño al cambiar `viejo` por `nuevo`. Solo cuenta lo que se puede traducir a números:
    /// fuerza, crítico, velocidad de ataque, multiplicadores [x] y el DPS del arma.
    static func cambio(_ d: DatosDano, viejo: Objeto?, nuevo: Objeto) -> CambioDano? {
        let base = golpe(d)
        guard base > 0 else { return nil }
        var x = d
        var factor = 1.0
        var notas: [String] = []
        for s in Stat.allCases {
            let a = viejo?.stats[s] ?? 0, b = nuevo.stats[s] ?? 0
            guard a != b else { continue }
            switch s {
            case .fuerza, .todasEstadisticas: x.valores[.fuerza, default: 0] += b - a
            case .danoTodo: x.valores[.todo, default: 0] += b - a
            case .danoVulnerable: x.valores[.vulnerable, default: 0] += b - a
            case .probCritico: x.valores[.probCritico, default: 0] += b - a
            case .danoCritico: x.valores[.danoCritico, default: 0] += b - a
            case .velAtaque: x.valores[.velAtaque, default: 0] += b - a
            case .multCritico, .multVulnerable, .multTodo, .multFisico:
                factor *= (1 + b / 100) / (1 + a / 100)
            default: continue
            }
        }
        let pa = viejo?.multPoder ?? 0, pb = nuevo.multPoder ?? 0
        if pa != pb { factor *= (1 + pb / 100) / (1 + pa / 100) }
        // Rangos que se ganan o se pierden al cambiar la pieza.
        if d.habilidad.rango > 0, let h = CatalogoHabilidades.buscar(d.habilidad.nombre) {
            let r = d.habilidad.rango
            let nuevoRango = max(1, r - (viejo.map { RangosEquipo.de($0, h) } ?? 0) + RangosEquipo.de(nuevo, h))
            if nuevoRango != r {
                factor *= EscaladoRango.multiplicador(nuevoRango) / EscaladoRango.multiplicador(r)
                notas.append("\(h.nombre): rango \(r) → \(nuevoRango)")
            }
        }
        if let a = viejo?.dps, let b = nuevo.dps, a > 0 {
            x.valores[x.habilidad.arma, default: 0] *= b / a
            notas.append("Arma: \(formato(a)) → \(formato(b)) de DPS")
        }
        notas.append("Aspectos y únicos solo cuentan si les has puesto su [x]% al editar la pieza; las gemas de multiplicador se suman solas.")
        let g = golpe(x) * factor
        let p = dps(x) * factor
        return CambioDano(golpe: (g / base - 1) * 100, dps: (p / dps(d) - 1) * 100, notas: notas)
    }

    static func porcentaje(_ v: Double) -> String {
        (v >= 0 ? "+" : "−") + formato((abs(v) * 10).rounded() / 10) + " %"
    }
}

// MARK: Lectura de la hoja de estadísticas

enum LectorPersonaje {
    private static func coincide(_ patron: String, _ s: String) -> Bool {
        s.range(of: patron, options: .regularExpression) != nil
    }

    /// Valor al final de la línea: «Prob. de golpe crítico 72,6 %».
    private static func finalDeLinea(_ n: String) -> Double? {
        Lector.numeros(#"([0-9][0-9.,]*)\s*%?\s*$"#, en: n).first
    }

    private static func soloNumero(_ n: String) -> Double? {
        guard coincide(#"^\s*[0-9][0-9.,]*\s*%?\s*$"#, n) else { return nil }
        return finalDeLinea(n)
    }

    /// Si la etiqueta y el número salen en cajas distintas, se busca el número a su derecha y a su altura.
    private static func vecino(de l: Linea, en lineas: [Linea]) -> Double? {
        var mejor: (Double, Double)?   // (distancia, valor)
        for o in lineas where o.caja.minX > l.caja.minX {
            guard let v = soloNumero(Lector.normaliza(o.texto)) else { continue }
            let alto = max(l.caja.height, o.caja.height)
            guard abs(o.caja.midY - l.caja.midY) < alto * 0.9 else { continue }
            let dist = Double(o.caja.minX - l.caja.maxX)
            if mejor == nil || dist < mejor!.0 { mejor = (dist, v) }
        }
        return mejor?.1
    }

    /// Lee la hoja por filas: el número va a la derecha y la etiqueta (que puede partirse en dos líneas) a su izquierda y a su altura.
    static func leer(_ lineas: [Linea]) -> [Campo: Double] {
        var res: [Campo: Double] = [:]
        let numeros = lineas.filter { soloNumero(Lector.normaliza($0.texto).trimmingCharacters(in: .whitespaces)) != nil }
        func mismaFila(_ a: Linea, _ b: Linea) -> Bool {
            abs(a.caja.midY - b.caja.midY) < max(a.caja.height, b.caja.height) * 1.3
        }
        // De izquierda a derecha: si una etiqueta ya tiene número, no la pisa otro panel de la foto.
        for v in numeros.sorted(by: { $0.caja.minX < $1.caja.minX }) {
            let nv = Lector.normaliza(v.texto).trimmingCharacters(in: .whitespaces)
            guard let valor = soloNumero(nv) else { continue }
            let etiquetas = lineas.filter { o in
                o.caja.maxX <= v.caja.minX + 0.01 && soloNumero(Lector.normaliza(o.texto)) == nil && mismaFila(o, v)
                    // Si entre la etiqueta y este número hay otro número, este es de otra columna (el panel de la derecha).
                    && !numeros.contains { n in
                        n.caja.minX >= o.caja.maxX - 0.01 && n.caja.maxX <= v.caja.minX + 0.01 && mismaFila(o, n)
                    }
            }.sorted { $0.caja.midY > $1.caja.midY }
            guard !etiquetas.isEmpty else { continue }
            let texto = Lector.normaliza(etiquetas.map(\.texto).joined(separator: " ")).trimmingCharacters(in: .whitespaces)
            if let c = Campo.allCases.first(where: { coincide($0.etiqueta, texto) }), res[c] == nil { res[c] = valor }
        }
        // Respaldo: etiqueta y número en la misma línea de texto.
        for l in lineas {
            let n = Lector.normaliza(l.texto).trimmingCharacters(in: .whitespaces)
            guard let c = Campo.allCases.first(where: { coincide($0.etiqueta, n) }) else { continue }
            if let v = finalDeLinea(n), !coincide(#"^[^0-9]*$"#, n) {
                if res[c] == nil { res[c] = v }
            } else if let v = vecino(de: l, en: lineas) {
                if res[c] == nil { res[c] = v }
            }
        }
        if let v = res[.velArma], !Dano.velocidadValida(v) { res[.velArma] = nil }
        return res
    }
}

// MARK: Lectura de la habilidad (foto o web)

struct Candidato: Identifiable {
    let id = UUID()
    let valor: Double
    let texto: String
}

enum LectorHabilidad {
    /// «62,5 % de daño» (español) o «62.5% damage» (inglés).
    static func numero(_ s: String, espanol: Bool) -> Double? {
        var t = s.trimmingCharacters(in: .whitespaces)
        if espanol {
            t = t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else {
            t = t.replacingOccurrences(of: ",", with: "")
        }
        return Double(t)
    }

    static func candidatas(_ texto: String, espanol: Bool, nombre: String = "") -> [Candidato] {
        let plano = texto.replacingOccurrences(of: "\n", with: " ")
        guard let re = try? NSRegularExpression(
            pattern: #"([0-9][0-9.,]*)\s*%\s*(?:of\s+)?(?:weapon\s+)?(?:de\s+)?(?:da[nñ]o|damage)"#,
            options: [.caseInsensitive]) else { return [] }
        let ns = plano as NSString
        var todos: [Candidato] = []
        for m in re.matches(in: plano, range: NSRange(location: 0, length: ns.length)) {
            guard let v = numero(ns.substring(with: m.range(at: 1)), espanol: espanol) else { continue }
            let ini = max(0, m.range.location - 70)
            let fin = min(ns.length, m.range.location + m.range.length + 70)
            let trozo = ns.substring(with: NSRange(location: ini, length: fin - ini))
            todos.append(Candidato(valor: v, texto: trozo))
        }
        let clave = Lector.normaliza(nombre)
        let propios = todos.filter {
            let t = Lector.normaliza($0.texto)
            return (!clave.isEmpty && t.contains(clave)) || t.contains("whirlwind") || t.contains("torbellino")
        }
        return Array((propios.isEmpty ? todos : propios).prefix(15))
    }

    static func rango(_ texto: String) -> Int? {
        let n = Lector.normaliza(texto)
        return Lector.numeros(#"(?:rango|rank)\s*([0-9]+)"#, en: n).first.map { Int($0) }
    }
}

extension DatosDano {
    /// Las copias y los datos guardados por versiones anteriores no traen todos los campos (p. ej. `rangoParagon`):
    /// lo que falte toma su valor por defecto. Al estar en una extensión, `DatosDano()` sigue funcionando.
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func leer<T: Decodable>(_ clave: CodingKeys, _ destino: inout T) throws {
            if let v = try c.decodeIfPresent(T.self, forKey: clave) { destino = v }
        }
        // Va primero: su `didSet` puede tocar `valores`, y lo guardado en `valores` debe mandar.
        try leer(.rangoParagon, &rangoParagon)
        try leer(.valores, &valores)
        try leer(.aplican, &aplican)
        try leer(.multiplicadores, &multiplicadores)
        try leer(.habilidad, &habilidad)
        try leer(.vulnerable, &vulnerable)
        try leer(.porPuntoFuerza, &porPuntoFuerza)
        try leer(.criticoBase, &criticoBase)
        try leer(.vulnerableBase, &vulnerableBase)
        try leer(.golpeReal, &golpeReal)
        try leer(.factor, &factor)
        try leer(.misHabilidades, &misHabilidades)
        try leer(.mCrit, &mCrit)
        // Compatibilidad: builds nuevas traen `modeloDano`; las antiguas `formulaGuia` (Bool).
        // Si hay `modeloDano`, manda; si no, se deduce a partir de `formulaGuia`.
        if let m = try? c.decodeIfPresent(ModeloDano.self, forKey: .modeloDano) {
            self.modeloDano = m
        } else if let fg = try? c.decodeIfPresent(Bool.self, forKey: .formulaGuia) {
            self.modeloDano = fg ? .infinity : .clasica
        }
        self.formulaGuia = self.modeloDano == .infinity
        try leer(.sinGritos, &sinGritos)
        try leer(.sinFuria, &sinFuria)
        try leer(.sinArrollamiento, &sinArrollamiento)
        try leer(.danoEnTiempo, &danoEnTiempo)
        try leer(.vesaniaCombate, &vesaniaCombate)
        try leer(.automatico, &automatico)
        try leer(.legendariosCumplidos, &legendariosCumplidos)
        try leer(.bonosLegendarios, &bonosLegendarios)
    }
}
