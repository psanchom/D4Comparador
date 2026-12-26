import Foundation

/// Los datos de juego de Maxroll (`data.min.json` y `data.enus.json`): afijos, objetos, habilidades,
/// tableros y glifos. Se descargan una sola vez y se guardan en la caché del dispositivo; no van
/// dentro de la app (pesan unos 13 MB). Si no hay red o aún no están, los importadores siguen
/// adelante con lo que traiga la página y avisan de lo que no han podido resolver.
enum CatalogoMaxroll {
    static let urlMin = "https://assets-ng.maxroll.gg/d4-tools/game/data.min.json"
    static let urlEnus = "https://assets-ng.maxroll.gg/d4-tools/game/data.enus.json"
    /// Traducciones oficiales de Maxroll (`data.eses.json`). Es opcional: si no está, se usa el inglés.
    static let urlEses = "https://assets-ng.maxroll.gg/d4-tools/game/data.eses.json"

    private(set) static var min: [String: Any] = [:]
    private(set) static var enus: [String: Any] = [:]
    private(set) static var eses: [String: Any] = [:]
    private(set) static var listo = false

    private static var tarea: Task<Void, Never>?
    private static var tareaEses: Task<Void, Never>?
    private static var esesDescargado = false
    private static var esesLeido = false
    private static var indiceNid: [Int: String]?
    private static var indiceHabilidad: [Int: String]?
    private static var etiquetas: [Int32: String]?
    private static var glifosPorClase: [String: [String: String]] = [:]

    /// Las webs piden navegador de escritorio; sin eso contestan 403.
    static let agente = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 "
        + "(KHTML, like Gecko) Version/17.0 Safari/605.1.15"

    /// Descarga (o lee de la caché) los dos catálogos. Devuelve si están disponibles.
    static func cargar(force: Bool = false) async -> Bool {
        if listo && !force { return true }
        if let pendiente = tarea {
            await pendiente.value
            return listo
        }
        let nueva = Task<Void, Never> {
            if !force, let m = leer("maxroll_data.min.json"), let e = leer("maxroll_data.enus.json") {
                min = m; enus = e; listo = true
                return
            }
            guard let m = await bajar(urlMin, "maxroll_data.min.json"),
                  let e = await bajar(urlEnus, "maxroll_data.enus.json") else { return }
            min = m; enus = e; listo = true
            indiceNid = nil; indiceHabilidad = nil; etiquetas = nil
        }
        tarea = nueva
        await nueva.value
        tarea = nil   // para que una recarga forzada vuelva a descargar
        return listo
    }

    /// Descarga (o lee de la caché) el catálogo en español de Maxroll. Es opcional: si no está
    /// disponible, las lecturas en español devuelven nil y el importador sigue con el inglés.
    static func cargarEses() async {
        if esesDescargado { return }
        if let pendiente = tareaEses {
            await pendiente.value
            return
        }
        let nueva = Task<Void, Never> {
            if let s = leer("maxroll_data.eses.json") {
                eses = s
            } else if let s = await bajar(urlEses, "maxroll_data.eses.json") {
                eses = s
            }
            esesDescargado = true
        }
        tareaEses = nueva
        await nueva.value
    }

    /// El catálogo en español que haya en la caché (sin red); se lee una sola vez.
    private static func es() -> [String: Any] {
        if !esesLeido {
            esesLeido = true
            eses = leer("maxroll_data.eses.json") ?? [:]
        }
        return eses
    }

    // MARK: - Lecturas

    static func objeto(_ d: [String: Any]?, _ k: String) -> [String: Any]? { d?[k] as? [String: Any] }
    static func cadena(_ d: [String: Any]?, _ k: String) -> String? { d?[k] as? String }
    static func entero(_ d: [String: Any]?, _ k: String) -> Int? {
        if let i = d?[k] as? Int { return i }
        return (d?[k] as? NSNumber)?.intValue
    }
    static func decimal(_ d: [String: Any]?, _ k: String) -> Double? {
        if let d2 = d?[k] as? Double { return d2 }
        return (d?[k] as? NSNumber)?.doubleValue
    }
    static func lista(_ d: [String: Any]?, _ k: String) -> [Any]? { d?[k] as? [Any] }
    static func tabla(_ d: [String: Any]?, _ k: String) -> [String: Any]? { d?[k] as? [String: Any] }

    /// `data.min.json["affixes"]` es clave → afijo; aquí se busca por su `nid` numérico.
    static func claveDeNid(_ nid: Int) -> String? {
        if let i = indiceNid { return i[nid] }
        var r: [Int: String] = [:]
        for (k, v) in tabla(min, "affixes") ?? [:] {
            if let o = v as? [String: Any], let id = (o["id"] as? NSNumber)?.intValue { r[id] = k }
        }
        indiceNid = r
        return r[nid]
    }

    /// Clave de una habilidad a partir de su id numérico («Barbarian_Whirlwind»).
    static func claveDeHabilidad(id: Int) -> String? {
        if indiceHabilidad == nil {
            var r: [Int: String] = [:]
            for (k, v) in tabla(min, "skills") ?? [:] {
                if let o = v as? [String: Any], let n = (o["id"] as? NSNumber)?.intValue { r[n] = k }
            }
            indiceHabilidad = r
        }
        return indiceHabilidad?[id]
    }

    /// Nombre en inglés de una habilidad a partir de su id numérico.
    static func habilidadEN(id: Int) -> String? {
        guard let k = claveDeHabilidad(id: id) else { return nil }
        return habilidadEN(clave: k)
    }

    /// Nombre en inglés de una habilidad por su clave.
    static func habilidadEN(clave: String) -> String? {
        guard !clave.isEmpty else { return nil }
        if let v = tabla(tabla(enus, "skills"), clave), let s = v["name"] as? String, !s.isEmpty { return s }
        if let v = tabla(tabla(min, "skills"), clave), let s = v["name"] as? String, !s.isEmpty { return s }
        return nil
    }

    /// Nombre en español de una habilidad por su clave; nil si el catálogo ES no la trae.
    static func habilidadES(clave: String) -> String? {
        guard !clave.isEmpty else { return nil }
        guard let v = tabla(tabla(es(), "skills"), clave),
              let s = v["name"] as? String, !s.isEmpty else { return nil }
        return s
    }

    /// Nombre en español de una habilidad por su id numérico (paramType 5 de un afijo).
    static func habilidadES(id: Int) -> String? {
        guard let k = claveDeHabilidad(id: id) else { return nil }
        return habilidadES(clave: k)
    }

    /// Nombre en español de un mercenario («MercenaryClass_BountyHunter» → «Subo»).
    static func mercenarioES(_ id: String) -> String? {
        guard let v = tabla(tabla(es(), "mercenaries"), id),
              let s = v["name"] as? String, !s.isEmpty else { return nil }
        return ImportadorOPGG.limpiar(s)
    }

    // MARK: - Catálogo en español

    /// Plantilla (descripción) de un atributo, en español si lo trae el catálogo de Maxroll.
    static func plantilla(atributo nombre: String) -> String? {
        guard !nombre.isEmpty else { return nil }
        // Intenta obtener la plantilla del catálogo ES (data.eses.json)
        if let descTabla = tabla(tabla(es(), "attributeDescriptions"), nombre),
           let s = descTabla.first(where: { $0.value is String })?.value as? String, !s.isEmpty {
            return s
        }
        // Fallback al catálogo ENUS
        if let descTabla = tabla(tabla(enus, "attributeDescriptions"), nombre),
           let s = descTabla.first(where: { $0.value is String })?.value as? String, !s.isEmpty {
            return s
        }
        return nil
    }

    /// Texto de un afijo por su clave, en español si lo trae el catálogo de Maxroll.
    static func descDeAfijo(_ clave: String) -> String? {
        guard !clave.isEmpty else { return nil }
        for origen in [es(), enus, min] {
            if let v = tabla(origen, "affixes"), let a = v[clave] as? [String: Any],
               let d = a["desc"] as? String, !d.isEmpty { return d }
        }
        return nil
    }

    /// Nombre de un objeto en español (sin las marcas de género); si no está, el inglés.
    static func nombreItemES(_ id: String) -> String? {
        if let v = tabla(tabla(es(), "items"), id), let s = v["name"] as? String, !s.isEmpty {
            return ImportadorOPGG.limpiar(s)
        }
        return nombreItemEN(id)
    }

    /// Nombre de un objeto en inglés.
    static func nombreItemEN(_ id: String) -> String? {
        guard !id.isEmpty else { return nil }
        for origen in [enus, min] {
            if let v = tabla(origen, "items"), let s = v["name"] as? String, !s.isEmpty { return s }
        }
        return nil
    }

    /// Texto de una tabla de parámetros del juego (damageType, resourceType…) en español si existe.
    static func textoUI(_ tablaUI: String, _ clave: Int) -> String? {
        let k = String(clave)
        for origen in [es(), enus, min] {
            if let t = tabla(origen, "uiStrings"), let sub = t[tablaUI] as? [String: Any],
               let s = sub[k] as? String, !s.isEmpty { return s }
        }
        return nil
    }

    /// Nombre de un requisito de objeto (paramType 24), en español si existe.
    static func requisito(_ id: Int) -> String? {
        let k = String(id)
        for origen in [es(), enus, min] {
            if let t = tabla(origen, "itemRequirements"), let sub = t[k] as? [String: Any],
               let s = sub["name"] as? String, !s.isEmpty { return s }
        }
        return nil
    }

    /// Hash djb2 (el que usa Maxroll) de una cadena en minúsculas.
    static func djb2(_ s: String) -> Int32 {
        var h: UInt32 = 0
        for u in s.unicodeScalars { h = h &* 33 &+ u.value }
        return Int32(bitPattern: h)
    }

    /// Nombre de una etiqueta de habilidad a partir de su hash (paramType 33).
    static func etiqueta(_ hash: Int32) -> String? {
        if let t = etiquetas { return t[hash] }
        var r: [Int32: String] = [:]
        for origen in [es(), enus, min] {
            if let tags = tabla(origen, "skillTags") {
                for (k, v) in tags {
                    let h = djb2(k.lowercased())
                    if r[h] != nil { continue }
                    if let o = v as? [String: Any], let n = o["name"] as? String, !n.isEmpty { r[h] = n }
                    else if let s = v as? String, !s.isEmpty { r[h] = s }
                }
            }
            if let cats = tabla(origen, "skillCategories") {
                for (_, v) in cats {
                    for x in (v as? [Any] ?? []) {
                        guard let s = x as? String, !s.isEmpty else { continue }
                        let h = djb2(s.lowercased())
                        if r[h] == nil { r[h] = s }
                    }
                }
            }
        }
        etiquetas = r
        return r[hash]
    }

    /// Nombre en inglés de un glifo (id «Rare_Str_Generic» → «Exploit»).
    static func glifoEN(_ id: String) -> String? {
        cadena(objeto(tabla(enus, "paragonGlyphs"), id), "name")
    }

    /// Nombre en español de un glifo conociendo su nombre en inglés (D4Builds lo da en inglés).
    static func glifoES(_ nombreEN: String, clase: Clase) -> String? {
        var mapa = glifosPorClase[clase.rawValue] ?? [:]
        if mapa.isEmpty {
            for g in ParagonES.glifos(de: clase) {
                if let en = glifoEN(g.id) { mapa[Comparador.clave(en)] = g.es }
            }
            glifosPorClase[clase.rawValue] = mapa
        }
        return mapa[Comparador.clave(nombreEN)]
    }

    /// Nombre en español de un glifo conociendo su id (lo trae Maxroll).
    static func glifoES(id: String, clase: Clase) -> String? {
        if let g = ParagonES.glifos(de: clase).first(where: { $0.id == id }) { return g.es }
        return glifoEN(id).flatMap { glifoES($0, clase: clase) }
    }

    /// Nombre del recurso primario (Mana, Furia, Espíritu…) a partir del índice que usa Maxroll.
    static func recurso(_ tipo: Int) -> String? {
        let t = tabla(tabla(enus, "uiStrings"), "resourceType") ?? [:]
        return t[String(tipo)] as? String
    }

    // MARK: - Descarga y caché

    private static func ruta(_ nombre: String) -> URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent(nombre)
    }

    private static func leer(_ nombre: String) -> [String: Any]? {
        guard let d = try? Data(contentsOf: ruta(nombre)),
              let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return nil }
        return o
    }

    private static func bajar(_ direccion: String, _ nombre: String) async -> [String: Any]? {
        guard let u = URL(string: direccion) else { return nil }
        var p = URLRequest(url: u)
        p.setValue(agente, forHTTPHeaderField: "User-Agent")
        p.timeoutInterval = 90
        guard let (d, resp) = try? await URLSession.shared.data(for: p),
              let httpResp = resp as? HTTPURLResponse,
              httpResp.statusCode < 300,
              let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return nil }
        try? d.write(to: ruta(nombre), options: .atomic)
        return o
    }

    /// Petición sencilla a una URL de texto (HTML o JSON) con navegador de escritorio.
    static func texto(_ direccion: String, timeout: TimeInterval = 45) async -> String? {
        guard let u = URL(string: direccion) else { return nil }
        var p = URLRequest(url: u)
        p.setValue(agente, forHTTPHeaderField: "User-Agent")
        p.timeoutInterval = timeout
        guard let (d, resp) = try? await URLSession.shared.data(for: p),
              let httpResp = resp as? HTTPURLResponse,
              httpResp.statusCode < 300 else { return nil }
        return String(data: d, encoding: .utf8) ?? String(data: d, encoding: .isoLatin1)
    }
}
