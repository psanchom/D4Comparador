import UIKit
import Combine

/// Avisa a las pantallas de que ha llegado un icono descargado, para que se redibujen.
final class SpritesEstado: ObservableObject {
    @Published var version = 0
}

/// Texturas del juego (fondo negro, se pintan con mezcla "pantalla").
/// Orden de búsqueda: 1) archivo PNG en Recursos, 2) caché en disco, 3) descarga de wow.zamimg.com
/// (como los iconos de las armas). Mientras llega la descarga `imagen` devuelve nil y, al llegar,
/// las pantallas que observan `Sprites.estado` se redibujan solas.
///
/// Dirección de cada icono:
/// - `hab_<id>`: el id de la textura va en el nombre; ruta texture/hash/<id % 256>/<id>.webp.
/// - cualquier otro: Recursos/iconos_web.json (nombre → ruta), generado con Herramientas/iconos_glifos.py.
enum Sprites {
    static let estado = SpritesEstado()
    private static let base = "https://wow.zamimg.com/d4/"
    private static var cache: [String: UIImage] = [:]
    private static var enCurso: Set<String> = []
    private static var fallidos: [String: Date] = [:]

    private static let tablaWeb: [String: String] = {
        guard let ruta = Bundle.main.path(forResource: "iconos_web", ofType: "json"),
              let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)),
              let t = try? JSONDecoder().decode([String: String].self, from: datos) else { return [:] }
        return t
    }()

    private static let carpetaCache: URL? = {
        guard let c = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return nil }
        let u = c.appendingPathComponent("sprites_web", isDirectory: true)
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }()

    /// Ruta del icono en la web, si se conoce.
    static func rutaWeb(_ nombre: String) -> String? {
        if let r = tablaWeb[nombre] { return r }
        if nombre.hasPrefix("hab_") || nombre.hasPrefix("ico_"), let id = UInt64(nombre.dropFirst(4)) {
            return "texture/hash/\(id % 256)/\(id).webp"
        }
        return nil
    }

    /// ¿Hay forma de conseguir este icono (archivo en la app o dirección web)?
    static func disponible(_ nombre: String) -> Bool {
        Bundle.main.path(forResource: nombre, ofType: "png") != nil || rutaWeb(nombre) != nil
    }

    static func imagen(_ nombre: String) -> UIImage? {
        if let i = cache[nombre] { return i }
        if let ruta = Bundle.main.path(forResource: nombre, ofType: "png"),
           let i = UIImage(contentsOfFile: ruta) {
            cache[nombre] = i
            return i
        }
        if let u = carpetaCache?.appendingPathComponent(nombre + ".img"),
           let d = try? Data(contentsOf: u), let i = UIImage(data: d) {
            cache[nombre] = i
            return i
        }
        descargar(nombre)
        return nil
    }

    private static func descargar(_ nombre: String) {
        guard let ruta = rutaWeb(nombre), let url = URL(string: base + ruta),
              !enCurso.contains(nombre) else { return }
        // Tras un fallo no se reintenta hasta pasados 5 minutos (para no repetir el intento en cada redibujado).
        if let f = fallidos[nombre], Date().timeIntervalSince(f) < 300 { return }
        enCurso.insert(nombre)
        Task {
            let bajada: (imagen: UIImage, datos: Data)?
            if let (d, r) = try? await URLSession.shared.data(from: url),
               (r as? HTTPURLResponse)?.statusCode == 200, let i = UIImage(data: d) {
                bajada = (i, d)
            } else {
                bajada = nil
            }
            await MainActor.run {
                enCurso.remove(nombre)
                if let x = bajada {
                    cache[nombre] = x.imagen
                    if let u = carpetaCache?.appendingPathComponent(nombre + ".img") { try? x.datos.write(to: u) }
                    estado.version += 1
                } else {
                    fallidos[nombre] = Date()
                }
            }
        }
    }
}
