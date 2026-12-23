import SwiftUI
import PhotosUI

/// Proyección entre la cuadrícula del plano y los píxeles de la foto (4 puntos de referencia).
struct Homografia {
    private let h: [Double]   // h0…h7, con h8 = 1

    init?(desde: [CGPoint], hasta: [CGPoint]) {
        guard desde.count == 4, hasta.count == 4 else { return nil }
        var a = [[Double]](repeating: [Double](repeating: 0, count: 9), count: 8)
        for k in 0..<4 {
            let x = Double(desde[k].x), y = Double(desde[k].y)
            let u = Double(hasta[k].x), v = Double(hasta[k].y)
            a[2 * k] = [x, y, 1, 0, 0, 0, -u * x, -u * y, u]
            a[2 * k + 1] = [0, 0, 0, x, y, 1, -v * x, -v * y, v]
        }
        // Eliminación gaussiana con pivote.
        for c in 0..<8 {
            var p = c
            for r in c..<8 where abs(a[r][c]) > abs(a[p][c]) { p = r }
            if abs(a[p][c]) < 1e-12 { return nil }
            a.swapAt(c, p)
            for r in 0..<8 where r != c {
                let f = a[r][c] / a[c][c]
                if f == 0 { continue }
                for k in c..<9 { a[r][k] -= f * a[c][k] }
            }
        }
        h = (0..<8).map { a[$0][8] / a[$0][$0] }
    }

    func aplicar(_ x: Double, _ y: Double) -> CGPoint {
        let w = h[6] * x + h[7] * y + 1
        return CGPoint(x: (h[0] * x + h[1] * y + h[2]) / w, y: (h[3] * x + h[4] * y + h[5]) / w)
    }
}

struct MedidaNodo: Identifiable {
    let id: Int
    let x: Double      // centro en píxeles del búfer
    let y: Double
    let r: Double
    let brillo: Double
}

struct Bufer {
    let ancho: Int
    let alto: Int
    let px: [UInt8]    // RGBA
}

enum LectorMarcas {
    /// Dibuja la foto derecha y a un tamaño razonable, y devuelve sus píxeles.
    static func bufer(_ original: UIImage) -> Bufer? {
        let lado = max(original.size.width, original.size.height) * original.scale
        let k = min(1, 2200 / lado) * original.scale
        let tam = CGSize(width: (original.size.width * k).rounded(), height: (original.size.height * k).rounded())
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1
        let img = UIGraphicsImageRenderer(size: tam, format: formato).image { _ in
            original.draw(in: CGRect(origin: .zero, size: tam))
        }
        guard let cg = img.cgImage else { return nil }
        let w = cg.width, h = cg.height
        var px = [UInt8](repeating: 0, count: w * h * 4)
        let ok = px.withUnsafeMutableBytes { p -> Bool in
            guard let ctx = CGContext(data: p.baseAddress, width: w, height: h, bitsPerComponent: 8,
                                      bytesPerRow: w * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        return ok ? Bufer(ancho: w, alto: h, px: px) : nil
    }

    /// Cuatro nodos bien separados: el de más arriba, abajo, a la izquierda y a la derecha.
    static func anclas(_ p: PlanoTablero) -> [NodoPlano] {
        let ns = p.nodos
        guard ns.count >= 4 else { return [] }
        let medioC = ns.map { $0.col }.sorted()[ns.count / 2]
        let medioF = ns.map { $0.fila }.sorted()[ns.count / 2]
        guard let arriba = ns.min(by: { ($0.fila, abs($0.col - medioC)) < ($1.fila, abs($1.col - medioC)) }),
              let abajo = ns.min(by: { (-$0.fila, abs($0.col - medioC)) < (-$1.fila, abs($1.col - medioC)) }),
              let izq = ns.min(by: { ($0.col, abs($0.fila - medioF)) < ($1.col, abs($1.fila - medioF)) }),
              let der = ns.min(by: { (-$0.col, abs($0.fila - medioF)) < (-$1.col, abs($1.fila - medioF)) })
        else { return [] }
        return [arriba, abajo, izq, der]
    }

    static let descripciones = [
        "el nodo de MÁS ARRIBA", "el nodo de MÁS ABAJO",
        "el nodo de MÁS A LA IZQUIERDA", "el nodo de MÁS A LA DERECHA",
    ]

    /// Brillo del aro rojo de cada nodo del plano (más brillo = activo).
    static func medir(plano: PlanoTablero, anclasPx: [CGPoint], bufer b: Bufer) -> [MedidaNodo]? {
        let ancl = anclas(plano)
        guard ancl.count == 4 else { return nil }
        let desde = ancl.map { CGPoint(x: Double($0.col) + 0.5, y: Double($0.fila) + 0.5) }
        guard let hm = Homografia(desde: desde, hasta: anclasPx) else { return nil }
        var res: [MedidaNodo] = []
        for n in plano.nodos {
            let gx = Double(n.col) + 0.5, gy = Double(n.fila) + 0.5
            let c = hm.aplicar(gx, gy)
            let e = hm.aplicar(gx + 0.38, gy)
            let r = hypot(Double(e.x - c.x), Double(e.y - c.y))
            guard r > 3 else { continue }
            let x0 = max(0, Int(Double(c.x) - r * 1.2) - 2), x1 = min(b.ancho - 1, Int(Double(c.x) + r * 1.2) + 2)
            let y0 = max(0, Int(Double(c.y) - r * 1.2) - 2), y1 = min(b.alto - 1, Int(Double(c.y) + r * 1.2) + 2)
            guard x0 < x1, y0 < y1 else { continue }
            var rojos: [Int] = []
            for yy in y0...y1 {
                for xx in x0...x1 {
                    let d = hypot(Double(xx) - Double(c.x), Double(yy) - Double(c.y))
                    if d > r * 0.8 && d < r * 1.12 { rojos.append(Int(b.px[(yy * b.ancho + xx) * 4])) }
                }
            }
            guard rojos.count >= 20 else { continue }
            rojos.sort()
            let top = rojos.suffix(max(1, rojos.count / 5))
            let brillo = Double(top.reduce(0, +)) / Double(top.count)
            res.append(MedidaNodo(id: n.id, x: Double(c.x), y: Double(c.y), r: r, brillo: brillo))
        }
        return res
    }

    /// Umbral que separa en dos grupos los brillos (método de Otsu).
    static func umbral(_ valores: [Double]) -> Double {
        let v = valores.sorted()
        guard v.count >= 4 else { return 190 }
        var mejor = 190.0, mejorVar = -1.0
        let total = v.reduce(0, +)
        var suma = 0.0
        for k in 1..<v.count {
            suma += v[k - 1]
            let w0 = Double(k), w1 = Double(v.count - k)
            let m0 = suma / w0, m1 = (total - suma) / w1
            let varianza = w0 * w1 * (m0 - m1) * (m0 - m1)
            if varianza > mejorVar { mejorVar = varianza; mejor = (v[k - 1] + v[k]) / 2 }
        }
        return mejor
    }
}

/// Marca los nodos activos de un tablero a partir de una foto o captura del juego.
struct MarcasDesdeFoto: View {
    @EnvironmentObject var datos: Datos
    @Environment(\.dismiss) private var cerrar
    let plano: PlanoTablero
    let buildID: UUID?
    let indice: Int

    @State private var foto: UIImage?
    @State private var bufer: Bufer?
    @State private var puntos: [CGPoint] = []     // normalizados (0…1)
    @State private var medidas: [MedidaNodo] = []
    @State private var umbral = 190.0
    @State private var destinoMio = true
    @State private var estado = ""

    private var anclas: [NodoPlano] { LectorMarcas.anclas(plano) }
    private var activos: Set<Int> { Set(medidas.filter { $0.brillo > umbral }.map { $0.id }) }

    var body: some View {
        List {
            Section {
                BotonesImagen { imgs in cargar(imgs[0]) }
                Text("Foto o captura del tablero «\(plano.nombre)» entera y lo más recta posible. Luego tocas 4 nodos de referencia y la app lee cuáles están activos.")
                    .font(.footnote)
                if !estado.isEmpty { Text(estado).font(.footnote).foregroundStyle(.orange) }
            }
            .listRowBackground(Color.clear)
            if let f = foto {
                Section {
                    if puntos.count < 4, anclas.count == 4 {
                        Text("Paso \(puntos.count + 1) de 4: toca en la foto \(LectorMarcas.descripciones[puntos.count]). Es el que lleva el círculo blanco en el dibujo.")
                            .font(.subheadline.bold())
                        HStack {
                            Spacer()
                            TableroLienzo(plano: plano, build: [], mio: [], capa: .mia, celda: 11,
                                          seleccion: anclas[puntos.count].id) { _ in }
                                .allowsHitTesting(false)
                            Spacer()
                        }
                    } else if medidas.isEmpty {
                        Text("No he podido calcular la proyección. Repite los 4 puntos.").font(.footnote)
                    }
                    imagenConMarcas(f)
                    if !puntos.isEmpty {
                        Button("Quitar el último punto") { puntos.removeLast(); medidas = [] }
                        Button("Empezar los puntos de nuevo", role: .destructive) { puntos = []; medidas = [] }
                    }
                }
                .listRowBackground(Color.clear)
                if !medidas.isEmpty { resultado }
            }
        }
        .fondoD4()
        .navigationTitle("Marcas desde foto")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var resultado: some View {
        Section("Resultado (revisa los círculos de la foto)") {
            Text("Activos: \(activos.count) de \(medidas.count) nodos leídos").font(.headline)
            HStack {
                Text("Más estricto").font(.caption)
                Slider(value: $umbral, in: 100...255)
                Text("Más permisivo").font(.caption)
            }
            Text("Verde = activo, rojo = apagado. Si ves mal alguno, mueve el control; luego puedes corregir a mano tocando en el tablero.")
                .font(.footnote)
            if buildID != nil {
                Picker("Guardar en", selection: $destinoMio) {
                    Text("Mi tablero").tag(true)
                    Text("La build").tag(false)
                }
                .pickerStyle(.segmented)
            }
            Button("Guardar estas marcas") {
                let s = activos
                datos.modificarMarcas(mios: destinoMio || buildID == nil, buildID: buildID, indice: indice, plano: plano.id) { $0 = s }
                cerrar()
            }
        }.listRowBackground(Color.clear)
    }

    private func imagenConMarcas(_ f: UIImage) -> some View {
        Image(uiImage: f)
            .resizable()
            .aspectRatio(f.size, contentMode: .fit)
            .overlay {
                GeometryReader { g in
                    ZStack {
                        Color.clear.contentShape(Rectangle())
                            .onTapGesture { p in tocar(p, g.size) }
                        Canvas { ctx, size in dibujar(&ctx, size) }
                            .allowsHitTesting(false)
                    }
                }
            }
    }

    private func dibujar(_ ctx: inout GraphicsContext, _ size: CGSize) {
        if let b = bufer {
            let k = size.width / CGFloat(b.ancho)
            for m in medidas {
                let on = m.brillo > umbral
                let c = CGPoint(x: m.x * Double(k), y: m.y * Double(k))
                let r = m.r * Double(k)
                ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                           with: .color(on ? .green : .red), lineWidth: 2.5)
            }
        }
        for (i, p) in puntos.enumerated() {
            let c = CGPoint(x: p.x * size.width, y: p.y * size.height)
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - 9, y: c.y - 9, width: 18, height: 18)), with: .color(.orange))
            ctx.draw(Text("\(i + 1)").font(.caption.bold()).foregroundColor(.black), at: c)
        }
    }

    private func tocar(_ p: CGPoint, _ size: CGSize) {
        guard puntos.count < 4, size.width > 0, size.height > 0 else { return }
        puntos.append(CGPoint(x: p.x / size.width, y: p.y / size.height))
        if puntos.count == 4 { calcular() }
    }

    private func cargar(_ img: UIImage) {
        puntos = []; medidas = []; foto = img; estado = "Preparando la foto…"
        Task {
            let b = LectorMarcas.bufer(img)
            bufer = b
            estado = b == nil ? "No he podido leer la imagen." : ""
        }
    }

    private func calcular() {
        guard let b = bufer else { return }
        let px = puntos.map { CGPoint(x: $0.x * Double(b.ancho), y: $0.y * Double(b.alto)) }
        guard let m = LectorMarcas.medir(plano: plano, anclasPx: px, bufer: b), !m.isEmpty else {
            medidas = []
            estado = "No he podido calcular la proyección. Repite los 4 puntos."
            return
        }
        medidas = m
        umbral = LectorMarcas.umbral(m.map { $0.brillo })
        estado = ""
    }
}
