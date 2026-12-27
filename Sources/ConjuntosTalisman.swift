import Foundation

/// Conjuntos de talismán (dijes). Se activan por tramos según cuántos dijes del conjunto llevas,
/// contando los «+1 contador del conjunto» del equipo, de los dijes y del sello.
/// Datos tomados de d4guides.gg (base de datos y guía del talismán, parche 3.3.0): 5 conjuntos por
/// cada una de las 8 clases y 5 genéricos que sirven a todas (clase = nil). Los textos son los de
/// la web en español; pueden cambiar con los parches.
struct ConjuntoTalisman {
    struct Tramo { let piezas: Int; let texto: String }

    let nombreEs: String
    let nombreEn: String
    let alias: [String]      // normalizados (minúsculas, sin tildes)
    let clase: Clase?        // nil = genérico, sirve a todas las clases
    let tramos: [Tramo]

    var clave: String { Lector.normaliza(nombreEn) }

    /// Si el conjunto lo puede usar (o contar) una clase.
    func sirve(para c: Clase) -> Bool { clase == nil || clase == c }
}

/// Cuenta de piezas de un conjunto: dijes del conjunto, «+N contador del conjunto» de dijes/sello y piezas del equipo.
struct CuentaConjunto: Identifiable {
    let id: String
    let nombre: String
    let info: ConjuntoTalisman?
    var dijes = 0
    var contadores = 0
    var equipo = 0
    var total: Int { dijes + contadores + equipo }
}

/// Un «+N contador del conjunto [nombre]» encontrado en un texto.
struct ContadorConjunto {
    let conjunto: ConjuntoTalisman?
    let nombre: String
    let cantidad: Int
}

enum ConjuntosTalisman {
    static let todos: [ConjuntoTalisman] = [
        // Bárbaro
        ConjuntoTalisman(
            nombreEs: "Furia de Sescheron", nombreEn: "Sescheron's Fury",
            alias: ["furia de sescheron", "sescheron's fury", "of sescheron", "sescheron"],
            clase: .barbaro,
            tramos: [
                .init(piezas: 2, texto: "Mientras tengas 100 de furia o más, te vuelves colosal, con lo que pierdes un 25% de velocidad de lanzamiento, pero el tamaño del personaje y de las habilidades aumenta un 20%, y el daño un 80%."),
                .init(piezas: 3, texto: "Obtienes 10 más de furia cuando te golpean y un 40% de vida máxima."),
                .init(piezas: 5, texto: "Tu furia máxima aumenta en 50.\nColosal aumenta el tamaño de las habilidades un 50% más, y el daño un 500%."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Crisol de vesania", nombreEn: "Berserker's Crucible",
            alias: ["crisol de vesania", "berserker's crucible", "crisol de la vesania", "crisol del berserker", "of the crucible", "crucible", "crisol"],
            clase: .barbaro,
            tramos: [
                .init(piezas: 2, texto: "El bonus de daño de vesania aumenta un 50%, y también proporciona un 20% de velocidad de lanzamiento."),
                .init(piezas: 3, texto: "Obtienes un 30% de reducción de daño mientras tienes vesania."),
                .init(piezas: 5, texto: "Obtienes bonus acumulables cuanto más mantengas la vesania:\n5 s - 200% de daño y 30% de reducción de coste de furia.\n10 s - 10 de furia por segundo y 10% de reducción de tiempo de reutilización.\n20 s - Cada 5 s, activa una habilidad de grito aleatoria.\n60 s - 10% más de daño contra enemigos de élite."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Armas de Arreat", nombreEn: "Arms of Arreat",
            alias: ["armas de arreat", "arms of arreat", "brazos de arreat", "of arreat", "arreat"],
            clase: .barbaro,
            tramos: [
                .init(piezas: 2, texto: "Lanzar habilidades que cambian de arma inflige un 100% más de daño y reduce 5 s los tiempos de reutilización de dominio de las armas."),
                .init(piezas: 3, texto: "Cambiar de arma proporciona 2 de Resolución y una barrera de un 10% de tu vida máxima, hasta un 100%, durante 6 s."),
                .init(piezas: 5, texto: "Cambiar de arma proporciona un 50% más de daño durante 6 s, que se acumula hasta un 150%, y además activa una habilidad no definitiva de dominio de las armas equipadas."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Flujo del Desangrador", nombreEn: "Bloodletter's Flow",
            alias: ["flujo del desangrador", "bloodletter's flow", "flujo de flebotomista", "corriente del desangrador", "of the bloodletter", "bloodletter", "flebotomista", "desangrador", "sangrador"],
            clase: .barbaro,
            tramos: [
                .init(piezas: 2, texto: "Tus efectos de sangrado duran un 80% más y vuelven vulnerables a los enemigos."),
                .init(piezas: 3, texto: "Obtienes un 30% de vida máxima y 500 de vida por golpe."),
                .init(piezas: 5, texto: "Lanzar una habilidad que aplica sangrado a los enemigos tiene una probabilidad del 10% de infligirles Ruptura para un 200% más de daño. Los enemigos reciben un 200% más de daño de sangrado."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Orgullo de Bul-Kathos", nombreEn: "Bul-Kathos' Pride",
            alias: ["orgullo de bul-kathos", "bul-kathos' pride", "orgullo de bulkathos", "of bul-kathos' pride", "bul-kathos", "bul kathos", "bulkathos", "kathos"],
            clase: .barbaro,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades ancestrales cuestan un 50% menos de furia, obtienen un 50% de reducción de tiempo de reutilización e infligen un 50% más de daño."),
                .init(piezas: 3, texto: "Invocar un Ancestro proporciona un 5% de reducción de daño durante 10 s, hasta un 30%."),
                .init(piezas: 5, texto: "Al invocar a un Ancestro, invocas a 1 Ancestro más. Las habilidades ancestrales infligen un 200% más de daño."),
            ]),
        // Druida
        ConjuntoTalisman(
            nombreEs: "Llamada de pastor de tormentas", nombreEn: "Storm Shepherd's Call",
            alias: ["llamada de pastor de tormentas", "storm shepherd's call", "of storm shepherd's call", "storm shepherd", "pastor de tormentas"],
            clase: .druida,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades de tormenta infligen un 60% más de daño y tienen un 20% de probabilidad de lanzarse dos veces y un 5% de probabilidad de lanzarse tres veces."),
                .init(piezas: 3, texto: "Obtienes Armadura de ciclón sin coste.\nArmadura de ciclón otorga un 30% de reducción de daño y se activa cuando los enemigos cercanos te infligen daño. Este efecto solo puede ocurrir una vez cada 10 s, y se ve afectado por la reducción de tiempo de reutilización."),
                .init(piezas: 5, texto: "Tus habilidades de tormenta infligen un 2,5 más de daño por cada punto de espíritu cuando se lanzan, hasta un máximo de un 500."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Canción de la vieja montaña", nombreEn: "Song of the Old Mountain",
            alias: ["cancion de la vieja montana", "song of the old mountain", "of the old mountain", "old mountain", "vieja montana"],
            clase: .druida,
            tramos: [
                .init(piezas: 2, texto: "Tus habilidades de tierra fosilizan a los enemigos, lo que reduce su velocidad de movimiento un 15% y aumenta el daño que reciben de ti un 20% durante 4 s. Con 3 acumulaciones, los enemigos se quedan fosilizados, lo cual los petrifica durante 5 s. Los enemigos petrificados quedan aturdidos y sufren un 100% más de daño de golpe crítico."),
                .init(piezas: 3, texto: "Fosilizar a los enemigos otorga un 30% de reducción de daño durante 15 s."),
                .init(piezas: 5, texto: "Los enemigos petrificados absorben el daño que les infliges y explotan para recibir un 300% de la cantidad absorbida cuando expira el efecto de Petrificar o si la cantidad absorbida es superior a la vida restante del objetivo."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Poderío de la Madre del Cubil", nombreEn: "Might of the Den Mother",
            alias: ["poderio de la madre del cubil", "might of the den mother", "of the den mother", "den mother", "madre del cubil"],
            clase: .druida,
            tramos: [
                .init(piezas: 2, texto: "Infligir daño en forma de hombre oso otorga 1 acumulación de estoicismo, ([2] mientras tienes vesania), que aumenta tu daño un 4%. Se acumula hasta 20 veces, y pierdes una acumulación al recibir daño directo."),
                .init(piezas: 3, texto: "Aumenta tu reducción de daño un 25% en forma de hombre oso y un 10% más mientras tienes vesania."),
                .init(piezas: 5, texto: "Al llegar a 20 acumulaciones de estoicismo, estallas con un Desenfreno feral hasta que tengas 15 acumulaciones o menos. Durante el Desenfreno, te vuelves más grande, con lo que tus habilidades de hombre oso infligen un 225% de daño adicional. Además, el Desenfreno te permite moverte sin trabas a través de los enemigos y derribarlos."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Acometida de la luna del lobo rojo", nombreEn: "Rush of the Red Wolf Moon",
            alias: ["acometida de la luna del lobo rojo", "rush of the red wolf moon", "of the red wolf moon", "red wolf moon", "lobo rojo"],
            clase: .druida,
            tramos: [
                .init(piezas: 2, texto: "En forma de hombre lobo, percibes periódicamente el pavor de los enemigos para marcarlos. Tus habilidades de hombre lobo infligen un 60% de daño adicional. Atacar a un enemigo marcado te otorga 1 s de Cacería sangrienta, lo que aumenta tus velocidades de movimiento y ataque un 20%. Asesinar a un objetivo marcado otorga instantáneamente 2 s."),
                .init(piezas: 3, texto: "Obtienes un 20% de reducción de daño mientras estés en forma de hombre lobo.\nTe curas un 70% de cualquier daño recibido durante 3 s."),
                .init(piezas: 5, texto: "Cuando Cacería sangrienta supera los 20 s, explotas con una Ira feral durante 10 s, lo que aumenta tu velocidad de movimiento y velocidad de lanzamiento 25% y permite que todas tus habilidades de hombre lobo te hagan avanzar rápidamente hasta el objetivo para infligir un 250% de daño adicional. Matar enemigos extiende la duración de Ira feral 1 s."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Bestiario de Nafain", nombreEn: "Nafain's Bestiary",
            alias: ["bestiario de nafain", "nafain's bestiary", "of nafain", "nafain"],
            clase: .druida,
            tramos: [
                .init(piezas: 2, texto: "Invoca a un compañero oso que ataca a los enemigos para infligirles 4.974 de daño y que puede lanzar Rugido de batalla, que aumenta el daño de todos los compañeros un 90% durante 10 s. (Tiempo de reutilización: 5 s)."),
                .init(piezas: 3, texto: "Un 30% del daño que recibes se reparte entre tu compañero oso y tú. Cuando tu compañero oso o tú resultéis heridos, tu compañero oso lanza Rugido debilitante contra los enemigos y se cura por completo."),
                .init(piezas: 5, texto: "Obtienes 1 oso más, e igual con los demás compañeros de cada tipo.\nObtienes todas las mejoras de compañeros sin coste y estos obtienen un 250% de daño adicional."),
            ]),
        // Nigromante
        ConjuntoTalisman(
            nombreEs: "Desacralización de Radament", nombreEn: "Radament's Desecration",
            alias: ["desacralizacion de radament", "radament's desecration", "of radament", "radament"],
            clase: .nigromante,
            tramos: [
                .init(piezas: 2, texto: "Formar o consumir un cadáver reduce un 25% el coste de esencia y el tiempo de reutilización de tus habilidades profanas y macabras y aumenta su daño un 70% durante 6 s.\nLanzar una habilidad definitiva base forma 10 cadáveres mientras dura."),
                .init(piezas: 3, texto: "Cuando formas o consumes un cadáver, obtienes un 30% de reducción de daño durante 6 s.\nLos enemigos cercanos a tus cadáveres sufren Decrepitud y Doncella de hierro."),
                .init(piezas: 5, texto: "Tus habilidades profanas o macabras infligen un 250% más de daño.\nTus habilidades definitivas también son profanas o macabras."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Arte de tejehuesos", nombreEn: "Art of the Bone Weaver",
            alias: ["arte de tejehuesos", "art of the bone weaver", "of the bone weaver", "bone weaver", "tejehuesos"],
            clase: .nigromante,
            tramos: [
                .init(piezas: 2, texto: "Tras gastar 100 de esencia en habilidades de hueso obtienes Quintaesencia durante 15 s. Quintaesencia aumenta un 10% tu probabilidad de golpe crítico y un 50% tu daño de golpe crítico."),
                .init(piezas: 3, texto: "Quintaesencia también otorga un 30% de reducción de daño."),
                .init(piezas: 5, texto: "Cada vez que obtienes Quintaesencia, lanzas 12 fragmentos de hueso penetrantes en todas direcciones que infligen 27.636 de daño cada uno, generan 3 de esencia por cada enemigo golpeado y provocan que los enemigos golpeados reciban un 200% más de daño de tus habilidades de hueso."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Palabra de vinculasangre", nombreEn: "Word of the Blood Binder",
            alias: ["palabra de vinculasangre", "word of the blood binder", "of the blood binder", "blood binder", "vinculasangre"],
            clase: .nigromante,
            tramos: [
                .init(piezas: 2, texto: "Tus habilidades de sangre te fortifican un 5% de tu vida máxima al lanzarse e infligen un 60% más de daño mientras la fortificación te esté curando."),
                .init(piezas: 3, texto: "Cada porcentaje de vida fortificada que ganes también aumenta tu vida máxima en un porcentaje equivalente hasta un 50% durante 20 s."),
                .init(piezas: 5, texto: "Tus habilidades de sangre básicas, principales y definitivas drenan un 3% de tu vida máxima para activarse dos veces. Tus habilidades de sangre infligen un 100% más de daño."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Paz del embozo negro", nombreEn: "Peace of the Black Shroud",
            alias: ["paz del embozo negro", "peace of the black shroud", "of the black shroud", "black shroud", "embozo negro"],
            clase: .nigromante,
            tramos: [
                .init(piezas: 2, texto: "Tus habilidades de oscuridad infligen un 90% de su daño como daño corruptor o de hipotermia adicional durante 10 s."),
                .init(piezas: 3, texto: "Obtienes un 30% de reducción de daño durante 5 s cada vez que infliges daño en el tiempo a un enemigo."),
                .init(piezas: 5, texto: "Infliges un 200% más de daño de sombra y de frío.\nLos enemigos con más corrupción o hipotermia que su vida restante quedan permanentemente vulnerables, debilitados y ralentizados un 85%, les infliges un 50% más de daño y quedan amedrentados durante 5 s."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Toque incipiente de Rathma", nombreEn: "Rathma's Waking Touch",
            alias: ["toque incipiente de rathma", "rathma's waking touch", "of rathma", "rathma"],
            clase: .nigromante,
            tramos: [
                .init(piezas: 2, texto: "Obtienes un 60% más de daño de invocaciones. Cada vez que tus esbirros infligen daño directo, se reduce el tiempo de reutilización de Ejército de muertos en 0,25 s."),
                .init(piezas: 3, texto: "Un 35% del daño que recibes se redirige a tus esbirros."),
                .init(piezas: 5, texto: "Obtienes un 200% de daño de invocaciones.\nMientras dure el efecto de Ejército de muertos, tus esbirros serán más grandes, tendrán un 100% más de vida y obtendrán un 25% de velocidad de ataque."),
            ]),
        // Paladín
        ConjuntoTalisman(
            nombreEs: "Voluntad justiciera de Cathan", nombreEn: "Cathan's Righteous Will",
            alias: ["voluntad justiciera de cathan", "cathan's righteous will", "righteous will", "voluntad justiciera"],
            clase: .paladin,
            tramos: [
                .init(piezas: 2, texto: "Los enemigos se acobardan y quedan amedrentados e inmovilizados durante 0,5 s cuando te ven por primera vez o cuando los bloqueas."),
                .init(piezas: 3, texto: "Reflejas efectos de aturdimiento y repulsión.\nTu Resolución mínima aumenta en 2, y tu Resolución máxima aumenta en 2. Además, obtienes un 10% de reducción de daño por cada Resolución mínima que tengas."),
                .init(piezas: 5, texto: "Cuando tratas de infligir control de masas a un enemigo poderoso que sea inmune a él, te creces y obtienes un 500% más de daño durante 20 s."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Fe intrépida de Cathan", nombreEn: "Cathan's Dauntless Faith",
            alias: ["fe intrepida de cathan", "cathan's dauntless faith", "dauntless faith", "fe intrepida"],
            clase: .paladin,
            tramos: [
                .init(piezas: 2, texto: "Lanzar habilidades de zelote otorga Todo o nada al golpear, lo que aumenta un 3,0% el daño de tus golpes críticos y la velocidad de lanzamiento un 0,4% durante 2 s. Se acumula hasta 25 veces."),
                .init(piezas: 3, texto: "Todo o nada activa Reunir de forma automática cada 6 s en acumulaciones máximas.\nReunir también otorga un 30% más de reducción de daño."),
                .init(piezas: 5, texto: "Las habilidades de zelote infligen un 200% más de daño.\nPor cada 5 acumulaciones de Todo o nada, obtienes una imagen residual de zelote almacenada. Al moverte, generas tus imágenes residuales almacenadas de forma periódica."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Fuego radiante celestial", nombreEn: "Heaven's Radiant Fire",
            alias: ["fuego radiante celestial", "heaven's radiant fire", "radiant fire", "fuego radiante"],
            clase: .paladin,
            tramos: [
                .init(piezas: 2, texto: "Sentencia ahora alcanza a los objetivos que no la tengan y Juzgar enemigos otorga Día del juicio, que aumenta un 12,5% el daño que infliges durante 10 s hasta 5 veces."),
                .init(piezas: 3, texto: "Obtienes un 30% de reducción de daño y te curas un 3% de tu vida máxima cada segundo mientras estés bajo el efecto de Día del juicio."),
                .init(piezas: 5, texto: "Aumenta el bonus de daño de Día del juicio a un 25% y el número máximo de acumulaciones a 20. Aplicar Sentencia a un jefe otorga 5 acumulaciones de Día del juicio."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Epifanía de la luz", nombreEn: "Light's Epiphany",
            alias: ["epifania de la luz", "light's epiphany", "of light's epiphany", "luz epifania"],
            clase: .paladin,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades de discípulo reducen el tiempo de reutilización de Árbitro justiciero en 0,1 s cuando infligen daño o en 0,5 s si tienen un tiempo de reutilización."),
                .init(piezas: 3, texto: "En forma de Árbitro, obtienes un 45% más de vida máxima y 10% más de velocidad de movimiento."),
                .init(piezas: 5, texto: "Cuando lanzas Árbitro justiciero, liberas todas las definitivas, lo que activa Furia celeste y Fortaleza, y reemplaza Árbitro justiciero por Cénit durante 10 s.\nObtienes un 500% más de daño con las habilidades de discípulo mientras dura Árbitro justiciero.\nTodas las definitivas también son habilidades de discípulo."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Convicción férrea de Cathan", nombreEn: "Cathan's Iron Conviction",
            alias: ["conviccion ferrea de cathan", "cathan's iron conviction", "iron conviction", "conviccion ferrea"],
            clase: .paladin,
            tramos: [
                .init(piezas: 2, texto: "Obtienes un 40% de potencia del aura."),
                .init(piezas: 3, texto: "Obtienes un 30% de reducción de daño.\nTus habilidades de aura obtienen todas sus mejoras y variantes.\nTus habilidades de aura activas ya no necesitan fe para lanzarlas."),
                .init(piezas: 5, texto: "Infliges un 80% más de daño.\nObtienes el aura de convicción, que aumenta el daño que reciben de todas las fuentes los enemigos cercanos un 0,5% por cada rango de habilidad que tengas en todas tus habilidades de aura."),
            ]),
        // Pícaro
        ConjuntoTalisman(
            nombreEs: "Ojo estrecho de Nilfur", nombreEn: "Nilfur's Narrow Eye",
            alias: ["ojo estrecho de nilfur", "nilfur's narrow eye", "of nilfur", "nilfur", "narrow eye"],
            clase: .picaro,
            tramos: [
                .init(piezas: 2, texto: "Cuando lanzas una habilidad básica de tirador obtienes una acumulación de venganza que otorga un 3% más de velocidad de movimiento y un 15% de daño aumentado para tus habilidades de tirador. Venganza se acumula hasta 5 veces y pierde 1 acumulación cada 8 s."),
                .init(piezas: 3, texto: "Mientras tengas venganza, obtienes 1 sombra de Embozo oscuro cada 2 s y un 30% de reducción de daño cuando tu número de sombras sea al menos de 1. También repeles a los enemigos cercanos cuando pierdes una."),
                .init(piezas: 5, texto: "Mientras tengas venganza, tus habilidades de tirador infligen un 200% más de daño y activas la última habilidad básica de tirador que utilizaste 3 veces cada vez que lances una habilidad de tirador a un enemigo seleccionado."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Vía de la hoja difuminada", nombreEn: "Way of the Blurring Blade",
            alias: ["via de la hoja difuminada", "way of the blurring blade", "of the blurring blade", "blurring blade", "hoja difuminada"],
            clase: .picaro,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades de degollador infligen un 60% más de daño.\nApuñalar a un enemigo por la espalda con una habilidad de degollador inflige un 10% más de daño de golpe crítico."),
                .init(piezas: 3, texto: "Lanzar una habilidad de agilidad te otorga un 30% de reducción de daño durante 8 s y ralentiza a los enemigos cercanos y a los pequeños misiles un 80% durante 4 s."),
                .init(piezas: 5, texto: "Tras apuñalar a un enemigo por la espalda o asestarle un golpe crítico, tus sentidos se agudizan, lo que significa que todos tus ataques de degollador cuentan como puñaladas por la espalda y otorgan un 40% más de velocidad de lanzamiento y un 250% más de daño durante 4 s.\nLas puñaladas por la espalda de las habilidades de degollador tienen un 10% de probabilidad de que tu próxima habilidad de agilidad no tenga coste, hasta un máximo de 3."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Alquimia aplicada", nombreEn: "Applied Alchemy",
            alias: ["alquimia aplicada", "applied alchemy"],
            clase: .picaro,
            tramos: [
                .init(piezas: 2, texto: "Tus habilidades de granada y de trampa infligen un 60% más de daño.\nLanzar una habilidad de granada o de trampa reduce el tiempo de reutilización activo de tus habilidades de granada y de trampa 1 s."),
                .init(piezas: 3, texto: "Obtienes un 5% de reducción de daño por cada habilidad de granada o de trampa lanzada en los últimos 12 s, hasta un 30%."),
                .init(piezas: 5, texto: "Lanzar una habilidad de granada o de trampa genera una sombra que también lanza una habilidad y activa un racimo de granadas aturdidoras explosivas que infligen un total de 9.041 de daño físico y aturden a los enemigos durante 1,00 s al caer sobre el enemigo más cercano. Los enemigos golpeados por estas granadas aturdidoras reciben un 250% más de daño de tus habilidades de granada y de trampa durante 6 s."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Acero hechizado", nombreEn: "Spellbound Steel",
            alias: ["acero hechizado", "spellbound steel"],
            clase: .picaro,
            tramos: [
                .init(piezas: 2, texto: "Golpe de suerte: Las habilidades imbuidas tienen hasta un 50% de probabilidad de activar Vista interior.\nMientras Vista interior dure, las habilidades imbuibles ahora están imbuidas de sombra por defecto.\nLas habilidades imbuidas infligen un 60% más de daño."),
                .init(piezas: 3, texto: "Tu vida máxima aumenta un 40% y te curas un 10% de tu vida máxima cada 1 s."),
                .init(piezas: 5, texto: "Tus imbuiciones obtienen todas sus mejoras sin coste, su potencia aumenta un 200% y otorgan un 50% de probabilidad de golpe de suerte mientras duren.\nMientras dure el efecto de Vista interior, tus habilidades imbuibles aplican todas las imbuiciones."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Legado del ojo ciego", nombreEn: "Legacy of the Sightless",
            alias: ["legado del ojo ciego", "legacy of the sightless", "of the sightless", "sightless", "ojo ciego"],
            clase: .picaro,
            tramos: [
                .init(piezas: 2, texto: "Al entrar en sigilo, se reduce en 6 s el tiempo de reutilización activo de cualquiera de tus habilidades definitivas, y rompen el sigilo para otorgar un 60% más de daño durante 6 s."),
                .init(piezas: 3, texto: "Al usar una habilidad definitiva se reinicia el tiempo de reutilización de Ocultación.\nOcultación obtiene todas sus mejoras sin coste y también otorga un 60% de reducción de daño mientras dure y un 30% durante 6 s después."),
                .init(piezas: 5, texto: "Obtienes un Clon tenebroso permanente que también puede lanzar Trampa mortal y Lluvia de flechas.\nSalir del sigilo ahora otorga un 250% más de daño."),
            ]),
        // Genéricos: sirven a todas las clases
        ConjuntoTalisman(
            nombreEs: "Matanza", nombreEn: "Slaughter",
            alias: ["matanza", "slaughter"],
            clase: nil,
            tramos: [
                .init(piezas: 2, texto: "+5% de reducción de daño\nx10% de daño"),
                .init(piezas: 3, texto: "+10% de reducción de daño de enemigos de élite\nx15% de daño a enemigos de élite"),
            ]),
        ConjuntoTalisman(
            nombreEs: "Técnica practicada", nombreEn: "Practiced Technique",
            alias: ["tecnica practicada", "practiced technique"],
            clase: nil,
            tramos: [
                .init(piezas: 2, texto: "+0% de velocidad de ataque\n+0% de velocidad de movimiento"),
                .init(piezas: 3, texto: "+0% de hallazgo de oro\n+1% de experiencia adicional por muerte (1% al nivel 70)"),
            ]),
        ConjuntoTalisman(
            nombreEs: "Supervivencia", nombreEn: "Survival",
            alias: ["supervivencia", "survival"],
            clase: nil,
            tramos: [
                .init(piezas: 2, texto: "+1.000 de armadura\n+100 a todas las resistencias"),
                .init(piezas: 3, texto: "+200 de todas las estadísticas"),
            ]),
        ConjuntoTalisman(
            nombreEs: "Pacto oscuro", nombreEn: "Dark Pact",
            alias: ["pacto oscuro", "dark pact"],
            clase: nil,
            tramos: [
                .init(piezas: 2, texto: "Golpe de suerte: Hasta un 40% de probabilidad de infligir 1.500 de daño de frío\nGolpe de suerte: Hasta un 40% de probabilidad de infligir 1.500 de daño de fuego\nGolpe de suerte: Hasta un 40% de probabilidad de infligir 1.500 de daño de rayos"),
            ]),
        ConjuntoTalisman(
            nombreEs: "Maestría", nombreEn: "Mastery",
            alias: ["maestria", "mastery"],
            clase: nil,
            tramos: [
                .init(piezas: 2, texto: "+2 a todas las habilidades"),
            ]),
        // Hechicero
        ConjuntoTalisman(
            nombreEs: "Caldero de Habacalva", nombreEn: "Habacalva's Cauldron",
            alias: ["caldero de habalva", "habacalva's cauldron", "caldero de habacalva", "of habacalva", "habacalva", "habalva"],
            clase: .hechicero,
            tramos: [
                .init(piezas: 2, texto: "Lanzar una habilidad de piromancia genera calor, lo que aumenta el daño de piromancia un 7% y se acumula hasta 15 veces. Pierdes 2 de calor cada segundo si no has ganado más en los últimos 3 s."),
                .init(piezas: 3, texto: "El calor ahora otorga 100 de vida por golpe y un 2% de reducción de daño en estado saludable."),
                .init(piezas: 5, texto: "Cuando llegas al nivel máximo de calor, te enardeces, lo que te otorga 50 de regeneración de maná y hace que tus habilidades de piromancia inflijan un 200% más de daño y tengan un 20% de probabilidad de infligir daño de área."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Aliento del Mar Helado", nombreEn: "Breath of the Frozen Sea",
            alias: ["aliento del mar helado", "breath of the frozen sea", "of the frozen sea", "frozen sea", "mar helado"],
            clase: .hechicero,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades de escarcha infligen un 70% de su daño directo como hipotermia adicional durante 12 s."),
                .init(piezas: 3, texto: "No puedes helarte ni congelarte.\nTu generación de vida máxima y de barrera aumenta un 30%."),
                .init(piezas: 5, texto: "El daño de las habilidades de escarcha aumenta un 200% y el coste de maná se reduce un 30%.\nAl tratar de Congelar enemigos, se consume toda la hipotermia que tienen para infligir el daño restante de inmediato."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Rayo salvaje de Caín", nombreEn: "Cain's Wild Lightning",
            alias: ["rayo salvaje de cain", "cain's wild lightning", "of cain's wild lightning", "wild lightning", "cain"],
            clase: .hechicero,
            tramos: [
                .init(piezas: 2, texto: "Las habilidades de electrocución obtienen Golpes salvajes, lo que aumenta el daño que infligen de forma aleatoria entre un 1% y un 125%."),
                .init(piezas: 3, texto: "Cuando Golpes salvajes otorga su bonus de daño máximo, se activa un Rayo que repite el daño y aturde a los enemigos durante 1 s."),
                .init(piezas: 5, texto: "El bonus de daño máximo de Golpes salvajes aumenta hasta un 750% y otorga un bonus adicional con el resultado más alto. Si da el máximo resultado, se activan 2 relámpagos."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Vía triple de Tal Rasha", nombreEn: "Tal Rasha's Threefold Way",
            alias: ["via triple de tal rasha", "tal rasha's threefold way", "of tal rasha's threefold way", "threefold way", "tal rasha"],
            clase: .hechicero,
            tramos: [
                .init(piezas: 2, texto: "Una vez por lanzamiento, al dañar a los enemigos se recurre al poder de Tal Rasha, lo que activa una habilidad de dominio. Cada elemento tiene un tiempo de reutilización de 6 s:\nLas habilidades de escarcha activan Ventisca.\nLas habilidades de piromancia activan Meteorito.\nLas habilidades de electrocución activan Bola de rayos."),
                .init(piezas: 3, texto: "Los lanzamientos y el daño otorgan un 30% a todas las resistencias por elemento durante 12 s."),
                .init(piezas: 5, texto: "El poder de Tal Rasha ahora desencadena todas las habilidades de dominio y otorga un 100% más de daño a un elemento distinto durante 12 s. Se acumula hasta 2 veces."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Lucidez inusitada de Tiraj", nombreEn: "Tiraj's Uncanny Insight",
            alias: ["lucidez inusitada de tiraj", "tiraj's uncanny insight", "of tiraj", "tiraj", "uncanny insight"],
            clase: .hechicero,
            tramos: [
                .init(piezas: 2, texto: "Tus habilidades de evocación infligen un 60% más de daño, obtienen todas sus mejoras sin coste y debilitan a los enemigos durante 3 s."),
                .init(piezas: 3, texto: "Lanzar evocaciones te otorga un 5% de reducción de daño durante 5 s, hasta un máximo de un 30%. Los lanzamientos se acumulan pero no reinician la duración."),
                .init(piezas: 5, texto: "Obtienes el efecto de encantamiento de cada habilidad de evocación equipada y estas infligen un 200% más de daño."),
            ]),
        // Espiritista
        ConjuntoTalisman(
            nombreEs: "Picadura de Balazan", nombreEn: "Balazan's Bite",
            alias: ["picadura de balazan", "balazan's bite", "of balazan", "balazan"],
            clase: .espiritista,
            tramos: [
                .init(piezas: 2, texto: "Tus efectos de envenenamiento duran un 80% más y debilitan a los enemigos."),
                .init(piezas: 3, texto: "Obtienes un 40% de vida máxima.\nInfligir daño de veneno tiene un 10% de probabilidad de curarte un 5% de tu vida máxima."),
                .init(piezas: 5, texto: "Cada 6 s, un enemigo que no sea un jefe al que hayas aplicado más veneno que su vida restante muere instantáneamente y desata Azote. Azote aumenta tu daño de veneno un 250% durante 10 s."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Abrazo de Wumba", nombreEn: "Wumba's Embrace",
            alias: ["abrazo de wumba", "wumba's embrace", "of wumba", "wumba"],
            clase: .espiritista,
            tramos: [
                .init(piezas: 2, texto: "Obtienes 10.000 de espinas.\nObtienes un 60% más de espinas.\nBloquear un ataque tiene una probabilidad del 20% de emitir un pulso de espinas a tu alrededor. Este daño cuenta como una habilidad de gorila."),
                .init(piezas: 3, texto: "Obtienes un 30% de probabilidad de bloqueo y un 25% de reducción de daño."),
                .init(piezas: 5, texto: "Tus habilidades de gorila infligen un 150% más de daño.\nObtienes el bonus primario de la sala de los espíritus de gorila gratis con una potencia del 250%."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Ira de Rezoka", nombreEn: "Rezoka's Rage",
            alias: ["ira de rezoka", "rezoka's rage", "of rezoka", "rezoka"],
            clase: .espiritista,
            tramos: [
                .init(piezas: 2, texto: "Infligir daño directo a los enemigos 65 veces otorga Pericia durante 5 s, que se acumula hasta 5 veces, pero no se restablece con 5 acumulaciones. Las habilidades de jaguar obtienen un 5% de velocidad de lanzamiento y un 10% de daño de golpe crítico por acumulación."),
                .init(piezas: 3, texto: "Obtienes un 5% de probabilidad de esquivar y un 5% de reducción de daño por acumulación de Pericia."),
                .init(piezas: 5, texto: "Pericia ahora dura 8 s, puede reiniciarse y sus bonus aumentan un 25%. Mientras tengas 5 acumulaciones de Pericia, tu Ferocidad se sobrecarga 2 y tus habilidades de jaguar infligen un 25% más de daño por cada acumulación de Ferocidad que tengas."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Gracia de Kwatli", nombreEn: "Kwatli's Grace",
            alias: ["gracia de kwatli", "kwatli's grace", "of kwatli", "kwatli"],
            clase: .espiritista,
            tramos: [
                .init(piezas: 2, texto: "Tras moverte 15 m, el daño de tus habilidades de águila aumenta un 50% durante 8 s y reduce los tiempos de reutilización activos de tus habilidades de águila en 2 s."),
                .init(piezas: 3, texto: "Obtienes un 30% de reducción de daño mientras te mueves y durante 1,5 s después."),
                .init(piezas: 5, texto: "Obtienes un 35% de velocidad de movimiento.\nTus habilidades de águila infligen un 225% más de daño mientras te mueves y durante 1,5 s después."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Dicha de la multitud", nombreEn: "Bliss of the Multitude",
            alias: ["dicha de la multitud", "bliss of the multitude", "of the multitude", "bliss", "multitude"],
            clase: .espiritista,
            tramos: [
                .init(piezas: 2, texto: "Mientras tengas una habilidad definitiva activa, tus habilidades obtienen el tipo de espíritu de dicha definitiva.\nTus habilidades infligen un 15% más de daño por cada tipo de espíritu que tengan."),
                .init(piezas: 3, texto: "Lanzar una habilidad te otorga un 70% de resistencia al tipo de daño primario de su espíritu, y obtienes el efecto pasivo de la habilidad de encarnación de dicho espíritu durante 10 s."),
                .init(piezas: 5, texto: "Lanzar una habilidad tiene un 5% de probabilidad de invocar al espíritu definitivo del tipo de la habilidad, además de aumentar tu daño de ese espíritu un 40% durante 10 s."),
            ]),
        // Brujo
        ConjuntoTalisman(
            nombreEs: "Eje de Mefis", nombreEn: "Fulcrum of Mefis",
            alias: ["eje de mefis", "fulcrum of mefis", "of mefis", "mefis", "fulcrum"],
            clase: .brujo,
            tramos: [
                .init(piezas: 2, texto: "Obtienes Crueldad durante 20 s cuando tus demonios sufren daño o mueren, lo que aumenta el daño que sufren tus demonios un 2% por acumulación. Infliges hasta un 200% más de daño a los enemigos en función de la cantidad de daño que hayan infligido a tus demonios."),
                .init(piezas: 3, texto: "Crueldad envía un 2% del daño que recibas a cada uno de tus demonios. Además, aumenta la agresividad de los enemigos hacia tus demonios."),
                .init(piezas: 5, texto: "Crueldad aumenta el daño de tus habilidades de demonología un 2% por acumulación. Matar enemigos con tu Crueldad al máximo tiene un 25% de probabilidad de transformarlos en una de tus invocaciones de demonios inferiores equipadas."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Carne de Abadón", nombreEn: "Flesh of Abaddon",
            alias: ["carne de abadon", "flesh of abaddon", "of abaddon", "abaddon", "abadon"],
            clase: .brujo,
            tramos: [
                .init(piezas: 2, texto: "Mientras estés en forma demoníaca, obtienes acumulaciones de Hambre infernal rápidamente, y cada una aumenta el daño que sufres un 0,5%. Matar enemigos y demonios o golpear a enemigos de élite convierte las acumulaciones de Hambre infernal en Fuerza demoníaca. Cada una otorga un 2% más de daño durante 20 s."),
                .init(piezas: 3, texto: "Forma demoníaca aumenta tu vida máxima un 20%. Cada acumulación de Fuerza demoníaca otorga un 0,55% más de vida máxima."),
                .init(piezas: 5, texto: "Los bonus de Fuerza demoníaca aumentan un 150% y se mantienen cuando sales de la forma demoníaca. Mientras tengas volatilidad, el daño de tus habilidades de fuego infernal aumenta un 66% y obtienes Hambre infernal el doble de rápido."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Sombra de Harash", nombreEn: "Shadow of Harash",
            alias: ["sombra de harash", "shadow of harash", "of harash", "harash"],
            clase: .brujo,
            tramos: [
                .init(piezas: 2, texto: "Los enemigos que estén dentro de las zonas de forma de sombra quedan dominados hasta 7,0 s, lo que impide que actúen y se muevan hacia el objetivo de tus habilidades de relanzamiento."),
                .init(piezas: 3, texto: "Forma de sombra reduce el daño sufrido un 25% y deja rastros de sombra de Sigilo desestabilizador mientras te mueves."),
                .init(piezas: 5, texto: "El daño de tus habilidades de abismo aumenta un 350% mientras estás en forma de sombra, pero cada lanzamiento consume 1 acumulaciones. Los enemigos dominados y los jefes desequilibrados sufren un 100% más de daño."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Rito del Sin Nombre", nombreEn: "Rite of the Nameless",
            alias: ["rito del sin nombre", "rite of the nameless", "of the nameless", "nameless", "sin nombre"],
            clase: .brujo,
            tramos: [
                .init(piezas: 2, texto: "Lanzar una habilidad de sigilo comienza un ritual durante 60 s que otorga un 100% de daño, el cual se intensifica hasta un 200% conforme el ritual llega a su fin. Completar sigilos avanza 6 s el progreso del ritual, y, cuando se acaba el tiempo, tu próxima habilidad de sigilo desata el Poder interior, que hace que tus habilidades esotéricas no tengan coste de lanzamiento durante 6 s."),
                .init(piezas: 3, texto: "El ritual otorga un 20% de reducción de daño que se intensifica a medida que avanza el ritual hasta un 40%."),
                .init(piezas: 5, texto: "Lanzar una habilidad de sigilo ahora crea todas las habilidades base de sigilo a la vez. Infliges un 200% más de daño a los enemigos afectados por las habilidades base de sigilo, y se duplica al desatar el Poder interior."),
            ]),
        ConjuntoTalisman(
            nombreEs: "Cadenas de Horazón", nombreEn: "Chains of Horazon",
            alias: ["cadenas de horazon", "chains of horazon", "of horazon", "horazon"],
            clase: .brujo,
            tramos: [
                .init(piezas: 2, texto: "Obtienes un bonus por cada demonio de esquirla de alma activo:\nAe'grom: Un 10% más de daño por cada invocación de demonio superior activa\nAbodian: Un 25% más de velocidades de movimiento y ataque\nLaalish: Los ataques ejecutan a los enemigos\nValloch: Un 50% más de generación de dominio"),
                .init(piezas: 3, texto: "Obtienes un 8,5% de reducción de daño por cada demonio de esquirla de alma activo."),
                .init(piezas: 5, texto: "Obtienes a todos los demonios de esquirla de alma e infliges un 200% más de daño durante 20 s tras lanzar una habilidad de esquirla de alma. El coste de todas las habilidades de esquirla de alma se reduce un 35%."),
            ]),
    ]

    /// Texto en minúsculas, sin tildes y solo con letras o números (para comparar sin apostrofes ni guiones).
    static func canonica(_ s: String) -> String {
        Lector.normaliza(s).replacingOccurrences(of: "’", with: "'").filter { $0.isLetter || $0.isNumber }
    }

    /// Conjunto al que pertenece un dije, según su nombre o su texto.
    static func detectar(en texto: String) -> ConjuntoTalisman? { buscar(texto) }

    /// Conjunto de un dije: el elegido a mano o, si no, el que se detecta por su nombre y texto.
    static func de(_ d: Nodo) -> ConjuntoTalisman? {
        if let m = d.conjunto, !m.isEmpty, let c = buscar(m) { return c }
        if let c = buscar(d.nombre) { return c }
        return buscar(d.texto)
    }

    /// Conjunto a partir de un nombre o una frase (por ejemplo, el de un «+1 contador del conjunto»).
    /// Gana el alias más largo que aparezca; también admite un nombre recortado por el OCR.
    static func buscar(_ texto: String) -> ConjuntoTalisman? {
        let t = canonica(texto)
        guard t.count >= 4 else { return nil }
        var mejor: (ConjuntoTalisman, Int)?
        for c in todos {
            for a in c.alias {
                let k = canonica(a)
                guard k.count >= 4 else { continue }
                if t.contains(k), mejor == nil || k.count > mejor!.1 { mejor = (c, k.count) }
            }
        }
        if let m = mejor { return m.0 }
        // OCR que se come el final o el principio de un nombre (solo fragmentos cortos, no una ficha entera).
        guard t.count >= 5, t.count <= 32 else { return nil }
        for c in todos {
            for a in c.alias {
                let k = canonica(a)
                guard k.count >= 6 else { continue }
                if k.hasPrefix(t) || (t.count >= 6 && k.contains(t)) || (t.count >= 8 && t.hasPrefix(k)) { return c }
            }
        }
        return nil
    }

    /// Busca todos los «+N contador del conjunto [nombre]» de un texto (de un dije, un sello o un objeto).
    /// El nombre puede seguir en la línea de abajo si el texto del juego se parte.
    static func contadores(en texto: String) -> [ContadorConjunto] {
        let lineas = texto.components(separatedBy: .newlines)
        let opciones: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        var res: [ContadorConjunto] = []
        var i = 0
        while i < lineas.count {
            let linea = lineas[i]
            guard let r = linea.range(of: "contador del conjunto", options: opciones) else {
                i += 1
                continue
            }
            let antes = Lector.normaliza(String(linea[..<r.lowerBound]))
            let ultimo = Lector.numeros(#"(\+?[0-9]+)[^0-9]*$"#, en: antes).last ?? 1
            let cantidad = max(1, Int(ultimo))
            var nombre = limpiarNombreContador(String(linea[r.upperBound...]))
            var j = i
            // Si el nombre no identifica ya un conjunto y la línea siguiente no es otro afijo, es que se partió.
            while buscar(nombre) == nil, j + 1 < lineas.count, j - i < 3 {
                let sig = lineas[j + 1].trimmingCharacters(in: .whitespacesAndNewlines)
                let n = Lector.normaliza(sig)
                if sig.isEmpty || n.hasPrefix("+") || n.hasPrefix("◆") || n.hasPrefix("-") { break }
                j += 1
                let unido = (nombre + " " + sig).trimmingCharacters(in: .whitespaces)
                nombre = limpiarNombreContador(unido)
                if nombre.contains(".") { break }
            }
            i = j
            if !nombre.isEmpty {
                res.append(ContadorConjunto(conjunto: buscar(nombre), nombre: nombre, cantidad: cantidad))
            }
            i += 1
        }
        return res
    }

    private static func limpiarNombreContador(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        t = t.trimmingCharacters(in: CharacterSet(charactersIn: " :;.,-–—•◆").union(.whitespaces))
        if let p = t.firstIndex(of: ".") { t = String(t[..<p]) }
        return t.trimmingCharacters(in: CharacterSet(charactersIn: " :;.,-–—").union(.whitespaces))
    }

    /// Conjuntos que puede llevar una clase: los suyos (5) y los genéricos (5). Con `clase` nil, todos.
    static func para(_ clase: Clase?) -> [ConjuntoTalisman] {
        guard let clase else { return todos }
        return todos.filter { $0.clase == clase } + todos.filter { $0.clase == nil }
    }

    /// Cuenta los conjuntos activos con los dijes (y el sello) y el equipo que llevas guardado.
    /// Con `clase`, solo cuenta los conjuntos de esa clase y los genéricos (los de otra clase no suman).
    static func cuentas(dijes: [Nodo], equipo: [Ranura: Objeto], clase: Clase? = nil) -> [CuentaConjunto] {
        var mapa: [String: CuentaConjunto] = [:]

        func sumar(_ c: ConjuntoTalisman?, _ nombre: String, campo: WritableKeyPath<CuentaConjunto, Int>, cantidad: Int) {
            // Un conjunto que no es de esta clase no cuenta para ella. Los desconocidos (sin ficha) sí.
            if let clase, let c, !c.sirve(para: clase) { return }
            let clave = c?.clave ?? canonica(nombre)
            guard !clave.isEmpty else { return }
            var v = mapa[clave] ?? CuentaConjunto(id: clave, nombre: c?.nombreEs ?? nombre, info: c)
            v[keyPath: campo] += cantidad
            mapa[clave] = v
        }

        for d in dijes {
            let conts = contadores(en: d.texto)
            if !d.esSello, let c = de(d) {
                sumar(c, c.nombreEs, campo: \.dijes, cantidad: 1)
                // La línea «+1 contador del conjunto» que nombra al propio conjunto solo describe la pieza:
                // no se cuenta dos veces. Si nombra a otro conjunto, sí suma para ese otro.
                for ctr in conts {
                    if let otra = ctr.conjunto, otra.clave == c.clave { continue }
                    sumar(ctr.conjunto, ctr.nombre, campo: \.contadores, cantidad: ctr.cantidad)
                }
            } else {
                // Sellos (y dijes sin conjunto detectado por su nombre): suman sus «+N contador del conjunto».
                for ctr in conts {
                    sumar(ctr.conjunto, ctr.nombre, campo: \.contadores, cantidad: ctr.cantidad)
                }
            }
        }

        for o in equipo.values {
            let ctrs = contadores(en: o.texto)
            if !ctrs.isEmpty {
                for ctr in ctrs {
                    sumar(ctr.conjunto, ctr.nombre, campo: \.equipo, cantidad: ctr.cantidad)
                }
            } else {
                // Objetos guardados antes de leer el contador: se usa lo que ya tuvieran en `conjuntos`.
                for nombre in o.conjuntos {
                    sumar(buscar(nombre), nombre, campo: \.equipo, cantidad: 1)
                }
            }
        }

        return mapa.values.sorted { $0.nombre < $1.nombre }
    }

    /// Quita del texto la parte de bonificación del conjunto (lista de piezas, contador y tramos):
    /// esa bonificación se muestra aparte, en el apartado de bonificación.
    static func sinBonificacion(_ texto: String) -> String {
        var res: [String] = []
        for l in texto.components(separatedBy: "\n") {
            let n = Lector.normaliza(l).trimmingCharacters(in: .whitespaces)
            // «+1 contador del conjunto …» sí es un afijo del propio dije: se conserva.
            if n.contains("contador del conjunto") {
                res.append(l)
                continue
            }
            if esInicioBonificacion(n) { break }
            res.append(l)
        }
        return res.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Alias de todos los conjuntos ya reducidos a letras y números (para no repetirlo en cada línea).
    private static let aliasCanonicos: [String] = todos.flatMap { $0.alias }.map { canonica($0) }.filter { $0.count >= 4 }

    private static func esInicioBonificacion(_ n: String) -> Bool {
        if n.isEmpty { return false }
        if n.range(of: #"^conjunto\s*\(\s*[0-9]+"#, options: .regularExpression) != nil { return true }
        if n.range(of: #"\(\s*[0-9]+\s*/\s*[0-9]+\s*\)"#, options: .regularExpression) != nil { return true }
        let cn = canonica(n)
        return cn.count >= 4 && aliasCanonicos.contains { cn.contains($0) }
    }

    /// Tramos genéricos para conjuntos que no conozco.
    static let tramosGenericos = [2, 3, 5]
}

extension Nodo {
    /// Guarda el conjunto detectado (antes de quitar su texto) y limpia del texto los tramos de bonificación.
    func limpiandoBonificacion() -> Nodo {
        var n = self
        let c = ConjuntosTalisman.de(n)
        n.texto = ConjuntosTalisman.sinBonificacion(n.texto)
        if n.conjunto == nil, let c { n.conjunto = c.nombreEs }
        return n
    }
}
