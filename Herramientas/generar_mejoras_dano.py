# Genera Sources/MejorasDano.swift
# clase|habilidad|hueco|valor|tipo|condición|nombre corto
# tipo: m=[x] · p=prob. crítico · c=[x] crítico · s=vel. ataque · i=informativa
# condición: vacía · V=vulnerable · NV=no vulnerable · E=élite · NE=no élite · A=arrollamiento · S=vesania · otro texto=casilla manual
# «*» delante de la habilidad: mejora que te potencia aunque calcules otra habilidad (tiene que estar en la barra)
import io
T = {}
T['barbaro'] = '''
Acometida|v2|5|p||Vesania
Acometida|a0|75|m||Ensarte
Ataque doble|v2|2|i|+2 % por enemigo golpeado, sin tope indicado|Aumento de daño
Ataque tectónico|v0|75|m|lanzado cerca, con el bonus completo|Supresión
Ataque tectónico|a1|30|m||Aumento de daño
Ataque tectónico|b1|20|m|A|Arrollamiento
Hender|v2|20|m|V|Vulnerabilidad
Hender|a0|40|m||Sacudida
Hender|b1|25|m|el enemigo está en movimiento|Enemigos en movimiento
Martillo de los Ancestros|v2|20|m|A|Arrollamiento
Martillo de los Ancestros|a1|20|p|200 de furia máxima|Golpe crítico
Martillo de los Ancestros|b0|20|m||Tamaño y daño
Torbellino|v2|20|m|20 acumulaciones de carga|Enrollamiento
Torbellino|a1|25|m||Canalización
Torbellino|b0|40|m||Daño de coste
*Grito desafiante|a0|20|m|el enemigo está en llamas|Iracundo
Pisotón|v2|20|m||Bonus de daño
Pisotón|a0|20|m|el enemigo está en llamas|Brecha
Carga|v2|20|m|empujas a 4 enemigos o más|Enemigos empujados
Carga|b0|22|m|a la distancia máxima|Daño a distancia
*Grito de guerra|a0|3|m|10 enemigos amedrentados|El grito
Patada|a1|20|m|te has estado moviendo, al máximo|Aumento de daño
Salto ofensivo|v2|20|m||Bonus de daño
Golpe mortal|v0|75|m|golpeaste a 3 enemigos antes, sin matar|Secuencial
Lanzamiento poderoso|v2|20|m|A|Arrollamiento
Ruptura|b0|25|m|golpeas a un solo enemigo|Bonus de daño
Cólera de berserker|b1|0|i|duplica el bonus base de vesania; márcalo a mano si quieres|Vesania
*Llamada a los Ancestros|v2|15|m|con los 3 Ancestros invocados|Daño
*Llamada a los Ancestros|v2|15|s|con los 3 Ancestros invocados|Velocidad de ataque
Vorágine de hierro|v1|75|m||Técnica oculta
Vorágine de hierro|v2|0|i|el efecto depende del arma|Efecto adicional
'''
T['druida'] = '''
Aguja de tierra|c0|5|m||Humano
Alud|c0|5|m||Humano
Armadura de ciclón|b0|5|m||Versátil
Atropellar|c0|5|m||Forma
Cataclismo|c0|5|m||Forma
Cortante de viento|c0|5|m||Forma
Cuervos|b0|5|m||Forma
Desgarrar|c1|5|m||Forma
Despedazar|c0|5|m||Forma
Enredadera venenosa|b0|5|m||Forma
Estallido de piedras|c0|5|m||Forma
Golpe de tormenta|c0|5|m||Forma
Huracán|b0|5|m||Forma
Lobos|b0|5|m||Forma
Peñasco|c0|5|m||Forma
Pulverizar|c0|5|m||Forma
Rabia|c1|5|m||Forma
Tormenta de rayos|c0|5|m||Forma
Tornado|c0|5|m||Forma
Vapulear|c0|5|m||Forma
Cataclismo|v1|200|m||Remolinos del terror
Cuervos|a1|300|m|calculas el daño activo|Daño activo
Golpe de tormenta|v2|150|m|propagación al mismo objetivo|Focalizado
Huracán|v0|30|i|+30 % por segundo que dure|Rápido
Huracán|v2|100|m||Derecho
*Ira de oso pardo|v0|35|m|habilidad de tierra o tormenta lanzada como oso|De la naturaleza
*Ira de oso pardo|v2|200|m|Ira de oso pardo al máximo|Acorralada
Lacerar|v1|50|m||Templanza
Lacerar|a0|5|i|+5 % acumulativo por golpe al mismo enemigo|Daño al objetivo
Lacerar|b1|200|m|acumulaciones al máximo|Daño a varios
Lacerar|c0|10|m||Hombre lobo
Lobos|v1|50|m||Manada de hombres lobo
Lobos|a0|100|m|durante los 15 s tras la activa|Daño
Peñasco|v0|300|m|primer enemigo golpeado|Aplastante
Pulverizar|a1|10|m||Bonus de daño
Pulverizar|a1|20|m|consumes 2 acumulaciones de arrollamiento|Bonus con arrollamiento
Pulverizar|b0|20|m|entre los 5 primeros golpeados|Daño inicial
Pulverizar|b0|40|m|S|Daño inicial con vesania
Rabia|v1|1500|m||Superinfección
Tormenta de rayos|v1|50|i|+50 % por cada relámpago combinado|Omnirrayo
Tormenta de rayos|a0|10|m|NV|Daño
Tormenta de rayos|a0|35|m|V|Daño contra vulnerables
Tornado|v0|35|i|+35 % por segundo que dure|Arreciante
Tornado|v0|50|p|el tornado lleva más de 3 s|Arreciante, crítico
Vapulear|v1|250|m||Imprudente
'''
T['nigromante'] = '''
Andanada de sangre|b1|50|m|consumes 2 acumulaciones de arrollamiento|Arrollamiento
Cercenar|a0|10|m||Daño
Cercenar|b0|7|i|+7 % por acumulación de Ferocidad|Ferocidad
Descomponer|b1|50|m||Daño
*Ejército de muertos|v0|50|m|daño de invocaciones mientras dura el ejército|Inflexible
Ejército de muertos|v2|300|m|acumulaciones al máximo|Pila de cuerpos
Ejército de muertos|a0|2|i|+2 % por esbirro|Daño
Espíritu de hueso|a1|3|i|+3 % según la esencia consumida|Habilidad principal
Espíritu de hueso|b1|30|m|acumulado al máximo|Daño
Explosión de cadáveres|v0|50|m||Tamaño y daño
Guerrero esqueleto|a0|25|m|los has comandado en los últimos 10 s|Daño
Gólem|a0|30|m|V|Daño
Lanza de hueso|a0|40|m|primer enemigo golpeado|Primer golpe
Lanza de hueso|b0|50|m|has perforado a 5 enemigos|Perforación
Lanza de hueso|b1|40|c|8 acumulaciones de Resolución|Resolución
Lanza de sangre|v0|45|i|+45 % por enemigo atravesado|Sangre
Mago esqueleto|v0|3|i|+3 % por punto de esencia consumido|Singularidad
Mago esqueleto|a0|15|m||Daño por duración
Mago esqueleto|b1|30|m|enemigo con control de masas|Control de masas
Ola de sangre|a1|30|m|tienes fortificación|Daño
Peste|a1|40|m|daño de la zona ultrajada|Daño de área
Peste|b1|30|m|enemigo con control de masas|Control de masas
'''
T['paladin'] = '''
Ahínco|v1|60|m|has perdido vida en los últimos 6 s|Muerte o gloria
Ahínco|v1|20|p|has perdido vida en los últimos 6 s|Muerte o gloria, crítico
Ahínco|v2|25|m|el enemigo está debilitado|Perversos
*Aura de Luz sagrada|b0|40|m|enemigo afectado por Sentencia y daño del aura|Sentencia
*Aura de fanatismo|v0|6|c||Venganza
*Aura desafiante|v0|10|m|has ganado Resolución en los últimos 4 s|Poderío
Avanzar|v0|25|i|+25 % por acumulación de Fervor|Vanguardia
Blandir|a0|20|m||Daño
Carga con escudo|a1|30|m|al máximo de acumulaciones|Daño
*Consagración|v0|7|m|estás dentro de Consagración|Consagrada
Cénit|v1|25|c||Empíreo
Enfrentamiento|v1|8|i|+8 % por acumulación de Resolución|Resolución
Enfrentamiento|a0|20|m||Daño
Escudo bendito|v0|40|m|lanzamiento potenciado por Sentencia|Justicia
Estrella caída|b0|20|m|relanzada en menos de 15 s|Relanzamiento
*Fortaleza|b1|4|i|+4 % por acumulación de Resolución dentro de la Fortaleza|Resolución
Lanza de los cielos|a0|40|m|enemigo afectado por Sentencia|Sentencia
Lanza divina|v2|10|c||Justa fanática
Lanza divina|b1|15|m|NV|Daño
Lanza divina|b1|30|m|V|Daño contra vulnerables
Martillo bendito|a0|25|m|5 golpes acumulados|Daño
'''
T['picaro'] = '''
Aluvión|v1|75|m||Transportador
Aluvión|v2|75|m|acumulaciones al máximo|Vehemencia
Aluvión|b1|45|m|bonus al máximo|Daño
Clon tenebroso|v0|25|m||Daño del clon
Disparo penetrante|a1|25|m|primer enemigo perforado|Daño
Disparo penetrante|b0|20|m|V|Vulnerables
Disparo penetrante|b1|7|i|+7 % por acumulación de Ferocidad|Ferocidad
Fuego rápido|b1|7|i|+7 % por acumulación de Ferocidad|Ferocidad
Granada de humo|a0|25|m||Daño
Hojas retorcidas|a1|20|m|daño de retorno|Retorno
Hojas retorcidas|b0|20|m|enemigo con control de masas o debilitado|Control
Lluvia de flechas|a0|20|m||Daño doble
Lluvia de flechas|b1|10|i|+10 % por acumulación de Ferocidad|Ferocidad
Paso de las sombras|v0|75|m|acumulaciones al máximo|Vista invisible
Ráfaga|v2|75|m|acumulaciones al máximo|Sucesión
Ráfaga|a0|20|m|enemigo vulnerable o debilitado|Vulnerable o debilitado
Ráfaga|b0|20|m|consumes arrollamiento|Arrollamiento
Trampa de veneno|v0|40|m||Contaminación
Trampa mortal|v1|50|m|consumes 4 acumulaciones de arrollamiento|Muerte súbita
Trampa mortal|b0|20|m|tienes Resolución|Resolución
'''
T['hechicero'] = '''
Arco eléctrico|v1|150|m|a la distancia máxima|Alcance ineludible
Arco eléctrico|v2|100|m|enemigo congelado|Paliza helada
Arco eléctrico|a1|50|m|enemigo con control de masas|Control de masas
Bola de fuego|v0|75|m||Destrucción instantánea
Bola de fuego|a1|30|c||Crítico
Bola de fuego|b1|40|m||Daño
Bola de rayos|b1|30|m|alcanza a 3 enemigos o menos|Daño
Cadena de rayos|v1|100|m|enemigo congelado|Cadena de frío
Cadena de rayos|v2|180|m|rebotes al máximo|Flujo de poder
Cadena de rayos|a1|100|m|primer enemigo golpeado|Primer golpe
Chispa|v1|50|m||Explosión eléctrica
Chispa|v2|25|c||Fuegos artificiales
*Corrientes inestables|b1|20|m|habilidad de electrocución con Corrientes activa|Daño
Descarga de energía|a0|15|m|enemigo cercano|Daño
Descarga de fuego|a0|50|m|daño de quemadura|Quemadura
Esquirlas de hielo|a0|20|m|tras perforar una vez|Perforación
Esquirlas de hielo|b1|10|i|+10 % por cada golpe del mismo lanzamiento|Daño del ataque
Incinerar|a0|25|m|estás en estado saludable|Saludable
Lanza de rayos|b0|100|m|primer enemigo dañado|Daño
Meteorito|a0|2|i|+2 % por punto de maná extra gastado|Recursos
Meteorito|b0|50|m||Tamaño y daño
Muro de fuego|a0|75|m||Daño
Orbe congelado|a1|100|m|daño de hipotermia|Daño en el tiempo
Orbe congelado|b0|30|m|daño de explosión|Explosión
Ventisca|a1|30|m|enemigo con control de masas|Control de masas
Ventisca|b0|3|i|+3 % por cada Ventisca activa|Ventiscas activas
'''
T['espiritista'] = '''
Aguijón|v0|50|m|enemigo envenenado|Punzada poderosa
Alas afiladas|a0|30|m|acumulaciones al máximo|Daño
Arpar|v2|100|m|golpea a un solo objetivo|Garra retentora
Ascender|b0|75|m||Daño
Contraataque|b0|30|m||Daño
El Cazador|v2|20|i|+20 % por punto de Ferocidad consumido|Despedazador
El Devorador|v0|50|m|daño de veneno a enemigos con pegotes|Escupitajo putrefacto
Estragador|v0|100|m|NE|Matanza
Estragador|v0|300|m|E|Matanza contra élites
Garra rauda|v1|50|i|+50 % por carga consumida|Garra colosal
Garra rauda|b0|60|m|esquivaste en los últimos 5 s|Daño
Mano aplastante|a1|25|m|bloqueos acumulados al máximo|Bloqueo
Parterrocas|a0|20|m|enemigo ralentizado o derribado|Control de masas
Salva de cálamos|v1|100|c||Orden plumífera
Toque de la muerte|a0|20|m|el enemigo está debilitado|Debilitado
Trizar|v0|50|m|tercer ataque|Destruir y trizar
Trizar|a1|30|m|acumulaciones al máximo|Daño imparable
Vórtice|b0|50|m||Daño
'''
T['brujo'] = '''
Agarre de tirano|a1|100|m|enemigo imparable|Daño imparable
Aguijón daemónico|a0|50|m|en los 3 s tras el primer golpe|Daño
Aliento infernal|v0|10|i|la explosión sube 10 % por golpe|Muerte explosiva
Aliento infernal|a1|25|m|acumulaciones al máximo|Daño imparable
Aliento infernal|b0|2000|m|primer golpe a cada enemigo|Impacto pesado
Aliento infernal|b1|140|m||Daño intenso
Apocalipsis|a0|100|m|el enemigo sobrevivió al primer golpe|Superviviente
Apocalipsis|b1|25|m|enemigos en el epicentro|Epicentro
Bomba fundida|a0|30|m|enemigos en el centro|Área
Bomba fundida|b1|40|m|a la distancia máxima|A distancia
Cadenas umbrías|a0|20|m|primera captura o enemigo embrujado|Captura
Cadenas umbrías|b1|50|m||Arpón pesado
Centinela profano|a0|30|m|golpea a un solo objetivo|Objetivo único
Centinela profano|b0|25|m||Explosión reducida
Comandar a los caídos|a0|20|m|20 demonios activos|Por demonio
Comandar a los caídos|b0|30|m|demonios con tiempo al máximo|De por vida
Desenfreno|v1|50|m||Titán abisal
Desenfreno|a1|20|m|has matado con él hace poco|Racha letal
Fatalidad|b1|1|i|+1 % por segundo embrujado|Daño
Fractura infernal|b1|40|m|tras lanzar una habilidad básica|Incremento
Garras pavorosas|v0|30|i|cada garra hace 30 % más que la anterior|Pavor torrencial
Garras pavorosas|a0|100|m|cargado al máximo|Daño
Garras pavorosas|b0|50|m|primer golpe de garra o en sigilo|Emboscada
Grito llameante|a0|30|m|golpeas a 10 enemigos|Daño
Grito llameante|b0|30|m|bonus de movimiento al máximo|Presteza
Maligno de Abadón|v0|2|i|+2 % por golpe tras el quinto|Enfurecimiento
*Maligno de Abadón|a0|20|m|habilidad de demonio inferior, 15 s tras lanzarlo|Demonio inferior
Maligno de Abadón|a1|40|m|20 enemigos cercanos|Multitud
Maligno de Abadón|b1|25|m|E|Élite
Muro de agonía|b0|2|i|+2 % por punto de Dominio|Daño
*Sigilo de invocación|a0|25|m|habilidad de demonio inferior contra enemigos en el sigilo|Daño
Sigilo de invocación|b0|25|m||Invocaciones
'''
CONDS = {'': '.siempre', 'V': '.vulnerable', 'NV': '.noVulnerable', 'E': '.elite', 'NE': '.noElite', 'A': '.arrollamiento', 'S': '.vesania'}
TIPOS = {'m': '.mult', 'p': '.probCritico', 'c': '.critico', 's': '.velAtaque'}
o = io.StringIO()
o.write('''import Foundation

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
        if case .manual(let texto) = cond { return "mej:\\(habilidad):\\(grupo)\\(indice):\\(texto)" }
        return "mej:\\(habilidad):\\(grupo)\\(indice)"
    }
}

enum MejorasDano {
    private static func r(_ habilidad: String, _ grupo: Character, _ indice: Int, _ valor: Double,
                          _ tipo: ReglaMejora.Tipo, _ cond: ReglaMejora.Cond, _ nombre: String,
                          potencia: Bool = false) -> ReglaMejora {
        ReglaMejora(habilidad: habilidad, grupo: grupo, indice: indice, valor: valor, tipo: tipo,
                    cond: cond, nombre: nombre, potencia: potencia)
    }

''')
n = 0
for cl, t in T.items():
    o.write(f'    private static let {cl}: [ReglaMejora] = [\n')
    for l in t.strip().split('\n'):
        h, g, v, k, c, nom = l.split('|')
        pot = h.startswith('*'); h = h.lstrip('*')
        if k == 'i': tipo, cond = '.mult', f'.info("{c}")'
        else: tipo, cond = TIPOS[k], CONDS.get(c, f'.manual("{c}")')
        o.write(f'        r("{h}", "{g[0]}", {g[1]}, {v}, {tipo}, {cond}, "{nom}"{", potencia: true" if pot else ""}),\n')
        n += 1
    o.write('    ]\n\n')
o.write('''    static func reglas(_ clase: Clase) -> [ReglaMejora] {
        switch clase {
''')
for cl in T: o.write(f'        case .{cl}: return {cl}\n')
o.write('''        }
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
                motivo = ok ? "marcado en «En combate»: \\(texto)" : "márcalo en Daño → En combate si: \\(texto)"
            case .info(let texto):
                ok = false
                informativa = true
                motivo = "no se calcula: \\(texto)"
            }
            let texto: String
            switch r.tipo {
            case .mult: texto = informativa ? "mejora de daño" : "+\\(formato(r.valor))%[x]"
            case .probCritico: texto = "+\\(formato(r.valor)) % de probabilidad de crítico"
            case .critico: texto = "+\\(formato(r.valor))%[x] de daño crítico"
            case .velAtaque: texto = "+\\(formato(r.valor)) % de velocidad de ataque"
            }
            e.lineas.append(LineaGlifoDano(glifo: "\\(r.habilidad) · \\(r.nombre)", texto: texto,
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
            res.append((r.clave, "\\(r.habilidad): \\(texto)"))
        }
        return res
    }
}
''')
open('Sources/MejorasDano.swift', 'w').write(o.getvalue())
print(n)
