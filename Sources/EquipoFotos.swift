import SwiftUI

/// Una pieza leída de una foto, a la espera de que confirmes su ranura.
struct PiezaLeida: Identifiable {
    let id = UUID()
    var objeto: Objeto
    var ranura: Ranura
}

extension Lector {
    /// Ranura más probable: la del tipo de pieza. Anillos y armas de una mano: la primera que siga libre.
    static func ranuraSugerida(_ o: Objeto, ocupadas: Set<Ranura>, clase: Clase) -> Ranura {
        if let r = ranura(de: o) { return r.adaptada(a: clase) }
        let t = normaliza(o.tipo)
        let grupo: [Ranura] = t.contains("anillo") ? [.anillo1, .anillo2] : [.manoDerecha, .manoIzquierda]
        return grupo.first { !ocupadas.contains($0) } ?? grupo[0]
    }
}

/// Lee el equipo de una build con fotos (cámara, Fotos o Archivos, varias a la vez): una foto por pieza.
/// Se usa dentro de una List. Nada se guarda hasta que pulsas «Guardar».
struct EquipoDesdeFotos: View {
    @EnvironmentObject var datos: Datos
    let alGuardar: ([PiezaLeida]) -> Void
    @State private var piezas: [PiezaLeida] = []
    @State private var estado = ""

    var body: some View {
        Section {
            BotonesImagen { imgs in Task { await leer(imgs) } }
            if !estado.isEmpty { Text(estado).font(.footnote).foregroundStyle(.secondary) }
        } header: {
            Text("Equipo de la build con fotos")
        } footer: {
            Text("Una foto por pieza, con el recuadro entero (puedes elegir todas a la vez). La ranura se detecta sola; en anillos y armas de una mano, revísala antes de guardar. Lo que ya hubiera en esa ranura se sustituye.")
        }.listRowBackground(Color.clear)
        if !piezas.isEmpty {
            Section("Leído: revisa la ranura de cada pieza") {
                ForEach($piezas) { $p in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(p.objeto.nombre).font(.subheadline.bold())
                        Picker("Ranura", selection: $p.ranura) {
                            ForEach(Ranura.visibles(datos.clase, ocupadas: [p.ranura])) { Text($0.rawValue).tag($0) }
                        }
                    }
                }
                .onDelete { piezas.remove(atOffsets: $0) }
                Button("Guardar \(piezas.count) pieza(s) en la build") {
                    alGuardar(piezas)
                    estado = "Guardadas \(piezas.count) pieza(s)."
                    piezas = []
                }
                Button("Descartar lo leído", role: .destructive) { piezas = [] }
            }.listRowBackground(Color.clear)
        }
    }

    @MainActor private func leer(_ imgs: [UIImage]) async {
        estado = "Leyendo \(imgs.count) foto(s)…"
        var fallos = 0
        var ocupadas = Set(piezas.map { $0.ranura })
        for img in imgs {
            guard let lineas = try? await Lector.leer(img), let o = Lector.interpretar(lineas) else {
                fallos += 1
                continue
            }
            let r = Lector.ranuraSugerida(o, ocupadas: ocupadas, clase: datos.clase)
            ocupadas.insert(r)
            piezas.append(PiezaLeida(objeto: o, ranura: r))
        }
        estado = fallos == 0 ? "" : "\(fallos) foto(s) sin «poder de objeto»: repítelas con el recuadro entero."
    }
}
