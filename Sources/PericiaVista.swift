import SwiftUI

/// Pericia con armas del Bárbaro (rango 0–10). Los textos son los del rango 10, de tu guía.
struct PericiaArma: Identifiable {
    let id: String
    let nombre: String
    let base: String
    let extra: String
}

enum Pericias {
    static let armas: [PericiaArma] = [
        PericiaArma(id: "hacha1", nombre: "Hacha a 1 mano",
                    base: "+10% de probabilidad de golpe crítico (se duplica al empuñar dos hachas).",
                    extra: "Golpe afortunado: los golpes críticos tienen hasta un 55% de probabilidad de otorgar +6% de velocidad de ataque durante 2 s (se duplica con dos hachas)."),
        PericiaArma(id: "maza1", nombre: "Maza a 1 mano",
                    base: "x10% más de daño contra enemigos aturdidos y jefes (se duplica con dos mazas).",
                    extra: "Golpe afortunado: hasta un 10% de probabilidad de obtener Vesania durante 3 s al golpear (se duplica con dos mazas)."),
        PericiaArma(id: "espada1", nombre: "Espada a 1 mano",
                    base: "Golpe afortunado: hasta un 10% de probabilidad de obtener 5 de furia al golpear a un enemigo bajo control de masas (se duplica con dos espadas).",
                    extra: "Matar a un enemigo bajo control de masas otorga +15% de velocidad de ataque durante 3 s (se duplica con dos espadas)."),
        PericiaArma(id: "hacha2", nombre: "Hacha a 2 manos",
                    base: "x10% más de daño contra enemigos vulnerables.",
                    extra: "+10% de probabilidad de golpe crítico contra enemigos vulnerables."),
        PericiaArma(id: "maza2", nombre: "Maza a 2 manos",
                    base: "Golpe afortunado: hasta un 10% de probabilidad de obtener 5 de furia al golpear (el doble durante Vesania).",
                    extra: "Infliges x15% más de daño de golpe crítico mientras estás bajo Vesania."),
        PericiaArma(id: "asta", nombre: "Arma de asta",
                    base: "+15% de probabilidad de golpe afortunado.",
                    extra: "Infliges x15% más de daño mientras estás sano (más del 80% de vida)."),
        PericiaArma(id: "espada2", nombre: "Espada a 2 manos",
                    base: "El x20% del daño directo básico infligido se aplica como daño de sangrado durante 5 s.",
                    extra: "Infliges x30% más de daño de sangrado durante 5 s tras matar a un enemigo."),
    ]
}

struct FilaPericia: View {
    let arma: PericiaArma
    let elegida: Bool
    let alElegir: () -> Void
    @AppStorage private var rango: Int

    /// `prefijo`: distingue la pericia de cada build (vacío = mi personaje).
    init(_ arma: PericiaArma, prefijo: String = "", elegida: Bool, alElegir: @escaping () -> Void) {
        self.arma = arma
        self.elegida = elegida
        self.alElegir = alElegir
        _rango = AppStorage(wrappedValue: 0, prefijo + "pericia_" + arma.id)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                if let im = Sprites.imagen("per_" + arma.id) {
                    Image(uiImage: im).resizable().scaledToFit().frame(width: 54, height: 54)
                        .opacity(elegida ? 1 : 0.55)
                }
                if elegida {
                    Circle().stroke(Color.green, lineWidth: 3).frame(width: 58, height: 58)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { alElegir() }
            VStack(alignment: .leading, spacing: 4) {
                Stepper("\(arma.nombre): rango \(rango)/10", value: $rango, in: 0...10)
                    .font(.subheadline.bold())
                Button(elegida ? "Quitar selección" : "Seleccionar esta pericia", action: alElegir)
                    .buttonStyle(.borderless)
                    .font(.footnote.bold())
                    .foregroundStyle(elegida ? Color.red : Color.green)
                Text("Base (rango 10): " + arma.base).font(.footnote)
                Text("Adicional (rango 10): " + arma.extra).font(.footnote)
            }
        }
        .padding(.vertical, 2)
    }
}

struct PericiaVista: View {
    @EnvironmentObject var datos: Datos
    @State private var elegida = ""

    /// Cada build guarda su propia pericia; la de mi personaje no lleva prefijo (así no se pierde lo ya guardado).
    private var prefijo: String { datos.perfilBuild.map { $0.uuidString + "_" } ?? "" }
    private var claveElegida: String { prefijo + "pericia_elegida" }

    private func elegir(_ id: String) {
        elegida = (elegida == id) ? "" : id
        UserDefaults.standard.set(elegida, forKey: claveElegida)
    }

    var body: some View {
        List {
            Section {
                ForEach(Pericias.armas) { a in
                    FilaPericia(a, prefijo: prefijo, elegida: elegida == a.id) { elegir(a.id) }
                        .id(a.id + (elegida == a.id ? "-si" : "-no"))
                }
            } footer: {
                Text("Sube el rango de todas las que quieras, pero solo una puede estar seleccionada: toca su icono para elegirla (otra vez para quitarla). Los bonos de la lista son los del rango 10; con menos rango el juego da menos y aún no tengo esa tabla.")
            }.listRowBackground(Color.clear)
        }
        .fondoD4()
        .navigationTitle("Pericia con armas")
        .onAppear { elegida = UserDefaults.standard.string(forKey: claveElegida) ?? "" }
    }
}

/// Icono del nodo legendario de un tablero (se descarga de la web).
struct IconoLegendario: View {
    let tablero: String
    var lado: CGFloat = 48
    @ObservedObject var sprites = Sprites.estado   // redibuja al llegar el icono
    var body: some View {
        if let im = Sprites.imagen("ico_\(ParagonES.tablero(tablero)?.icono ?? 0)") {
            Image(uiImage: im).resizable().scaledToFit().frame(width: lado, height: lado)
        }
    }
}

/// Ficha del nodo legendario de un tablero: su icono, su nombre y su bonificación.
struct FichaLegendario: View {
    let tablero: String
    var body: some View {
        if let l = GuiaNodos.legendario(tablero), !l.texto.isEmpty {
            HStack(alignment: .top, spacing: 10) {
                IconoLegendario(tablero: tablero, lado: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Nodo legendario: \(l.nombre)").font(.footnote.bold()).foregroundStyle(.orange)
                    Text(l.texto).font(.footnote)
                }
            }
        }
    }
}
