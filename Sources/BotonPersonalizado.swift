import SwiftUI

struct BotonPersonalizado: View {
    let titulo: String
    accion: () -> Void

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