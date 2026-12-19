import UIKit

/// Pone una barra con «Aceptar» sobre el teclado en todos los campos de texto de la app.
enum BarraTeclado {
    static func activar() {
        for nombre in [UITextField.textDidBeginEditingNotification, UITextView.textDidBeginEditingNotification] {
            NotificationCenter.default.addObserver(forName: nombre, object: nil, queue: .main) { n in
                if let t = n.object as? UITextField, t.inputAccessoryView == nil {
                    t.inputAccessoryView = barra()
                    t.reloadInputViews()
                } else if let t = n.object as? UITextView, t.inputAccessoryView == nil {
                    t.inputAccessoryView = barra()
                    t.reloadInputViews()
                }
            }
        }
    }

    private static func barra() -> UIToolbar {
        let b = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
        let aceptar = UIAction { _ in
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        b.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Aceptar", primaryAction: aceptar),
        ]
        return b
    }
}
