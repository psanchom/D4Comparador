import Foundation

/// Importa una build de D4Builds.gg con sus datos reales: baja el `page-data.json` de la página,
/// lee el `seoId` que trae y carga el documento de Firestore (solo lectura, sin permiso de escritura).
/// La web no publica los números de los afijos: se guardan con el nombre que trae y «—». No se
/// inventa ni un cero, no se mezcla con otras fuentes y lo que no se entiende se avisa.
enum ImportadorD4Builds {
    private static let proyecto = "d4builds-a3254"
    private static let claveAPI = "AIzaSyDiFjyn-CH9a80pzfcwMd_AH-zSstNmjDc"

    struct Resultado {
        var build: Build? = nil
        var error: String? = nil
    }

    // MARK: - Dirección

    static func esDeD4Builds(_ url: String) -> Bool {
        url.lowercased().contains("d4builds.gg")
    }

    /// Trocea la dirección de la build: el slug de la página y la variante (?var=2).
    static func ruta(_ url: String) -> (slug: String, variante: Int)? {
        let u = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let sitio = u.range(of: "d4builds.gg/"),
              let ini = u.range(of: "builds/", range: sitio.upperBound..<u.endIndex) else { return nil }
        var slug = String(u[ini.upperBound...])
        for marca in ["?", "#"] {
            if let r = slug.range(of: marca) { slug = String(slug[..<r.lowerBound]) }
        }
        while slug.hasSuffix("/") { slug.removeLast() }
        guard !slug.isEmpty else { return nil }
        var variante = 0
        if let v = u.range(of: "var=") {
            let digitos = u[v.upperBound...].prefix { $0.isNumber }
            if let n = Int(digitos) { variante = n }
        }
        return (slug, variante)
    }

    // MARK: - Descarga

    static func importar(url: String) async -> Resultado {
        guard let r = ruta(url) else {
            return Resultado(error: "Esa dirección no parece una build de D4Builds.")
        }
        let pagina = "https://d4builds.gg/page-data/builds/\(r.slug)/page-data.json"
        guard let crudo = await CatalogoMaxroll.texto(pagina),
              let json = objeto(crudo),
              let seo = buscar("seoId", en: json) as? String, !seo.isEmpty else {
            return Resultado(error: "No he podido leer esa página de D4Builds. Espera a que cargue y vuelve a pulsar «Crear build».")
        }
        let documento = "https://firestore.googleapis.com/v1/projects/\(proyecto)"
            + "/databases/(default)/documents/builds/\(seo)?key=\(claveAPI)"
        guard let crudo2 = await CatalogoMaxroll.texto(documento),
              let json2 = objeto(crudo2),
              let campos = buscar("fields", en: json2) as? [String: Any],
              let raiz = desenrollar(campos) as? [String: Any] else {
            return Resultado(error: "No he podido cargar los datos de esa build en D4Builds.")
        }
        // Los glifos se traducen con el catálogo de Maxroll; si no se puede, se quedan en inglés.
        _ = await CatalogoMaxroll.cargar()
        return construir(raiz, variante: r.variante)
    }

    // MARK: - Build

    private static func construir(_ todo: [String: Any], variante: Int) -> Resultado {
        var avisos: [String] = []
        var doc = todo
        if variante > 0 {
            let variantes = (todo["variants"] as? [Any] ?? []).compactMap { $0 as? [String: Any] }
            if variante - 1 < variantes.count {
                doc = variantes[variante - 1]
            } else {
                avisos.append("La web no tiene la variante \(variante): se ha usado la principal.")
            }
        }
        guard let clase = Clase(rawValue: doc["class"] as? String ?? "") else {
            let que = doc["class"] as? String ?? "?"
            return Resultado(error: "No sé qué clase es «\(que)».")
        }

        let base = (doc["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let varianteNombre = (doc["variantName"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        var nombre = base.isEmpty ? "Build de D4Builds" : base
        if !varianteNombre.isEmpty { nombre += " · " + varianteNombre }

        let gear = tabla(doc, "gear") ?? [:]
        let nuevos = tabla(doc, "newStats") ?? [:]
        let templados = tabla(doc, "temperingStats") ?? [:]
        let gemas = tabla(doc, "newGems") ?? [:]
        let santificacion = tabla(doc, "sanctification") ?? [:]
        let horadrico = tabla(doc, "horadricAffix") ?? [:]
        let ensangrentados = tabla(doc, "bloodiedAffixes") ?? [:]
        let mayores = tabla(doc, "greaterAffixes") ?? [:]
        let maestrias = tabla(doc, "masterworking") ?? [:]

        let claves = Set(gear.keys).union(nuevos.keys).union(templados.keys).union(gemas.keys)
            .union(santificacion.keys).union(horadrico.keys).union(ensangrentados.keys)

        var equipo: [Ranura: Objeto] = [:]
        var metas: [Ranura: Meta] = [:]
        for clave in claves.sorted() {
            let pieza = gear[clave] as? String
            var lineas: [LineaAfijo] = []
            var prioridades: [Stat] = []
            for s in textos(nuevos, clave) {
                let t = trozar(s)
                let st = statOpcional(t.nombre)
                lineas.append(LineaAfijo(stat: st ?? .fuerza, valor: 0, tipo: .normal, simbolo: nil,
                                         nombre: t.nombre, valorTexto: t.valor ?? "—"))
                if let st, !prioridades.contains(st) { prioridades.append(st) }
            }
            for s in textos(templados, clave) {
                lineas.append(LineaAfijo(stat: stat(s), valor: 0, tipo: .herrero, simbolo: nil,
                                         nombre: s, valorTexto: "—"))
            }
            let extra = listaDe(santificacion[clave]) + listaDe(horadrico[clave]) + listaDe(ensangrentados[clave])
            for s in extra {
                lineas.append(LineaAfijo(stat: stat(s), valor: 0, tipo: .normal, simbolo: nil,
                                         nombre: s, valorTexto: "—"))
            }
            let engarces = textos(gemas, clave).map { engarce($0) }
            guard pieza != nil || !lineas.isEmpty || !engarces.isEmpty else { continue }
            guard let r = ranuraDe(clave, clase: clase) else {
                avisos.append("No sé en qué hueco va «\(clave)»: esa pieza no se ha guardado.")
                continue
            }
            guard equipo[r] == nil else {
                avisos.append("La web trae «\(clave)» y ya había algo en \(r.rawValue.lowercased()).")
                continue
            }
            // Nombre del juego en castellano; si no está en la tabla, se deja el de la web.
            let oficial = pieza.flatMap { NombresOficiales.es($0) }
            var o = Objeto(nombre: oficial ?? pieza ?? "", tipo: "Legendario", poder: 0, stats: [:], texto: "")
            o.lineas = lineas.isEmpty ? nil : lineas
            o.engarces = engarces
            o.recalcular()
            equipo[r] = o

            var m = Meta()
            m.nombre = oficial ?? pieza
            m.poderIngles = pieza
            m.poder = oficial ?? ""
            m.prioridades = prioridades
            m.afijosLibres = lineas.isEmpty ? nil : lineas
            m.engarces = engarces
            m.tipo = "Legendario"
            metas[r] = m
        }

        // Afijos mayores y maestría: la web los marca, pero no da sus números.
        var nMayores = 0, nMaestrias = 0
        for k in mayores.keys { nMayores += textos(mayores, k).filter { $0 == "1" }.count }
        for k in maestrias.keys { nMaestrias += textos(maestrias, k).filter { $0 == "1" }.count }
        if nMayores > 0 || nMaestrias > 0 {
            var partes: [String] = []
            if nMayores > 0 { partes.append("\(nMayores) afijos mayores") }
            if nMaestrias > 0 { partes.append("\(nMaestrias) afijos con golpe maestro") }
            avisos.append("La web marca " + partes.joined(separator: " y ")
                + ", pero no sus números: no se han podido copiar.")
        }

        var habilidades: [String: EstadoHabilidad] = [:]
        var sinTraducir: [String] = []
        for s in textos(doc, "skills") {
            let es = HabilidadesWebES.es(s, clase: clase)
            if es == s { sinTraducir.append(s) }
            habilidades[es] = EstadoHabilidad(puntos: 0, usa: true)
        }
        if !sinTraducir.isEmpty {
            avisos.append("Habilidades que no he sabido traducir: " + sinTraducir.joined(separator: ", ") + ".")
        }

        var paragon: Paragon? = nil
        if let p = paragonDe(doc, clase: clase, avisos: &avisos) { paragon = p }

        var dijes: [Nodo] = []
        var selloTextos = textos(doc, "sealStats")
        if let s = tabla(doc, "seal") {
            let v = (s["value"] as? [Any] ?? []).compactMap { $0 as? String }
            if !v.isEmpty { selloTextos = v }
        }
        if !selloTextos.isEmpty {
            var n = Nodo()
            n.nombre = "Sello"
            n.texto = selloTextos.joined(separator: "\n")
            n.sello = true
            dijes.append(n)
        }
        let charms = doc["charms"] as? [Any] ?? []
        let porHueco = tabla(doc, "charmStats") ?? [:]
        for (i, c) in charms.enumerated() {
            let titulo: String
            if let s = c as? String { titulo = s }
            else if let o = c as? [String: Any], let s = o["name"] as? String { titulo = s }
            else { continue }
            var n = Nodo()
            n.nombre = titulo
            n.hueco = i
            let st = textos(porHueco, String(i))
            if !st.isEmpty { n.texto = st.joined(separator: "\n") }
            dijes.append(n)
        }

        if let exp = doc["expertise"] as? String, !exp.trimmingCharacters(in: .whitespaces).isEmpty {
            avisos.append("Pericia recomendada: \(exp.trimmingCharacters(in: .whitespaces)).")
        }
        if let mer = doc["mercenary2"] as? String, !mer.trimmingCharacters(in: .whitespaces).isEmpty {
            avisos.append("Mercenario: \(mer.trimmingCharacters(in: .whitespaces)).")
        }
        var partesFecha: [String] = []
        if let s = doc["season"] as? String, !s.isEmpty { partesFecha.append("Temporada \(s)") }
        if let u = doc["lastUpdated"] as? String, !u.isEmpty { partesFecha.append("actualizada en la web el \(u)") }
        if !partesFecha.isEmpty { avisos.append(partesFecha.joined(separator: ", ") + ".") }
        if let n = doc["notes"] as? String { avisos += notas(n) }

        if equipo.isEmpty && paragon == nil && habilidades.isEmpty {
            return Resultado(error: "No veo equipo, habilidades ni Paragon en esa build.")
        }

        var b = Build(nombre: NombreBuild.es(nombre))
        b.clase = clase
        b.metas = metas
        if !equipo.isEmpty { b.equipo = equipo }
        b.paragon = paragon
        if !habilidades.isEmpty {
            var d = DatosDano()
            d.misHabilidades = habilidades
            b.dano = d
        }
        if !dijes.isEmpty { b.dijes = dijes }
        b.avisos = avisos.isEmpty ? nil : avisos
        return Resultado(build: b)
    }

    // MARK: - Piezas

    /// Hueco de la app para cada nombre de ranura que usa D4Builds.
    private static func ranuraDe(_ clave: String, clase: Clase) -> Ranura? {
        if let r = Importador.ranuras[clave] { return r.adaptada(a: clase) }
        switch clave {
        case "Weapon", "Main Hand", "Mainhand":
            return clase == .barbaro ? nil : .manoDerecha
        case "Offhand", "Shield", "Focus", "Source", "Totem":
            return .manoIzquierda
        default:
            return nil
        }
    }

    /// «1h Mace: 196.3% Overpower Damage» → («1h Mace: Overpower Damage», «196,3 %»).
    /// Si al quitar el número la frase se queda coja (termina en «by», «per»…), se deja entera.
    private static func trozar(_ bruto: String) -> (nombre: String, valor: String?) {
        let s = bruto.trimmingCharacters(in: .whitespacesAndNewlines)
        let patron = #"([0-9]+(?:[.,][0-9]+)?)(?![0-9a-zA-Z])\s*(%|seconds?|yards?|meters?|charges?|stacks?|points?)?(?![a-zA-Z])"#
        guard let re = try? NSRegularExpression(pattern: patron, options: .caseInsensitive),
              let m = re.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)),
              let r = Range(m.range, in: s),
              let rc = Range(m.range(at: 1), in: s),
              let numero = Double(String(s[rc]).replacingOccurrences(of: ",", with: ".")) else {
            return (s, nil)
        }
        let conPorcentaje = String(s[r]).contains("%")
        var nombre = (String(s[..<r.lowerBound]) + String(s[r.upperBound...]))
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let preposiciones: Set<String> = ["by", "per", "for", "of", "in", "to", "with", "and", "or",
                                          "up", "the", "a", "an", "while", "when", "from", "into",
                                          "than", "at", "on"]
        let ultima = nombre.lowercased().components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }.last ?? ""
        if nombre.isEmpty || preposiciones.contains(ultima) { nombre = s }
        let valor = conPorcentaje ? numeroES(numero) + " %" : numeroES(numero)
        return (nombre, valor)
    }

    private static let formatoNumero: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.usesGroupingSeparator = false
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 6
        return f
    }()

    /// Número con coma decimal y sin separador de miles («196,3»).
    private static func numeroES(_ v: Double) -> String {
        formatoNumero.string(from: NSNumber(value: v)) ?? String(v)
    }

    /// Dato de la app para el nombre de un afijo de la web. `nil` si no se atreve: mejor no ponerlo.
    private static func statOpcional(_ nombre: String) -> Stat? {
        if let s = Importador.stats[nombre] { return s }
        let n = Lector.normaliza(nombre)
        if n.contains("resist") {
            if n.contains("fisic") || n.contains("physical") { return .resFisico }
            if n.contains("fuego") || n.contains("fire") || n.contains("infernal") { return .resFuego }
            if n.contains("frio") || n.contains("cold") { return .resFrio }
            if n.contains("rayo") || n.contains("lightning") { return .resRayos }
            if n.contains("veneno") || n.contains("poison") { return .resVeneno }
            if n.contains("sombra") || n.contains("shadow") { return .resSombra }
            return .resTodos
        }
        if n.contains("critical strike chance") { return .probCritico }
        if n.contains("critical strike damage") { return .danoCritico }
        if n.contains("cooldown reduction") { return .reutilizacion }
        if n.contains("movement speed") { return .velMovimiento }
        if n.contains("attack speed") { return .velAtaque }
        if n.contains("resource generation") { return .genRecursos }
        if n.contains("maximum resource") { return .recursoMaximo }
        if n.contains("resource cost") { return .costeRecursos }
        if n.contains("maximum life") || n.contains("vida maxima") { return .vida }
        if n.contains("armadura") || n.contains("armor") { return .armadura }
        if n.contains("fuerza") || n.contains("strength") { return .fuerza }
        if n.contains("inteligencia") || n.contains("intelligence") { return .inteligencia }
        if n.contains("destreza") || n.contains("dexterity") { return .destreza }
        if n.contains("voluntad") || n.contains("willpower") { return .voluntad }
        if n.contains("generacion de furia") || n.contains("fury regeneration") { return .regenFuria }
        return nil
    }

    private static func stat(_ nombre: String) -> Stat { statOpcional(nombre) ?? .fuerza }

    /// Gema o runa de la web en el nombre que usa la app (las runas llevan «Runa» delante).
    private static func engarce(_ nombre: String) -> String {
        if let es = ImportadorOPGG.gemas[nombre] { return es }
        if CatalogoObjetos.esRuna(nombre) { return "Runa " + nombre }
        return nombre
    }

    // MARK: - Paragon

    private static func paragonDe(_ doc: [String: Any], clase: Clase, avisos: inout [String]) -> Paragon? {
        guard let p = tabla(doc, "paragon") else { return nil }
        var brutas = (p["boards"] as? [Any] ?? []).compactMap { $0 as? [String: Any] }
        guard !brutas.isEmpty else { return nil }
        brutas.sort { a, b in
            let nx = numero(a["boardNumber"])
            let ny = numero(b["boardNumber"])
            if let x = nx, let y = ny, x != y { return x < y }
            let wx = (a["name"] as? String ?? "").lowercased()
            let wy = (b["name"] as? String ?? "").lowercased()
            let ix = wx.contains("start") || wx.contains("inicial")
            let iy = wy.contains("start") || wy.contains("inicial")
            if ix != iy { return ix }
            return wx < wy
        }
        var planos: [String: PlanoTablero] = [:]
        var claves: [String] = []
        var tableros: [Tablero] = []
        var glifosSinTraducir: [String] = []
        for b in brutas {
            let web = (b["name"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !web.isEmpty, let pl = Planos.buscar(web, clase: clase) else {
                avisos.append("No encuentro el tablero «\(web)» del Paragon.")
                continue
            }
            var t = Tablero()
            t.nombre = pl.nombre
            t.planoID = pl.id
            let giro = numero(b["rotation"]) ?? 0
            t.giro = ((giro / 90) % 4 + 4) % 4
            if let x = numero(b["x"]) { t.mapaX = x }
            if let y = numero(b["y"]) { t.mapaY = y }
            if let n = numero(b["glyphLevel"]) { t.glifoNivel = n }
            let g = (b["glyph"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !g.isEmpty {
                if let es = CatalogoMaxroll.glifoES(g, clase: clase) {
                    t.glifo = es
                } else {
                    t.glifo = g
                    if !glifosSinTraducir.contains(g) { glifosSinTraducir.append(g) }
                }
            }
            var k = Comparador.clave(web)
            if k.isEmpty { k = Comparador.clave(pl.en) }
            planos[k] = pl
            planos[Comparador.clave(pl.en)] = pl
            planos[Comparador.clave(pl.es)] = pl
            claves.append(k)
            tableros.append(t)
        }
        guard !tableros.isEmpty else { return nil }
        // La app pone el tablero inicial en (0, 0): el resto se mueve con él para conservar el dibujo de la web.
        // En D4Builds la `y` crece hacia arriba y en el mapa de la app hacia abajo: por eso se invierte.
        if let x0 = tableros[0].mapaX, let y0 = tableros[0].mapaY {
            for i in tableros.indices {
                tableros[i].mapaX = tableros[i].mapaX.map { $0 - x0 }
                tableros[i].mapaY = tableros[i].mapaY.map { y0 - $0 }
            }
        }
        if tableros.contains(where: { $0.mapaX == nil || $0.mapaY == nil }) {
            avisos.append("La web no trae la posición de algún tablero: comprueba el mapa.")
        }
        if !glifosSinTraducir.isEmpty {
            avisos.append("Glifos que no he sabido traducir: " + glifosSinTraducir.joined(separator: ", ") + ".")
        }

        // «startingboard_r15c11» → tablero + casilla ((fila - 1) * ancho + (columna - 1)).
        var marcadas: [String: [Int]] = [:]
        for t in (p["selectedTiles"] as? [Any] ?? []).compactMap({ $0 as? String }) {
            guard let guion = t.firstIndex(of: "_") else { continue }
            let k = Comparador.clave(String(t[..<guion]))
            let resto = String(t[t.index(after: guion)...])
            guard let re = try? NSRegularExpression(pattern: #"r(\d+)c(\d+)"#),
                  let m = re.firstMatch(in: resto, range: NSRange(resto.startIndex..., in: resto)),
                  let rf = Range(m.range(at: 1), in: resto),
                  let rc = Range(m.range(at: 2), in: resto),
                  let fila = Int(resto[rf]), let col = Int(resto[rc]) else { continue }
            let ancho = planos[k]?.ancho ?? 21
            marcadas[k, default: []].append((fila - 1) * ancho + (col - 1))
        }
        var gastados = 0
        for i in tableros.indices {
            let lista = (marcadas[claves[i]] ?? []).sorted()
            guard !lista.isEmpty else { continue }
            tableros[i].activosLista = lista
            tableros[i].puntos = lista.count
            gastados += lista.count

            let plano = planos[claves[i]]
            tableros[i].nodosLista = plano.map { p in
                lista.compactMap { casilla -> Nodo? in
                    guard let n = p.porIndice[casilla], n.tipo != .normal,
                          n.tipo != .puerta, n.tipo != .hueco else { return nil }
                    var nombre = p.nombreEs(n)
                    if n.tipo == .raro, let raro = GuiaNodos.raro(p.id, n.nombre) { nombre = raro.es }
                    if n.tipo == .legendario, let leyenda = GuiaNodos.legendario(p.id) { nombre = leyenda.nombre }
                    let oficial = Traductor.es(n.nombre)
                    if oficial != n.nombre { nombre = oficial }
                    guard !nombre.isEmpty else { return nil }
                    var nodo = Nodo()
                    nodo.nombre = nombre
                    nodo.texto = n.nombre
                    return nodo
                }
            }
        }
        var res = Paragon()
        res.tableros = tableros
        res.gastados = gastados
        return res
    }

    // MARK: - Notas de la web

    private static func notas(_ t: String) -> [String] {
        var s = t
        if let re = try? NSRegularExpression(pattern: #"#\[([^\]]*)\]\[([^\]]*)\]#"#) {
            s = re.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s),
                                            withTemplate: "$2 ($1)")
        }
        s = s.replacingOccurrences(of: "**", with: "")
        if let re = try? NSRegularExpression(pattern: #"~([^~]+)~"#) {
            s = re.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s),
                                            withTemplate: "$1")
        }
        var salida: [String] = []
        for linea in s.components(separatedBy: .newlines) {
            var l = linea.trimmingCharacters(in: .whitespacesAndNewlines)
            while let c = l.first, c == "#" || c == "-" || c == "*" || c == ">" {
                l = String(l.dropFirst()).trimmingCharacters(in: .whitespaces)
            }
            guard !l.isEmpty else { continue }
            salida.append(l)
            if salida.count >= 60 {
                salida.append("… (la nota sigue en la web)")
                break
            }
        }
        return salida
    }

    // MARK: - JSON

    private static func objeto(_ s: String) -> [String: Any]? {
        guard let d = s.data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: d)) as? [String: Any]
    }

    private static func buscar(_ clave: String, en v: Any?) -> Any? {
        if let d = v as? [String: Any] {
            if let x = d[clave] { return x }
            for (_, val) in d { if let x = buscar(clave, en: val) { return x } }
        } else if let a = v as? [Any] {
            for val in a { if let x = buscar(clave, en: val) { return x } }
        }
        return nil
    }

    /// Firestore devuelve cada valor envuelto (`{"stringValue": "…"}`); esto lo deja como JSON llano.
    /// Los nulos se descartan: en las listas marcan hueco vacío, que para nosotros no es un afijo.
    private static func desenrollar(_ v: Any?) -> Any? {
        if v == nil || v is NSNull { return nil }
        guard let d = v as? [String: Any] else { return v }
        if let s = d["stringValue"] as? String { return s }
        if let b = d["booleanValue"] as? Bool { return b }
        if d["nullValue"] != nil { return nil }
        if let s = d["integerValue"] as? String {
            if let i = Int(s) { return i }
            return Double(s)
        }
        if let i = d["integerValue"] as? Int { return i }
        if let s = d["doubleValue"] as? String { return Double(s) }
        if let x = d["doubleValue"] as? Double { return x }
        if let a = d["arrayValue"] as? [String: Any] {
            return (a["values"] as? [Any] ?? []).compactMap { desenrollar($0) }
        }
        if let m = d["mapValue"] as? [String: Any] { return desenrollar(m["fields"]) }
        var r: [String: Any] = [:]
        for (k, val) in d { if let x = desenrollar(val) { r[k] = x } }
        return r
    }

    private static func tabla(_ d: [String: Any], _ k: String) -> [String: Any]? { d[k] as? [String: Any] }

    /// La web guarda algunos números como texto y otros como número: se admiten los dos.
    private static func numero(_ v: Any?) -> Int? {
        if let s = v as? String { return Int(s) }
        return (v as? NSNumber)?.intValue
    }

    private static func textos(_ d: [String: Any], _ k: String) -> [String] {
        (d[k] as? [Any] ?? []).compactMap { $0 as? String }
    }

    private static func listaDe(_ v: Any?) -> [String] {
        if let s = v as? String { return [s] }
        if let a = v as? [Any] { return a.compactMap { $0 as? String } }
        return []
    }
}
