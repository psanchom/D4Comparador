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
        case .distancia: return "🏹"
        }
    }
}

enum Rareza: String, CaseIterable {
    case comun = "Común"            // blanco normal
    case magico = "Mágico"          // azul
    case raro = "Raro"              // amarillo
    case legendario = "Legendario"  // naranja
    case unico = "Único"            // dorado
    case mitico = "Mítico"          // morado

    var color: Color {
        switch self {
        case .comun: return Color(white: 0.88)
        case .magico: return Color(red: 0.25, green: 0.50, blue: 1.0)
        case .raro: return Color(red: 0.97, green: 0.90, blue: 0.25)
        case .legendario: return Color(red: 1.0, green: 0.48, blue: 0.12)
        case .unico: return Color(red: 0.85, green: 0.68, blue: 0.20)
        case .mitico: return Color(red: 0.70, green: 0.25, blue: 1.0)
        }
    }

    var nombre: String { rawValue }

    /// Claves (sin tildes ni espacios) de objetos míticos. Añade aquí los que te falten.
    static let miticosConocidos: [String] = [
        "elpadrino", "cielossinestrellas", "ahavarion"
    ]

    /// Rareza a partir del tipo leído («Yelmo mítico», «Anillo raro»…) y de si lleva aspecto o poder único.
    static func detectar(tipo: String, tienePoder: Bool) -> Rareza {
        let t = Lector.normaliza(tipo)
        if t.contains("mitic") { return .mitico }
        if t.contains("unic") { return .unico }
        if t.contains("legendari") || tienePoder { return .legendario }
        if t.contains("raro") { return .raro }
        if t.contains("magico") { return .magico }
        return .comun
    }
}

extension Objeto {
    var rareza: Rareza {
        if let m = rarezaManual, let r = Rareza(rawValue: m) { return r }
        // Una pieza que solo trae el rasgo es legendaria, igual que en las builds.
        if NombrePieza.esRasgo(nombre) { return .legendario }
        // Míticos conocidos por su nombre (la foto no siempre dice «mítico» y el OCR cambia letras).
        let k = Comparador.clave(nombre)
        for m in Rareza.miticosConocidos where k.contains(m) { return .mitico }
        // El morado del nombre en la foto es inequívoco: manda sobre el texto del tipo.
        if rarezaFoto == Rareza.mitico.rawValue { return .mitico }
        let porTexto = Rareza.detectar(tipo: tipo, tienePoder: !aspecto.isEmpty || !poderUnico.isEmpty)
        if porTexto == .comun, let f = rarezaFoto, let r = Rareza(rawValue: f) { return r }
        return porTexto
    }
}

/// Casilla oscura con borde del color de la rareza, como en el inventario.
struct Baldosa: View {
    let icono: String
    var rareza: Rareza?
    var tam: CGFloat = 46
    var url: String? = nil
    var silueta: String? = nil
    var engarces: [String] = []   // gemas y runas, se dibujan encima del icono como en el juego

    /// Dibujo de relleno: la silueta de la ranura o el emoji. Solo se ve si no hay icono real.
    @ViewBuilder private var relleno: some View {
        if let s = silueta, let im = Sprites.imagen(s) {
            Image(uiImage: im).resizable().scaledToFit()
                .padding(tam * 0.14).opacity(rareza == nil ? 0.9 : 0.6)
        } else {
            Text(icono).font(.system(size: tam * 0.52))
                .opacity(rareza == nil ? 0.45 : 1)
        }
    }

    /// El mismo icono con «d4/d4/texture» en vez de «d4/texture», o al revés.
    private static func otraRuta(_ u: String) -> URL? {
        if u.contains("/d4/d4/texture/") { return URL(string: u.replacingOccurrences(of: "/d4/d4/texture/", with: "/d4/texture/")) }
        if u.contains("/d4/texture/") { return URL(string: u.replacingOccurrences(of: "/d4/texture/", with: "/d4/d4/texture/")) }
        return nil
    }

    /// Los huecos de gema o runa, abajo a la izquierda: el icono si se reconoce la gema, un rombo si no.
    @ViewBuilder private var engastes: some View {
        if !engarces.isEmpty {
            let lado = tam * 0.30
            VStack {
                Spacer()
                HStack(spacing: 1) {
                    ForEach(Array(engarces.flatMap { CatalogoObjetos.huecosLista($0) }.prefix(4).enumerated()), id: \.offset) { _, e in
                        IconoEngarce(texto: e, lado: lado)
                    }
                    Spacer(minLength: 0)
                }
            }
            .padding(2)
        }
    }

    var body: some View {
        let color = rareza?.color ?? Color(white: 0.30)
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(LinearGradient(colors: [Color(white: 0.20), Color(white: 0.05)],
                                     startPoint: .top, endPoint: .bottom))
            RoundedRectangle(cornerRadius: 9).strokeBorder(color, lineWidth: 3)
            if let url, let u = URL(string: url) {
                AsyncImage(url: u) { fase in
                    if let img = fase.image {
                        img.resizable().scaledToFit().padding(3)
                    } else if fase.error != nil, let otra = Self.otraRuta(url) {
                        AsyncImage(url: otra) { f in
                            if let img = f.image {
                                img.resizable().scaledToFit().padding(3)
                            } else {
                                relleno
                            }
                        }
                    } else {
                        relleno
                    }
                }
            } else {
                relleno
            }
            engastes
        }
        .clipShape(RoundedRectangle(cornerRadius: 9))
        .frame(width: tam, height: tam)
        .shadow(color: color.opacity(rareza == nil ? 0 : 0.55), radius: 5)
    }
}

/// El icono redondo de una gema o runa: su dibujo de la web si se reconoce; si no, la runa genérica, el emoji de la gema o un rombo.
struct IconoEngarce: View {
    let texto: String
    var lado: CGFloat = 28

    @ViewBuilder private var respaldo: some View {
        if CatalogoObjetos.esRuna(texto), let im = Sprites.imagen("tal_runa") {
            Image(uiImage: im).resizable().scaledToFit().padding(lado * 0.18)
        } else if let em = CatalogoObjetos.emojiGema(texto) {
            Text(em).font(.system(size: lado * 0.6))
        } else {
            Image(systemName: "diamond.fill").font(.system(size: lado * 0.5)).foregroundColor(.yellow)
        }
    }

    var body: some View {
        let varias = CatalogoObjetos.runasDe(texto)
        if varias.count >= 2 {
            // «BacGar»: una runa por hueco, cada una con su dibujo.
            HStack(spacing: 2) {
                ForEach(Array(CatalogoObjetos.huecosLista(texto).enumerated()), id: \.offset) { _, r in
                    IconoEngarce(texto: r, lado: lado)
                }
            }
        } else {
            icono
        }
    }

    private var icono: some View {
        ZStack {
            Circle().fill(Color.black.opacity(0.85))
            if CatalogoObjetos.esPalabraRunica(texto), let im = Sprites.imagen("tal_runa") {
                Image(uiImage: im).resizable().scaledToFit().padding(lado * 0.18)
            } else if let u = CatalogoObjetos.iconoEngarce(texto), let url = URL(string: u) {
                AsyncImage(url: url) { fase in
                    if let img = fase.image {
                        img.resizable().scaledToFit().padding(1)
                    } else {
                        respaldo
                    }
                }
            } else {
                respaldo
            }
        }
        .overlay(Circle().strokeBorder(Color(red: 0.93, green: 0.72, blue: 0.25), lineWidth: 1))
        .frame(width: lado, height: lado)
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
                // Caja transparente: solo el borde dorado fino, se ve el fondo de piedra.
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.clear)
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.oroD4.opacity(0.5), lineWidth: 1))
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
        // Texto centrado en la caja; el icono a la izquierda y la flecha a la derecha, con el mismo hueco a cada lado.
        VStack(spacing: 2) {
            Text(titulo).font(.headline).foregroundStyle(Color.cremaD4)
            Text(detalle).font(.footnote).foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 44)
        .padding(.horizontal, 48)
        .padding(.vertical, 12)
        .overlay(alignment: .leading) {
            Image(systemName: simbolo)
                .font(.title2).foregroundStyle(Color.ambarD4)
                .frame(width: 44, height: 44)
                .padding(.leading, 6)
        }
        .overlay(alignment: .trailing) {
            Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(Color.oroD4)
                .frame(width: 30)
                .padding(.trailing, 8)
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.clear)
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.oroD4.opacity(0.5), lineWidth: 1))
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
        .background(Capsule().fill(orden == nil ? Color.clear : Color.orange.opacity(0.22)))
        .overlay(Capsule().strokeBorder(orden == nil ? Color.oroD4.opacity(0.5) : Color.orange, lineWidth: 1.5))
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
            Text(linea.nombre ?? linea.stat.rawValue)
            Spacer()
            Text(valorTexto ?? linea.valorTexto ?? formato(linea.valor)).bold()
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background {
            if let c = linea.tipo.colorFondo {
                RoundedRectangle(cornerRadius: 8).fill(c.opacity(0.55)).blur(radius: 6)
            }
        }
    }
}
