import SwiftUI
import UIKit

extension Color {
    /// Dorado suave de los bordes y de los rótulos de sección (#D6B98A).
    static let oroD4 = Color(red: 0.84, green: 0.73, blue: 0.54)
    /// Crema de los títulos y del texto principal (#F6ECD8).
    static let cremaD4 = Color(red: 0.965, green: 0.925, blue: 0.847)
    /// Ámbar de los iconos y de la pestaña activa (#F0A04B).
    static let ambarD4 = Color(red: 0.94, green: 0.63, blue: 0.29)
}

/// Aspecto común de la app: títulos centrados con letra de serif y barra de pestañas translúcida con borde dorado.
/// Se llama una vez al arrancar (App.swift → init).
enum AparienciaD4 {
    private static func serif(_ tam: CGFloat, _ peso: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: tam, weight: peso)
        if let d = base.fontDescriptor.withDesign(.serif) { return UIFont(descriptor: d, size: tam) }
        return base
    }

    static func activar() {
        let crema = UIColor(red: 0.965, green: 0.925, blue: 0.847, alpha: 1)
        let claro = UIColor(red: 0.91, green: 0.86, blue: 0.77, alpha: 1)
        let oro = UIColor(red: 0.84, green: 0.73, blue: 0.54, alpha: 1)
        let ambar = UIColor(red: 0.94, green: 0.63, blue: 0.29, alpha: 1)
        let marron = UIColor(red: 0.094, green: 0.063, blue: 0.043, alpha: 1)

        // Filas de lista sin fondo negro (el resto de pantallas con List; en Perfiles va además listRowBackground).
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = .clear
        UICollectionView.appearance().backgroundColor = .clear
        UICollectionViewListCell.appearance().backgroundColor = .clear

        // Barra de título: transparente arriba del todo y con un velo oscuro al desplazar.
        let alDesplazar = UINavigationBarAppearance()
        alDesplazar.configureWithDefaultBackground()
        alDesplazar.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        alDesplazar.backgroundColor = marron.withAlphaComponent(0.55)
        alDesplazar.shadowColor = oro.withAlphaComponent(0.3)
        let arriba = UINavigationBarAppearance()
        arriba.configureWithTransparentBackground()
        for a in [alDesplazar, arriba] {
            a.titleTextAttributes = [.foregroundColor: crema, .font: serif(20, .bold)]
            a.largeTitleTextAttributes = [.foregroundColor: crema, .font: serif(34, .bold)]
        }
        // Sin velo al desplazar: la barra de arriba es siempre transparente y se ve el marco detrás.
        arriba.shadowColor = .clear
        UINavigationBar.appearance().standardAppearance = arriba
        UINavigationBar.appearance().compactAppearance = arriba
        UINavigationBar.appearance().scrollEdgeAppearance = arriba

        // Barra de pestañas: translúcida, borde dorado fino, pestaña activa en ámbar.
        let pestanas = UITabBarAppearance()
        pestanas.configureWithDefaultBackground()
        pestanas.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        pestanas.backgroundColor = marron.withAlphaComponent(0.55)
        pestanas.shadowColor = oro.withAlphaComponent(0.4)
        let item = UITabBarItemAppearance()
        item.normal.iconColor = claro
        item.normal.titleTextAttributes = [.foregroundColor: claro, .font: UIFont.systemFont(ofSize: 11, weight: .medium)]
        item.selected.iconColor = ambar
        item.selected.titleTextAttributes = [.foregroundColor: ambar, .font: UIFont.systemFont(ofSize: 11, weight: .semibold)]
        pestanas.stackedLayoutAppearance = item
        pestanas.inlineLayoutAppearance = item
        pestanas.compactInlineLayoutAppearance = item
        UITabBar.appearance().standardAppearance = pestanas
        UITabBar.appearance().scrollEdgeAppearance = pestanas
    }
}

/// Rótulo de sección: letras doradas en versalitas con una línea a cada lado y centrado.
struct RotuloD4: View {
    let texto: String
    var body: some View {
        HStack(spacing: 10) {
            Rectangle().fill(LinearGradient(colors: [Color.oroD4.opacity(0), Color.oroD4.opacity(0.6)],
                                            startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
            Text(texto)
                .font(.system(.footnote, design: .serif).weight(.semibold))
                .tracking(2.2)
                .textCase(.uppercase)
                .foregroundStyle(Color.oroD4)
                .shadow(color: .black.opacity(0.9), radius: 2, y: 1)
                .fixedSize()
            Rectangle().fill(LinearGradient(colors: [Color.oroD4.opacity(0), Color.oroD4.opacity(0.6)],
                                            startPoint: .trailing, endPoint: .leading))
                .frame(height: 1)
        }
        .frame(maxWidth: .infinity)
    }
}
