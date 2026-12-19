import SwiftUI

// MARK: Iconos y rareza (estilo del juego, sin usar imágenes del juego)

extension Ranura {
    /// Dibujo de la ranura. Son emojis del sistema: no se usan imágenes de Blizzard.
    var icono: String {
        switch self {
        case .yelmo: return "🪖"
        case .peto: return "🧥"
        case .guantes: return "🧤"
        case .pantalones: return "👖"
        case .botas: return "🥾"
        case .amuleto: return "📿"
        case .anillo1, .anillo2: return "💍"
        case .contundente2M: return "🔨"
        case .cortante2M: return "⚔️"
        case .manoDerecha: return "🗡️"
        case .manoIzquierda: return "🪓"
        }
    }
}

enum Rareza {
    case unico, legendario, raro, comun

    var color: Color {
        switch self {
        case .unico: return Color(red: 1.0, green: 0.82, blue: 0.30)
        case .legendario: return Color(red: 1.0, green: 0.48, blue: 0.12)
        case .raro: return Color(red: 0.93, green: 0.88, blue: 0.42)
        case .comun: return Color(white: 0.55)
        }
    }

    var nombre: String {
        switch self {
        case .unico: return "Único"
        case .legendario: return "Legendario"
        case .raro: return "Raro"
        case .comun: return "Común"
        }
    }
}

extension Objeto {
    var rareza: Rareza {
        let t = Lector.normaliza(tipo)
        if t.contains("unic") { return .unico }
        if t.contains("legendari") || !aspecto.isEmpty || !poderUnico.isEmpty { return .legendario }
        if t.contains("raro") { return .raro }
        return .comun
    }
}

/// Casilla oscura con borde del color de la rareza, como en el inventario.
struct Baldosa: View {
    let icono: String
    var rareza: Rareza?
    var tam: CGFloat = 46
    var url: String? = nil
    var silueta: String? = nil

    var body: some View {
        let color = rareza?.color ?? Color(white: 0.30)
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(LinearGradient(colors: [Color(white: 0.20), Color(white: 0.05)],
                                     startPoint: .top, endPoint: .bottom))
            RoundedRectangle(cornerRadius: 9).strokeBorder(color, lineWidth: 2)
            if let s = silueta, let im = Sprites.imagen(s) {
                Image(uiImage: im).resizable().scaledToFit()
                    .padding(tam * 0.14).opacity(rareza == nil ? 0.9 : 0.6)
            } else {
                Text(icono).font(.system(size: tam * 0.52))
                    .opacity(rareza == nil ? 0.45 : 1)
            }
            if let url, let u = URL(string: url) {
                AsyncImage(url: u) { fase in
                    if let img = fase.image {
                        img.resizable().scaledToFit().padding(3)
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 9))
        .frame(width: tam, height: tam)
        .shadow(color: color.opacity(rareza == nil ? 0 : 0.55), radius: 5)
    }
}

// MARK: Tarjetas y botones

struct Tarjeta<Contenido: View>: View {
    @ViewBuilder let contenido: () -> Contenido
    var body: some View {
        VStack(alignment: .leading, spacing: 10, content: contenido)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(white: 0.12))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color(white: 0.28), lineWidth: 1))
            )
    }
}

/// Fila de resumen con barra de progreso coloreada.
struct FilaProgreso: View {
    let titulo: String
    let simbolo: String
    let punt: Puntuacion

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Label(titulo, systemImage: simbolo).font(.subheadline.bold())
                Spacer()
                Text(punt.texto).font(.subheadline).foregroundStyle(punt.color)
            }
            ZStack(alignment: .leading) {
                Capsule().fill(Color(white: 0.25))
                GeometryReader { g in
                    Capsule().fill(punt.color)
                        .frame(width: g.size.width * CGFloat(punt.fraccion ?? 0))
                }
            }
            .frame(height: 8)
        }
    }
}

/// Botón grande de enlace con icono.
struct EnlaceGrande: View {
    let simbolo: String
    let titulo: String
    let detalle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: simbolo)
                .font(.title2).foregroundStyle(Color.orange)
                .frame(width: 44, height: 44)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.orange.opacity(0.16)))
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.headline)
                Text(detalle).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.secondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(white: 0.12))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.orange.opacity(0.35), lineWidth: 1))
        )
    }
}

/// Píldora para elegir (con número de orden si está elegida).
struct Pildora: View {
    let texto: String
    let orden: Int?

    var body: some View {
        HStack(spacing: 6) {
            if let o = orden {
                Text(o == 1 ? "★" : "\(o)")
                    .font(.caption.bold()).foregroundStyle(.black)
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(Color.orange))
            }
            Text(texto).font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(Capsule().fill(orden == nil ? Color(white: 0.16) : Color.orange.opacity(0.22)))
        .overlay(Capsule().strokeBorder(orden == nil ? Color(white: 0.3) : Color.orange, lineWidth: 1.5))
        .foregroundStyle(.primary)
    }
}

/// Sin fondo de fila para que se vean las tarjetas.
extension View {
    func filaLimpia() -> some View {
        self.listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
    }
}


// MARK: Afijos con color

extension TipoAfijo {
    /// Naranja = golpe maestro · amarillo = añadido por el herrero · naranja oscuro = herrero con golpe maestro.
    var colorFondo: Color? {
        switch self {
        case .normal: return nil
        case .maestria: return Color(red: 1.0, green: 0.55, blue: 0.1)
        case .herrero: return Color(red: 1.0, green: 0.85, blue: 0.2)
        case .herreroMaestria: return Color(red: 0.78, green: 0.33, blue: 0.05)
        }
    }
}

struct FilaAfijoColor: View {
    let linea: LineaAfijo
    var valorTexto: String? = nil

    var body: some View {
        HStack(spacing: 6) {
            if linea.tipo.esHerrero {
                Text(linea.simbolo ?? LineaAfijo.simboloPorDefecto(linea.stat)).font(.subheadline)
            }
            Text(linea.stat.rawValue)
            Spacer()
            Text(valorTexto ?? formato(linea.valor)).bold()
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background {
            if let c = linea.tipo.colorFondo {
                RoundedRectangle(cornerRadius: 8).fill(c.opacity(0.55)).blur(radius: 6)
            }
        }
    }
}
