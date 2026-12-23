import SwiftUI

/// Efectos de las runas (resumidos en español a partir de d4guides.gg y op.gg, temporada 16).
struct InfoRuna: Identifiable {
    let nombre: String
    let ritual: Bool
    let rareza: String
    let ofrenda: Int
    let texto: String
    var id: String { (ritual ? "r_" : "i_") + nombre }
}

enum Runas {
    static func info(_ nombre: String, ritual: Bool) -> InfoRuna? {
        todas.first { $0.nombre == nombre && $0.ritual == ritual }
    }

    static let todas: [InfoRuna] = [
        InfoRuna(nombre: "Ahu", ritual: true, rareza: "Legendaria", ofrenda: 15, texto: "Golpe de suerte: hasta un 100% de probabilidad contra enemigos que no estén saludables."),
        InfoRuna(nombre: "Amn", ritual: true, rareza: "Única", ofrenda: 4, texto: "Infliges daño de espinas."),
        InfoRuna(nombre: "Bac", ritual: true, rareza: "Legendaria", ofrenda: 50, texto: "Te mueves 5 metros."),
        InfoRuna(nombre: "Cem", ritual: true, rareza: "Mágica", ofrenda: 75, texto: "Usas Evadir."),
        InfoRuna(nombre: "Cir", ritual: true, rareza: "Mágica", ofrenda: 300, texto: "Lanzas 5 habilidades y después quedas agotado 3 s."),
        InfoRuna(nombre: "Eth", ritual: true, rareza: "Única", ofrenda: 600, texto: "Pasas 5 s en combate sin gastar recurso principal."),
        InfoRuna(nombre: "Feo", ritual: true, rareza: "Rara", ofrenda: 1000, texto: "Quedas herido o sufres control de masas (una vez cada 10 s)."),
        InfoRuna(nombre: "Igni", ritual: true, rareza: "Legendaria", ofrenda: 25, texto: "Acumula ofrenda cada 0,3 s; al lanzar una habilidad que no sea básica la recibes (máximo 500)."),
        InfoRuna(nombre: "Kaa", ritual: true, rareza: "Rara", ofrenda: 50, texto: "Pierdes el 25% de tu vida máxima."),
        InfoRuna(nombre: "Lith", ritual: true, rareza: "Legendaria", ofrenda: 25, texto: "Te quedas quieto mientras combates."),
        InfoRuna(nombre: "Mal", ritual: true, rareza: "Única", ofrenda: 666, texto: "Manifiestas tu poder de mal supremo."),
        InfoRuna(nombre: "Moni", ritual: true, rareza: "Mágica", ofrenda: 100, texto: "Lanzas 2 habilidades de movilidad o macabras."),
        InfoRuna(nombre: "Nagu", ritual: true, rareza: "Rara", ofrenda: 100, texto: "Mantienes al menos una invocación activa 5 s; recibes ofrenda por cada una, hasta 5."),
        InfoRuna(nombre: "Neo", ritual: true, rareza: "Rara", ofrenda: 200, texto: "Pasas 2 s en combate sin perder vida."),
        InfoRuna(nombre: "Noc", ritual: true, rareza: "Rara", ofrenda: 5, texto: "Aplicas control de masas (el doble de ofrenda si no es ralentizar ni helar)."),
        InfoRuna(nombre: "Ort", ritual: true, rareza: "Única", ofrenda: 1, texto: "Infliges daño directo no físico."),
        InfoRuna(nombre: "Poc", ritual: true, rareza: "Rara", ofrenda: 5, texto: "Gastas el 5% de tu recurso máximo."),
        InfoRuna(nombre: "Tal", ritual: true, rareza: "Única", ofrenda: 3, texto: "Infliges daño en el tiempo."),
        InfoRuna(nombre: "Tam", ritual: true, rareza: "Legendaria", ofrenda: 25, texto: "Lanzas una habilidad principal no canalizada."),
        InfoRuna(nombre: "Ur", ritual: true, rareza: "Mágica", ofrenda: 10, texto: "Tu esbirro o compañero mata a un enemigo o muere."),
        InfoRuna(nombre: "Xol", ritual: true, rareza: "Legendaria", ofrenda: 150, texto: "Evocas una habilidad de otra clase."),
        InfoRuna(nombre: "Yax", ritual: true, rareza: "Mágica", ofrenda: 200, texto: "Bebes una poción de curación."),
        InfoRuna(nombre: "Yul", ritual: true, rareza: "Legendaria", ofrenda: 50, texto: "Lanzas una habilidad con tiempo de reutilización."),
        InfoRuna(nombre: "Zan", ritual: true, rareza: "Rara", ofrenda: 200, texto: "Lanzas una habilidad definitiva."),
        InfoRuna(nombre: "Ber", ritual: false, rareza: "Única", ofrenda: 200, texto: "Tus 5 siguientes habilidades pueden asestar un golpe aplastante."),
        InfoRuna(nombre: "Ceh", ritual: false, rareza: "Mágica", ofrenda: 100, texto: "Invoca un lobo espiritual durante 8 s."),
        InfoRuna(nombre: "Chac", ritual: false, rareza: "Rara", ofrenda: 20, texto: "Evoca el Rayo del druida sobre un enemigo cercano."),
        InfoRuna(nombre: "Eom", ritual: false, rareza: "Legendaria", ofrenda: 100, texto: "Reduce tus tiempos de reutilización activos."),
        InfoRuna(nombre: "Gar", ritual: false, rareza: "Mágica", ofrenda: 25, texto: "+2% de probabilidad de golpe crítico durante 5 s (máximo 10%)."),
        InfoRuna(nombre: "Ist", ritual: false, rareza: "Única", ofrenda: 1000, texto: "Manifiestas tu poder de mal supremo."),
        InfoRuna(nombre: "Ith", ritual: false, rareza: "Única", ofrenda: 175, texto: "+5 de daño de arma durante 5 s (máximo +125)."),
        InfoRuna(nombre: "Jah", ritual: false, rareza: "Legendaria", ofrenda: 350, texto: "Tu siguiente Evadir es un Teletransporte del hechicero: llega más lejos, hace daño y te vuelve imparable."),
        InfoRuna(nombre: "Kel", ritual: false, rareza: "Rara", ofrenda: 500, texto: "Evoca Reunir del paladín: recurso y velocidad de movimiento."),
        InfoRuna(nombre: "Kry", ritual: false, rareza: "Mágica", ofrenda: 300, texto: "Evoca Vórtice del espiritualista: daña y atrae enemigos."),
        InfoRuna(nombre: "Lac", ritual: false, rareza: "Rara", ofrenda: 600, texto: "Evoca Grito desafiante del bárbaro: provoca enemigos y reduce el daño que recibes."),
        InfoRuna(nombre: "Lo", ritual: false, rareza: "Única", ofrenda: 600, texto: "25% de probabilidad de golpe mortífero durante 10 s."),
        InfoRuna(nombre: "Lum", ritual: false, rareza: "Mágica", ofrenda: 5, texto: "Restaura recurso principal."),
        InfoRuna(nombre: "Met", ritual: false, rareza: "Mágica", ofrenda: 100, texto: "Deja una zona de Tierra profanada del nigromante durante 3 s."),
        InfoRuna(nombre: "Mot", ritual: false, rareza: "Rara", ofrenda: 150, texto: "Otorga sombras de Cubierta oscura del pícaro, que reducen el daño recibido."),
        InfoRuna(nombre: "Ner", ritual: false, rareza: "Mágica", ofrenda: 600, texto: "Evoca Ocultación del pícaro: velocidad, imparable y sigilo."),
        InfoRuna(nombre: "Obr", ritual: false, rareza: "Rara", ofrenda: 100, texto: "Crea azufre de brujo donde estás."),
        InfoRuna(nombre: "Ohm", ritual: false, rareza: "Legendaria", ofrenda: 600, texto: "Evoca Grito de guerra del bárbaro: más daño durante unos segundos."),
        InfoRuna(nombre: "Ono", ritual: false, rareza: "Mágica", ofrenda: 25, texto: "Evoca Descargas danzantes del druida."),
        InfoRuna(nombre: "Prid", ritual: false, rareza: "Mágica", ofrenda: 500, texto: "Evoca Prisión oscura del brujo, que retiene a los enemigos 3 s."),
        InfoRuna(nombre: "Qax", ritual: false, rareza: "Rara", ofrenda: 400, texto: "Las habilidades que no sean básicas ni defensivas gastan todo tu recurso principal para hacer más daño durante 1 s."),
        InfoRuna(nombre: "Qua", ritual: false, rareza: "Mágica", ofrenda: 50, texto: "+10% de velocidad de movimiento (máximo 50%)."),
        InfoRuna(nombre: "Que", ritual: false, rareza: "Rara", ofrenda: 500, texto: "Evoca Baluarte terrenal del druida: barrera."),
        InfoRuna(nombre: "Ral", ritual: false, rareza: "Única", ofrenda: 400, texto: "250% de hallazgo de oro durante 7 s."),
        InfoRuna(nombre: "Sol", ritual: false, rareza: "Única", ofrenda: 350, texto: "15% de reducción de daño durante unos segundos."),
        InfoRuna(nombre: "Tal", ritual: false, rareza: "Mágica", ofrenda: 30, texto: "Evoca Enjambre pestilente del espiritualista."),
        InfoRuna(nombre: "Teb", ritual: false, rareza: "Mágica", ofrenda: 100, texto: "Evoca Doncella de hierro del nigromante."),
        InfoRuna(nombre: "Tec", ritual: false, rareza: "Mágica", ofrenda: 50, texto: "Evoca Terremoto del bárbaro."),
        InfoRuna(nombre: "Thul", ritual: false, rareza: "Rara", ofrenda: 250, texto: "Evoca Nova de escarcha del hechicero: congela enemigos."),
        InfoRuna(nombre: "Tir", ritual: false, rareza: "Única", ofrenda: 300, texto: "+2 de recurso principal al matar durante 8 s (máximo +8)."),
        InfoRuna(nombre: "Ton", ritual: false, rareza: "Mágica", ofrenda: 20, texto: "Evoca Meteorito del hechicero."),
        InfoRuna(nombre: "Tun", ritual: false, rareza: "Mágica", ofrenda: 25, texto: "Evoca Granadas aturdidoras del pícaro."),
        InfoRuna(nombre: "Tzic", ritual: false, rareza: "Mágica", ofrenda: 200, texto: "Evoca Pisotón conmocionante del espiritualista."),
        InfoRuna(nombre: "Vex", ritual: false, rareza: "Legendaria", ofrenda: 300, texto: "+1 a todas las habilidades durante 10 s."),
        InfoRuna(nombre: "Wat", ritual: false, rareza: "Rara", ofrenda: 100, texto: "Evoca Decrepitud del nigromante: debilita y ralentiza."),
        InfoRuna(nombre: "Xal", ritual: false, rareza: "Rara", ofrenda: 300, texto: "+20% de vida máxima durante unos segundos."),
        InfoRuna(nombre: "Xan", ritual: false, rareza: "Legendaria", ofrenda: 300, texto: "Tu siguiente ataque es crítico y aplastante."),
        InfoRuna(nombre: "Yom", ritual: false, rareza: "Legendaria", ofrenda: 500, texto: "Evoca Petrificar del druida: aturde y aumenta tu daño crítico contra ellos."),
        InfoRuna(nombre: "Zec", ritual: false, rareza: "Rara", ofrenda: 100, texto: "Reduce el tiempo de reutilización de tu definitiva activa."),
        InfoRuna(nombre: "Zid", ritual: false, rareza: "Mágica", ofrenda: 25, texto: "Invoca la Lanza bendita del paladín."),
    ]
}

/// Consulta de runas: ritual (llenan la ofrenda) e invocación (la gastan).
struct RunasVista: View {
    @State private var ritual = true
    @State private var buscar = ""

    private var lista: [InfoRuna] {
        Runas.todas.filter {
            $0.ritual == ritual && (buscar.isEmpty || Lector.normaliza($0.nombre + " " + $0.texto).contains(Lector.normaliza(buscar)))
        }
    }

    var body: some View {
        List {
            Section {
                Picker("Tipo", selection: $ritual) {
                    Text("Ritual").tag(true)
                    Text("Invocación").tag(false)
                }
                .pickerStyle(.segmented)
                Text(ritual ? "Al cumplir su condición, la runa de ritual genera ofrenda."
                            : "Cuando hay ofrenda suficiente, la runa de invocación la gasta y hace su efecto.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.listRowBackground(Color.clear)
            Section {
                ForEach(lista) { r in
                    HStack(alignment: .top, spacing: 10) {
                        IconoEngarce(texto: "Runa \(r.nombre)", lado: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(r.nombre).font(.subheadline.bold())
                            Text("\(r.rareza) · \(r.ritual ? "Genera" : "Cuesta") \(r.ofrenda) de ofrenda")
                                .font(.caption).foregroundStyle(.orange)
                            Text(r.texto).font(.footnote)
                        }
                    }
                }
            }.listRowBackground(Color.clear)
        }
        .searchable(text: $buscar, prompt: "Buscar runa o efecto")
        .fondoD4()
        .navigationTitle("Runas")
    }
}
