import Foundation

/// Lo que la mecánica de clase (favores, sacrificios, juramento, esquirla…) suma al daño.
/// Cifras de los textos de la app. Las estadísticas fijas (crítico, velocidad…) ya salen en la hoja
/// del juego y no se vuelven a sumar. El Bárbaro no pasa por aquí: tiene su Pericia con armas.
struct ReglaMecanica {
    enum Tipo { case mult, probCritico, danoCritico }
    let origen: String
    let valor: Double
    var tipo = Tipo.mult
    var condicion: String? = nil   // la marcas tú en «En combate»
    var vulnerable = false         // solo con «El enemigo está vulnerable»

    /// Las reglas de un mismo origen y condición comparten casilla.
    var clave: String { "mec:\(origen):\(condicion ?? "")" }
}

extension Datos {
    /// Reglas de lo que tienes elegido en la mecánica de tu clase.
    func reglasMecanica() -> [ReglaMecanica] {
        func elegido(_ hueco: String) -> String { Elecciones.leer(self, hueco) }
        var res: [ReglaMecanica] = []
        func si(_ origen: String, _ valor: Double, _ condicion: String, _ tipo: ReglaMecanica.Tipo = .mult) {
            res.append(ReglaMecanica(origen: origen, valor: valor, tipo: tipo, condicion: condicion))
        }
        switch clase {
        case .druida:
            let favores = ["Ciervo", "Águila", "Lobo", "Serpiente", "extra"].map { elegido($0) }
            if favores.contains("Piel espinosa") { si("Piel espinosa", 15, "te han atacado hace poco") }
            if favores.contains("Embate de obsidiana") { si("Embate de obsidiana", 20, "habilidad de tierra con Resolución reciente") }
            if favores.contains("Masoquista") { si("Masoquista", 10, "habilidad de cambio de forma con vesania") }
        case .nigromante:
            if elegido("Guerreros esqueléticos") == "Segadores#Sacrificio" {
                res.append(ReglaMecanica(origen: "Sacrificio de Segadores", valor: 15))
            }
            switch elegido("Magos esqueléticos") {
            case "Frío#Sacrificio":
                res.append(ReglaMecanica(origen: "Sacrificio de Magos de frío", valor: 20, vulnerable: true))
            case "Hueso#Sacrificio":
                si("Sacrificio de Magos de hueso", 20, "tienes una acumulación de sobrepoder")
            default: break
            }
        case .picaro:
            if elegido("eleccion") == "Vista interior" {
                si("Vista interior", 25, "la barra de Vista interior está llena", .probCritico)
                si("Vista interior", 25, "la barra de Vista interior está llena", .danoCritico)
            }
        case .espiritista:
            if [elegido("principal"), elegido("secundario")].contains("Jaguar") {
                si("Jaguar", 15, "Golpe de ritmo con 5 acumulaciones")
            }
        case .paladin:
            switch elegido("eleccion") {
            case "Juggernaut": si("Juggernaut", 100, "habilidad de juggernaut tras consumir Resolución")
            case "Judicante": si("Judicante", 80, "enemigo juzgado, al máximo")
            case "Discípulo": si("Discípulo", 100, "habilidad de discípulo en forma de Árbitro")
            default: break
            }
        case .brujo:
            let esquirla = elegido("esquirla")
            if esquirla.isEmpty { break }
            if esquirla == "Esquirla de mente maestra" { si(esquirla, 30, "habilidad de abismo en forma de sombra") }
            switch elegido(esquirla) {
            case "Fragmento sacrificial": si("Fragmento sacrificial", 20, "demonología con demonios inferiores activos")
            case "Fragmento de guardián": si("Fragmento de guardián", 30, "fuego infernal demonológico en forma demoníaca")
            case "Fragmento inconcebible": si("Fragmento inconcebible", 20, "habilidad que no es de relanzamiento de abismo")
            case "Fragmento blasfemo": si("Fragmento blasfemo", 35, "invocación de abismo contra embrujado")
            case "Fragmento calcinante": si("Fragmento calcinante", 30, "habilidad potenciada, volatilidad al máximo")
            case "Fragmento retorcido": si("Fragmento retorcido", 25, "fuego infernal consumiendo embrujo")
            default: break
            }
        default:
            break   // Hechicero: los encantamientos lanzan efectos, no multiplican tu golpe.
        }
        return res
    }

    func efectosMecanica() -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let d = danoParaEfectos
        for r in reglasMecanica() {
            let ok: Bool
            let motivo: String
            if r.vulnerable {
                ok = d.vulnerable
                motivo = ok ? "el enemigo está vulnerable" : "«El enemigo está vulnerable» está desactivado"
            } else if let c = r.condicion {
                ok = d.legendariosCumplidos?.contains(r.clave) == true
                motivo = ok ? "marcado en «En combate»: \(c)" : "márcalo en Daño → En combate si: \(c)"
            } else {
                ok = true
                motivo = "sin condiciones"
            }
            let texto: String
            switch r.tipo {
            case .mult:
                texto = "+\(formato(r.valor))%[x] de daño"
                if ok { e.mult.append(r.valor) }
            case .probCritico:
                texto = "+\(formato(r.valor)) % de probabilidad de crítico"
                if ok { e.probCritico += r.valor }
            case .danoCritico:
                texto = "+\(formato(r.valor)) % de daño crítico"
                if ok { e.danoCritico += r.valor }
            }
            e.lineas.append(LineaGlifoDano(glifo: r.origen, texto: texto, simbolo: ok ? "✓" : "✗", motivo: motivo))
        }
        return e
    }

    /// Casillas de la mecánica que hay que marcar a mano (una por origen).
    var mecanicaConCondicion: [(clave: String, titulo: String)] {
        var res: [(clave: String, titulo: String)] = []
        for r in reglasMecanica() {
            guard let c = r.condicion, !res.contains(where: { $0.clave == r.clave }) else { continue }
            res.append((r.clave, "\(r.origen): \(c)"))
        }
        return res
    }
}
