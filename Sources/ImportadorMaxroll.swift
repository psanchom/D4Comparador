import Foundation

/// Importa una build de Maxroll (guía o planner) con sus datos reales: lee el `__remixContext`
/// que la página trae dentro, coge el perfil activo y traduce sus piezas, afijos, habilidades y
/// Paragon con los catálogos de `CatalogoMaxroll` (en español si está el `data.eses.json`).
/// Lo que no se entiende se avisa y lo que no tiene número se queda en «—»: nunca se inventa.
enum ImportadorMaxroll {
    struct Resultado {
        var build: Build? = nil
        var error: String? = nil
        /// Afijos que no estaban en el catálogo guardado.
        var sinLeer = 0
    }

    // MARK: - Dirección

    static func esDeMaxroll(_ url: String) -> Bool {
        url.lowercased().contains("maxroll.gg")
    }

    // MARK: - Descarga

    static func importar(url: String) async -> Resultado {
        guard let html = await CatalogoMaxroll.texto(url) else {
            return Resultado(error: "No he podido leer esa página de Maxroll. "
                + "Espera a que cargue y vuelve a pulsar «Crear build».")
        }
        return await importar(url: url, html: html)
    }

    static func importar(url: String, html original: String) async -> Resultado {
        var fuente = original
        if !fuente.contains("__remixContext") {
            fuente = await CatalogoMaxroll.texto(url) ?? ""
        }
        // Enlace del planificador: se pide el perfil directamente. Si no, el que venga dentro de la guía,
        // y si la guía solo trae el enlace a su planificador, se sigue ese enlace.
        let esPlanner = url.contains("/d4/planner/")
        var variante: Int? = nil
        var pl: [String: Any]? = nil
        if esPlanner, let r = await planner(url) { pl = r.perfil; variante = r.variante }
        if pl == nil, let p = remix(fuente).flatMap({ perfilDe($0) }), perfilDatos(p) != nil { pl = p }
        if pl == nil, !esPlanner, let enlace = enlacePlanner(fuente), let r = await planner(enlace) {
            pl = r.perfil; variante = r.variante
        }
        guard let pl else {
            return Resultado(error: "No encuentro los datos de la build en esa página de Maxroll. "
                + "Espera a que cargue del todo y vuelve a pulsar «Crear build».")
        }
        guard let d = perfilDatos(pl) else {
            return Resultado(error: "Esa página de Maxroll no trae el perfil de la build.")
        }
        guard let clase = Clase(rawValue: CatalogoMaxroll.cadena(pl, "class") ?? "") else {
            let que = CatalogoMaxroll.cadena(pl, "class") ?? "?"
            return Resultado(error: "No sé qué clase es «\(que)».")
        }
        _ = await CatalogoMaxroll.cargar()
        await CatalogoMaxroll.cargarEses()
        var res = construir(pl, d: d, clase: clase, variante: variante)
        // Si faltan afijos, el catálogo guardado es viejo (temporada nueva): se baja otra vez.
        if res.sinLeer > 0 {
            _ = await CatalogoMaxroll.cargar(force: true)
            res = construir(pl, d: d, clase: clase, variante: variante)
        }
        return res
    }

    // MARK: - Planificador

    /// Primer enlace a un planificador que aparezca en la página.
    private static func enlacePlanner(_ html: String) -> String? {
        let limpio = html.replacingOccurrences(of: "\\u002F", with: "/")
            .replacingOccurrences(of: "\\/", with: "/")
        guard let r = limpio.range(of: #"maxroll\.gg/d4/planner/[A-Za-z0-9_-]+(#[0-9]+)?"#,
                                   options: .regularExpression) else { return nil }
        return "https://" + limpio[r]
    }

    /// Perfil que da `planners.maxroll.gg` para un enlace del planificador; «#2» elige la segunda variante.
    private static func planner(_ enlace: String) async -> (perfil: [String: Any], variante: Int?)? {
        guard let r = enlace.range(of: "/d4/planner/") else { return nil }
        let resto = String(enlace[r.upperBound...])
        let id = String(resto.prefix { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" })
        guard !id.isEmpty,
              let texto = await CatalogoMaxroll.texto("https://planners.maxroll.gg/profiles/d4/" + id),
              let dato = texto.data(using: .utf8),
              let perfil = (try? JSONSerialization.jsonObject(with: dato)) as? [String: Any],
              perfil["data"] != nil else { return nil }
        var variante: Int? = nil
        if let h = resto.firstIndex(of: "#") {
            variante = Int(resto[resto.index(after: h)...].prefix { $0.isNumber })
        }
        return (perfil, variante)
    }

    // MARK: - Página

    /// El objeto JSON de `window.__remixContext = {…}`, contando llaves sin entrar en las cadenas.
    private static func remix(_ html: String) -> [String: Any]? {
        let b = Array(html.utf8)
        let marca = Array("window.__remixContext".utf8)
        guard let i = buscar(marca, en: b) else { return nil }
        var j = i + marca.count
        while j < b.count && b[j] != UInt8(ascii: "=") { j += 1 }
        guard j < b.count else { return nil }
        j += 1
        while j < b.count, b[j] == UInt8(ascii: " ") || b[j] == UInt8(ascii: "\t")
            || b[j] == UInt8(ascii: "\n") || b[j] == UInt8(ascii: "\r") { j += 1 }
        guard j < b.count, b[j] == UInt8(ascii: "{") else { return nil }
        var prof = 0, dentro = false, esc = false, fin = -1
        var k = j
        while k < b.count {
            let c = b[k]
            if dentro {
                if esc { esc = false }
                else if c == UInt8(ascii: "\\") { esc = true }
                else if c == UInt8(ascii: "\"") { dentro = false }
            } else if c == UInt8(ascii: "\"") { dentro = true }
            else if c == UInt8(ascii: "{") { prof += 1 }
            else if c == UInt8(ascii: "}") {
                prof -= 1
                if prof == 0 { fin = k; break }
            }
            k += 1
        }
        guard fin >= 0 else { return nil }
        return (try? JSONSerialization.jsonObject(with: Data(b[j...fin]))) as? [String: Any]
    }

    /// El perfil de la build: el de la guía (`branch-posts`) o el del planner (`d4planner-by-id`).
    private static func perfilDe(_ raiz: [String: Any]) -> [String: Any]? {
        guard let estado = raiz["state"] as? [String: Any],
              let loader = estado["loaderData"] as? [String: Any] else { return nil }
        if let posts = loader["branch-posts"] as? [String: Any],
           let post = posts["post"] as? [String: Any],
           let bloques = post["gutenbergBlock"] as? [Any] {
            for b in bloques {
                if let primero = b as? [String: Any],
                   let p = primero["plannerProfile"] as? [String: Any] { return p }
            }
        }
        if let plan = loader["d4planner-by-id"] as? [String: Any],
           let p = plan["profile"] as? [String: Any] { return p }
        return buscarPerfil(raiz, hondura: 0)
    }

    /// Respaldo: el primer diccionario con «class» y «data» (los plannerProfile traen esos dos).
    private static func buscarPerfil(_ v: Any, hondura: Int) -> [String: Any]? {
        guard hondura < 8 else { return nil }
        if let d = v as? [String: Any] {
            if d["class"] is String, d["data"] != nil { return d }
            for (_, x) in d { if let r = buscarPerfil(x, hondura: hondura + 1) { return r } }
        } else if let a = v as? [Any] {
            for x in a { if let r = buscarPerfil(x, hondura: hondura + 1) { return r } }
        }
        return nil
    }

    /// `data` viene a veces como objeto y a veces como cadena con el JSON dentro.
    private static func perfilDatos(_ pl: [String: Any]) -> [String: Any]? {
        if let s = CatalogoMaxroll.cadena(pl, "data"), let dato = s.data(using: .utf8),
           let o = (try? JSONSerialization.jsonObject(with: dato)) as? [String: Any] { return o }
        return CatalogoMaxroll.tabla(pl, "data")
    }

    // MARK: - Build

    private static func construir(_ pl: [String: Any], d: [String: Any], clase: Clase,
                                  variante: Int?) -> Resultado {
        let perfiles = CatalogoMaxroll.lista(d, "profiles") ?? []
        var activo = CatalogoMaxroll.entero(d, "activeProfile") ?? 0
        if let v = variante {
            let visibles = perfiles.indices.filter { (perfiles[$0] as? [String: Any])?["hidden"] as? Bool != true }
            if v >= 1, v <= visibles.count { activo = visibles[v - 1] }
        }
        guard activo >= 0, activo < perfiles.count, let pfl = perfiles[activo] as? [String: Any] else {
            return Resultado(error: "Esa página de Maxroll no trae ningún perfil de build.")
        }
        // El nombre del perfil es «Endgame» en todas las guías: manda el de la página.
        let titulo = (CatalogoMaxroll.cadena(pl, "name") ?? CatalogoMaxroll.cadena(pfl, "name") ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let nombre = titulo.isEmpty ? "Build de Maxroll" : titulo

        var avisos: [String] = []
        var equipo: [Ranura: Objeto] = [:]
        var metas: [Ranura: Meta] = [:]
        var dijes: [Nodo] = []
        var sinLeer: Set<String> = []
        var sinTraducir: Set<String> = []

        let ranurasWeb = CatalogoMaxroll.tabla(pfl, "items") ?? [:]
        let catalogo = CatalogoMaxroll.tabla(d, "items") ?? [:]
        let orden = ranurasWeb.keys.sorted { (Int($0) ?? 0) < (Int($1) ?? 0) }

        for claveSlot in orden {
            guard let slot = Int(claveSlot) else { continue }
            guard let indice = entero(ranurasWeb[claveSlot]),
                  let item = catalogo[String(indice)] as? [String: Any] else { continue }
            let pieza = objetoDe(item, slot: slot, sinLeer: &sinLeer)

            if slot == 20 || (21...26).contains(slot) {
                var n = Nodo()
                n.nombre = pieza.nombre.isEmpty ? (slot == 20 ? "Sello" : "") : pieza.nombre
                if slot == 20 { n.sello = true } else { n.hueco = slot - 21 }
                if !pieza.textos.isEmpty { n.texto = pieza.textos.joined(separator: "\n") }
                if !n.nombre.isEmpty || !n.texto.isEmpty { dijes.append(n) }
                continue
            }
            guard let r = ranuraDe(slot, clase: clase) else {
                avisos.append("No sé en qué hueco va la ranura \(slot): esa pieza no se ha guardado.")
                continue
            }
            guard equipo[r] == nil else {
                avisos.append("La web trae dos piezas en \(r.rawValue.lowercased()): se ha quedado la primera.")
                continue
            }
            equipo[r] = pieza.objeto
            metas[r] = pieza.meta
        }

        if !sinLeer.isEmpty {
            avisos.append("No he podido leer \(sinLeer.count) afijos: faltan en el catálogo de Maxroll.")
        }

        let habilidades = habilidadesDe(pfl, clase: clase, sinTraducir: &sinTraducir)
        if !sinTraducir.isEmpty {
            avisos.append("Habilidades que no he sabido traducir: "
                + sinTraducir.sorted().joined(separator: ", ") + ".")
        }

        let paragon = paragonDe(pfl, clase: clase, avisos: &avisos)

        if let mer = CatalogoMaxroll.tabla(pfl, "mercenary"), let id = CatalogoMaxroll.cadena(mer, "id"),
           !id.isEmpty {
            avisos.append("Mercenario: " + (CatalogoMaxroll.mercenarioES(id) ?? id) + ".")
        }
        if let tec = CatalogoMaxroll.cadena(pfl, "technique"), !tec.isEmpty {
            let n = CatalogoMaxroll.habilidadES(clave: tec) ?? CatalogoMaxroll.habilidadEN(clave: tec) ?? tec
            avisos.append("Pericia: \(n).")
        }

        if equipo.isEmpty && paragon == nil && habilidades.isEmpty {
            return Resultado(error: "No veo equipo, habilidades ni Paragon en esa build de Maxroll.")
        }

        var b = Build(nombre: NombreBuild.es(nombre))
        b.clase = clase
        b.metas = metas
        if !equipo.isEmpty { b.equipo = equipo }
        b.paragon = paragon
        if !habilidades.isEmpty {
            var dg = DatosDano()
            dg.misHabilidades = habilidades
            b.dano = dg
        }
        if !dijes.isEmpty { b.dijes = dijes }
        b.avisos = avisos.isEmpty ? nil : avisos
        return Resultado(build: b, sinLeer: sinLeer.count)
    }

    // MARK: - Piezas

    private struct Pieza {
        var objeto: Objeto
        var meta: Meta
        var nombre: String
        var textos: [String]
    }

    /// Hueco de la app para el número de ranura que usa Maxroll (4 es yelmo, 5 peto…).
    private static func ranuraDe(_ slot: Int, clase: Clase) -> Ranura? {
        let base: Ranura?
        switch slot {
        case 4: base = .yelmo
        case 5: base = .peto
        case 6, 12: base = .manoIzquierda
        case 7, 11: base = .manoDerecha
        case 8: base = .contundente2M
        case 9: base = .cortante2M
        case 10: base = .distancia
        case 13: base = .guantes
        case 14: base = .pantalones
        case 15: base = .botas
        case 16: base = .anillo2
        case 17: base = .anillo1
        case 18: base = .amuleto
        default: base = nil
        }
        return base?.adaptada(a: clase)
    }

    /// Rareza de la pieza según los datos del juego: 4 = mítico, 2 = único, 1 = legendario,
    /// 0 = raro. El encendido «mythic» de la web marca los únicos, no los míticos.
    private static func rareza(_ magicType: Int?, mythic: Bool) -> String {
        switch magicType {
        case 4: return "Mítico"
        case 2: return "Único"
        case 1: return "Legendario"
        case 3: return "Único"
        case 0: return "Raro"
        default: return mythic ? "Único" : ""
        }
    }

    private static func objetoDe(_ item: [String: Any], slot: Int, sinLeer: inout Set<String>) -> Pieza {
        let id = CatalogoMaxroll.cadena(item, "id") ?? ""
        let juego = CatalogoMaxroll.tabla(CatalogoMaxroll.tabla(CatalogoMaxroll.min, "items"), id)
        let magic = CatalogoMaxroll.entero(juego, "magicType")
        let mythic = item["mythic"] as? Bool ?? false
        let nombreEN = CatalogoMaxroll.nombreItemEN(id)
        let crudo = (item["name"] as? String) ?? CatalogoMaxroll.nombreItemES(id) ?? nombreEN ?? id
        let nombre = ImportadorOPGG.limpiar(crudo)
        let tipo = rareza(magic, mythic: mythic)

        var lineas: [LineaAfijo] = []
        var textos: [String] = []
        var poderUnico: [String] = []
        var aspectos: [String] = []
        var prioridades: [Stat] = []
        var valores: [Stat: Double] = [:]
        let esMythic = mythic

        for (seccion, herrero) in [("implicits", false), ("explicits", false),
                                   ("tempered", true), ("horadric", false)] {
            for a in secciones(item, seccion) {
                guard let nid = entero(a["nid"]) else { continue }
                guard let r = resolver(nid, valores: decimales(a["values"]), esMythic: esMythic) else {
                    sinLeer.insert(String(nid))
                    continue
                }
                textos.append(r.texto)
                if seccion == "explicits", r.poderUnico {
                    poderUnico.append(r.texto)
                    continue
                }
                let t = trozar(r.texto)
                let n = valorNumero(t.valor)
                lineas.append(LineaAfijo(stat: r.stat ?? .fuerza, valor: n ?? 0,
                                         tipo: herrero ? .herrero : .normal, simbolo: nil,
                                         nombre: t.nombre, valorTexto: t.valor))
                if let s = r.stat, let v = n {
                    if !prioridades.contains(s) { prioridades.append(s) }
                    valores[s, default: 0] += v
                }
            }
        }

        for a in secciones(item, "aspects") {
            guard let nid = entero(a["nid"]) else { continue }
            guard let r = resolver(nid, valores: decimales(a["values"]), esMythic: esMythic) else {
                sinLeer.insert(String(nid))
                continue
            }
            textos.append(r.texto)
            aspectos.append(r.texto)
        }

        var engarces: [String] = []
        for s in (item["sockets"] as? [Any] ?? []).compactMap({ $0 as? String }) {
            engarces.append(engarce(s))
        }

        var o = Objeto(nombre: nombre, tipo: tipo, poder: entero(item["power"]) ?? 0,
                       stats: [:], texto: "")
        o.lineas = lineas.isEmpty ? nil : lineas
        o.aspecto = aspectos.joined(separator: "\n")
        o.poderUnico = poderUnico.joined(separator: "\n")
        o.engarces = engarces
        o.recalcular()
        // Los números de Maxroll son reales: se suman para que la build tenga estadísticas.
        if !valores.isEmpty { o.stats = valores }

        var m = Meta()
        m.nombre = nombre
        m.poderIngles = nombreEN
        m.poder = nombre
        m.tipo = tipo
        m.prioridades = prioridades
        m.afijosLibres = lineas.isEmpty ? nil : lineas
        m.engarces = engarces
        if !valores.isEmpty { m.valores = valores }
        let poder = poderUnico.isEmpty ? aspectos.joined(separator: "\n") : poderUnico.joined(separator: "\n")
        if !poder.isEmpty { m.poderTexto = poder }

        return Pieza(objeto: o, meta: m, nombre: nombre, textos: textos)
    }

    /// Una sección de afijos del objeto; `horadric` a veces viene como objeto suelto.
    private static func secciones(_ item: [String: Any], _ clave: String) -> [[String: Any]] {
        guard let v = item[clave] else { return [] }
        if let a = v as? [Any] { return a.compactMap { $0 as? [String: Any] } }
        if let o = v as? [String: Any] { return [o] }
        return []
    }

    /// Gema o runa de Maxroll en el nombre que usa la app («Gem_Ruby_07» → «Rubí»).
    private static func engarce(_ id: String) -> String {
        if id.hasPrefix("Gem_") {
            let partes = id.dropFirst(4).components(separatedBy: "_")
            if let primero = partes.first, let n = ImportadorOPGG.gemas[primero] { return n }
            return ImportadorOPGG.gemas[String(id.dropFirst(4))] ?? String(id.dropFirst(4))
        }
        if id.hasPrefix("Rune_") {
            if let n = CatalogoMaxroll.nombreItemES(id) { return "Runa " + n }
            return "Runa " + id.dropFirst(5).replacingOccurrences(of: "_", with: " ")
        }
        return id
    }

    // MARK: - Afijos

    private struct Afijo {
        var texto: String
        var stat: Stat? = nil
        var deDesc: Bool = false
        var magico: Int? = nil
        /// El efecto único del objeto, no un afijo con número.
        var poderUnico: Bool { deDesc && (magico == 2 || magico == 3 || magico == 4) }
    }

    private static func resolver(_ nid: Int, valores: [Double], esMythic: Bool) -> Afijo? {
        guard let clave = CatalogoMaxroll.claveDeNid(nid),
              let af = CatalogoMaxroll.tabla(CatalogoMaxroll.tabla(CatalogoMaxroll.min, "affixes"), clave)
        else { return nil }
        let magico = CatalogoMaxroll.entero(af, "magicType")
        let attrs = CatalogoMaxroll.lista(af, "attributes") ?? []
        var plantilla: String? = nil
        var atributo: String? = nil
        var deDesc = false
        var hayParam = false
        var paramTexto: String? = nil
        var paramNum: Double? = nil
        if let a0 = attrs.first as? [String: Any], let attrId = entero(a0["id"]) {
            let md = CatalogoMaxroll.tabla(CatalogoMaxroll.tabla(CatalogoMaxroll.min, "attributes"),
                                           String(attrId))
            atributo = CatalogoMaxroll.cadena(md, "name")
            if let n = atributo { plantilla = CatalogoMaxroll.plantilla(atributo: n) }
            if a0["param"] != nil {
                hayParam = true
                let p = parametro(tipo: CatalogoMaxroll.entero(md, "paramType"),
                                  param: entero(a0["param"]) ?? 0)
                paramTexto = p.texto
                paramNum = p.numero
            }
        }
        if plantilla == nil {
            plantilla = CatalogoMaxroll.descDeAfijo(clave)
            deDesc = plantilla != nil
        }
        guard let t = plantilla else { return nil }
        if hayParam && paramTexto == nil && paramNum == nil && t.contains("{value1}") { return nil }
        guard let texto = render(t, valores: valores, paramTexto: paramTexto,
                                 paramNum: paramNum, esMythic: esMythic) else { return nil }
        return Afijo(texto: texto, stat: atributo.flatMap { Importador.stats[$0] },
                     deDesc: deDesc, magico: magico)
    }

    private struct Parametro {
        var texto: String? = nil
        var numero: Double? = nil
    }

    /// El valor de `{value1}` cuando el juego lo rellena con un nombre («Rayo», «Furia»…).
    private static func parametro(tipo: Int?, param: Int) -> Parametro {
        guard let t = tipo else { return Parametro() }
        switch t {
        case 0: return Parametro(texto: CatalogoMaxroll.textoUI("damageType", param))
        case 1: return Parametro(texto: CatalogoMaxroll.textoUI("dotDamage", param))
        case 5: return Parametro(texto: CatalogoMaxroll.habilidadES(id: param))
        case 7: return Parametro(texto: CatalogoMaxroll.textoUI("resourceType", param))
        case 19: return Parametro(texto: CatalogoMaxroll.textoUI("ccType", param))
        case 20: return Parametro(texto: CatalogoMaxroll.textoUI("ccTarget", param))
        case 24: return Parametro(texto: CatalogoMaxroll.requisito(param))
        case 29: return Parametro(texto: CatalogoMaxroll.textoUI("necroarmyUnittype", param))
        case 30: return Parametro(texto: CatalogoMaxroll.textoUI("shapeshiftForm", param))
        case 33: return Parametro(texto: CatalogoMaxroll.etiqueta(Int32(truncatingIfNeeded: param)))
        case 14, 16, 41: return Parametro(numero: Double(param))
        default: return Parametro()
        }
    }

    // MARK: - Formato de las plantillas

    private static let reSi = try? NSRegularExpression(pattern: #"\{if:([^}]*)\}([\s\S]*?)\{/if\}"#)
    private static let reCorchete = try? NSRegularExpression(pattern: #"\[[^\[\]]*\]"#)
    private static let reValor = try? NSRegularExpression(pattern: #"\{value\d?\}"#)
    private static let reCifra = try? NSRegularExpression(pattern: #"[0-9]+(?:[.,][0-9]+)?"#)

    /// Sustituye los condicionales, los corchetes y las `{valueN}` de una plantilla del juego.
    private static func render(_ plantilla: String, valores: [Double], paramTexto: String?,
                               paramNum: Double?, esMythic: Bool) -> String? {
        var t = plantilla.replacingOccurrences(of: "\\[", with: "\u{E000}")
            .replacingOccurrences(of: "\\]", with: "\u{E001}")
        for _ in 0..<8 {
            guard let re = reSi, let m = re.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)),
                  let ri = Range(m.range, in: t), let rc = Range(m.range(at: 1), in: t),
                  let rb = Range(m.range(at: 2), in: t) else { break }
            let cond = String(t[rc])
            let cuerpo = String(t[rb])
            let a: String
            let b: String
            if let e = cuerpo.range(of: "{else}") {
                a = String(cuerpo[..<e.lowerBound])
                b = String(cuerpo[e.upperBound...])
            } else {
                a = cuerpo
                b = ""
            }
            let elegido = (cond == "IsMythic" && esMythic) ? a : b
            t = String(t[..<ri.lowerBound]) + elegido + String(t[ri.upperBound...])
        }
        // Se buscan todos los trozos en el original: el resultado puede traer «[x]», que no se
        // debe volver a leer como una expresión.
        t = sustituir(t, patron: reCorchete) { trozo in
            let partes = trozo.dropFirst().dropLast().components(separatedBy: "|")
            let expr = partes.first ?? ""
            let fmt = partes.count > 1 ? partes[1] : ""
            guard let v = evaluar(expr, valores: valores, paramTexto: paramTexto, paramNum: paramNum),
                  let s = fmtNum(v, fmt) else { return "" }
            return s
        }
        // Las `{valueN}` sí abortan la línea si no hay número que poner (como en Maxroll).
        if let re = reValor {
            let ms = re.matches(in: t, range: NSRange(t.startIndex..., in: t))
            if !ms.isEmpty {
                var salida = ""
                var cursor = t.startIndex
                for m in ms {
                    guard let r = Range(m.range, in: t) else { continue }
                    let trozo = String(t[r])
                    let nuevo: String
                    if trozo == "{value1}", let p = paramTexto {
                        nuevo = p
                    } else {
                        let base = trozo == "{value1}" ? (paramNum ?? valores.first) : valores.first
                        guard let b = base, let s = fmtNum(b, "") else { return nil }
                        nuevo = s
                    }
                    salida += String(t[cursor..<r.lowerBound]) + nuevo
                    cursor = r.upperBound
                }
                salida += String(t[cursor...])
                t = salida
            }
        }
        return plural(limpiar(t))
    }

    /// Reemplaza cada coincidencia de `patron` con lo que devuelva `f` (vacío = se quita el trozo).
    private static func sustituir(_ s: String, patron: NSRegularExpression?,
                                  _ f: (String) -> String) -> String {
        guard let re = patron else { return s }
        let ns = NSRange(s.startIndex..., in: s)
        let ms = re.matches(in: s, range: ns)
        guard !ms.isEmpty else { return s }
        var salida = ""
        var cursor = s.startIndex
        for m in ms {
            guard let r = Range(m.range, in: s) else { continue }
            salida += String(s[cursor..<r.lowerBound])
            salida += f(String(s[r]))
            cursor = r.upperBound
        }
        salida += String(s[cursor...])
        return salida
    }

    /// Número dentro de un corchete: `Affix_Value_N`, `value`, `valueN` y multiplicadores `*2`.
    private static func evaluar(_ bruto: String, valores: [Double], paramTexto: String?,
                                paramNum: Double?) -> Double? {
        var e = bruto.trimmingCharacters(in: .whitespacesAndNewlines)
        e = e.replacingOccurrences(of: "{", with: "").replacingOccurrences(of: "}", with: "")
        if e.hasPrefix("Affix_Value_") {
            guard let n = Int(e.dropFirst("Affix_Value_".count)), n >= 1, n <= valores.count else {
                return nil
            }
            return valores[n - 1]
        }
        var expr = e
        var mult: Double? = nil
        if let a = expr.range(of: "*") {
            let k = String(expr[a.upperBound...])
            expr = String(expr[..<a.lowerBound])
            if let d = Double(k.replacingOccurrences(of: ",", with: ".")) { mult = d }
        }
        let valido = expr == "value"
            || (expr.hasPrefix("value") && expr.count == 6 && expr.last?.isNumber == true)
        guard valido else { return nil }
        var base: Double?
        if expr == "value1" {
            if paramTexto != nil { return nil }
            base = paramNum ?? valores.first
        } else {
            base = valores.first
        }
        guard let b = base else { return nil }
        return mult.map { b * $0 } ?? b
    }

    /// Cómo pinta el juego el número: `~` sin decimales, un dígito = decimales, `%` y `x` al final.
    private static func fmtNum(_ v: Double, _ fmt: String) -> String? {
        guard v.isFinite else { return nil }
        var s: String
        if fmt.contains("~") {
            let r = v.rounded()
            s = abs(r) < 9e15 ? String(Int64(r)) : String(format: "%.0f", r)
        } else if let d = fmt.first(where: { $0.isNumber }), let n = Int(String(d)) {
            s = numero(v, decimales: n)
        } else {
            s = numero(v, decimales: 2)
        }
        if fmt.contains("+") { s = "+" + s }
        if fmt.contains("%") { s += "%" }
        if fmt.contains("x") { s += "[x]" }
        return s
    }

    private static func numero(_ v: Double, decimales d: Int) -> String {
        var s = String(format: "%.\(d)f", locale: Locale(identifier: "en_US_POSIX"), v)
        if d > 0 && s.contains(".") {
            while s.hasSuffix("0") { s.removeLast() }
            if s.hasSuffix(".") { s.removeLast() }
        }
        return s.replacingOccurrences(of: ".", with: ",")
    }

    /// Quita las marcas de color y los iconos del texto del juego.
    private static func limpiar(_ texto: String) -> String {
        var s = texto
        for (a, b) in [("\r\n", " "), ("\r", " "), ("\n", " "), ("\u{A0}", " "),
                       ("\u{E000}", "["), ("\u{E001}", "]")] {
            s = s.replacingOccurrences(of: a, with: b)
        }
        for p in [#"\{/?c_[a-z0-9_]+\}"#, #"\{/?c\}"#, #"\{/?[ubi]\}"#, #"\{icon:[^}]*\}"#] {
            if let re = try? NSRegularExpression(pattern: p) {
                s = re.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s),
                                                withTemplate: "")
            }
        }
        s = s.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `|4singular:plural;` según el último número que se haya visto antes.
    private static func plural(_ texto: String) -> String {
        let patron = #"\|4([^:|]*):([^;]*);"#
        guard let re = try? NSRegularExpression(pattern: patron) else { return texto }
        let ms = re.matches(in: texto, range: NSRange(texto.startIndex..., in: texto))
        guard !ms.isEmpty else { return texto }
        var salida = ""
        var cursor = texto.startIndex
        for m in ms {
            guard let r = Range(m.range, in: texto), let rg = Range(m.range(at: 1), in: texto),
                  let rb = Range(m.range(at: 2), in: texto) else { continue }
            salida += String(texto[cursor..<r.lowerBound])
            let antes = String(texto[..<r.lowerBound])
            var n = 2.0
            if let ultimo = cifras(antes).last,
               let v = Double(ultimo.replacingOccurrences(of: ",", with: ".")) { n = v }
            salida += n == 1 ? String(texto[rg]) : String(texto[rb])
            cursor = r.upperBound
        }
        salida += String(texto[cursor...])
        return salida
    }

    private static func cifras(_ s: String) -> [String] {
        guard let re = reCifra else { return [] }
        return re.matches(in: s, range: NSRange(s.startIndex..., in: s)).compactMap {
            guard let r = Range($0.range, in: s) else { return nil }
            return String(s[r])
        }
    }

    // MARK: - Nombre y valor de cada línea

    private static let reInicial = try? NSRegularExpression(
        pattern: #"^([+\-]?[0-9]+(?:[.,][0-9]+)?%?(?:\[x\])?)"#)
    private static let reFinal = try? NSRegularExpression(
        pattern: #"([xX][ \t]*)?[+\-]?[0-9]+(?:[.,][0-9]+)?%?(?:\[x\])?$"#)

    /// Reparte la línea en el número (a la izquierda o al final) y lo que queda de nombre.
    private static func trozar(_ bruto: String) -> (nombre: String, valor: String) {
        let s = bruto.trimmingCharacters(in: .whitespacesAndNewlines)
        if let r = reInicial?.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)),
           let rr = Range(r.range, in: s), rr.lowerBound == s.startIndex,
           let rv = Range(r.range(at: 1), in: s) {
            let resto = String(s[rr.upperBound...])
            if let c = resto.first, c.isLetter {
                // El número va pegado al nombre («10%Velocidad»): el nombre es todo lo demás.
                let n = resto.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty { return (n, String(s[rv])) }
            } else {
                var n = resto.trimmingCharacters(in: .whitespaces)
                let preposiciones: Set<String> = ["de", "del", "a", "al", "en", "por"]
                let partes = n.components(separatedBy: " ")
                if partes.count > 1, let p = partes.first?.lowercased(), preposiciones.contains(p) {
                    n = partes.dropFirst().joined(separator: " ")
                }
                n = n.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty { return (n, String(s[rv])) }
            }
        }
        if let r = reFinal?.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)),
           let rr = Range(r.range, in: s) {
            let nombre = String(s[..<rr.lowerBound])
                .trimmingCharacters(in: CharacterSet(charactersIn: " ,:-–"))
            if !nombre.isEmpty { return (nombre, String(s[rr])) }
        }
        return (s, "—")
    }

    /// El número de una línea ya formateado («+1812,5», «16%», «x50%»), para sumarlo.
    private static func valorNumero(_ t: String) -> Double? {
        let s = t.replacingOccurrences(of: "[x]", with: "")
            .replacingOccurrences(of: "%", with: "")
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        if let v = Double(s) { return v }
        if s.first == "+" || s.first == "x" || s.first == "X" {
            return Double(String(s.dropFirst()))
        }
        return nil
    }

    // MARK: - Habilidades

    private static func habilidadesDe(_ pfl: [String: Any], clase: Clase,
                                      sinTraducir: inout Set<String>) -> [String: EstadoHabilidad] {
        let arbol = clase == .paladin ? "Paladin_NEW" : clase.rawValue
        let datosArbol = CatalogoMaxroll.tabla(CatalogoMaxroll.tabla(CatalogoMaxroll.min, "skillTrees"),
                                               arbol)
        var porID: [Int: [String: Any]] = [:]
        for n in (CatalogoMaxroll.lista(datosArbol, "nodes") ?? []).compactMap({ $0 as? [String: Any] }) {
            if let i = CatalogoMaxroll.entero(n, "id") { porID[i] = n }
        }
        let recompensas = CatalogoMaxroll.tabla(CatalogoMaxroll.min, "skillTreeRewards") ?? [:]

        var enBarra: [String] = []
        for s in CatalogoMaxroll.lista(pfl, "skillBar") ?? [] {
            if let k = s as? String, !k.isEmpty { enBarra.append(k) }
        }

        var puntos: [String: Int] = [:]
        if let st = CatalogoMaxroll.tabla(pfl, "skillTree") {
            let pasos = CatalogoMaxroll.lista(st, "steps") ?? []
            if !pasos.isEmpty {
                var pos = CatalogoMaxroll.entero(st, "position") ?? 0
                pos = min(max(pos, 0), pasos.count - 1)
                if let paso = pasos[pos] as? [String: Any],
                   let data = CatalogoMaxroll.lista(paso, "data") {
                    var contados: [Int: Int] = [:]
                    for v in data { if let i = entero(v) { contados[i, default: 0] += 1 } }
                    for (i, cuenta) in contados {
                        guard let n = porID[i], let rid = CatalogoMaxroll.cadena(n, "rewardId"),
                              let r = CatalogoMaxroll.tabla(recompensas, rid),
                              CatalogoMaxroll.entero(r, "type") == 0,
                              let poder = CatalogoMaxroll.cadena(r, "power") else { continue }
                        puntos[poder, default: 0] += cuenta
                    }
                }
            }
        }

        var res: [String: EstadoHabilidad] = [:]
        for k in Set(enBarra).union(puntos.keys).sorted() {
            var nombre = CatalogoMaxroll.habilidadES(clave: k)
            if nombre == nil {
                let (t, ok) = HabilidadesWebES.esClaveMaxroll(k, clase: clase)
                if ok { nombre = t } else { sinTraducir.insert(k) }
            }
            guard let n = nombre else { continue }
            res[n] = EstadoHabilidad(puntos: puntos[k] ?? 0, usa: enBarra.contains(k))
        }
        return res
    }

    // MARK: - Paragon

    private static func paragonDe(_ pfl: [String: Any], clase: Clase,
                                  avisos: inout [String]) -> Paragon? {
        guard let pg = CatalogoMaxroll.tabla(pfl, "paragon") else { return nil }
        let pasos = CatalogoMaxroll.lista(pg, "steps") ?? []
        guard !pasos.isEmpty else { return nil }
        var pos = CatalogoMaxroll.entero(pg, "position") ?? 0
        pos = min(max(pos, 0), pasos.count - 1)
        guard let paso = pasos[pos] as? [String: Any],
              let data = CatalogoMaxroll.tabla(paso, "data") else { return nil }
        let brutas = (CatalogoMaxroll.lista(data, "boards") ?? []).compactMap { $0 as? [String: Any] }
        guard !brutas.isEmpty else { return nil }

        var tableros: [Tablero] = []
        var gastados = 0
        var glifosSinTraducir: Set<String> = []
        for b in brutas {
            let id = CatalogoMaxroll.cadena(b, "id") ?? ""
            guard let pl = Planos.porID(id) else {
                avisos.append("No encuentro el tablero «\(id)» del Paragon.")
                continue
            }
            var t = Tablero()
            t.nombre = pl.nombre
            t.planoID = pl.id
            let giro = CatalogoMaxroll.entero(b, "rotation") ?? 0
            t.giro = ((giro / 90) % 4 + 4) % 4
            if let p = CatalogoMaxroll.tabla(b, "position") {
                t.mapaX = CatalogoMaxroll.entero(p, "x")
                t.mapaY = CatalogoMaxroll.entero(p, "y")
            }
            if let n = CatalogoMaxroll.entero(b, "glyphLevel") { t.glifoNivel = n }
            if let g = CatalogoMaxroll.cadena(b, "glyph"), !g.isEmpty {
                if let es = CatalogoMaxroll.glifoES(id: g, clase: clase) {
                    t.glifo = es
                } else {
                    t.glifo = g
                    glifosSinTraducir.insert(g)
                }
            }
            var activos: [Int] = []
            if let nodos = CatalogoMaxroll.tabla(b, "nodes") {
                for (k, v) in nodos where (entero(v) ?? 1) != 0 {
                    guard let i = Int(k), pl.porIndice[i] != nil else { continue }
                    activos.append(i)
                }
            }
            activos.sort()
            if !activos.isEmpty {
                t.activosLista = activos
                t.puntos = activos.count
                gastados += activos.count
            }
            tableros.append(t)
        }
        guard !tableros.isEmpty else { return nil }
        if !glifosSinTraducir.isEmpty {
            avisos.append("Glifos que no he sabido traducir: "
                + glifosSinTraducir.sorted().joined(separator: ", ") + ".")
        }
        var res = Paragon()
        res.tableros = tableros
        res.gastados = gastados
        return res
    }

    // MARK: - Auxiliares

    private static func entero(_ v: Any?) -> Int? {
        if let i = v as? Int { return i }
        if let d = v as? Double { return Int(d) }
        return (v as? NSNumber)?.intValue
    }

    private static func decimales(_ v: Any?) -> [Double] {
        (v as? [Any] ?? []).compactMap {
            if let d = $0 as? Double { return d }
            if let i = $0 as? Int { return Double(i) }
            return ($0 as? NSNumber)?.doubleValue
        }
    }

    private static func buscar(_ patrón: [UInt8], en b: [UInt8]) -> Int? {
        guard !patrón.isEmpty, b.count >= patrón.count else { return nil }
        var i = 0
        while i <= b.count - patrón.count {
            var j = 0
            while j < patrón.count, b[i + j] == patrón[j] { j += 1 }
            if j == patrón.count { return i }
            i += 1
        }
        return nil
    }
}
