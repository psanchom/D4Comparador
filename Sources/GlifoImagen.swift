import SwiftUI

/// Dibuja el glifo en el hueco del tablero (GraphicsContext).
/// Si existe el recurso `gl_<id>.png` lo usa; si no, dibuja un rombo morado con la inicial,
/// para que ningún glifo se quede sin imagen (también glifos que la app no tiene en su lista).
enum GlifoDibujo {
    /// Devuelve false solo si no hay ni id ni nombre de glifo.
    @discardableResult
    static func en(_ ctx: inout GraphicsContext, id: String?, nombre: String,
                   c: CGPoint, tam: CGFloat, activo: Bool) -> Bool {
        let ident = id ?? ""
        if ident.isEmpty && nombre.isEmpty { return false }
        let caja = CGRect(x: c.x - tam / 2, y: c.y - tam / 2, width: tam, height: tam)
        if !ident.isEmpty, let im = Sprites.imagen("gl_" + ident) {
            var cc = ctx
            cc.opacity = activo ? 1 : 0.6
            cc.draw(cc.resolve(Image(uiImage: im)), in: caja)
            return true
        }
        // Respaldo vectorial.
        let r = tam / 2
        var rombo = Path()
        rombo.move(to: CGPoint(x: c.x, y: c.y - r))
        rombo.addLine(to: CGPoint(x: c.x + r, y: c.y))
        rombo.addLine(to: CGPoint(x: c.x, y: c.y + r))
        rombo.addLine(to: CGPoint(x: c.x - r, y: c.y))
        rombo.closeSubpath()
        var cc = ctx
        cc.opacity = activo ? 0.9 : 0.4
        cc.fill(rombo, with: .color(Color.purple))
        cc.stroke(rombo, with: .color(Color.white.opacity(0.8)), lineWidth: max(1.5, tam * 0.06))
        let letra = String(nombre.prefix(1)).uppercased()
        let texto = Text(letra).font(.system(size: tam * 0.42, weight: .bold)).foregroundColor(Color.white)
        cc.opacity = activo ? 1 : 0.6
        cc.draw(cc.resolve(texto), at: c)
        return true
    }
}
