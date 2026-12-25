import SwiftUI

struct BotonPersonalizado: View {
    var titulo: String
    var accion: () -> Void

    var body: some View {
        Button(titulo, action: accion)
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.orange)
            .cornerRadius(10)
    }
}