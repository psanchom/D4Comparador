import Foundation

// MARK: [x]% que se leen solos del texto de aspectos y únicos

extension Datos {
    /// Multiplicadores reconocidos en el texto de una pieza. `conHabilidad` = contar los que solo valen
    /// para la habilidad elegida (las tolvaneras no los reciben).
    func leerAspecto(_ o: Objeto, conHabilidad: Bool = true) -> [(valor: Double, motivo: String)] {
        // Si has puesto el [x]% a mano (aunque sea 0), manda lo tuyo.
        guard o.multPoder == nil else { return [] }
        let texto = Lector.normaliza(o.aspecto + " " + o.poderUnico).replacingOccurrences(of: "\n", with: " ")
        guard !texto.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }
        let n = #"([0-9][0-9.,]*)\s*%"#
        var r: [(valor: Double, motivo: String)] = []

        let nombreHabilidad = habilidadParaCalculo.nombre
        let habilidad = Lector.normaliza(nombreHabilidad).trimmingCharacters(in: .whitespaces)
        if conHabilidad && !habilidad.isEmpty {
            let p = NSRegularExpression.escapedPattern(for: habilidad) + " inflige un " + n + " mas de dano"
            for v in Lector.numeros(p, en: texto) { r.append((v, "solo \(nombreHabilidad)")) }
        }
        // La furia solo es del Bárbaro: en las demás clases no hay casilla de furia y estos aspectos no salen.
        if clase == .barbaro, !(dano.sinFuria ?? false) {
            for v in Lector.numeros("infligen un " + n + " mas de dano por cada punto de furia", en: texto) {
                r.append((v * 100, "con 100 de furia"))
            }
        }
        for v in Lector.numeros(#"aumenta tu dano un [0-9][0-9.,]*\s*% durante [^.]*?maximo de un "# + n, en: texto) {
            r.append((v, "con las acumulaciones al máximo"))
        }
        // «Cuando obtienes vesania…»: en el Bárbaro depende de los gritos/Cólera; en las demás clases, de «Tengo vesania».
        let conVesania = clase == .barbaro ? dano.sinGritos != true : dano.vesaniaCombate == true
        if conVesania {
            for v in Lector.numeros(#"cuando obtienes vesania[^.]*?otorga un "# + n + " mas de dano", en: texto) {
                r.append((v, "con vesanía activa"))
            }
        }
        return r
    }

    func efectosTextoAspectos(equipo otro: [Ranura: Objeto]? = nil, conHabilidad: Bool = true) -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        for r in Ranura.allCases {
            guard let o = (otro ?? equipo)[r] else { continue }
            for x in leerAspecto(o, conHabilidad: conHabilidad) {
                e.mult.append(x.valor)
                e.lineas.append(LineaGlifoDano(glifo: "\(r.rawValue) · \(o.nombre)", texto: "+\(formato(x.valor))%[x] leído del texto",
                                               simbolo: "✓", motivo: x.motivo))
            }
        }
        return e
    }

    /// La pieza tiene aspecto o poder y ninguna parte de él entra en el cálculo.
    func aspectoSinContar(_ o: Objeto) -> Bool {
        let texto = Lector.normaliza(o.aspecto + " " + o.poderUnico).replacingOccurrences(of: "\n", with: " ")
        if texto.trimmingCharacters(in: .whitespaces).isEmpty || o.multPoder != nil { return false }
        if texto.contains("mientras canalizas") || texto.contains("tolvaneras infligen") { return false }
        return leerAspecto(o).isEmpty
    }
}
