import Foundation

// Generado con Herramientas/generar_mejoras_dano.py: cambia la tabla allí, no aquí.

/// Una mejora del árbol que cambia el daño.
struct ReglaMejora {
    enum Tipo { case mult, probCritico, critico, velAtaque }
    enum Cond {
        case siempre, vulnerable, noVulnerable, elite, noElite, arrollamiento, vesania
        case manual(String)     // lo marcas tú en «En combate»
        case info(String)       // no se puede calcular
    }
    let habilidad: String
    let grupo: Character        // v, a, b o c
    let indice: Int
    let valor: Double
    let tipo: Tipo
    let cond: Cond
    let nombre: String
    let potencia: Bool          // cuenta aunque calcules otra habilidad, si está en la barra

    var clave: String {
        if case .manual(let texto) = cond { return "mej:\(habilidad):\(grupo)\(indice):\(texto)" }
        return "mej:\(habilidad):\(grupo)\(indice)"
    }
}

enum MejorasDano {
    private static func r(_ habilidad: String, _ grupo: Character, _ indice: Int, _ valor: Double,
                          _ tipo: ReglaMejora.Tipo, _ cond: ReglaMejora.Cond, _ nombre: String,
                          potencia: Bool = false) -> ReglaMejora {
        ReglaMejora(habilidad: habilidad, grupo: grupo, indice: indice, valor: valor, tipo: tipo,
                    cond: cond, nombre: nombre, potencia: potencia)
    }

    private static let barbaro: [ReglaMejora] = [
        r("Acometida", "v", 2, 5, .probCritico, .siempre, "Vesania"),
        r("Acometida", "a", 0, 75, .mult, .siempre, "Ensarte"),
        r("Ataque doble", "v", 2, 2, .mult, .info("+2 % por enemigo golpeado, sin tope indicado"), "Aumento de daño"),
        r("Ataque tectónico", "v", 0, 75, .mult, .manual("lanzado cerca, con el bonus completo"), "Supresión"),
        r("Ataque tectónico", "a", 1, 30, .mult, .siempre, "Aumento de daño"),
        r("Ataque tectónico", "b", 1, 20, .mult, .arrollamiento, "Arrollamiento"),
        r("Hender", "v", 2, 20, .mult, .vulnerable, "Vulnerabilidad"),
        r("Hender", "a", 0, 40, .mult, .siempre, "Sacudida"),
        r("Hender", "b", 1, 25, .mult, .manual("el enemigo está en movimiento"), "Enemigos en movimiento"),
        r("Martillo de los Ancestros", "v", 2, 20, .mult, .arrollamiento, "Arrollamiento"),
        r("Martillo de los Ancestros", "a", 1, 20, .probCritico, .manual("200 de furia máxima"), "Golpe crítico"),
        r("Martillo de los Ancestros", "b", 0, 20, .mult, .siempre, "Tamaño y daño"),
        r("Torbellino", "v", 2, 20, .mult, .manual("20 acumulaciones de carga"), "Enrollamiento"),
        r("Torbellino", "a", 1, 25, .mult, .siempre, "Canalización"),
        r("Torbellino", "b", 0, 40, .mult, .siempre, "Daño de coste"),
        r("Grito desafiante", "a", 0, 20, .mult, .manual("el enemigo está en llamas"), "Iracundo", potencia: true),
        r("Pisotón", "v", 2, 20, .mult, .siempre, "Bonus de daño"),
        r("Pisotón", "a", 0, 20, .mult, .manual("el enemigo está en llamas"), "Brecha"),
        r("Carga", "v", 2, 20, .mult, .manual("empujas a 4 enemigos o más"), "Enemigos empujados"),
        r("Carga", "b", 0, 22, .mult, .manual("a la distancia máxima"), "Daño a distancia"),
        r("Grito de guerra", "a", 0, 3, .mult, .manual("10 enemigos amedrentados"), "El grito", potencia: true),
        r("Patada", "a", 1, 20, .mult, .manual("te has estado moviendo, al máximo"), "Aumento de daño"),
        r("Salto ofensivo", "v", 2, 20, .mult, .siempre, "Bonus de daño"),
        r("Golpe mortal", "v", 0, 75, .mult, .manual("golpeaste a 3 enemigos antes, sin matar"), "Secuencial"),
        r("Lanzamiento poderoso", "v", 2, 20, .mult, .arrollamiento, "Arrollamiento"),
        r("Ruptura", "b", 0, 25, .mult, .manual("golpeas a un solo enemigo"), "Bonus de daño"),
        r("Cólera de berserker", "b", 1, 0, .mult, .info("duplica el bonus base de vesania; márcalo a mano si quieres"), "Vesania"),
        r("Llamada a los Ancestros", "v", 2, 15, .mult, .manual("con los 3 Ancestros invocados"), "Daño", potencia: true),
        r("Llamada a los Ancestros", "v", 2, 15, .velAtaque, .manual("con los 3 Ancestros invocados"), "Velocidad de ataque", potencia: true),
        r("Vorágine de hierro", "v", 1, 75, .mult, .siempre, "Técnica oculta"),
        r("Vorágine de hierro", "v", 2, 0, .mult, .info("el efecto depende del arma"), "Efecto adicional"),
    ]

    private static let druida: [ReglaMejora] = [
        r("Aguja de tierra", "c", 0, 10, .mult, .siempre, "Humano"),
        r("Alud", "c", 0, 10, .mult, .siempre, "Humano"),
        r("Armadura de ciclón", "c", 0, 5, .mult, .siempre, "Versátil"),
        r("Atropellar", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Cataclismo", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Cortante de viento", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Cuervos", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Desgarrar", "c", 1, 5, .mult, .siempre, "Forma"),
        r("Despedazar", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Enredadera venenosa", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Estallido de piedras", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Golpe de tormenta", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Huracán", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Lobos", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Peñasco", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Pulverizar", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Rabia", "c", 1, 5, .mult, .siempre, "Forma"),
        r("Tormenta de rayos", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Tornado", "c", 0, 10, .mult, .siempre, "Forma"),
        r("Vapulear", "c", 0, 5, .mult, .siempre, "Forma"),
        r("Cataclismo", "v", 1, 200, .mult, .siempre, "Remolinos del terror"),
        r("Cuervos", "a", 1, 300, .mult, .manual("calculas el daño activo"), "Daño activo"),
        r("Golpe de tormenta", "v", 2, 150, .mult, .manual("propagación al mismo objetivo"), "Focalizado"),
        r("Huracán", "v", 0, 30, .mult, .info("+30 % por segundo que dure"), "Rápido"),
        r("Huracán", "v", 2, 100, .mult, .siempre, "Derecho"),
        r("Ira de oso pardo", "v", 0, 35, .mult, .manual("habilidad de tierra o tormenta lanzada como oso"), "De la naturaleza", potencia: true),
        r("Ira de oso pardo", "v", 2, 50, .mult, .manual("Ira de oso pardo al máximo"), "Acorralada", potencia: true),
        r("Lacerar", "v", 1, 50, .mult, .siempre, "Templanza"),
        r("Lacerar", "a", 0, 5, .mult, .info("+5 % acumulativo por golpe al mismo enemigo"), "Daño al objetivo"),
        r("Lacerar", "b", 1, 200, .mult, .manual("acumulaciones al máximo"), "Daño a varios"),
        r("Lacerar", "c", 0, 10, .mult, .siempre, "Hombre lobo"),
        r("Lobos", "v", 1, 50, .mult, .siempre, "Manada de hombres lobo"),
        r("Lobos", "a", 0, 100, .mult, .manual("durante los 15 s tras la activa"), "Daño"),
        r("Peñasco", "v", 0, 300, .mult, .manual("primer enemigo golpeado"), "Aplastante"),
        r("Pulverizar", "a", 1, 10, .mult, .siempre, "Bonus de daño"),
        r("Pulverizar", "a", 1, 20, .mult, .manual("consumes 2 acumulaciones de arrollamiento"), "Bonus con arrollamiento"),
        r("Pulverizar", "b", 0, 20, .mult, .manual("entre los 5 primeros golpeados"), "Daño inicial"),
        r("Pulverizar", "b", 0, 40, .mult, .vesania, "Daño inicial con vesania"),
        r("Rabia", "v", 1, 1500, .mult, .siempre, "Superinfección"),
        r("Tormenta de rayos", "v", 1, 50, .mult, .info("+50 % por cada relámpago combinado"), "Omnirrayo"),
        r("Tormenta de rayos", "a", 0, 10, .mult, .noVulnerable, "Daño"),
        r("Tormenta de rayos", "a", 0, 25, .mult, .vulnerable, "Daño contra vulnerables"),
        r("Tornado", "v", 0, 35, .mult, .info("+35 % por segundo que dure"), "Arreciante"),
        r("Tornado", "v", 0, 50, .probCritico, .manual("el tornado lleva más de 3 s"), "Arreciante, crítico"),
        r("Vapulear", "v", 1, 250, .mult, .siempre, "Imprudente"),
        r("Aguja de tierra", "a", 0, 10, .probCritico, .siempre, "Crítico"),
        r("Alud", "v", 1, 500, .mult, .manual("la explosión golpea a un solo enemigo"), "Mina"),
        r("Alud", "a", 1, 100, .mult, .manual("primer enemigo golpeado"), "Daño inicial"),
        r("Alud", "b", 1, 5, .probCritico, .siempre, "Crítico"),
        r("Armadura de ciclón", "v", 0, 100, .mult, .siempre, "Armadura mayor"),
        r("Armadura de ciclón", "a", 0, 200, .mult, .manual("calculas el daño de la activa"), "Daño de la activa"),
        r("Atropellar", "v", 0, 500, .mult, .manual("primer enemigo golpeado"), "Fuerza bruta"),
        r("Desgarrar", "a", 1, 10, .probCritico, .siempre, "Crítico"),
        r("Despedazar", "v", 0, 100, .probCritico, .manual("primer ataque de Despedazar"), "Primer ataque, crítico"),
        r("Despedazar", "v", 0, 50, .critico, .manual("primer ataque de Despedazar"), "Primer ataque, daño crítico"),
        r("Huracán", "a", 0, 5, .probCritico, .siempre, "Crítico"),
        r("Petrificar", "c", 0, 10, .critico, .manual("hay enemigos petrificados"), "Forma", potencia: true),
        r("Peñasco", "v", 2, 200, .mult, .manual("enemigo sobre el que cae"), "Caída"),
        r("Peñasco", "a", 0, 12, .probCritico, .siempre, "Crítico"),
        r("Pulverizar", "v", 0, 400, .mult, .manual("golpeas a un solo enemigo"), "Daño repartido"),
        r("Tornado", "v", 2, 100, .mult, .manual("tornado mayor"), "Tornado mayor"),
        r("Aguja de tierra", "v", 2, 75, .mult, .manual("3 acumulaciones sobre el mismo enemigo"), "Megalito"),
        r("Cortante de viento", "v", 2, 150, .mult, .manual("el enemigo ya ha sido golpeado"), "Bumerán"),
        r("Despedazar", "v", 2, 80, .mult, .siempre, "Despedazar de tormenta"),
    ]

    private static let nigromante: [ReglaMejora] = [
        r("Andanada de sangre", "b", 1, 50, .mult, .manual("consumes 2 acumulaciones de arrollamiento"), "Arrollamiento"),
        r("Cercenar", "a", 0, 10, .mult, .siempre, "Daño"),
        r("Cercenar", "b", 0, 7, .mult, .info("+7 % por acumulación de Ferocidad"), "Ferocidad"),
        r("Descomponer", "b", 1, 50, .mult, .siempre, "Daño"),
        r("Ejército de muertos", "v", 0, 30, .mult, .manual("daño de invocaciones mientras dura el ejército"), "Inflexible, base", potencia: true),
        r("Ejército de muertos", "v", 2, 300, .mult, .manual("acumulaciones al máximo"), "Pila de cuerpos"),
        r("Ejército de muertos", "a", 0, 2, .mult, .info("+2 % por esbirro"), "Daño"),
        r("Espíritu de hueso", "a", 1, 3, .mult, .info("+3 % según la esencia consumida"), "Habilidad principal"),
        r("Espíritu de hueso", "b", 1, 30, .mult, .manual("acumulado al máximo"), "Daño"),
        r("Explosión de cadáveres", "v", 0, 75, .mult, .siempre, "Tamaño y daño"),
        r("Guerrero esqueleto", "a", 0, 25, .mult, .manual("los has comandado en los últimos 10 s"), "Daño"),
        r("Gólem", "a", 0, 30, .mult, .vulnerable, "Daño"),
        r("Lanza de hueso", "a", 0, 40, .mult, .manual("primer enemigo golpeado"), "Primer golpe"),
        r("Lanza de hueso", "b", 1, 40, .critico, .manual("8 acumulaciones de Resolución"), "Resolución"),
        r("Lanza de sangre", "v", 0, 50, .mult, .info("+50 % por enemigo atravesado"), "Sangre"),
        r("Lanza de sangre", "v", 0, 50, .mult, .manual("primer enemigo golpeado"), "Primer golpe"),
        r("Mago esqueleto", "v", 0, 3, .mult, .info("+3 % por punto de esencia consumido"), "Singularidad"),
        r("Mago esqueleto", "a", 0, 15, .mult, .siempre, "Daño por duración"),
        r("Mago esqueleto", "b", 1, 30, .mult, .manual("enemigo con control de masas"), "Control de masas"),
        r("Ola de sangre", "a", 1, 20, .mult, .manual("tienes fortificación"), "Daño"),
        r("Peste", "a", 1, 40, .mult, .manual("daño de la zona ultrajada"), "Daño de área"),
        r("Peste", "b", 1, 30, .mult, .manual("enemigo con control de masas"), "Control de masas"),
        r("Cosechar", "a", 1, 10, .probCritico, .siempre, "Crítico"),
        r("Decrepitud", "a", 0, 5, .probCritico, .manual("enemigo afectado por Decrepitud"), "Crítico", potencia: true),
        r("Mago esqueleto", "a", 1, 5, .probCritico, .manual("enemigo dañado por tus magos esqueletos"), "Crítico", potencia: true),
        r("Tormenta de hueso", "v", 1, 15, .probCritico, .manual("Tormenta de hueso activa"), "Crítico, base", potencia: true),
        r("Zarcillos cadavéricos", "a", 0, 5, .probCritico, .manual("enemigo dañado por Zarcillos en los últimos 6 s"), "Crítico", potencia: true),
        r("Andanada de sangre", "a", 1, 25, .mult, .manual("estás saludable"), "Aumento de daño"),
        r("Bruma de sangre", "a", 1, 5, .probCritico, .manual("acaba de terminar Bruma de sangre"), "Golpe crítico"),
        r("Hemorragia", "b", 1, 20, .velAtaque, .siempre, "Velocidad de lanzamiento"),
        r("Lanza de hueso", "b", 0, 10, .probCritico, .siempre, "Golpe crítico"),
        r("Peste", "v", 2, 75, .mult, .manual("contra un jefe"), "Oscuridad perforante"),
    ]

    private static let paladin: [ReglaMejora] = [
        r("Ahínco", "v", 1, 70, .mult, .manual("has perdido vida en los últimos 6 s"), "Muerte o gloria"),
        r("Ahínco", "v", 1, 20, .probCritico, .manual("has perdido vida en los últimos 6 s"), "Muerte o gloria, crítico"),
        r("Ahínco", "v", 2, 25, .mult, .manual("el enemigo está debilitado"), "Perversos"),
        r("Aura de Luz sagrada", "b", 0, 40, .mult, .manual("enemigo afectado por Sentencia y daño del aura"), "Sentencia", potencia: true),
        r("Aura de fanatismo", "v", 0, 6, .critico, .siempre, "Venganza", potencia: true),
        r("Aura desafiante", "v", 0, 10, .mult, .manual("has ganado Resolución en los últimos 4 s"), "Poderío", potencia: true),
        r("Avanzar", "v", 0, 25, .mult, .info("+25 % por acumulación de Fervor"), "Vanguardia"),
        r("Blandir", "a", 0, 20, .mult, .siempre, "Daño"),
        r("Carga con escudo", "a", 1, 30, .mult, .manual("al máximo de acumulaciones"), "Daño"),
        r("Consagración", "v", 0, 7, .mult, .manual("estás dentro de Consagración"), "Consagrada", potencia: true),
        r("Cénit", "v", 1, 50, .critico, .siempre, "Empíreo"),
        r("Enfrentamiento", "v", 1, 128, .mult, .manual("16 acumulaciones de Resolución"), "Resolución"),
        r("Enfrentamiento", "a", 0, 20, .mult, .siempre, "Daño"),
        r("Escudo bendito", "v", 0, 40, .mult, .manual("lanzamiento potenciado por Sentencia"), "Justicia"),
        r("Estrella caída", "b", 0, 20, .mult, .manual("relanzada en menos de 15 s"), "Relanzamiento"),
        r("Fortaleza", "b", 1, 2, .mult, .info("+2 % por acumulación de Resolución dentro de la Fortaleza"), "Resolución", potencia: true),
        r("Lanza de los cielos", "a", 0, 40, .mult, .manual("enemigo afectado por Sentencia"), "Sentencia"),
        r("Lanza divina", "v", 2, 10, .critico, .siempre, "Justa fanática"),
        r("Lanza divina", "b", 1, 15, .mult, .noVulnerable, "Daño"),
        r("Lanza divina", "b", 1, 30, .mult, .vulnerable, "Daño contra vulnerables"),
        r("Martillo bendito", "a", 0, 25, .mult, .manual("5 golpes acumulados"), "Daño"),
        r("Ahínco", "b", 1, 6, .probCritico, .siempre, "Crítico"),
        r("Ahínco", "b", 1, 6, .probCritico, .manual("el enemigo está debilitado"), "Crítico contra debilitados"),
        r("Cénit", "b", 0, 5, .probCritico, .manual("has lanzado Cénit hace poco"), "Crítico", potencia: true),
        r("Avanzar", "a", 1, 5, .probCritico, .manual("has usado Avanzar en los últimos 8 s"), "Crítico", potencia: true),
        r("Avanzar", "b", 1, 100, .mult, .siempre, "Sin trabas"),
        r("Furia celeste", "a", 0, 30, .mult, .manual("habilidad de judicator contra enemigos alcanzados"), "Judicator", potencia: true),
        r("Golpe de escudo", "b", 0, 100, .mult, .manual("objetivo principal"), "Objetivo principal"),
        r("Lanza divina", "a", 0, 30, .mult, .manual("golpes seguidos al mismo enemigo, al máximo"), "Golpes seguidos"),
        r("Reunir", "a", 0, 5, .probCritico, .manual("Reunir activo"), "Crítico", potencia: true),
        r("Árbitro justiciero", "v", 0, 200, .mult, .manual("calculas los golpes de ala"), "Serafín"),
        r("Saeta sagrada", "b", 0, 20, .mult, .siempre, "Aumento de daño"),
    ]

    private static let picaro: [ReglaMejora] = [
        r("Aluvión", "v", 1, 75, .mult, .siempre, "Transportador"),
        r("Aluvión", "v", 2, 75, .mult, .manual("acumulaciones al máximo"), "Vehemencia"),
        r("Aluvión", "b", 1, 45, .mult, .manual("bonus al máximo"), "Daño"),
        r("Clon tenebroso", "v", 0, 25, .mult, .siempre, "Daño del clon"),
        r("Disparo penetrante", "a", 1, 25, .mult, .manual("primer enemigo perforado"), "Daño"),
        r("Disparo penetrante", "b", 0, 20, .mult, .vulnerable, "Vulnerables"),
        r("Disparo penetrante", "b", 1, 4, .mult, .info("+4 % por acumulación de Ferocidad"), "Ferocidad"),
        r("Fuego rápido", "b", 1, 4, .mult, .info("+4 % por acumulación de Ferocidad"), "Ferocidad"),
        r("Granada de humo", "a", 0, 25, .mult, .siempre, "Daño"),
        r("Hojas retorcidas", "a", 1, 20, .mult, .manual("daño de retorno"), "Retorno"),
        r("Hojas retorcidas", "b", 0, 20, .mult, .manual("enemigo con control de masas o debilitado"), "Control"),
        r("Lluvia de flechas", "a", 0, 20, .mult, .siempre, "Daño doble"),
        r("Lluvia de flechas", "b", 1, 4, .mult, .info("+4 % por acumulación de Ferocidad"), "Ferocidad"),
        r("Paso de las sombras", "v", 0, 75, .mult, .manual("acumulaciones al máximo"), "Vista invisible"),
        r("Ráfaga", "v", 2, 75, .mult, .manual("acumulaciones al máximo"), "Sucesión"),
        r("Ráfaga", "a", 0, 20, .mult, .manual("enemigo vulnerable o debilitado"), "Vulnerable o debilitado"),
        r("Ráfaga", "b", 0, 20, .mult, .manual("consumes arrollamiento"), "Arrollamiento"),
        r("Trampa de veneno", "v", 0, 40, .mult, .siempre, "Contaminación"),
        r("Trampa mortal", "v", 1, 50, .mult, .manual("consumes 4 acumulaciones de arrollamiento"), "Muerte súbita"),
        r("Trampa mortal", "b", 0, 20, .mult, .manual("tienes Resolución"), "Resolución"),
        r("Abrojos", "b", 1, 3, .probCritico, .manual("enemigo dentro de Abrojos"), "Crítico", potencia: true),
        r("Abrojos", "b", 1, 3, .probCritico, .manual("enemigo vulnerable dentro de Abrojos"), "Crítico contra vulnerables", potencia: true),
        r("Buscacorazones", "a", 0, 5, .probCritico, .manual("5 golpes al mismo enemigo"), "Crítico"),
        r("Embozo oscuro", "a", 0, 5, .probCritico, .manual("tienes alguna sombra de Embozo oscuro"), "Crítico", potencia: true),
        r("Fuego rápido", "a", 0, 5, .probCritico, .siempre, "Crítico"),
        r("Ocultación", "v", 0, 10, .probCritico, .manual("acabas de salir de Ocultación"), "Crítico, base", potencia: true),
        r("Traslación eviscerante", "v", 0, 75, .mult, .manual("has atravesado a un enemigo"), "Potenciada"),
        r("Buscacorazones", "v", 2, 40, .mult, .manual("acumulaciones al máximo"), "Flecha devoradora"),
    ]

    private static let hechicero: [ReglaMejora] = [
        r("Arco eléctrico", "v", 1, 150, .mult, .manual("a la distancia máxima"), "Alcance ineludible"),
        r("Arco eléctrico", "v", 2, 100, .mult, .manual("enemigo congelado"), "Paliza helada"),
        r("Arco eléctrico", "a", 1, 50, .mult, .manual("enemigo con control de masas"), "Control de masas"),
        r("Bola de fuego", "v", 0, 75, .mult, .siempre, "Destrucción instantánea"),
        r("Bola de fuego", "a", 1, 30, .critico, .siempre, "Crítico"),
        r("Bola de fuego", "b", 1, 40, .mult, .siempre, "Daño"),
        r("Bola de rayos", "b", 1, 30, .mult, .manual("alcanza a 3 enemigos o menos"), "Daño"),
        r("Cadena de rayos", "v", 1, 100, .mult, .manual("enemigo congelado"), "Cadena de frío"),
        r("Cadena de rayos", "v", 2, 180, .mult, .manual("rebotes al máximo"), "Flujo de poder"),
        r("Cadena de rayos", "a", 1, 100, .mult, .manual("primer enemigo golpeado"), "Primer golpe"),
        r("Chispa", "v", 1, 50, .mult, .siempre, "Explosión eléctrica"),
        r("Chispa", "v", 2, 25, .critico, .siempre, "Fuegos artificiales"),
        r("Corrientes inestables", "b", 1, 20, .mult, .manual("habilidad de electrocución con Corrientes activa"), "Daño", potencia: true),
        r("Descarga de energía", "a", 0, 15, .mult, .manual("enemigo cercano"), "Daño"),
        r("Descarga de fuego", "a", 0, 50, .mult, .manual("daño de quemadura"), "Quemadura"),
        r("Esquirlas de hielo", "a", 0, 20, .mult, .manual("tras perforar una vez"), "Perforación"),
        r("Esquirlas de hielo", "b", 1, 10, .mult, .info("+10 % por cada golpe del mismo lanzamiento"), "Daño del ataque"),
        r("Incinerar", "a", 0, 25, .mult, .manual("estás en estado saludable"), "Saludable"),
        r("Lanza de rayos", "b", 0, 100, .mult, .manual("primer enemigo dañado"), "Daño"),
        r("Meteorito", "a", 0, 2, .mult, .info("+2 % por punto de maná extra gastado"), "Recursos"),
        r("Meteorito", "b", 0, 50, .mult, .siempre, "Tamaño y daño"),
        r("Muro de fuego", "a", 0, 75, .mult, .siempre, "Daño"),
        r("Orbe congelado", "a", 1, 100, .mult, .manual("daño de hipotermia"), "Daño en el tiempo"),
        r("Orbe congelado", "b", 0, 30, .mult, .manual("daño de explosión"), "Explosión"),
        r("Ventisca", "a", 1, 30, .mult, .manual("enemigo con control de masas"), "Control de masas"),
        r("Ventisca", "b", 0, 3, .mult, .info("+3 % por cada Ventisca activa"), "Ventiscas activas"),
        r("Averno", "v", 0, 100, .mult, .siempre, "Daño"),
        r("Averno", "b", 1, 20, .critico, .siempre, "Daño crítico"),
        r("Cadena de rayos", "b", 1, 5, .probCritico, .siempre, "Crítico"),
        r("Chispa", "b", 1, 10, .probCritico, .siempre, "Crítico"),
        r("Esquirlas de hielo", "v", 0, 50, .mult, .siempre, "Perforación mejorada"),
        r("Lanza de rayos", "b", 1, 10, .probCritico, .siempre, "Crítico"),
        r("Averno", "a", 0, 20, .mult, .siempre, "Aumento de daño"),
        r("Cadena de rayos", "b", 0, 25, .mult, .manual("bonus al máximo"), "Daño creciente"),
        r("Esquirlas de hielo", "v", 2, 10, .mult, .info("+10 % más por cada esquirla"), "Pincho glacial"),
    ]

    private static let espiritista: [ReglaMejora] = [
        r("Aguijón", "v", 0, 50, .mult, .manual("enemigo envenenado"), "Punzada poderosa"),
        r("Alas afiladas", "a", 0, 30, .mult, .manual("acumulaciones al máximo"), "Daño"),
        r("Arpar", "v", 2, 100, .mult, .manual("golpea a un solo objetivo"), "Garra retentora"),
        r("Ascender", "b", 0, 75, .mult, .siempre, "Daño"),
        r("Contraataque", "b", 0, 30, .mult, .siempre, "Daño"),
        r("El Cazador", "v", 2, 20, .mult, .info("+20 % por punto de Ferocidad consumido"), "Despedazador"),
        r("El Devorador", "v", 0, 50, .mult, .manual("daño de veneno a enemigos con pegotes"), "Escupitajo putrefacto"),
        r("Estragador", "v", 0, 100, .mult, .noElite, "Matanza"),
        r("Estragador", "v", 0, 300, .mult, .elite, "Matanza contra élites"),
        r("Garra rauda", "v", 1, 50, .mult, .info("+50 % por carga consumida"), "Garra colosal"),
        r("Garra rauda", "b", 0, 60, .mult, .manual("esquivaste en los últimos 5 s"), "Daño"),
        r("Mano aplastante", "a", 1, 25, .mult, .manual("bloqueos acumulados al máximo"), "Bloqueo"),
        r("Parterrocas", "a", 0, 20, .mult, .manual("enemigo ralentizado o derribado"), "Control de masas"),
        r("Salva de cálamos", "v", 1, 100, .critico, .siempre, "Orden plumífera"),
        r("Toque de la muerte", "a", 0, 20, .mult, .manual("el enemigo está debilitado"), "Debilitado"),
        r("Trizar", "v", 0, 50, .mult, .manual("tercer ataque"), "Destruir y trizar"),
        r("Trizar", "a", 1, 30, .mult, .manual("acumulaciones al máximo"), "Daño imparable"),
        r("Vórtice", "b", 0, 50, .mult, .siempre, "Daño"),
        r("Aguijón", "a", 0, 25, .mult, .manual("impacto inicial"), "Impacto inicial"),
        r("Aguijón", "b", 1, 20, .mult, .manual("el enemigo está debilitado"), "Debilitados"),
        r("Alas afiladas", "v", 0, 20, .mult, .info("+20 % por cada Tormenta de espíritus activa"), "Tormentas"),
        r("Arpar", "b", 1, 5, .mult, .info("+5 % al impacto inicial por Ferocidad"), "Ferocidad"),
        r("El Buscador", "v", 2, 250, .mult, .siempre, "Daño"),
        r("El Protector", "a", 1, 30, .mult, .siempre, "Daño"),
        r("Garra rauda", "v", 0, 30, .mult, .siempre, "Daño"),
        r("Perforatrueno", "a", 0, 50, .mult, .manual("enemigo con chispas"), "Chispas"),
        r("Pisotón conmocionante", "v", 1, 500, .mult, .manual("enemigo imparable o jefe"), "Imparables y jefes"),
        r("Pisotón conmocionante", "b", 1, 100, .mult, .siempre, "Daño"),
        r("Puño marchitador", "v", 1, 600, .mult, .manual("daño de veneno del tercer ataque"), "Tercer ataque"),
        r("Salva de cálamos", "b", 1, 20, .mult, .manual("has esquivado en los últimos 5 s"), "Tras evadir"),
        r("Trizar", "v", 1, 20, .mult, .manual("tercer ataque lanzado por el primero o segundo"), "Desenfreno"),
        r("Vórtice", "v", 0, 200, .mult, .siempre, "Vórtice mayor"),
        r("Estragador", "b", 1, 20, .mult, .siempre, "Aumento de daño"),
        r("Garra rauda", "a", 0, 100, .mult, .manual("bonus al máximo sobre el enemigo"), "Aumento de daño"),
        r("Mano aplastante", "b", 1, 50, .mult, .siempre, "Más coste y daño"),
        r("Resarcimiento", "a", 1, 50, .mult, .manual("bonus al máximo"), "Aumento de daño"),
        r("Salva de cálamos", "a", 1, 20, .mult, .vulnerable, "Daño a vulnerables"),
    ]

    private static let brujo: [ReglaMejora] = [
        r("Agarre de tirano", "a", 1, 100, .mult, .manual("enemigo imparable"), "Daño imparable"),
        r("Aguijón daemónico", "a", 0, 50, .mult, .manual("en los 3 s tras el primer golpe"), "Daño"),
        r("Aliento infernal", "v", 0, 20, .mult, .info("la explosión sube 20 % por golpe"), "Muerte explosiva"),
        r("Aliento infernal", "a", 1, 25, .mult, .manual("acumulaciones al máximo"), "Daño imparable"),
        r("Aliento infernal", "b", 0, 2000, .mult, .manual("primer golpe a cada enemigo"), "Impacto pesado"),
        r("Aliento infernal", "b", 1, 140, .mult, .siempre, "Daño intenso"),
        r("Apocalipsis", "a", 0, 80, .mult, .manual("12 acumulaciones de Apocalipsis"), "Superviviente"),
        r("Apocalipsis", "b", 1, 25, .mult, .manual("enemigos en el epicentro"), "Epicentro"),
        r("Bomba fundida", "a", 0, 30, .mult, .manual("enemigos en el centro"), "Área"),
        r("Bomba fundida", "b", 1, 36, .mult, .manual("a la distancia máxima"), "A distancia"),
        r("Cadenas umbrías", "a", 0, 20, .mult, .manual("primera captura o enemigo embrujado"), "Captura"),
        r("Cadenas umbrías", "b", 1, 50, .mult, .siempre, "Arpón pesado"),
        r("Centinela profano", "a", 0, 30, .mult, .manual("golpea a un solo objetivo"), "Objetivo único"),
        r("Centinela profano", "b", 0, 25, .mult, .siempre, "Explosión reducida"),
        r("Comandar a los caídos", "a", 0, 20, .mult, .manual("20 demonios activos"), "Por demonio"),
        r("Comandar a los caídos", "b", 0, 30, .mult, .manual("demonios con tiempo al máximo"), "De por vida"),
        r("Desenfreno", "a", 1, 20, .mult, .manual("has matado con él hace poco"), "Racha letal"),
        r("Fatalidad", "b", 1, 2, .mult, .info("+2 % por segundo embrujado, hasta 200 %"), "Daño"),
        r("Fractura infernal", "b", 1, 160, .mult, .manual("tras 4 habilidades básicas"), "Incremento"),
        r("Garras pavorosas", "v", 0, 30, .mult, .info("cada garra hace 30 % más que la anterior"), "Pavor torrencial"),
        r("Garras pavorosas", "a", 0, 100, .mult, .manual("cargado al máximo"), "Daño"),
        r("Garras pavorosas", "b", 0, 50, .mult, .manual("primer golpe de garra o en sigilo"), "Emboscada"),
        r("Grito llameante", "a", 0, 30, .mult, .manual("golpeas a 10 enemigos"), "Daño"),
        r("Grito llameante", "b", 0, 30, .mult, .manual("bonus de movimiento al máximo"), "Presteza"),
        r("Maligno de Abadón", "v", 0, 5, .mult, .info("+5 % por golpe tras el quinto"), "Enfurecimiento"),
        r("Maligno de Abadón", "a", 0, 30, .mult, .manual("habilidad de demonio inferior con 1 Maligno activo"), "Demonio inferior", potencia: true),
        r("Maligno de Abadón", "a", 1, 60, .mult, .manual("30 enemigos cercanos"), "Multitud"),
        r("Maligno de Abadón", "b", 1, 25, .mult, .elite, "Élite"),
        r("Muro de agonía", "b", 0, 2, .mult, .info("+2 % por punto de Dominio"), "Daño"),
        r("Sigilo de invocación", "a", 0, 25, .mult, .manual("habilidad de demonio inferior contra enemigos en el sigilo"), "Daño", potencia: true),
        r("Sigilo de invocación", "b", 0, 25, .mult, .siempre, "Invocaciones"),
        r("Bombardeo", "b", 0, 30, .mult, .manual("golpea a un solo enemigo"), "Objetivo único"),
        r("Enjambre terrorífico", "a", 0, 40, .mult, .manual("habilidad de archidemonio contra enemigos alcanzados"), "Archidemonios", potencia: true),
    ]

    static func reglas(_ clase: Clase) -> [ReglaMejora] {
        switch clase {
        case .barbaro: return barbaro
        case .druida: return druida
        case .nigromante: return nigromante
        case .paladin: return paladin
        case .picaro: return picaro
        case .hechicero: return hechicero
        case .espiritista: return espiritista
        case .brujo: return brujo
        }
    }
}

extension Datos {
    /// Mejoras que tienes elegidas en el árbol y que afectan a la habilidad que se está calculando.
    var mejorasElegidas: [ReglaMejora] {
        let calculada = Lector.normaliza(habilidadParaCalculo.nombre)
        return MejorasDano.reglas(clase).filter { r in
            guard let h = dano.misHabilidades?[r.habilidad] else { return false }
            if r.potencia {
                guard h.usa else { return false }
            } else {
                guard h.usa || h.puntos > 0, calculada.contains(Lector.normaliza(r.habilidad)) else { return false }
            }
            switch r.grupo {
            case "v": return h.variante == r.indice
            case "a": return h.modA == r.indice
            case "b": return h.modB == r.indice
            default: return (h.modC ?? 0) == r.indice
            }
        }
    }

    func efectosMejorasArbol() -> EfectoGlifoDano {
        var e = EfectoGlifoDano()
        let d = danoParaEfectos
        for r in mejorasElegidas {
            let ok: Bool
            var informativa = false
            let motivo: String
            switch r.cond {
            case .siempre:
                ok = true
                motivo = "mejora elegida en el árbol"
            case .vulnerable:
                ok = d.vulnerable
                motivo = ok ? "el enemigo está vulnerable" : "«El enemigo está vulnerable» está desactivado"
            case .noVulnerable:
                if d.vulnerable { continue }
                ok = true
                motivo = "sin vulnerabilidad"
            case .elite:
                ok = d.aplican.contains(.elite)
                motivo = ok ? "daño contra élites activado" : "activa «Daño contra élites» en «Qué bonus cuentan»"
            case .noElite:
                if d.aplican.contains(.elite) { continue }
                ok = true
                motivo = "sin daño contra élites"
            case .arrollamiento:
                ok = d.sinArrollamiento != true
                motivo = ok ? "con cargas de arrollamiento" : "marca «Tengo cargas de arrollamiento»"
            case .vesania:
                ok = d.vesaniaCombate == true
                motivo = ok ? "con vesania" : "marca «Tengo vesania activa en combate»"
            case .manual(let texto):
                ok = d.legendariosCumplidos?.contains(r.clave) == true
                motivo = ok ? "marcado en «En combate»: \(texto)" : "márcalo en Daño → En combate si: \(texto)"
            case .info(let texto):
                ok = false
                informativa = true
                motivo = "no se calcula: \(texto)"
            }
            let texto: String
            switch r.tipo {
            case .mult: texto = informativa ? "mejora de daño" : "+\(formato(r.valor))%[x]"
            case .probCritico: texto = "+\(formato(r.valor)) % de probabilidad de crítico"
            case .critico: texto = "+\(formato(r.valor))%[x] de daño crítico"
            case .velAtaque: texto = "+\(formato(r.valor)) % de velocidad de ataque"
            }
            e.lineas.append(LineaGlifoDano(glifo: "\(r.habilidad) · \(r.nombre)", texto: texto,
                                           simbolo: informativa ? "≡" : (ok ? "✓" : "✗"), motivo: motivo))
            guard ok else { continue }
            switch r.tipo {
            case .mult: e.mult.append(r.valor)
            case .probCritico: e.probCritico += r.valor
            case .critico: e.factorCritico *= 1 + r.valor / 100
            case .velAtaque: e.velAtaque += r.valor
            }
        }
        return e
    }

    /// Casillas de las mejoras que hay que marcar a mano.
    var mejorasConCondicion: [(clave: String, titulo: String)] {
        var res: [(clave: String, titulo: String)] = []
        for r in mejorasElegidas {
            guard case .manual(let texto) = r.cond, !res.contains(where: { $0.clave == r.clave }) else { continue }
            res.append((r.clave, "\(r.habilidad): \(texto)"))
        }
        return res
    }
}
