import UIKit

/// Texturas del juego recortadas en Recursos/*.png (fondo negro, se pintan con mezcla "pantalla").
enum Sprites {
    private static var cache: [String: UIImage] = [:]
    static func imagen(_ nombre: String) -> UIImage? {
        if let i = cache[nombre] { return i }
        guard let ruta = Bundle.main.path(forResource: nombre, ofType: "png"),
              let i = UIImage(contentsOfFile: ruta) else { return nil }
        cache[nombre] = i
        return i
    }
}
