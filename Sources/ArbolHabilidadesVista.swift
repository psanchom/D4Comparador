import SwiftUI
import UIKit

// MARK: - Geometría del árbol (la misma de la maqueta)

enum ArbolGeo {
    static let ancho: CGFloat = 1452
    static let alto: CGFloat = 1866
    static let bandaAlto: CGFloat = 298
    static let bandaSep: CGFloat = 10
    static let bandaY0: CGFloat = 14
    static let cabeceraAlto: CGFloat = 40
    static let colX0: CGFloat = 26
    static let colPaso: CGFloat = 282

    static let principalX: CGFloat = 28
    static let principalY: CGFloat = 68
    static let principalLado: CGFloat = 96
    static let varianteLado: CGFloat = 40
    static let modLado: CGFloat = 42
    static let rangoY: CGFloat = 170

    static let A: [CGPoint] = [CGPoint(x: 56, y: 30), CGPoint(x: 102, y: 30)]
    static let B: [CGPoint] = [CGPoint(x: 56, y: 216), CGPoint(x: 102, y: 216)]
    static let V: [CGPoint] = [CGPoint(x: 194, y: 58), CGPoint(x: 240, y: 116), CGPoint(x: 194, y: 174)]
    static let cruceI = CGPoint(x: 14, y: 116)
    static let cruceD = CGPoint(x: 152, y: 116)

    static func banda(_ ci: Int) -> CGFloat { bandaY0 + CGFloat(ci) * (bandaAlto + bandaSep) }

    static func origen(_ ci: Int, _ si: Int) -> CGPoint {
        CGPoint(x: colX0 + CGFloat(si) * colPaso, y: banda(ci) + cabeceraAlto)
    }
}

extension Color {
    init(arbolHex hex: UInt32, opacidad: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: opacidad)
    }
}

enum ArbolColor {
    static let oro = Color(arbolHex: 0xd9b472)
    static let oroClaro = Color(arbolHex: 0xf3dcab)
    static let rojoLinea = Color(arbolHex: 0xe0452c)
    static let fondo = Color(arbolHex: 0x0b0b0a)
}

/// Gradiente lineal con paradas (color, posición 0…1), como los linear-gradient de la maqueta.
func gradienteArbol(_ paradas: [(UInt32, CGFloat)],
                    desde: UnitPoint = .topLeading, hasta: UnitPoint = .bottomTrailing) -> LinearGradient {
    LinearGradient(
        gradient: Gradient(stops: paradas.map { .init(color: Color(arbolHex: $0.0), location: $0.1) }),
        startPoint: desde, endPoint: hasta)
}

// MARK: - Clusters y nodos tocables

struct ClusterArbol: Identifiable {
    let id: String
    let ci: Int
    let si: Int
    let origen: CGPoint
    let info: HabilidadInfo
    let arbol: HabilidadArbol
}

enum ArbolClusters {
    static let todos: [ClusterArbol] = {
        var r: [ClusterArbol] = []
        for (ci, cat) in ArbolHabilidades.categorias.enumerated() {
            for (si, a) in ArbolHabilidades.de(cat).enumerated() {
                let info = CatalogoHabilidades.buscar(a.nombre)
                    ?? HabilidadInfo(nombre: a.nombre, categoria: cat)
                r.append(ClusterArbol(id: a.slug, ci: ci, si: si,
                                      origen: ArbolGeo.origen(ci, si), info: info, arbol: a))
            }
        }
        return r
    }()
}

enum TipoNodoArbol { case principal, variante, modA, modB }

struct NodoArbol {
    let cluster: Int
    let tipo: TipoNodoArbol
    let indice: Int
    let centro: CGPoint
    let radio: CGFloat
}

enum ArbolNodos {
    static let todos: [NodoArbol] = {
        var r: [NodoArbol] = []
        for (k, cl) in ArbolClusters.todos.enumerated() {
            let o = cl.origen
            r.append(NodoArbol(cluster: k, tipo: .principal, indice: 0,
                               centro: CGPoint(x: o.x + ArbolGeo.principalX + 48, y: o.y + ArbolGeo.principalY + 48),
                               radio: 58))
            for i in 0..<3 {
                r.append(NodoArbol(cluster: k, tipo: .variante, indice: i,
                                   centro: CGPoint(x: o.x + ArbolGeo.V[i].x, y: o.y + ArbolGeo.V[i].y),
                                   radio: 38))
            }
            for i in 0..<2 {
                r.append(NodoArbol(cluster: k, tipo: .modA, indice: i,
                                   centro: CGPoint(x: o.x + ArbolGeo.A[i].x, y: o.y + ArbolGeo.A[i].y),
                                   radio: 36))
                r.append(NodoArbol(cluster: k, tipo: .modB, indice: i,
                                   centro: CGPoint(x: o.x + ArbolGeo.B[i].x, y: o.y + ArbolGeo.B[i].y),
                                   radio: 36))
            }
        }
        return r
    }()

    /// Nodo más cercano a un punto del lienzo (si el toque cae dentro de su radio).
    static func masCercano(_ p: CGPoint) -> NodoArbol? {
        var mejor: NodoArbol?
        var dMejor = CGFloat.greatestFiniteMagnitude
        for n in todos {
            let dx = p.x - n.centro.x, dy = p.y - n.centro.y
            let d = dx * dx + dy * dy
            if d <= n.radio * n.radio && d < dMejor {
                mejor = n
                dMejor = d
            }
        }
        return mejor
    }
}

/// Lo que hace falta para pintar un cluster: si está activo y qué tiene elegido.
struct EstadoPintado {
    let activo: Bool
    let rango: Int
    let variante: Int
    let modA: Int
    let modB: Int
}

// MARK: - Texto con negritas y iconos

/// Pasa el texto con **negritas** de la base al estilo de la ficha (oro y seminegrita).
func textoArbol(_ texto: String, tamano: CGFloat, base: Color, fuerte: Color) -> AttributedString {
    var a = (try? AttributedString(markdown: texto,
                                   options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
        ?? AttributedString(texto)
    a.font = .system(size: tamano)
    a.foregroundColor = base
    for r in a.runs where r.inlinePresentationIntent?.contains(.stronglyEmphasized) == true {
        a[r.range].font = .system(size: tamano, weight: .semibold)
        a[r.range].foregroundColor = fuerte
    }
    return a
}

/// Nombre de recurso con respaldo: las mejoras sin icono propio usan el de su habilidad.
struct IconoHabilidadArbol: View {
    let nombre: String
    let respaldo: String
    var lado: CGFloat
    var apagado = false

    var body: some View {
        Group {
            if let im = Sprites.imagen(nombre) ?? Sprites.imagen(respaldo) {
                Image(uiImage: im)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
                    .frame(width: lado, height: lado)
                    .clipped()
            } else {
                ZStack {
                    Color(arbolHex: 0x0b0907)
                    Image(systemName: "flame.fill")
                        .font(.system(size: lado * 0.5))
                        .foregroundStyle(Color(arbolHex: 0x8a6b3d))
                }
                .frame(width: lado, height: lado)
            }
        }
        .saturation(apagado ? 0.12 : 1)
        .brightness(apagado ? -0.28 : 0)
        .contrast(apagado ? 0.95 : 1)
    }
}

// MARK: - Nodos del árbol

/// Nodo cuadrado de la habilidad principal, con su rango debajo.
private struct NodoPrincipalArbol: View {
    let icono: String
    let activo: Bool

    var body: some View {
        let fondo = activo
            ? gradienteArbol([(0x6e5632, 0), (0x3a2c18, 0.3), (0x1b140b, 0.7), (0x4a3820, 1)])
            : gradienteArbol([(0x3d3427, 0), (0x221c13, 0.4), (0x120e09, 1)])
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous).fill(fondo)
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(Color(arbolHex: 0x0b0805), lineWidth: 2)
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(LinearGradient(colors: [Color(arbolHex: 0x2a2013), Color(arbolHex: 0x120d08)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 82, height: 82)
                .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(activo ? Color(arbolHex: 0xecc27a) : Color(arbolHex: 0xcd9f5f).opacity(0.55), lineWidth: 1))
            IconoHabilidadArbol(nombre: icono, respaldo: icono, lado: 72, apagado: !activo)
                .clipShape(RoundedRectangle(cornerRadius: 1, style: .continuous))
        }
        .frame(width: 96, height: 96)
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous)
            .strokeBorder(activo ? Color(arbolHex: 0xe7b96c) : Color(arbolHex: 0x4a3d2a), lineWidth: 1)
            .padding(-1))
        .shadow(color: .black.opacity(0.6), radius: 8, x: 0, y: 6)
        .shadow(color: activo ? Color(arbolHex: 0xffa142).opacity(0.45) : .clear, radius: activo ? 11 : 0)
    }
}

/// Rombo de variante (el tercero lleva la marca LoH).
private struct NodoVarianteArbol: View {
    let icono: String
    let respaldo: String
    let elegido: Bool
    let loh: Bool

    var body: some View {
        let borde = loh && !elegido ? Color(arbolHex: 0x3a1f1b) : Color(arbolHex: 0x0b0805)
        let fondo: LinearGradient
        if elegido {
            fondo = loh
                ? gradienteArbol([(0x8a4b30, 0), (0x3a1e13, 0.6), (0x1d0f0a, 1)])
                : gradienteArbol([(0x8a6c3b, 0), (0x3a2a15, 0.6), (0x1d140a, 1)])
        } else {
            fondo = gradienteArbol([(0x69522f, 0), (0x2b1f10, 0.6), (0x171009, 1)])
        }
        let bordeInterior = loh && !elegido ? Color(arbolHex: 0x7b3f34) : Color(arbolHex: 0xd2a864).opacity(0.55)

        ZStack {
            if elegido {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(Color(arbolHex: 0xffd68c).opacity(0.28), lineWidth: 1)
                    .frame(width: 54, height: 54)
                    .rotationEffect(.degrees(45))
            }
            ZStack {
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(fondo)
                RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(borde, lineWidth: 2)
            }
            .frame(width: 40, height: 40)
            .rotationEffect(.degrees(45))
            .shadow(color: .black.opacity(0.55), radius: 5, x: 0, y: 4)
            .shadow(color: elegido ? (loh ? Color(arbolHex: 0xff5432).opacity(0.55) : Color(arbolHex: 0xffa546).opacity(0.5)) : .clear,
                    radius: elegido ? 10 : 0)
            IconoHabilidadArbol(nombre: icono, respaldo: respaldo, lado: 28, apagado: !elegido)
                .clipShape(RoundedRectangle(cornerRadius: 1, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 1, style: .continuous).strokeBorder(bordeInterior, lineWidth: 1))
        }
        .frame(width: 40, height: 40)
    }
}

/// Círculo de modificador (pares A y B).
private struct NodoModArbol: View {
    let icono: String
    let respaldo: String
    let elegido: Bool

    var body: some View {
        let fondo = elegido
            ? gradienteArbol([(0x8b6e3d, 0), (0x3c2c16, 0.55), (0x1d140a, 1)])
            : gradienteArbol([(0x6f5835, 0), (0x332615, 0.55), (0x1a130b, 1)])
        ZStack {
            Circle()
                .fill(fondo)
                .frame(width: 42, height: 42)
                .overlay(Circle().strokeBorder(Color(arbolHex: 0x0b0805), lineWidth: 2))
                .overlay(Circle().strokeBorder(elegido ? Color(arbolHex: 0xeec27a) : Color(arbolHex: 0x9b7a46), lineWidth: 1)
                    .padding(-1))
                .shadow(color: .black.opacity(0.6), radius: 5, x: 0, y: 4)
                .shadow(color: elegido ? Color(arbolHex: 0xffa546).opacity(0.45) : .clear, radius: elegido ? 8 : 0)
            IconoHabilidadArbol(nombre: icono, respaldo: respaldo, lado: 32, apagado: !elegido)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color(arbolHex: 0xd6ac68).opacity(0.45), lineWidth: 1))
        }
        .frame(width: 42, height: 42)
    }
}

/// Rango de la habilidad debajo del nodo principal (x/15).
private struct EtiquetaRangoArbol: View {
    let rango: Int
    let activo: Bool

    var body: some View {
        let maximo = rango >= 15
        Text("\(rango)/15")
            .font(.system(size: activo ? 15 : 13, weight: activo ? .bold : .semibold, design: .serif))
            .tracking(0.45)
            .foregroundStyle(activo ? (maximo ? Color(arbolHex: 0xffd77a) : Color(arbolHex: 0xf1d391))
                                    : Color(arbolHex: 0x7d7362))
            .shadow(color: activo ? Color(arbolHex: 0xffaa3c).opacity(0.25) : .clear, radius: 4)
            .shadow(color: .black.opacity(0.9), radius: 0.5, x: 0, y: 1)
            .frame(width: 96, alignment: .center)
    }
}

// MARK: - Lienzo con cámara (arrastrar / pellizcar / botones)

private struct LienzoArbolVista: View {
    @EnvironmentObject var datos: Datos
    let estados: [EstadoPintado]
    let abrirFicha: (HabilidadInfo) -> Void

    @State private var escala: CGFloat = 0.46
    @State private var camX: CGFloat = -4
    @State private var camY: CGFloat = -4
    @State private var inicioPan: CGPoint?
    @State private var inicioZoom: ZoomInicio?
    @State private var inicializado = false

    private let escalaMin: CGFloat = 0.28
    private let escalaMax: CGFloat = 1.05
    private struct ZoomInicio { let escala: CGFloat; let x: CGFloat; let y: CGFloat }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                fondo
                arbol
                vinieta
                    .frame(width: geo.size.width, height: geo.size.height)
                    .allowsHitTesting(false)
                botonesZoom(geo.size)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, 10)
                    .padding(.bottom, 14)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .background(ArbolColor.fondo)
            .clipped()
            .contentShape(Rectangle())
            .simultaneousGesture(gestoPan(geo.size))
            .simultaneousGesture(gestoZoom(geo.size))
            .onAppear {
                if !inicializado { inicializado = true; vistaInicial(geo.size) }
            }
            .onChange(of: geo.size) { _, nueva in
                if !inicializado { inicializado = true; vistaInicial(nueva) } else { limitar(nueva) }
            }
        }
    }

    // MARK: Fondo

    private var fondo: some View {
        ZStack {
            LinearGradient(colors: [Color(arbolHex: 0x14150e), Color(arbolHex: 0x0e100b), Color(arbolHex: 0x0a0b08)],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color(arbolHex: 0x3c361e).opacity(0.35), .clear],
                           center: UnitPoint(x: 0.5, y: 0), startRadius: 0, endRadius: 420)
            RadialGradient(colors: [Color(arbolHex: 0x28321a).opacity(0.30), .clear],
                           center: UnitPoint(x: 0.2, y: 1), startRadius: 0, endRadius: 380)
        }
    }

    private var vinieta: some View {
        GeometryReader { g in
            RadialGradient(gradient: Gradient(stops: [
                .init(color: .clear, location: 0.55),
                .init(color: .black.opacity(0.55), location: 1),
            ]), center: UnitPoint(x: 0.5, y: 0.45), startRadius: 0,
                endRadius: max(g.size.width, g.size.height) * 0.78)
                .frame(width: g.size.width, height: g.size.height)
        }
    }

    // MARK: Cámara

    private func vistaInicial(_ tam: CGSize) {
        guard tam.width > 0 else { return }
        let anchoTresColumnas = ArbolGeo.colX0 + 2 * ArbolGeo.colPaso + 282
        escala = min(0.5, max(0.42, (tam.width - 10) / anchoTresColumnas))
        camX = -4
        camY = -4
    }

    private func limitar(_ tam: CGSize) {
        guard tam.width > 0, tam.height > 0 else { return }
        let ancho = ArbolGeo.ancho * escala, alto = ArbolGeo.alto * escala
        let margen: CGFloat = 60
        let minX = min(0, tam.width - ancho), maxX = max(0, tam.width - ancho)
        let minY = min(0, tam.height - alto), maxY = max(0, tam.height - alto)
        camX = min(maxX + margen, max(minX - margen, camX))
        camY = min(maxY + margen, max(minY - margen, camY))
    }

    private func zoomEn(_ factor: CGFloat, _ tam: CGSize) {
        let nueva = min(escalaMax, max(escalaMin, escala * factor))
        let k = nueva / escala
        let cx = tam.width / 2, cy = tam.height / 2
        camX = cx - (cx - camX) * k
        camY = cy - (cy - camY) * k
        escala = nueva
        limitar(tam)
    }

    private func gestoPan(_ tam: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { v in
                if inicioPan == nil { inicioPan = CGPoint(x: camX, y: camY) }
                let base = inicioPan ?? .zero
                camX = base.x + v.translation.width
                camY = base.y + v.translation.height
                limitar(tam)
            }
            .onEnded { _ in inicioPan = nil }
    }

    private func gestoZoom(_ tam: CGSize) -> some Gesture {
        MagnifyGesture(minimumScaleDelta: 0.01)
            .onChanged { v in
                let base: ZoomInicio
                if let i = inicioZoom {
                    base = i
                } else {
                    base = ZoomInicio(escala: escala, x: camX, y: camY)
                    inicioZoom = base
                }
                let nueva = min(escalaMax, max(escalaMin, base.escala * v.magnification))
                let k = nueva / base.escala
                let ancho = max(tam.width, 1), alto = max(tam.height, 1)
                let anc = CGPoint(x: v.startAnchor.x * ancho, y: v.startAnchor.y * alto)
                camX = anc.x - (anc.x - base.x) * k
                camY = anc.y - (anc.y - base.y) * k
                escala = nueva
                limitar(tam)
            }
            .onEnded { _ in inicioZoom = nil }
    }

    private func gestoTap() -> some Gesture {
        SpatialTapGesture(coordinateSpace: .named("lienzo"))
            .onEnded { valor in tocar(valor.location) }
    }

    private func tocar(_ punto: CGPoint) {
        guard let nodo = ArbolNodos.masCercano(punto) else { return }
        let cl = ArbolClusters.todos[nodo.cluster]
        let activo = datos.rangoTotal(cl.info) > 0
        switch nodo.tipo {
        case .principal:
            abrirFicha(cl.info)
        case .variante:
            if activo {
                datos.modificarHabilidad(cl.info) { $0.variante = nodo.indice }
            } else {
                abrirFicha(cl.info)
            }
        case .modA:
            if activo {
                datos.modificarHabilidad(cl.info) { $0.modA = nodo.indice }
            } else {
                abrirFicha(cl.info)
            }
        case .modB:
            if activo {
                datos.modificarHabilidad(cl.info) { $0.modB = nodo.indice }
            } else {
                abrirFicha(cl.info)
            }
        }
    }

    private func botonZoom(_ simbolo: String, grande: Bool = true, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: simbolo)
                .font(.system(size: grande ? 13 : 12, weight: .bold))
                .foregroundStyle(Color(arbolHex: 0xf0d59d))
                .frame(width: 34, height: 34)
                .background(Circle().fill(gradienteArbol([(0x4d3b21, 0), (0x20170c, 1)])))
                .overlay(Circle().strokeBorder(Color(arbolHex: 0x987745), lineWidth: 1))
                .overlay(Circle().strokeBorder(Color(arbolHex: 0x0b0805), lineWidth: 1).padding(-1))
                .shadow(color: .black.opacity(0.6), radius: 5, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private func botonesZoom(_ tam: CGSize) -> some View {
        VStack(spacing: 8) {
            botonZoom("plus") { zoomEn(1.18, tam) }
                .accessibilityLabel("Acercar")
            botonZoom("minus") { zoomEn(1 / 1.18, tam) }
                .accessibilityLabel("Alejar")
            botonZoom("arrow.counterclockwise", grande: false) {
                vistaInicial(tam)
                limitar(tam)
            }
            .accessibilityLabel("Centrar el árbol")
        }
    }

    // MARK: Árbol

    private var arbol: some View {
        ZStack(alignment: .topLeading) {
            Canvas { ctx, _ in dibujar(&ctx) }
                .frame(width: ArbolGeo.ancho, height: ArbolGeo.alto)
            encabezados
            nodos
        }
        .frame(width: ArbolGeo.ancho, height: ArbolGeo.alto, alignment: .topLeading)
        .coordinateSpace(.named("lienzo"))
        .scaleEffect(escala, anchor: .topLeading)
        .offset(x: camX, y: camY)
        .gesture(gestoTap())
    }

    // MARK: Encabezados de categoría

    private var encabezados: some View {
        ForEach(0..<ArbolHabilidades.categorias.count, id: \.self) { ci in
            encabezado(ArbolHabilidades.categorias[ci])
                .offset(x: 26, y: ArbolGeo.banda(ci) + 2)
        }
    }

    private func encabezado(_ cat: String) -> some View {
        HStack(spacing: 13) {
            Rectangle()
                .fill(LinearGradient(colors: [.clear, Color(arbolHex: 0xc49a5a).opacity(0.65), Color(arbolHex: 0xf0ce8c).opacity(0.8)],
                                      startPoint: .leading, endPoint: .trailing))
                .frame(width: 130, height: 1)
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(arbolHex: 0xb48b4e))
                .frame(width: 7, height: 7)
                .rotationEffect(.degrees(45))
                .shadow(color: Color(arbolHex: 0xffbe5a).opacity(0.4), radius: 3)
                .padding(.horizontal, 1)
            Text(cat.uppercased())
                .font(.system(size: 19, weight: .bold, design: .serif))
                .tracking(19 * 0.26)
                .foregroundStyle(Color(arbolHex: 0xd9b775))
                .shadow(color: .black.opacity(0.95), radius: 0.5, x: 0, y: 1)
                .shadow(color: Color(arbolHex: 0xd8963c).opacity(0.25), radius: 7)
                .fixedSize()
            RoundedRectangle(cornerRadius: 1)
                .fill(Color(arbolHex: 0xb48b4e))
                .frame(width: 7, height: 7)
                .rotationEffect(.degrees(45))
                .shadow(color: Color(arbolHex: 0xffbe5a).opacity(0.4), radius: 3)
                .padding(.horizontal, 1)
            Rectangle()
                .fill(LinearGradient(colors: [Color(arbolHex: 0xf0ce8c).opacity(0.8), Color(arbolHex: 0xc49a5a).opacity(0.65), .clear],
                                      startPoint: .leading, endPoint: .trailing))
                .frame(width: 130, height: 1)
        }
        .fixedSize()
    }

    // MARK: Nodos

    @ViewBuilder private var nodos: some View {
        ForEach(ArbolClusters.todos.indices, id: \.self) { k in
            let cl = ArbolClusters.todos[k]
            let e = estados[k]
            let o = cl.origen
            let arbol = cl.arbol
            NodoPrincipalArbol(icono: arbol.icono, activo: e.activo)
                .frame(width: ArbolGeo.principalLado, height: ArbolGeo.principalLado)
                .offset(x: o.x + ArbolGeo.principalX, y: o.y + ArbolGeo.principalY)
            EtiquetaRangoArbol(rango: e.rango, activo: e.activo)
                .offset(x: o.x + ArbolGeo.principalX, y: o.y + ArbolGeo.rangoY)
            ForEach(0..<3, id: \.self) { i in
                let mej = arbol.variantes.indices.contains(i) ? arbol.variantes[i] : nil
                NodoVarianteArbol(icono: mej?.icono ?? arbol.icono, respaldo: arbol.icono,
                                  elegido: e.activo && e.variante == i, loh: mej?.loh ?? (i == 2))
                    .offset(x: o.x + ArbolGeo.V[i].x - 20, y: o.y + ArbolGeo.V[i].y - 20)
            }
            if arbol.variantes.indices.contains(2), arbol.variantes[2].loh {
                Text("LoH")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(0.64)
                    .foregroundStyle(Color(arbolHex: 0xd98f79))
                    .shadow(color: .black.opacity(0.9), radius: 0.5, x: 0, y: 1)
                    .frame(width: 60)
                    .offset(x: o.x + ArbolGeo.V[2].x - 30, y: o.y + ArbolGeo.V[2].y + 29)
            }
            ForEach(0..<2, id: \.self) { i in
                let ma = arbol.modsA.indices.contains(i) ? arbol.modsA[i] : nil
                NodoModArbol(icono: ma?.icono ?? arbol.icono, respaldo: arbol.icono,
                             elegido: e.activo && e.modA == i)
                    .offset(x: o.x + ArbolGeo.A[i].x - 21, y: o.y + ArbolGeo.A[i].y - 21)
                let mb = arbol.modsB.indices.contains(i) ? arbol.modsB[i] : nil
                NodoModArbol(icono: mb?.icono ?? arbol.icono, respaldo: arbol.icono,
                             elegido: e.activo && e.modB == i)
                    .offset(x: o.x + ArbolGeo.B[i].x - 21, y: o.y + ArbolGeo.B[i].y - 21)
            }
        }
    }

    // MARK: Dibujo (bandas, líneas y cruces)

    private func polilinea(_ rel: [CGPoint], _ o: CGPoint) -> Path {
        var p = Path()
        guard let a = rel.first else { return p }
        p.move(to: CGPoint(x: o.x + a.x, y: o.y + a.y))
        for q in rel.dropFirst() { p.addLine(to: CGPoint(x: o.x + q.x, y: o.y + q.y)) }
        return p
    }

    private func rombo(_ c: CGPoint, _ r: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - r))
        p.addLine(to: CGPoint(x: c.x + r, y: c.y))
        p.addLine(to: CGPoint(x: c.x, y: c.y + r))
        p.addLine(to: CGPoint(x: c.x - r, y: c.y))
        p.closeSubpath()
        return p
    }

    private func segmentosActivos(_ e: EstadoPintado) -> [[CGPoint]] {
        var r: [[CGPoint]] = []
        r.append([CGPoint(x: 28, y: 116), CGPoint(x: 14, y: 116)])
        switch e.variante {
        case 0:
            r.append([CGPoint(x: 124, y: 116), CGPoint(x: 152, y: 116), CGPoint(x: 152, y: 58), CGPoint(x: 194, y: 58)])
        case 1:
            r.append([CGPoint(x: 124, y: 116), CGPoint(x: 240, y: 116)])
        default:
            r.append([CGPoint(x: 124, y: 116), CGPoint(x: 152, y: 116), CGPoint(x: 152, y: 174), CGPoint(x: 194, y: 174)])
        }
        r.append([CGPoint(x: 14, y: 116), CGPoint(x: 14, y: 30), CGPoint(x: ArbolGeo.A[e.modA].x, y: 30)])
        r.append([CGPoint(x: 14, y: 116), CGPoint(x: 14, y: 216), CGPoint(x: ArbolGeo.B[e.modB].x, y: 216)])
        return r
    }

    private static let segmentosBase: [[CGPoint]] = [
        [CGPoint(x: 28, y: 116), CGPoint(x: 14, y: 116)],
        [CGPoint(x: 14, y: 116), CGPoint(x: 14, y: 30), CGPoint(x: 102, y: 30)],
        [CGPoint(x: 14, y: 116), CGPoint(x: 14, y: 216), CGPoint(x: 102, y: 216)],
        [CGPoint(x: 124, y: 116), CGPoint(x: 240, y: 116)],
        [CGPoint(x: 152, y: 116), CGPoint(x: 152, y: 58), CGPoint(x: 194, y: 58)],
        [CGPoint(x: 152, y: 116), CGPoint(x: 152, y: 174), CGPoint(x: 194, y: 174)],
    ]

    private func dibujar(_ ctx: inout GraphicsContext) {
        // Bandas de categoría.
        for ci in 0..<ArbolHabilidades.categorias.count {
            let rect = CGRect(x: 12, y: ArbolGeo.banda(ci), width: ArbolGeo.ancho - 24, height: ArbolGeo.bandaAlto - 8)
            let forma = Path(roundedRect: rect, cornerRadius: 8)
            ctx.fill(forma, with: .linearGradient(
                Gradient(stops: [
                    .init(color: Color(arbolHex: 0x2e2718).opacity(0.42), location: 0),
                    .init(color: Color(arbolHex: 0x18150d).opacity(0.30), location: 0.45),
                    .init(color: Color(arbolHex: 0x0e0c08).opacity(0.18), location: 1),
                ]),
                startPoint: CGPoint(x: rect.midX, y: rect.minY),
                endPoint: CGPoint(x: rect.midX, y: rect.maxY)))
            ctx.stroke(forma, with: .color(Color(arbolHex: 0x7a6037).opacity(0.22)), lineWidth: 1)
        }

        // Líneas base de todos los clusters.
        let base = Color(arbolHex: 0x0a0805)
        let metal = Color(arbolHex: 0x5c4a2d).opacity(0.95)
        for cl in ArbolClusters.todos {
            for seg in LienzoArbolVista.segmentosBase {
                let p = polilinea(seg, cl.origen)
                ctx.stroke(p, with: .color(base), style: StrokeStyle(lineWidth: 5.4, lineCap: .round, lineJoin: .round))
                ctx.stroke(p, with: .color(metal), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
        }

        // Tramos encendidos: primero todos los brillos y luego todas las líneas rojas.
        var encendidos: [Path] = []
        for (k, cl) in ArbolClusters.todos.enumerated() where estados.indices.contains(k) && estados[k].activo {
            for seg in segmentosActivos(estados[k]) {
                encendidos.append(polilinea(seg, cl.origen))
            }
        }
        for p in encendidos {
            var sombra = ctx
            sombra.addFilter(.blur(radius: 2))
            sombra.stroke(p, with: .color(Color(arbolHex: 0xff4623).opacity(0.55)),
                          style: StrokeStyle(lineWidth: 6.5, lineCap: .round, lineJoin: .round))
        }
        for p in encendidos {
            var luz = ctx
            luz.addFilter(.shadow(color: Color(arbolHex: 0xff5c32).opacity(0.9), radius: 3))
            luz.stroke(p, with: .color(ArbolColor.rojoLinea),
                       style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
        }

        // Cruces (el punto de unión de cada lado).
        for (k, cl) in ArbolClusters.todos.enumerated() {
            let on = estados.indices.contains(k) && estados[k].activo
            for rel in [ArbolGeo.cruceI, ArbolGeo.cruceD] {
                let centro = CGPoint(x: cl.origen.x + rel.x, y: cl.origen.y + rel.y)
                let d = rombo(centro, 5.66)
                if on {
                    var luz = ctx
                    luz.addFilter(.shadow(color: Color(arbolHex: 0xff5a32).opacity(0.65), radius: 4))
                    luz.fill(d, with: .color(Color(arbolHex: 0xb33a25)))
                    ctx.stroke(d, with: .color(Color(arbolHex: 0xff8b5c)), lineWidth: 1)
                } else {
                    ctx.fill(d, with: .color(Color(arbolHex: 0x3a2d1a)))
                    ctx.stroke(d, with: .color(Color(arbolHex: 0x8a6b3d)), lineWidth: 1)
                }
            }
        }
    }
}

// MARK: - Ficha de la habilidad (hoja inferior)

private struct FichaArbolVista: View {
    @EnvironmentObject var datos: Datos
    let info: HabilidadInfo
    let arbol: HabilidadArbol
    let cerrar: () -> Void

    var body: some View {
        let estado = datos.estadoHabilidad(info)
        let eq = datos.rangosEquipo(info)
        let total = estado.puntos + eq
        let rango = min(15, max(0, total))
        let activo = total > 0
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    adorno
                    cabecera(estado: estado, eq: eq, rango: rango, activo: activo)
                    cuerpo(activo: activo)
                    mejoras(estado: estado, activo: activo)
                }
                .padding(.bottom, 26)
            }
            .scrollIndicators(.visible)
        }
        .background(fondo)
        .clipShape(forma)
        .overlay {
            forma.strokeBorder(
                LinearGradient(colors: [Color(arbolHex: 0xf0ce8c).opacity(0.55), Color(arbolHex: 0x8a6b3d), Color(arbolHex: 0x8a6b3d).opacity(0.25)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: 1)
        }
        .overlay(alignment: .topTrailing) { botonCerrar }
        .shadow(color: .black.opacity(0.85), radius: 20, x: 0, y: -7)
    }

    private var forma: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: 0,
                               bottomTrailingRadius: 0, topTrailingRadius: 20, style: .continuous)
    }

    private var fondo: some View {
        ZStack {
            LinearGradient(colors: [Color(arbolHex: 0x1c1710), Color(arbolHex: 0x14110c), Color(arbolHex: 0x0e0c09)],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color(arbolHex: 0x5f4822).opacity(0.32), .clear],
                           center: UnitPoint(x: 0.5, y: 0), startRadius: 0, endRadius: 320)
        }
    }

    private var adorno: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(LinearGradient(gradient: Gradient(stops: [
                .init(color: .clear, location: 0),
                .init(color: Color(arbolHex: 0x6b5330), location: 0.2),
                .init(color: Color(arbolHex: 0xc59a52), location: 0.5),
                .init(color: Color(arbolHex: 0x6b5330), location: 0.8),
                .init(color: .clear, location: 1),
            ]), startPoint: .leading, endPoint: .trailing))
            .frame(height: 5)
            .opacity(0.55)
            .padding(.horizontal, 14)
            .padding(.top, 7)
    }

    private var botonCerrar: some View {
        Button(action: cerrar) {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color(arbolHex: 0xe6c98f))
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color(arbolHex: 0x1c150d)))
                .overlay(Circle().strokeBorder(Color(arbolHex: 0x7a5f37), lineWidth: 1))
                .shadow(color: .black.opacity(0.8), radius: 3, x: 0, y: 2)
                .padding(8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
        .padding(.trailing, 2)
        .accessibilityLabel("Cerrar")
    }

    // MARK: Cabecera

    private func cabecera(estado: EstadoHabilidad, eq: Int, rango: Int, activo: Bool) -> some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(gradienteArbol([(0x71603d, 0), (0x3a2c18, 0.35), (0x171009, 0.75), (0x5a4525, 1)]))
                    .frame(width: 74, height: 74)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Color(arbolHex: 0x0b0805), lineWidth: 2)
                    .frame(width: 74, height: 74)
                IconoHabilidadArbol(nombre: arbol.icono, respaldo: arbol.icono, lado: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .strokeBorder(Color(arbolHex: 0xdcb46e).opacity(0.35), lineWidth: 1))
            }
            .frame(width: 76, height: 76)
            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(Color(arbolHex: 0xb08a4f), lineWidth: 1)
                .padding(-1))
            .shadow(color: .black.opacity(0.65), radius: 9, x: 0, y: 8)
            .padding(.top, -2)

            Text(arbol.nombre)
                .font(.system(size: 25, weight: .bold, design: .serif))
                .tracking(0.5)
                .foregroundStyle(Color(arbolHex: 0xf5e6c2))
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.9), radius: 1.5, x: 0, y: 2)
                .padding(.top, 10)
                .padding(.horizontal, 22)

            barraRango(rango: rango)
                .padding(.top, 8)

            etiquetas
                .padding(.top, 10)
                .padding(.horizontal, 24)

            controles(estado: estado, eq: eq, rango: rango, activo: activo)
                .padding(.top, 12)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private func barraRango(rango: Int) -> some View {
        let pct = min(1, max(0, CGFloat(rango) / 15))
        return GeometryReader { g in
            ZStack(alignment: .leading) {
                LinearGradient(gradient: Gradient(stops: [
                    .init(color: Color(arbolHex: 0x140f09).opacity(0.1), location: 0),
                    .init(color: Color(arbolHex: 0x46341a).opacity(0.55), location: 0.5),
                    .init(color: Color(arbolHex: 0x140f09).opacity(0.1), location: 1),
                ]), startPoint: .leading, endPoint: .trailing)
                LinearGradient(colors: [Color(arbolHex: 0xc48f3c).opacity(0.28), Color(arbolHex: 0xe6b258).opacity(0.38)],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: g.size.width * pct)
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(Color(arbolHex: 0xffd68c).opacity(0.55)).frame(width: 1)
                    }
                Text("RANGO \(rango)/15")
                    .font(.system(size: 11.5, weight: .bold, design: .serif))
                    .tracking(11.5 * 0.24)
                    .foregroundStyle(Color(arbolHex: 0xe8cc91))
                    .shadow(color: .black.opacity(0.9), radius: 0.5, x: 0, y: 1)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 23)
        .overlay(alignment: .top) { Rectangle().fill(Color(arbolHex: 0x7c6138)).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Color(arbolHex: 0x7c6138)).frame(height: 1) }
        .frame(maxWidth: 286)
        .padding(.horizontal, 30)
    }

    private var etiquetas: some View {
        DisposicionEtiquetas(espacio: 6) {
            ForEach(arbol.etiquetas.indices, id: \.self) { i in
                EtiquetaArbol(texto: arbol.etiquetas[i], categoria: i == 0)
            }
        }
    }

    // MARK: Puntos y barra

    private func controles(estado: EstadoHabilidad, eq: Int, rango: Int, activo: Bool) -> some View {
        let enBarra = Binding<Bool>(
            get: { datos.estadoHabilidad(info).usa },
            set: { v in datos.modificarHabilidad(info) { $0.usa = v } })
        let esDelCalculo = !info.nombre.isEmpty
            && Comparador.clave(datos.dano.habilidad.nombre) == Comparador.clave(info.nombre)
        return VStack(spacing: 8) {
            HStack(spacing: 10) {
                HStack(spacing: 4) {
                    botonPaso("minus", habilitado: estado.puntos > 0) {
                        datos.modificarHabilidad(info) { $0.puntos = max(0, $0.puntos - 1) }
                    }
                    .accessibilityLabel("Quitar un punto")
                    VStack(spacing: 0) {
                        Text("PUNTOS")
                            .font(.system(size: 8.5, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(Color(arbolHex: 0x9c8866))
                        Text("\(estado.puntos)")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundStyle(Color(arbolHex: 0xf3dcab))
                            .contentTransition(.numericText())
                    }
                    .frame(minWidth: 46)
                    botonPaso("plus", habilitado: estado.puntos < 15) {
                        datos.modificarHabilidad(info) { $0.puntos = min(15, $0.puntos + 1) }
                    }
                    .accessibilityLabel("Poner un punto")
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Del equipo +\(eq)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color(arbolHex: 0xb6a688))
                    Text("Total \(rango)/15")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(activo ? Color(arbolHex: 0xffe2a6) : Color(arbolHex: 0xa3937b))
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Toggle(isOn: enBarra) {
                    Text("En la barra")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(arbolHex: 0xd7c29c))
                }
                .toggleStyle(.switch)
                .tint(Color(arbolHex: 0xb08a4f))
                .fixedSize()
                Spacer(minLength: 0)
                if estado.usa {
                    if esDelCalculo {
                        Label("En el cálculo de Daño", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(Color(arbolHex: 0xe9d6ac))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color(arbolHex: 0x2b2112)))
                            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(Color(arbolHex: 0xb08a4f), lineWidth: 1))
                    } else {
                        Button {
                            datos.dano.habilidad.nombre = info.nombre
                        } label: {
                            Label("Calcular el daño con esta", systemImage: "function")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundStyle(Color(arbolHex: 0xffe2a6))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color(arbolHex: 0x2b2112)))
                                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(Color(arbolHex: 0xb08a4f), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: 430)
    }

    private func botonPaso(_ simbolo: String, habilitado: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Image(systemName: simbolo)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(habilitado ? Color(arbolHex: 0xf0d59d) : Color(arbolHex: 0x6b5f4c))
                .frame(width: 34, height: 34)
                .background(Circle().fill(gradienteArbol([(0x4d3b21, 0), (0x20170c, 1)])))
                .overlay(Circle().strokeBorder(habilitado ? Color(arbolHex: 0x987745) : Color(arbolHex: 0x4a3a22), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(!habilitado)
    }

    // MARK: Cuerpo

    private func textoCoste(_ linea: String) -> AttributedString {
        if let i = linea.range(of: ":", options: .backwards) {
            let etiqueta = String(linea[..<i.lowerBound])
            let valor = String(linea[i.upperBound...]).trimmingCharacters(in: .whitespaces)
            var a = AttributedString(etiqueta + ": ")
            var v = AttributedString(valor)
            v.font = .system(size: 12.5, weight: .semibold)
            v.foregroundColor = Color(arbolHex: 0xefc36d)
            a.append(v)
            return a
        }
        return AttributedString(linea)
    }

    @ViewBuilder private func cuerpo(activo: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !arbol.coste.isEmpty {
                VStack(alignment: .leading, spacing: 1) {
                    ForEach(arbol.coste.indices, id: \.self) { i in
                        Text(textoCoste(arbol.coste[i]))
                            .font(.system(size: 12.5))
                            .foregroundStyle(Color(arbolHex: 0xd7c29c))
                            .lineSpacing(2)
                    }
                }
            }
            if !arbol.descripcion.isEmpty {
                Text(textoArbol(arbol.descripcion, tamano: 13.5,
                                base: Color(arbolHex: 0xd9cbb2), fuerte: Color(arbolHex: 0xefc36d)))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, arbol.coste.isEmpty ? 0 : 6)
            }
            if !arbol.siguiente.isEmpty {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Siguiente rango:")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Color(arbolHex: 0xbfae92))
                    Text(textoArbol(arbol.siguiente, tamano: 12.5,
                                    base: Color(arbolHex: 0xbfae92), fuerte: Color(arbolHex: 0xefc36d)))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 8)
            }
            if !arbol.requisito.isEmpty {
                Text(arbol.requisito)
                    .font(.system(size: 11.5))
                    .italic()
                    .foregroundStyle(Color(arbolHex: 0xa3937b))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 9)
            }
            if !arbol.tipo.isEmpty {
                HStack(spacing: 5) {
                    Circle()
                        .fill(RadialGradient(colors: [Color(arbolHex: 0xe2a35c), Color(arbolHex: 0x7c3a1d), Color(arbolHex: 0x2a150a)],
                                             center: UnitPoint(x: 0.35, y: 0.35), startRadius: 1, endRadius: 8))
                        .frame(width: 13, height: 13)
                        .overlay(Circle().strokeBorder(Color(arbolHex: 0x0d0805), lineWidth: 1))
                        .shadow(color: .black.opacity(0.8), radius: 1.5)
                    Text(arbol.tipo)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Color(arbolHex: 0xc8ab7a))
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    // MARK: Mejoras

    private func mejoras(estado: EstadoHabilidad, activo: Bool) -> some View {
        VStack(spacing: 0) {
            separador
            if !activo {
                Text("Pon puntos a la habilidad para poder elegir sus mejoras.")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(arbolHex: 0xa3937b))
                    .padding(.top, 8)
                    .padding(.horizontal, 16)
            }
            grupo("Variantes · elige 1", opciones: arbol.variantes, tipo: .variante,
                  elegido: estado.variante, activo: activo, romboide: true)
            grupo("Modificadores A · elige 1", opciones: arbol.modsA, tipo: .modA,
                  elegido: estado.modA, activo: activo, romboide: false)
            grupo("Modificadores B · elige 1", opciones: arbol.modsB, tipo: .modB,
                  elegido: estado.modB, activo: activo, romboide: false)
        }
    }

    private var separador: some View {
        HStack(spacing: 10) {
            lineaSeparador(desdeIzquierda: true)
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color(arbolHex: 0xc5a568))
                    .frame(width: 6, height: 6)
                    .rotationEffect(.degrees(45))
                Text("Mejoras")
                    .font(.system(size: 11.5, design: .serif))
                    .tracking(11.5 * 0.22)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(arbolHex: 0xc5a568))
                    .fixedSize()
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color(arbolHex: 0xc5a568))
                    .frame(width: 6, height: 6)
                    .rotationEffect(.degrees(45))
            }
            lineaSeparador(desdeIzquierda: false)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 6)
    }

    private func lineaSeparador(desdeIzquierda: Bool) -> some View {
        let cs = desdeIzquierda
            ? [Color.clear, Color(arbolHex: 0x6f5730)]
            : [Color(arbolHex: 0x6f5730), Color.clear]
        return Rectangle()
            .fill(LinearGradient(colors: cs, startPoint: .leading, endPoint: .trailing))
            .frame(height: 1)
    }

    private func grupo(_ titulo: String, opciones: [MejoraHabilidad], tipo: TipoNodoArbol,
                       elegido: Int, activo: Bool, romboide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(titulo)
                    .font(.system(size: 10))
                    .tracking(1.6)
                    .textCase(.uppercase)
                    .foregroundStyle(Color(arbolHex: 0x9c8866))
                    .fixedSize()
                Rectangle()
                    .fill(LinearGradient(colors: [Color(arbolHex: 0x4a3c24), .clear],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(height: 1)
            }
            .padding(.horizontal, 16)
            .padding(.top, 9)
            VStack(spacing: 7) {
                ForEach(opciones.indices, id: \.self) { i in
                    let m = opciones[i]
                    let sel = activo && elegido == i
                    FilaMejoraArbol(mejora: m, respaldo: arbol.icono, romboide: romboide,
                                    elegida: sel, seleccionable: activo,
                                    marca: sel ? (romboide ? "Elegida" : "Elegido") : nil) {
                        elegir(tipo, i, activo: activo)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 4)
        }
    }

    private func elegir(_ tipo: TipoNodoArbol, _ indice: Int, activo: Bool) {
        guard activo else { return }
        datos.modificarHabilidad(info) { e in
            switch tipo {
            case .variante: e.variante = indice
            case .modA: e.modA = indice
            case .modB: e.modB = indice
            case .principal: break
            }
        }
    }
}

// MARK: - Piezas de la ficha

/// Fila de una mejora en la ficha: icono, nombre (con marca LoH si toca), texto y "Elegida".
private struct FilaMejoraArbol: View {
    let mejora: MejoraHabilidad
    let respaldo: String
    let romboide: Bool
    let elegida: Bool
    let seleccionable: Bool
    let marca: String?
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(alignment: .top, spacing: 10) {
                icono
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(mejora.nombre)
                            .font(.system(size: 13.5, weight: .bold, design: .serif))
                            .tracking(0.14)
                            .foregroundStyle(elegida ? Color(arbolHex: 0xffe2a6) : Color(arbolHex: 0xe9d6ac))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if mejora.loh {
                            Text("LoH")
                                .font(.system(size: 9, weight: .bold))
                                .tracking(0.54)
                                .foregroundStyle(Color(arbolHex: 0xf0a48f))
                                .padding(.horizontal, 4)
                                .background(RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(Color(arbolHex: 0x2a130e)))
                                .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .strokeBorder(Color(arbolHex: 0x7c3a2b), lineWidth: 1))
                                .fixedSize()
                        }
                    }
                    Text(textoArbol(mejora.descripcion, tamano: 12,
                                    base: elegida ? Color(arbolHex: 0xd3c3a6) : Color(arbolHex: 0xb8a98f),
                                    fuerte: elegida ? Color(arbolHex: 0xffe2a6) : Color(arbolHex: 0xe9c680)))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.trailing, marca == nil ? 0 : 52)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(elegida
                          ? gradienteArbol([(0x2b2112, 0), (0x1a140c, 1)], desde: .top, hasta: .bottom)
                          : gradienteArbol([(0x1d1811, 0), (0x14110c, 1)], desde: .top, hasta: .bottom))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(elegida
                                  ? (mejora.loh ? Color(arbolHex: 0xc0523f) : Color(arbolHex: 0xb08a4f))
                                  : Color(arbolHex: 0x382d1c), lineWidth: 1)
            )
            .overlay(alignment: .trailing) {
                if let marca {
                    Text(marca.uppercased())
                        .font(.system(size: 9.5, weight: .semibold))
                        .tracking(0.5)
                        .foregroundStyle(mejora.loh ? Color(arbolHex: 0xffb099) : Color(arbolHex: 0xf6d791))
                        .fixedSize()
                        .padding(.trailing, 10)
                }
            }
            .shadow(color: elegida
                    ? (mejora.loh ? Color(arbolHex: 0xff5032).opacity(0.16) : Color(arbolHex: 0xff9632).opacity(0.12))
                    : Color.black.opacity(0.35),
                    radius: elegida ? 8 : 2.5, x: 0, y: 2)
            .opacity(seleccionable ? 1 : 0.72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!seleccionable)
    }

    private var icono: some View {
        ZStack {
            Circle()
                .fill(Color(arbolHex: 0x0b0907))
                .overlay(Circle().strokeBorder(mejora.loh ? Color(arbolHex: 0xa54335) : Color(arbolHex: 0x8a6b3d), lineWidth: 1))
                .overlay(Circle().strokeBorder(mejora.loh ? Color(arbolHex: 0x6d2e25) : Color(arbolHex: 0x5f4b2c), lineWidth: 1)
                    .padding(-2))
                .shadow(color: .black.opacity(0.6), radius: 2.5, x: 0, y: 2)
            IconoHabilidadArbol(nombre: mejora.icono, respaldo: respaldo, lado: 32)
                .clipShape(Circle())
                .rotationEffect(.degrees(romboide ? -45 : 0))
                .scaleEffect(romboide ? 1.1 : 1)
        }
        .frame(width: 34, height: 34)
        .rotationEffect(.degrees(romboide ? 45 : 0))
        .scaleEffect(romboide ? 0.86 : 1)
        .frame(width: 38, height: 38)
    }
}

/// Etiqueta pequeña (la primera, la categoría, en verde).
private struct EtiquetaArbol: View {
    let texto: String
    let categoria: Bool

    var body: some View {
        Text(texto)
            .font(.system(size: 11.5))
            .tracking(0.2)
            .lineLimit(1)
            .foregroundStyle(categoria ? Color(arbolHex: 0xdcf0d0) : Color(arbolHex: 0xd8c39c))
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(categoria
                          ? gradienteArbol([(0x33622f, 0), (0x1e3a1d, 1)], desde: .top, hasta: .bottom)
                          : gradienteArbol([(0x231b10, 0), (0x16110a, 1)], desde: .top, hasta: .bottom))
            )
            .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                .strokeBorder(categoria ? Color(arbolHex: 0x5d9450) : Color(arbolHex: 0x4a3a22), lineWidth: 1))
    }
}

/// Coloca las etiquetas en filas, centradas, saltando de línea cuando no caben.
private struct DisposicionEtiquetas: Layout {
    var espacio: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let anchoMax = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, altoFila: CGFloat = 0, usado: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > anchoMax { x = 0; y += altoFila + espacio; altoFila = 0 }
            x += s.width + espacio
            altoFila = max(altoFila, s.height)
            usado = max(usado, x - espacio)
        }
        return CGSize(width: usado, height: y + altoFila)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var filas: [[(Int, CGSize)]] = [[]]
        var anchoFila: CGFloat = 0
        var indice = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if anchoFila > 0 && anchoFila + s.width > bounds.width {
                filas.append([])
                anchoFila = 0
            }
            filas[filas.count - 1].append((indice, s))
            anchoFila += s.width + espacio
            indice += 1
        }
        var y = bounds.minY
        for fila in filas {
            let ancho = fila.reduce(CGFloat(0)) { $0 + $1.1.width } + CGFloat(max(0, fila.count - 1)) * espacio
            var x = bounds.minX + max(0, (bounds.width - ancho) / 2)
            let alto = fila.map { $0.1.height }.max() ?? 0
            for (i, s) in fila {
                subviews[i].place(at: CGPoint(x: x, y: y), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: s.width, height: s.height))
                x += s.width + espacio
            }
            y += alto + espacio
        }
    }
}

// MARK: - Pantalla del árbol de habilidades

/// Árbol de habilidades del Bárbaro: 24 habilidades en 6 categorías, con sus variantes (3 rombos,
/// el tercero de Lord of Hatred) y modificadores (2 pares de círculos). Arrastra para mover,
/// pellizca para el zoom y toca un nodo para elegir o abrir su ficha.
struct ArbolHabilidadesVista: View {
    @EnvironmentObject var datos: Datos
    @State private var seleccion: String?

    private var estados: [EstadoPintado] {
        ArbolClusters.todos.map { cl in
            let e = datos.estadoHabilidad(cl.info)
            let total = e.puntos + datos.rangosEquipo(cl.info)
            return EstadoPintado(activo: total > 0,
                                 rango: min(15, max(0, total)),
                                 variante: min(max(e.variante, 0), 2),
                                 modA: min(max(e.modA, 0), 1),
                                 modB: min(max(e.modB, 0), 1))
        }
    }

    private var puntosTotales: Int {
        CatalogoHabilidades.todas.reduce(0) { $0 + min(15, max(0, datos.rangoTotal($1))) }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    subbarra
                    LienzoArbolVista(estados: estados) { info in
                        seleccion = info.nombre
                    }
                }
                if let sel = seleccion,
                   let info = CatalogoHabilidades.buscar(sel),
                   let arbol = ArbolHabilidades.buscar(info.nombre) {
                    ZStack(alignment: .bottom) {
                        Color.black.opacity(0.45)
                            .ignoresSafeArea()
                            .contentShape(Rectangle())
                            .onTapGesture { seleccion = nil }
                            .transition(.opacity)
                        FichaArbolVista(info: info, arbol: arbol) { seleccion = nil }
                            .frame(height: geo.size.height * 0.78)
                            .transition(.move(edge: .bottom))
                    }
                    .zIndex(10)
                }
            }
            .background(ArbolColor.fondo)
            .animation(.easeInOut(duration: 0.26), value: seleccion)
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle("Árbol de habilidades")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Árbol de habilidades")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .tracking(2.24)
                    .textCase(.uppercase)
                    .foregroundStyle(ArbolColor.oroClaro)
                    .shadow(color: .black.opacity(0.9), radius: 0.5, x: 0, y: 1)
                    .shadow(color: Color(arbolHex: 0xd69a3d).opacity(0.2), radius: 7)
            }
        }
        .toolbarBackground(Color(arbolHex: 0x130f0a), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var subbarra: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(RadialGradient(colors: [Color(arbolHex: 0xffd27d), Color(arbolHex: 0xc0432b), Color(arbolHex: 0x52120c)],
                                         center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: 9))
                    .frame(width: 11, height: 11)
                    .shadow(color: Color(arbolHex: 0xff8a3a).opacity(0.55), radius: 4)
                Text("Puntos: ")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color(arbolHex: 0xb6a688))
                Text("\(puntosTotales)")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(ArbolColor.oroClaro)
            }
            .fixedSize()
            Spacer(minLength: 6)
            Text("Arrastra · pellizca para zoom · toca un nodo")
                .font(.system(size: 10.5))
                .foregroundStyle(Color(arbolHex: 0x8e7f66))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 16)
        .frame(height: 30)
        .background(LinearGradient(colors: [Color(arbolHex: 0x0c0a07), Color(arbolHex: 0x110e09)],
                                   startPoint: .top, endPoint: .bottom))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color(arbolHex: 0x2d2417)).frame(height: 1)
        }
    }
}
