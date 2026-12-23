import SwiftUI

/// Tipos de casilla de un tablero de Paragon.
enum TipoNodo: String {
    case normal = "n", magico = "m", raro = "r", legendario = "l"
    case puerta = "g", hueco = "s", inicio = "e", otro = "x"

    var nombre: String {
        switch self {
        case .normal: return "Normal"
        case .magico: return "Mágico"
        case .raro: return "Raro"
        case .legendario: return "Legendario"
        case .puerta: return "Puerta"
        case .hueco: return "Hueco de glifo"
        case .inicio: return "Inicio"
        case .otro: return "Otro"
        }
    }
    var color: Color {
        switch self {
        case .normal: return Color(white: 0.62)
        case .magico: return Color(red: 0.30, green: 0.50, blue: 1.0)
        case .raro: return Color(red: 0.95, green: 0.85, blue: 0.30)
        case .legendario: return Color(red: 1.0, green: 0.50, blue: 0.10)
        case .puerta: return Color(white: 0.92)
        case .hueco: return Color(red: 0.75, green: 0.35, blue: 0.95)
        case .inicio: return Color.white
        case .otro: return Color.red
        }
    }
}

struct NodoPlano: Identifiable {
    let id: Int          // posición 0..440 en la cuadrícula
    let tipo: TipoNodo
    let stat: String     // f fuerza, d destreza, i inteligencia, v voluntad
    let nombre: String   // nombre en inglés (solo mágicos, raros y legendarios)
    let ancho: Int
    var efectos: [String: Double] = [:]   // bonos del nodo (claves: Str, Dex, Int, Will, todo, vuln, elite, near, crit, fort, vel…)
    var fila: Int { id / ancho }
    var col: Int { id % ancho }

    var statNombre: String {
        switch stat {
        case "f": return "Fuerza"
        case "d": return "Destreza"
        case "i": return "Inteligencia"
        case "v": return "Voluntad"
        default: return ""
        }
    }
    var statColor: Color {
        switch stat {
        case "f": return Color(red: 0.85, green: 0.45, blue: 0.40)
        case "d": return Color(red: 0.50, green: 0.80, blue: 0.50)
        case "i": return Color(red: 0.45, green: 0.65, blue: 0.90)
        case "v": return Color(red: 0.75, green: 0.55, blue: 0.90)
        default: return Color(white: 0.62)
        }
    }
}

struct PlanoTablero: Identifiable {
    let id: String
    let en: String
    let es: String
    let ancho: Int
    let nodos: [NodoPlano]
    let porIndice: [Int: NodoPlano]

    var nombre: String { es.isEmpty ? en : es }
    /// El tablero inicial de cada clase se llama «Start» en los datos del juego.
    var esInicial: Bool { en == "Start" }

    /// Nombre en español de un nodo: el de la guía (raros y legendario) o, si no, la tabla de traducciones.
    func nombreEs(_ n: NodoPlano) -> String {
        if n.tipo == .legendario, let l = GuiaNodos.legendario(id) { return l.nombre }
        if let i = GuiaNodos.raro(id, n.nombre) { return i.es }
        let mio = Traductor.es(n.nombre)        // tu corrección («Recordar») manda
        if mio != n.nombre { return mio }
        return DatosES.nodoNombre(n.nombre) ?? ParagonES.nodo(id, n.id)?.es ?? mio
    }

    func cuenta(_ marcados: Set<Int>) -> [TipoNodo: Int] {
        var r: [TipoNodo: Int] = [:]
        for i in marcados { if let n = porIndice[i] { r[n.tipo, default: 0] += 1 } }
        return r
    }
}

/// Planos reales de los tableros de cada clase (datos del juego, ver Herramientas/extraer_tableros.py).
enum Planos {
    private static var memoria: [Clase: [PlanoTablero]] = [:]

    /// Tableros de una clase; el primero es el inicial.
    static func de(_ clase: Clase) -> [PlanoTablero] {
        if let hecho = memoria[clase] { return hecho }
        let lista = cargar(clase.tablerosJSON)
        memoria[clase] = lista
        return lista
    }

    /// Los de todas las clases (el Bárbaro primero). Solo para buscar por identificador, que no se repite entre clases.
    private static var todasLasClases: [PlanoTablero] { Clase.allCases.flatMap { de($0) } }

    /// La clase a la que pertenece un tablero (los identificadores no se repiten entre clases).
    static func clase(del id: String) -> Clase? {
        Clase.allCases.first { de($0).contains { $0.id == id } }
    }

    private static func cargar(_ json: String) -> [PlanoTablero] {
        guard let datos = json.data(using: .utf8),
              let raiz = (try? JSONSerialization.jsonObject(with: datos)) as? [String: Any],
              let lista = raiz["tableros"] as? [[String: Any]] else { return [] }
        return lista.compactMap { t -> PlanoTablero? in
            guard let id = t["id"] as? String, let en = t["en"] as? String,
                  let n = t["n"] as? [[Any]] else { return nil }
            var es = t["es"] as? String ?? ""
            if es.isEmpty { es = ParagonES.tablero(id)?.es ?? "" }
            let ancho = t["w"] as? Int ?? 21
            let nodos = n.compactMap { a -> NodoPlano? in
                guard a.count >= 4, let i = a[0] as? Int, let tp = a[1] as? String else { return nil }
                return NodoPlano(id: i, tipo: TipoNodo(rawValue: tp) ?? .otro,
                                 stat: a[2] as? String ?? "", nombre: a[3] as? String ?? "", ancho: ancho,
                                 efectos: (a.count > 4 ? a[4] as? [String: Double] : nil) ?? [:])
            }
            var mapa: [Int: NodoPlano] = [:]
            for x in nodos { mapa[x.id] = x }
            return PlanoTablero(id: id, en: en, es: es, ancho: ancho, nodos: nodos, porIndice: mapa)
        }
    }

    static func porID(_ id: String) -> PlanoTablero? { todasLasClases.first { $0.id == id } }

    /// Busca el plano por el nombre del tablero (en inglés o en español). Con `clase` solo entre los de esa clase;
    /// sin ella, entre los de todas (el inicial sería el del Bárbaro: mejor pasar siempre la clase).
    static func buscar(_ nombre: String, clase: Clase? = nil) -> PlanoTablero? {
        let k = Comparador.clave(nombre)
        if k.isEmpty { return nil }
        let lista = clase.map { de($0) } ?? todasLasClases
        let inicio = ["startingboard", "start", "tableroinicial", "tablerodeinicio", "iniciar", "inicio"]
        if inicio.contains(k) { return lista.first }
        for p in lista {
            if Comparador.clave(p.en) == k { return p }
            if !p.es.isEmpty && Comparador.clave(p.es) == k { return p }
            if Comparador.clave(Traductor.es(p.en)) == k { return p }
        }
        // «Warbringer (Wrath)»: se prueba con lo que va antes del paréntesis.
        if let antes = nombre.components(separatedBy: "(").first, antes != nombre { return buscar(antes, clase: clase) }
        return nil
    }
}

// MARK: Marcas guardadas en los tableros

extension Datos {
    func tableroDeBuild(_ id: UUID?, _ i: Int) -> Tablero? {
        guard let id, let b = builds.first(where: { $0.id == id }) else { return nil }
        return b.paragon?.tableros[safe: i]
    }

    func planoActual(buildID: UUID?, indice: Int) -> PlanoTablero? {
        let t = tableroDeBuild(buildID, indice)
        let m = miParagon.tableros[safe: indice]
        if let id = t?.planoID ?? m?.planoID, let p = Planos.porID(id) { return p }
        if let n = t?.nombre, let p = Planos.buscar(n, clase: claseDe(id: buildID)) { return p }
        if let n = m?.nombre, let p = Planos.buscar(n, clase: clase) { return p }
        return nil
    }

    func marcas(mios: Bool, buildID: UUID?, indice: Int) -> Set<Int> {
        mios ? (miParagon.tableros[safe: indice]?.activos ?? []) : (tableroDeBuild(buildID, indice)?.activos ?? [])
    }

    /// Cambia las marcas de una capa. El plano se guarda en las dos para que coincidan.
    func modificarMarcas(mios: Bool, buildID: UUID?, indice: Int, plano: String, _ cambio: (inout Set<Int>) -> Void) {
        if mios {
            asegurarTableros(indice + 1)
            var t = miParagon.tableros[indice]
            var s = t.activos
            cambio(&s)
            t.activos = s
            t.planoID = plano
            miParagon.tableros[indice] = t
        } else {
            guard let id = buildID, let bi = builds.firstIndex(where: { $0.id == id }),
                  var t = builds[bi].paragon?.tableros[safe: indice] else { return }
            var s = t.activos
            cambio(&s)
            t.activos = s
            t.planoID = plano
            builds[bi].paragon?.tableros[indice] = t
        }
    }

    func fijarPlano(_ plano: String, buildID: UUID?, indice: Int) {
        asegurarTableros(indice + 1)
        miParagon.tableros[indice].planoID = plano
        if let id = buildID, let bi = builds.firstIndex(where: { $0.id == id }),
           builds[bi].paragon?.tableros.indices.contains(indice) == true {
            builds[bi].paragon?.tableros[indice].planoID = plano
        }
    }
}


extension Datos {
    /// Atributo que suma uno de mis tableros: el que escribiste o, si no, el calculado con los nodos marcados.
    func atributoMio(_ i: Int, _ a: Atributo) -> Double? {
        guard let t = miParagon.tableros[safe: i] else { return nil }
        if let v = t[keyPath: a.ruta] { return Double(v) }
        guard !(t.activosLista ?? []).isEmpty, let plano = planoActual(buildID: nil, indice: i) else { return nil }
        let clave = ["Fuerza": "Str", "Destreza": "Dex", "Inteligencia": "Int", "Voluntad": "Will"][a.id] ?? a.id
        return ParagonCalculo.total(plano: plano, activos: marcas(mios: true, buildID: nil, indice: i), tablero: t)[clave]
    }
}
