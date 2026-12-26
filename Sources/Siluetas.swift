import SwiftUI

extension Ranura {
    /// Silueta del juego para la casilla vacía (Recursos/sil_*.png).
    var silueta: String {
        switch self {
        case .yelmo: return "sil_yelmo"
        case .peto: return "sil_peto"
        case .guantes: return "sil_guantes"
        case .pantalones: return "sil_pantalones"
        case .botas: return "sil_botas"
        case .amuleto: return "sil_amuleto"
        case .anillo1, .anillo2: return "sil_anillo"
        case .contundente2M: return "sil_2m_contundente"
        case .cortante2M: return "sil_2m_cortante"
        case .manoDerecha: return "sil_1m_hacha"
        case .manoIzquierda: return "sil_1m_espada"
        case .distancia: return "sil_arco"   // no hay dibujo: sale el 🏹
        }
    }
}

private func imagen(_ nombre: String) -> Image {
    Image(uiImage: Sprites.imagen(nombre) ?? UIImage())
}

/// Una opción del desplegable de un hueco vacío o del sello del talismán.
struct OpcionTalisman: Identifiable {
    let id = UUID()
    let titulo: String
    var simbolo = "tray.full"
    let accion: () -> Void
}

/// Pantalla del talismán como en el juego: el sello en el centro y seis huecos alrededor (los que no da tu sello, con candado).
/// Tocar un sello o un dije puesto lo quita (`alSello`, `alHueco`). Tocar un sitio vacío abre un desplegable
/// con las opciones que se le pasen (`opcionesSello`, `opcionesHueco`).
struct TalismanDiseno: View {
    let sello: Nodo?
    let dijes: [Nodo?]      // un elemento por hueco (nil = vacío)
    let huecos: Int
    var alSello: () -> Void
    var alHueco: (Int) -> Void
    var opcionesSello: [OpcionTalisman] = []
    var opcionesHueco: (Int) -> [OpcionTalisman] = { _ in [] }
    /// true si la bonificación del conjunto de esa pieza está activa: nombre y marco en verde.
    var conBonus: (Nodo) -> Bool = { _ in false }

    private let verde = Color(red: 0.30, green: 0.85, blue: 0.40)
    private let dorado = Color(red: 0.93, green: 0.72, blue: 0.25)

    /// Nombre de la pieza colgado debajo de su cuadrado (no ocupa sitio en el diseño).
    private func rotulo(_ n: Nodo, _ w: CGFloat, _ ancho: CGFloat, _ bajada: CGFloat) -> some View {
        Text(TextoDije.nombre(n.nombre))
            .font(.system(size: max(8, w * 0.026), weight: .semibold))
            .foregroundStyle(conBonus(n) ? verde : dorado)
            .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
            .frame(width: ancho)
            .offset(y: bajada)
            .allowsHitTesting(false)
    }

    // Centros de los huecos sobre un lienzo cuadrado (0…1), tomados de la pantalla del juego.
    private let centros: [(CGFloat, CGFloat)] = [(0.34, 0.20), (0.66, 0.20), (0.19, 0.50), (0.81, 0.50), (0.34, 0.79), (0.66, 0.79)]

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(Color(white: 0.03))
                imagen("tal_hexagono").resizable().scaledToFit()
                    .frame(width: w * 0.33).position(x: w / 2, y: w / 2).blendMode(.screen)
                botonSello(w)
                    .frame(width: w * 0.21, height: w * 0.21).position(x: w / 2, y: w / 2)
                ForEach(0..<6, id: \.self) { k in
                    hueco(k, w).position(x: centros[k].0 * w, y: centros[k].1 * w)
                }
            }
            .frame(width: w, height: w)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    /// Con opciones, la vista se convierte en un desplegable; sin ellas se queda tal cual.
    @ViewBuilder private func desplegable<L: View>(_ opciones: [OpcionTalisman], etiqueta: L) -> some View {
        if opciones.isEmpty {
            etiqueta
        } else {
            Menu {
                ForEach(opciones) { o in
                    Button(o.titulo, systemImage: o.simbolo, action: o.accion)
                }
            } label: {
                etiqueta
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
        }
    }

    @ViewBuilder private func botonSello(_ w: CGFloat) -> some View {
        let dibujo = Group {
            if let s = sello, let u = CatalogoObjetos.icono(nombre: s.nombre, casilla: "sello"), let url = URL(string: u) {
                AsyncImage(url: url) { fase in
                    if let img = fase.image {
                        img.resizable().scaledToFit()
                    } else {
                        imagen("tal_sello").resizable().scaledToFit()
                    }
                }
            } else {
                imagen("tal_sello").resizable().scaledToFit().opacity(sello == nil ? 0.35 : 1)
            }
        }
        if let sl = sello {
            Button(action: alSello) {
                dibujo
                    .overlay {
                        if conBonus(sl) { Circle().strokeBorder(verde, lineWidth: 2.5).padding(w * 0.01) }
                    }
                    .overlay(alignment: .top) { rotulo(sl, w, w * 0.30, w * 0.215) }
            }
                .buttonStyle(.plain)
                .accessibilityLabel("Quitar el sello")
        } else {
            desplegable(opcionesSello, etiqueta: dibujo)
                .accessibilityLabel("Poner un sello")
        }
    }

    private func casilla(_ k: Int, _ w: CGFloat) -> some View {
        let lado = w * 0.22
        let dijeAqui: Nodo? = k < dijes.count ? dijes[k] : nil
        let abierto = k < huecos || dijeAqui != nil
        return ZStack {
            imagen("tal_marco").resizable().frame(width: lado, height: lado).blendMode(.screen)
            if !abierto {
                imagen("tal_candado").resizable().scaledToFit().frame(width: lado * 0.34).opacity(0.85)
            } else if let d = dijeAqui {
                imagen("tal_runa").resizable().scaledToFit().frame(width: lado * 0.45).opacity(0.25)
                if let u = CatalogoObjetos.icono(nombre: d.nombre, casilla: "dije"), let url = URL(string: u) {
                    AsyncImage(url: url) { fase in
                        if let img = fase.image {
                            img.resizable().scaledToFit().padding(lado * 0.12)
                        } else {
                            Color.clear
                        }
                    }
                    .frame(width: lado, height: lado)
                }
            } else {
                imagen("tal_runa").resizable().scaledToFit().frame(width: lado * 0.45).opacity(0.85)
            }
        }
        .frame(width: lado, height: lado)
        .overlay {
            if let d = dijeAqui, conBonus(d) {
                RoundedRectangle(cornerRadius: lado * 0.08).strokeBorder(verde, lineWidth: 2.5)
            }
        }
        .overlay(alignment: .top) {
            if let d = dijeAqui { rotulo(d, w, lado * 1.35, lado + 2) }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private func hueco(_ k: Int, _ w: CGFloat) -> some View {
        let dijeAqui: Nodo? = k < dijes.count ? dijes[k] : nil
        if dijeAqui != nil {
            Button { alHueco(k) } label: { casilla(k, w) }
                .buttonStyle(.plain)
                .accessibilityLabel("Quitar el dije del hueco \(k + 1)")
        } else if k < huecos {
            desplegable(opcionesHueco(k), etiqueta: casilla(k, w))
                .accessibilityLabel("Hueco \(k + 1) vacío: elegir un dije")
        } else {
            casilla(k, w)
                .accessibilityLabel("Hueco \(k + 1) bloqueado")
        }
    }
}
