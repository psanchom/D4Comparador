import Foundation

/// Lee el cuadro de texto de un objeto (sello, dije…) a partir de las líneas del OCR, de arriba abajo.
/// Se queda con el título (las líneas en mayúsculas justo encima del tipo), y deja fuera el ruido de
/// alrededor (nombre del jugador, pestañas, «Requiere nivel», «Valor», botones).
enum LectorFicha {
    static func leer(_ lineas: [String]) -> (nombre: String, texto: String) {
        let norm = lineas.map { Lector.normaliza($0) }
        // La línea «NNN de poder de objeto» va justo debajo del tipo; el tipo, debajo del título.
        guard let poder = norm.firstIndex(where: { $0.contains("poder de objeto") }), poder >= 1 else {
            return (lineas.first ?? "", lineas.dropFirst().joined(separator: "\n"))
        }
        let tipo = poder - 1
        var titulo: [String] = []
        var i = tipo - 1
        var saltos = 0
        while i >= 0 && titulo.count < 3 {
            if esTitulo(lineas[i]) {
                titulo.insert(lineas[i], at: 0)
            } else if saltos == 0 && !titulo.isEmpty {
                saltos = 1          // una línea de ruido entre dos líneas del título
            } else {
                break
            }
            i -= 1
        }
        if titulo.isEmpty { return (lineas[tipo], lineas[(tipo + 1)...].joined(separator: "\n")) }
        var cuerpo: [String] = [lineas[tipo]]
        var j = poder
        while j < lineas.count {
            let n = norm[j]
            if n.hasPrefix("requiere nivel") || n.hasPrefix("valor") { break }
            cuerpo.append(lineas[j])
            j += 1
        }
        return (titulo.joined(separator: " "), cuerpo.joined(separator: "\n"))
    }

    private static func esTitulo(_ s: String) -> Bool {
        let letras = s.filter(\.isLetter)
        guard letras.count >= 3 else { return false }
        let mayus = letras.filter(\.isUppercase).count
        return Double(mayus) / Double(letras.count) >= 0.8
    }
}

extension Nodo {
    /// Es el sello horádrico (marcado a mano o detectado por su nombre).
    var esSello: Bool {
        sello == true || Lector.normaliza(nombre + " " + texto).contains("sello horadrico")
    }

    /// Huecos de dije que da, si el texto dice «Desbloquea N huecos de dije».
    var huecosQueDa: Int? {
        let t = Lector.normaliza(texto + " " + nombre)
        return Lector.numeros(#"desbloquea ([0-9]+) huecos? de dije"#, en: t).first.map { Int($0) }
    }

    /// Huecos de dije que da el sello: los de su texto o, si no los dice, los que se pusieron a mano (4 por defecto).
    var huecosTotales: Int {
        let manual = UserDefaults.standard.object(forKey: "dijeHuecos") as? Int
        return min(6, max(0, huecosQueDa ?? huecosManual ?? manual ?? 4))
    }

    /// El texto dice que es un sello (aunque no se haya marcado a mano).
    var pareceSello: Bool {
        if esSello || huecosQueDa != nil { return true }
        return Lector.normaliza(nombre + " " + texto).contains("sello")
    }

    /// El texto dice que es un dije y no un sello.
    var pareceDije: Bool {
        guard !pareceSello else { return false }
        return Lector.normaliza(nombre + " " + texto).contains("dije")
    }
}
