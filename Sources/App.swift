import SwiftUI
import Photos
import WebKit
import UniformTypeIdentifiers

@main
struct D4App: App {
    @StateObject private var datos = Datos()

    init() {
        URLCache.shared = URLCache(memoryCapacity: 30_000_000, diskCapacity: 400_000_000)
        BarraTeclado.activar()
        AparienciaD4.activar()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
            FondoD4()
            TabView {
                PerfilesVista().tabItem { Label("Perfiles", systemImage: "person.2") }
                ComparaVista().tabItem { Label("Comparar", systemImage: "rectangle.split.3x1") }
                CompararVista().tabItem { Label("Objeto", systemImage: "camera") }
                HojaVista().tabItem { Label("Personaje", systemImage: "figure.stand") }
                NavigationStack { DatosVista() }.tabItem { Label("Mis datos", systemImage: "externaldrive") }
            }
            }
            .environmentObject(datos)
            .tint(.orange)
            .preferredColorScheme(.dark)
        }
    }
}

func formato(_ v: Double) -> String { v.formatted(.number.locale(Locale(identifier: "es_ES"))) }