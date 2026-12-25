import Foundation

/// Valores de daño que la app puede deducir sola del equipo, del Paragon y de la habilidad elegida.
/// Solo se usan para rellenar lo que falte en la hoja del personaje; si un valor está puesto a mano,
/// manda el valor puesto a mano.
enum DanoAutomatico {
    /// Porcentaje de daño de arma por golpe que describe el árbol de habilidades (p. ej. «3.556 [71,5%]»).
    static func porcentajeHabilidad(_ nombre: String) -> Double? {
        if let h = ArbolHabilidades.buscar(nombre) {
            let d = h.descripcion
            // En los textos del árbol el porcentaje de daño de arma va entre corchetes: [71,5%].
            if let v = Lector.numeros(#"\[([0-9][0-9.,]*)\s*%\]"#, en: d).first { return v }
            // Respaldo para textos que digan «inflige un 120% de daño» en negrita.
            if let v = Lector.numeros(#"(?:inflig\w*|hace|hacen)[^*]{0,90}\*\*([0-9][0-9.,]*)\s*%\*\*\s*(?:de\s+)?da[nñ]o"#, en: d).first { return v }
        }
        // Otras clases: descripción en español de sus habilidades (DatosES).
        if let d = DatosES.habilidad(nombre),
           let v = Lector.numeros(#"(?:inflig\w*|hace|hacen)\s+(?:un\s+)?([0-9][0-9.,]*)\s*%\s*(?:de\s+)?da[nñ]o"#,
                                   en: Lector.normaliza(d)).first {
            return v
        }
        return nil
    }

    static func elementoHabilidad(_ nombre: String) -> Campo? {
        guard let h = ArbolHabilidades.buscar(nombre) else { return nil }
        let t = Lector.normaliza(h.tipo)
        if t.contains("fisico") { return nil }
        if t.contains("fuego") { return .danoFuego }
        if t.contains("rayo") || t.contains("relampago") { return .danoRayos }
        if t.contains("frio") || t.contains("hielo") || t.contains("escarcha") { return .danoFrio }
        if t.contains("sagrado") { return .danoSagrado }
        if t.contains("veneno") { return .danoVeneno }
        if t.contains("sombra") || t.contains("oscur") { return .danoSombra }
        return nil
    }

    private static func esDeDano(_ nombre: String) -> Bool {
        porcentajeHabilidad(nombre) != nil
    }

    /// Habilidad efectiva para el cálculo: si el % está vacío se deduce del árbol de habilidades;
    /// si la elegida no hace daño y tienes una habilidad de daño marcada como usada, se usa esa.
    static func habilidadEfectiva(_ d: DatosDano, clase: Clase) -> Habilidad {
        var h = d.habilidad
        if h.porcentaje > 0 {
            if h.elemento == nil { h.elemento = elementoHabilidad(h.nombre) }
            return h
        }
        if let p = porcentajeHabilidad(h.nombre) {
            h.porcentaje = p
            if h.elemento == nil { h.elemento = elementoHabilidad(h.nombre) }
            return h
        }
        // La habilidad puesta no tiene daño (por ejemplo un grito): busca una usada que sí lo tenga.
        let usadas = (d.misHabilidades ?? [:]).filter { $0.value.usa || $0.value.puntos > 0 }
        let candidatas = usadas.keys.filter { esDeDano($0) }
        let ordenadas = candidatas.sorted { a, b in
            let ca = ArbolHabilidades.buscar(a)?.categoria ?? CatalogoHabilidades.buscar(a)?.categoria ?? ""
            let cb = ArbolHabilidades.buscar(b)?.categoria ?? CatalogoHabilidades.buscar(b)?.categoria ?? ""
            let pa = ca == "Principal" ? 0 : 1
            let pb = cb == "Principal" ? 0 : 1
            if pa != pb { return pa < pb }
            let ta = Lector.normaliza(a).contains("torbellino") ? 0 : 1
            let tb = Lector.normaliza(b).contains("torbellino") ? 0 : 1
            if ta != tb { return ta < tb }
            return a < b
        }
        if let nombre = ordenadas.first, let p = porcentajeHabilidad(nombre) {
            let arbol = ArbolHabilidades.buscar(nombre)
            h.nombre = arbol?.nombre ?? nombre
            h.porcentaje = p
            h.elemento = elementoHabilidad(h.nombre)
        }
        return h
    }

    static func velocidadDeArma(_ o: Objeto) -> Double? {
        if let v = o.velocidadArma, Dano.velocidadValida(v) { return v }
        let t = Lector.normaliza(o.texto)
        if let v = Lector.numeros(#"([0-9][0-9.,]*)\s*ataques por segundo"#, en: t).first,
           Dano.velocidadValida(v) { return v }
        // Estimación si la pieza antigua no guardó la velocidad.
        return Lector.normaliza(o.tipo).contains("dos manos") ? 0.9 : 1.1
    }

    /// Ranuras de arma que corresponden al tipo de arma que usa la habilidad.
    static func ranurasDeArma(_ campo: Campo, clase: Clase) -> [Ranura] {
        switch campo {
        case .armaCortante: return clase == .barbaro ? [.cortante2M] : [.manoDerecha]
        case .armaContundente: return clase == .barbaro ? [.contundente2M] : [.manoDerecha]
        case .armaDoble: return [.manoDerecha, .manoIzquierda]
        default: return []
        }
    }
}

extension Datos {
    /// Valores que se pueden deducir del equipo, del Paragon y de las armas puestas.
    func valoresDeducidos(equipo otroEquipo: [Ranura: Objeto]? = nil, habilidad: Habilidad? = nil) -> [Campo: Double] {
        let items = otroEquipo ?? equipo
        var v: [Campo: Double] = [:]
        func suma(_ s: Stat) -> Double {
            items.values.reduce(0) { $0 + ($1.stats[s] ?? 0) }
        }

        // Afijos aditivos del equipo.
        let fuerzaEquipo = suma(.fuerza) + suma(.todasEstadisticas)
        if fuerzaEquipo > 0 { v[.fuerza, default: 0] += fuerzaEquipo }
        v[.probCritico, default: 0] += 5 + suma(.probCritico)
        v[.danoCritico, default: 0] += 50 + suma(.danoCritico)
        if suma(.danoVulnerable) > 0 { v[.vulnerable, default: 0] += suma(.danoVulnerable) }
        if suma(.danoTodo) > 0 { v[.todo, default: 0] += suma(.danoTodo) }
        if suma(.velAtaque) > 0 { v[.velAtaque, default: 0] += suma(.velAtaque) }

        // Nodos activos del Paragon (solo los que se pueden atribuir a la hoja).
        for i in miParagon.tableros.indices {
            guard let plano = planoActual(buildID: nil, indice: i) else { continue }
            let activos = marcas(mios: true, buildID: nil, indice: i)
            guard !activos.isEmpty else { continue }
            let total = ParagonCalculo.total(plano: plano, activos: activos, tablero: miParagon.tableros[safe: i])
            for (k, x) in total {
                if let c = ParagonCalculo.campos[k] { v[c, default: 0] += x }
            }
        }

        // Daño base y velocidad del arma que usa la habilidad, a partir de las armas puestas.
        let h = habilidad ?? DanoAutomatico.habilidadEfectiva(dano, clase: clase)
        let armas = DanoAutomatico.ranurasDeArma(h.arma, clase: clase).compactMap { items[$0] }
        let golpes = armas.compactMap { o -> Double? in
            guard let dps = o.dps, dps > 0, let vel = DanoAutomatico.velocidadDeArma(o) else { return nil }
            return dps / max(vel, 0.1)
        }
        if !golpes.isEmpty {
            v[h.arma] = golpes.reduce(0, +) / Double(golpes.count)
        }
        if let vel = armas.compactMap({ DanoAutomatico.velocidadDeArma($0) }).first {
            v[.velArma] = vel
        }
        return v
    }

    /// Aplica al cálculo los valores deducidos que falten en la hoja. No modifica lo guardado.
    func completarDano(_ original: DatosDano, conEquipo eq: [Ranura: Objeto]? = nil) -> DatosDano {
        guard original.usaAutomaticos else { return original }
        var d = original
        // % escrito a mano para esta misma habilidad (0 si se ha deducido).
        let escrito = d.habilidad.porcentaje
        d.habilidad = DanoAutomatico.habilidadEfectiva(d, clase: clase)
        aplicarRango(&d.habilidad, escrito: escrito, conEquipo: eq)
        let auto = valoresDeducidos(equipo: eq, habilidad: d.habilidad)
        for (c, valor) in auto where valor != 0 {
            let actual = d.valores[c] ?? 0
            if actual == 0 { d.valores[c] = valor }
        }
        if let v = d.valores[.velArma], !Dano.velocidadValida(v) {
            if let buena = auto[.velArma] { d.valores[.velArma] = buena } else { d.valores[.velArma] = nil }
        }
        return d
    }

    /// Ajusta la hoja de daño guardada al abrir las pantallas de daño: quita una velocidad de arma imposible
    /// (la sustituyen la del arma equipada o 1) y los ceros escritos, que cuentan como dato vacío para que
    /// los puedan completar los datos automáticos. No rellena valores: de eso se encarga `completarDano` al calcular.
    func autoAjustar() {
        var v = dano.valores
        if let x = v[.velArma], !Dano.velocidadValida(x) { v[.velArma] = nil }
        let limpio = v.filter { $0.value != 0 }
        guard limpio != dano.valores else { return }
        dano.valores = limpio
    }

    /// Valores que está usando el cálculo ahora mismo y que no están escritos en la hoja.
    func valoresAutomaticosUsados() -> [Campo: Double] {
        guard dano.usaAutomaticos else { return [:] }
        let efectivo = completarDano(dano)
        var res: [Campo: Double] = [:]
        for (c, v) in efectivo.valores where v != 0 {
            if (dano.valores[c] ?? 0) == 0 { res[c] = v }
        }
        return res
    }

    /// Habilidad que está usando el cálculo (puede ser la deducida automáticamente).
    var habilidadParaCalculo: Habilidad {
        guard dano.usaAutomaticos else { return dano.habilidad }
        return DanoAutomatico.habilidadEfectiva(dano, clase: clase)
    }

    /// Copia de los datos de daño con la habilidad ya deducida, para evaluar efectos y glifos.
    var danoParaEfectos: DatosDano {
        var d = dano
        d.habilidad = habilidadParaCalculo
        return d
    }
}
