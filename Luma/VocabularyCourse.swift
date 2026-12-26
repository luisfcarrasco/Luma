import Foundation
extension Curriculum {
    static func vocabularyUnit(_ id:String,_ title:String,_ subtitle:String,_ symbol:String,_ rows:[(String,String,String,String)]) -> Unit {
        Unit(id:id,title:title,subtitle:subtitle,symbol:symbol,phrases:rows.enumerated().map { i,r in
            Phrase(id:"\(id)-\(i)",spanish:r.0,english:r.1,symbol:symbol,note:r.3,gloss:r.2.isEmpty ? nil : r.2)
        })
    }
    static func vocabulary(_ level:CourseLevel)->[Unit] {
        switch level {
        case .a1: return a1Vocabulary
        case .a2: return a2Vocabulary
        case .b1: return b1Vocabulary
        case .b2: return b2Vocabulary
        case .c1: return c1Vocabulary
        case .c2: return c2Vocabulary
        }
    }
    static let a1Vocabulary:[Unit] = [
        vocabularyUnit("home_words", "At home", "Furniture and everyday objects", "house", [
            ("la cama", "the bed", "", "Dormimos en la cama."),
            ("la silla", "the chair", "", "Me siento en la silla."),
            ("la mesa", "the table", "", "El plato está sobre la mesa."),
            ("la puerta", "the door", "", "Cierra la puerta."),
            ("la ventana", "the window", "", "Abre la ventana."),
            ("el sofá", "the sofa", "", "Estoy en el sofá."),
            ("la lámpara", "the lamp", "", "Enciendo la lámpara."),
            ("el espejo", "the mirror", "", "Me miro en el espejo."),
            ("la almohada", "the pillow", "", "Necesito una almohada."),
            ("la manta", "the blanket", "", "La manta es muy suave."),
            ("el suelo", "the floor", "", "El suelo está limpio."),
            ("el techo", "the ceiling / roof", "", "El techo es alto.")
        ]),
        vocabularyUnit("colors_words", "Colors and shapes", "Describing what you see", "paintpalette", [
            ("rojo", "red", "", "Un coche rojo."),
            ("azul", "blue", "", "El cielo es azul."),
            ("verde", "green", "", "La hierba es verde."),
            ("amarillo", "yellow", "", "Una flor amarilla."),
            ("morado", "purple", "", "Mi color favorito es el morado."),
            ("blanco", "white", "", "Una pared blanca."),
            ("negro", "black", "", "Un lápiz negro."),
            ("gris", "gray", "", "El cielo está gris."),
            ("rosa", "pink", "", "Una camisa rosa."),
            ("naranja", "orange", "", "Una taza naranja."),
            ("el círculo", "the circle", "", "Dibuja un círculo."),
            ("el triángulo", "the triangle", "", "El triángulo tiene tres lados.")
        ]),
        vocabularyUnit("body_words", "The body", "Body parts", "figure.stand", [
            ("la cabeza", "the head", "", "Me duele la cabeza."),
            ("el ojo", "the eye", "", "Tengo dos ojos."),
            ("la boca", "the mouth", "", "Abre la boca."),
            ("la nariz", "the nose", "", "Respiro por la nariz."),
            ("la oreja", "the outer ear", "", "El pendiente está en la oreja."),
            ("el brazo", "the arm", "", "Levanta el brazo."),
            ("la mano", "the hand", "", "Dame la mano."),
            ("el dedo", "the finger", "", "Me duele el dedo."),
            ("la pierna", "the leg", "", "Muevo la pierna."),
            ("el pie", "the foot", "", "Me duele el pie."),
            ("la espalda", "the back", "", "Tengo dolor de espalda."),
            ("el hombro", "the shoulder", "", "La mochila está sobre mi hombro.")
        ]),
        vocabularyUnit("food_words", "Food vocabulary", "Ingredients and meals", "fork.knife", [
            ("el huevo", "the egg", "", "Quiero un huevo."),
            ("la leche", "the milk", "", "No tomo leche."),
            ("el queso", "the cheese", "", "El queso es salado."),
            ("el pollo", "the chicken", "", "Me gusta el pollo."),
            ("el pescado", "the fish (food)", "", "Comemos pescado."),
            ("la carne", "the meat", "", "No quiero carne."),
            ("la verdura", "the vegetable", "", "La verdura está fresca."),
            ("la fruta", "the fruit", "", "Como fruta."),
            ("la sopa", "the soup", "", "La sopa está caliente."),
            ("el plátano", "the banana", "", "Quiero un plátano."),
            ("la sal", "the salt", "", "Sin sal, por favor."),
            ("el aceite", "the oil", "", "Un poco de aceite.")
        ]),
        vocabularyUnit("time_words", "Time vocabulary", "Days and seasons", "calendar", [
            ("el lunes", "Monday", "", "Trabajo el lunes."),
            ("el martes", "Tuesday", "", "Viajo el martes."),
            ("el miércoles", "Wednesday", "", "Nos vemos el miércoles."),
            ("el jueves", "Thursday", "", "Llego el jueves."),
            ("el viernes", "Friday", "", "Salgo el viernes."),
            ("el sábado", "Saturday", "", "Descanso el sábado."),
            ("el domingo", "Sunday", "", "El domingo estoy libre."),
            ("la semana", "the week", "", "Una semana en México."),
            ("el mes", "the month", "", "Un mes de vacaciones."),
            ("el año", "the year", "", "Este año estudio español."),
            ("la primavera", "spring", "", "Las flores salen en primavera."),
            ("el invierno", "winter", "", "Hace frío en invierno.")
        ])
    ]
    static let a2Vocabulary:[Unit] = [
        vocabularyUnit("clothing_words", "Clothing and shopping", "Sizes and materials", "tshirt", [
            ("la camisa", "the shirt", "", "Me pruebo la camisa."),
            ("los pantalones", "the trousers", "", "Estos pantalones son largos."),
            ("los zapatos", "the shoes", "", "Necesito zapatos cómodos."),
            ("la chaqueta", "the jacket", "", "Llévate la chaqueta."),
            ("el abrigo", "the coat", "", "Me pongo el abrigo cuando hace frío."),
            ("los calcetines", "the socks", "", "Compré unos calcetines."),
            ("el cinturón", "the belt", "", "El cinturón es de cuero."),
            ("la talla", "the size (clothing)", "", "¿Tiene otra talla?"),
            ("el probador", "the fitting room", "", "¿Dónde está el probador?"),
            ("la tela", "the fabric", "", "La tela es ligera."),
            ("el algodón", "cotton", "", "La camisa es de algodón."),
            ("el descuento", "the discount", "", "Hay un descuento del diez por ciento.")
        ]),
        vocabularyUnit("transport_words", "Getting around", "Public transport and travel", "tram", [
            ("el andén", "the platform", "", "El tren sale del andén tres."),
            ("la parada", "the stop", "", "Bajo en la siguiente parada."),
            ("el billete", "the ticket (especially Spain)", "", "He comprado un billete de tren."),
            ("el boleto", "the ticket (Mexico and much of Latin America)", "", "¿Dónde compro el boleto?"),
            ("el horario", "the schedule", "", "Consulta el horario."),
            ("el trayecto", "the journey / route", "", "El trayecto dura media hora."),
            ("la maleta", "the suitcase", "", "La maleta pesa poco."),
            ("el equipaje", "the luggage", "", "Recojo mi equipaje."),
            ("el retraso", "the delay", "", "Hay un retraso de veinte minutos."),
            ("la salida", "the departure / exit", "", "Busca la salida."),
            ("la llegada", "the arrival", "", "La llegada está prevista a las seis."),
            ("el cruce", "the crossing / intersection", "", "Gira en el próximo cruce.")
        ]),
        vocabularyUnit("weather_words", "Weather and outdoors", "Describe conditions", "cloud.sun", [
            ("el viento", "the wind", "", "Hace mucho viento."),
            ("la lluvia", "the rain", "", "La lluvia no para."),
            ("la nieve", "the snow", "", "Hay nieve en la montaña."),
            ("la tormenta", "the storm", "", "Se acerca una tormenta."),
            ("la nube", "the cloud", "", "Hay pocas nubes."),
            ("la niebla", "the fog", "", "La niebla dificulta conducir."),
            ("el calor", "the heat", "", "No soporto el calor."),
            ("el frío", "the cold", "", "Tengo frío."),
            ("la humedad", "humidity", "", "Hay mucha humedad."),
            ("el tiempo", "the weather / time", "", "¿Qué tiempo hace?"),
            ("el pronóstico", "the forecast", "", "El pronóstico anuncia lluvia."),
            ("la sombra", "the shade / shadow", "", "Vamos a sentarnos a la sombra.")
        ]),
        vocabularyUnit("verbs_motion", "Everyday movement", "Useful action verbs", "figure.walk", [
            ("subir", "to go up / get on", "", "Subo las escaleras."),
            ("bajar", "to go down / get off", "", "Bajo del autobús."),
            ("cruzar", "to cross", "", "Cruzo la calle."),
            ("girar", "to turn", "", "Giro a la derecha."),
            ("seguir", "to follow / continue", "", "Sigue todo recto."),
            ("salir", "to go out / leave", "", "Salgo de casa."),
            ("entrar", "to enter", "", "Entro en la tienda."),
            ("volver", "to return", "", "Vuelvo mañana."),
            ("llevar", "to carry / take", "", "Llevo una mochila."),
            ("traer", "to bring", "", "¿Puedes traer agua?"),
            ("recoger", "to pick up / collect", "", "Recojo el pedido."),
            ("acercarse", "to approach", "", "Me acerco a la ventana.")
        ]),
        vocabularyUnit("daily_verbs", "Daily action verbs", "Routines and chores", "checklist", [
            ("despertarse", "to wake up", "", "Me despierto a las siete."),
            ("vestirse", "to get dressed", "", "Me visto rápido."),
            ("lavar", "to wash", "", "Lavo los platos."),
            ("secar", "to dry", "", "Seco las manos."),
            ("ordenar", "to tidy / arrange", "", "Ordeno mi habitación."),
            ("barrer", "to sweep", "", "Barro el suelo."),
            ("cocinar", "to cook", "", "Cocino en casa."),
            ("guardar", "to put away / save", "", "Guardo los documentos."),
            ("apagar", "to turn off", "", "Apago la luz."),
            ("encender", "to turn on", "", "Enciendo el ordenador."),
            ("descansar", "to rest", "", "Descanso después del trabajo."),
            ("acostarse", "to go to bed", "", "Me acuesto temprano.")
        ])
    ]
    static let b1Vocabulary:[Unit] = [
        vocabularyUnit("money_words", "Dinero y compras", "Economía cotidiana", "banknote", [
            ("el ahorro", "savings", "Guardar parte del dinero para el futuro.", "El ahorro permite afrontar gastos inesperados."),
            ("el gasto", "expense", "Dinero que se utiliza para pagar algo.", "Anoto mis gastos mensuales."),
            ("el ingreso", "income", "Dinero que recibe una persona o entidad.", "Sus ingresos varían según el mes."),
            ("el presupuesto", "budget", "Estimación de los recursos y los gastos.", "El proyecto tiene un presupuesto limitado."),
            ("el recibo", "receipt", "Documento que demuestra un pago.", "Guarda el recibo."),
            ("la factura", "invoice / bill", "Documento que detalla bienes, servicios y precio.", "Solicité una factura."),
            ("la cuota", "installment / fee", "Cantidad que se paga periódicamente.", "La cuota se paga cada mes."),
            ("la deuda", "debt", "Obligación de devolver dinero o cumplir algo.", "Quiero reducir mi deuda."),
            ("el saldo", "balance", "Cantidad que queda en una cuenta.", "Consulté el saldo de la cuenta."),
            ("el plazo", "deadline / term", "Tiempo establecido para cumplir una obligación.", "El plazo vence el viernes."),
            ("el cambio", "change / exchange", "Dinero devuelto o conversión entre monedas según contexto.", "Me dio el cambio."),
            ("el efectivo", "cash", "Dinero en billetes y monedas.", "¿Puedo pagar en efectivo?")
        ]),
        vocabularyUnit("learning_words", "Aprender y mejorar", "Procesos de estudio", "book", [
            ("el hábito", "habit", "Comportamiento que se repite con regularidad.", "Leer es un buen hábito."),
            ("la habilidad", "skill", "Capacidad para hacer algo bien.", "Quiero mejorar mi habilidad para hablar."),
            ("el esfuerzo", "effort", "Energía dedicada a alcanzar un objetivo.", "El esfuerzo continuado da resultados."),
            ("el logro", "achievement", "Resultado positivo conseguido mediante una acción.", "Celebro cada logro."),
            ("la duda", "doubt", "Falta de certeza sobre algo.", "Tengo una duda sobre ese verbo."),
            ("la explicación", "explanation", "Información que ayuda a comprender una cuestión.", "La explicación fue clara."),
            ("la práctica", "practice", "Ejercicio repetido para desarrollar una capacidad.", "La práctica diaria ayuda."),
            ("la memoria", "memory", "Capacidad de recordar información.", "Es útil repasar para reforzar la memoria."),
            ("la fluidez", "fluency", "Capacidad de expresarse con soltura.", "Su fluidez mejora cada día."),
            ("la comprensión", "comprehension", "Acción de entender un mensaje o idea.", "Ejercitamos la comprensión auditiva."),
            ("el repaso", "review", "Nueva revisión de algo ya estudiado.", "Hago un repaso breve cada mañana."),
            ("la dificultad", "difficulty", "Obstáculo o falta de facilidad.", "La dificultad aumenta poco a poco.")
        ])
    ]
    static let b2Vocabulary:[Unit] = [
        vocabularyUnit("debate_words", "Vocabulario del debate", "Argumentos y evaluación", "bubble.left.and.bubble.right", [
            ("la objeción", "objection", "Razón que se presenta en contra de una afirmación.", "Su objeción era pertinente."),
            ("la premisa", "premise", "Proposición de la que parte un razonamiento.", "La premisa no estaba demostrada."),
            ("la inferencia", "inference", "Conclusión obtenida a partir de otra información.", "Esa inferencia no es obligatoria."),
            ("la falacia", "fallacy", "Razonamiento engañoso o inválido.", "El argumento incurre en una falacia."),
            ("el sesgo", "bias", "Inclinación que afecta la objetividad.", "El sesgo puede alterar la interpretación."),
            ("la pertinencia", "relevance / appropriateness", "Relación adecuada con el asunto tratado.", "Hay que evaluar la pertinencia de la pregunta."),
            ("el matiz", "nuance", "Diferencia pequeña pero significativa.", "Ese matiz cambia el sentido."),
            ("el consenso", "consensus", "Acuerdo amplio entre varias partes.", "No hubo consenso."),
            ("la discrepancia", "disagreement", "Diferencia entre opiniones o interpretaciones.", "La discrepancia persiste."),
            ("el alcance", "scope", "Amplitud o límites de lo que abarca algo.", "El alcance del estudio es reducido."),
            ("la refutación", "refutation", "Demostración de que una afirmación es incorrecta.", "La refutación fue convincente."),
            ("la suposición", "assumption", "Idea aceptada provisionalmente sin certeza.", "No confundas una suposición con un hecho.")
        ]),
        vocabularyUnit("art_words", "Vocabulario visual", "Arte, luz y composición", "paintpalette", [
            ("la silueta", "silhouette", "Contorno visible de una figura.", "La silueta destaca sobre el fondo."),
            ("la perspectiva", "perspective", "Representación espacial de profundidad y proporción.", "Usa una perspectiva de dos puntos."),
            ("el encuadre", "framing", "Selección de lo que aparece dentro de la imagen.", "El encuadre centra la atención."),
            ("el contraluz", "backlighting", "Iluminación con la fuente detrás del sujeto.", "La figura aparece a contraluz."),
            ("la penumbra", "semidarkness", "Zona de iluminación tenue entre luz y oscuridad.", "El corredor queda en penumbra."),
            ("el claroscuro", "chiaroscuro", "Contraste marcado entre zonas iluminadas y oscuras.", "El claroscuro aporta volumen."),
            ("la textura", "texture", "Cualidad superficial visible o táctil.", "La textura sugiere piedra."),
            ("el relieve", "relief", "Formas que sobresalen de una superficie.", "El relieve proyecta sombras."),
            ("el boceto", "sketch", "Dibujo preliminar que explora una idea.", "El boceto sirve de punto de partida."),
            ("el acabado", "finish", "Aspecto final de una superficie o diseño.", "Buscamos un acabado mate."),
            ("la profundidad", "depth", "Distancia entre planos o sensación espacial.", "La niebla crea profundidad."),
            ("la saturación", "saturation", "Intensidad cromática de un color.", "Reduce la saturación del fondo.")
        ]),
        vocabularyUnit("work_words", "Vocabulario profesional", "Gestión de proyectos", "briefcase", [
            ("el hito", "milestone", "Momento importante que marca avance.", "La entrega es un hito del proyecto."),
            ("la entrega", "delivery / submission", "Acción de presentar un trabajo terminado.", "La entrega está prevista el lunes."),
            ("el encargo", "commission / assignment", "Trabajo solicitado por otra persona.", "Acepté un nuevo encargo."),
            ("el presupuesto", "budget", "Recursos económicos previstos.", "Revisa el presupuesto antes de aprobar."),
            ("la incidencia", "incident / issue", "Problema que interrumpe un proceso previsto.", "Reporta la incidencia al equipo."),
            ("el requisito", "requirement", "Condición necesaria para algo.", "El requisito está en el documento."),
            ("la revisión", "review / revision", "Examen que busca corregir o mejorar.", "La revisión final será mañana."),
            ("la viabilidad", "feasibility", "Posibilidad real de ejecutar un plan.", "Evaluemos la viabilidad técnica."),
            ("la responsabilidad", "responsibility", "Obligación de responder de una tarea.", "Cada persona tiene su responsabilidad."),
            ("la disponibilidad", "availability", "Posibilidad de dedicar tiempo o recursos.", "Confirma tu disponibilidad."),
            ("el rendimiento", "performance / output", "Resultado obtenido en relación con el esfuerzo.", "El rendimiento ha mejorado."),
            ("la coordinación", "coordination", "Organización de acciones entre varias partes.", "La coordinación evita retrasos.")
        ])
    ]
    static let c1Vocabulary:[Unit] = [
        vocabularyUnit("nuance_words", "Precisión léxica", "Verbos de razonamiento", "brain", [
            ("aducir", "to put forward as a reason", "Presentar razones o pruebas para apoyar algo.", "Adujo motivos de peso."),
            ("esgrimir", "to wield / invoke an argument", "Presentar un argumento para defender una postura.", "Esgrimió un argumento convincente."),
            ("dilucidar", "to elucidate", "Aclarar un asunto difícil de comprender.", "Intentamos dilucidar la discrepancia."),
            ("corroborar", "to corroborate", "Confirmar una afirmación con pruebas adicionales.", "Los datos corroboran la hipótesis."),
            ("desvirtuar", "to distort / undermine", "Alterar el valor o sentido original de algo.", "La simplificación desvirtúa el argumento."),
            ("sopesar", "to weigh up", "Considerar cuidadosamente ventajas y desventajas.", "Conviene sopesar las opciones."),
            ("discernir", "to discern", "Distinguir una cosa de otra con criterio.", "Debemos discernir lo esencial."),
            ("inferir", "to infer", "Obtener una conclusión a partir de indicios.", "No podemos inferir la causa."),
            ("elucidar", "to clarify", "Explicar o aclarar cuestiones complejas.", "El texto busca elucidar el concepto."),
            ("constatar", "to establish / verify", "Comprobar que un hecho es real.", "Constatamos una mejora."),
            ("rebatir", "to rebut", "Contradecir una afirmación mediante razones.", "Rebatió la objeción con datos."),
            ("sustentar", "to substantiate / support", "Dar base o fundamento a una afirmación.", "Necesitamos evidencias que sustenten la propuesta.")
        ]),
        vocabularyUnit("emotions_words", "Matices emocionales", "Estados y sentimientos", "heart", [
            ("el desasosiego", "unease", "Sensación de inquietud que impide estar tranquilo.", "Sentía desasosiego antes de la reunión."),
            ("la añoranza", "longing", "Deseo melancólico de algo ausente o pasado.", "La añoranza le hizo recordar su casa."),
            ("la perplejidad", "bewilderment", "Estado de confusión ante algo inesperado.", "La noticia causó perplejidad."),
            ("el alivio", "relief", "Disminución del sufrimiento o la preocupación.", "Sentí alivio al recibir la respuesta."),
            ("el recelo", "mistrust", "Desconfianza o temor ante una situación.", "Miró la propuesta con recelo."),
            ("la congoja", "anguish", "Pena o aflicción intensa.", "La despedida le produjo congoja."),
            ("la gratitud", "gratitude", "Reconocimiento por un favor o beneficio.", "Expresó su gratitud."),
            ("la resignación", "resignation", "Aceptación de una situación desfavorable.", "Aceptó el resultado con resignación."),
            ("el entusiasmo", "enthusiasm", "Interés y alegría intensos hacia algo.", "Mostró entusiasmo por el proyecto."),
            ("la incertidumbre", "uncertainty", "Falta de seguridad sobre lo que sucederá.", "La incertidumbre complicaba la decisión."),
            ("el hastío", "weariness / boredom", "Cansancio o rechazo por repetición excesiva.", "Sintió hastío ante la rutina."),
            ("la zozobra", "anxiety / distress", "Inquietud intensa causada por temor o inseguridad.", "La espera provocó zozobra.")
        ]),
        vocabularyUnit("social_words", "Sociedad y cultura", "Cambios colectivos", "person.3", [
            ("la cohesión", "cohesion", "Unión o vínculo entre las partes de un grupo.", "El proyecto fomenta la cohesión social."),
            ("la desigualdad", "inequality", "Diferencia injusta o marcada entre condiciones.", "El informe estudia la desigualdad."),
            ("el arraigo", "rootedness", "Vinculación profunda con un lugar o comunidad.", "Siente un fuerte arraigo cultural."),
            ("la pertenencia", "belonging", "Sensación de formar parte de un grupo.", "La convivencia fortalece la pertenencia."),
            ("el legado", "legacy", "Aquello que se transmite a generaciones posteriores.", "La arquitectura forma parte del legado."),
            ("la diversidad", "diversity", "Variedad de características y perspectivas.", "La diversidad enriquece el diálogo."),
            ("la integración", "integration", "Incorporación de personas o elementos a un conjunto.", "La integración requiere participación."),
            ("la movilidad", "mobility", "Posibilidad de desplazarse o cambiar de posición social.", "El transporte mejora la movilidad."),
            ("la convivencia", "coexistence", "Acción de compartir un espacio o comunidad.", "La convivencia exige respeto mutuo."),
            ("la equidad", "equity", "Justicia que considera necesidades y circunstancias.", "La equidad no siempre implica trato idéntico."),
            ("la brecha", "gap / divide", "Diferencia significativa entre grupos o condiciones.", "Existe una brecha digital."),
            ("la resiliencia", "resilience", "Capacidad de recuperarse o adaptarse ante dificultades.", "La comunidad mostró resiliencia.")
        ])
    ]
    static let c2Vocabulary:[Unit] = [
        vocabularyUnit("abstract_words", "Léxico de alta precisión", "Conceptos y distinciones", "text.book.closed", [
            ("la ambivalencia", "ambivalence", "Coexistencia de actitudes opuestas respecto a algo.", "Mostraba ambivalencia ante el cambio."),
            ("la idiosincrasia", "idiosyncrasy", "Rasgos distintivos de una persona o colectividad.", "La obra refleja la idiosincrasia local."),
            ("la disyuntiva", "dilemma / alternative", "Situación que obliga a elegir entre opciones.", "Se enfrentó a una disyuntiva."),
            ("la paradoja", "paradox", "Afirmación o situación aparentemente contradictoria.", "La paradoja invita a reflexionar."),
            ("la contingencia", "contingency", "Hecho posible pero no necesario.", "El plan contempla distintas contingencias."),
            ("la transversalidad", "cross-cutting nature", "Presencia de un aspecto en distintas áreas.", "La accesibilidad tiene carácter transversal."),
            ("la verosimilitud", "plausibility", "Cualidad de parecer verdadero o creíble.", "La narración gana verosimilitud."),
            ("la arbitrariedad", "arbitrariness", "Decisión basada en voluntad sin justificación adecuada.", "Criticaron la arbitrariedad del criterio."),
            ("la reciprocidad", "reciprocity", "Correspondencia mutua entre acciones o relaciones.", "La confianza exige reciprocidad."),
            ("la incongruencia", "incongruity", "Falta de relación lógica o coherente.", "Hay una incongruencia en el argumento."),
            ("la preponderancia", "predominance", "Mayor influencia o peso sobre otros elementos.", "Se observa la preponderancia de un enfoque."),
            ("la disonancia", "dissonance", "Falta de armonía o consonancia entre elementos.", "La disonancia refuerza la tensión visual.")
        ]),
        vocabularyUnit("literary_words", "Léxico narrativo", "Imágenes y prosa", "book", [
            ("el fulgor", "radiance / gleam", "Resplandor intenso o brillante.", "El fulgor iluminó el umbral."),
            ("el desvanecimiento", "fading", "Pérdida gradual de presencia o intensidad.", "El desvanecimiento del recuerdo fue lento."),
            ("el recoveco", "nook / hidden recess", "Rincón o espacio poco visible, a menudo estrecho.", "Encontró el objeto en un recoveco."),
            ("el umbral", "threshold", "Límite que separa dos espacios o estados.", "Se quedó en el umbral."),
            ("la oquedad", "hollow / cavity", "Espacio vacío dentro de un material o superficie.", "La oquedad guardaba sombras."),
            ("la tersura", "smoothness", "Cualidad de una superficie lisa y suave.", "La tersura de la piedra contrastaba con el suelo."),
            ("el añil", "indigo", "Color azul oscuro característico.", "El horizonte se tiñó de añil."),
            ("el vestigio", "trace / remnant", "Resto que evidencia la existencia de algo anterior.", "Quedaban vestigios de la antigua muralla."),
            ("la penumbra", "semidarkness", "Sombra parcial donde la luz es débil.", "Su rostro se perdió en la penumbra."),
            ("el sosiego", "calm / peace", "Estado de tranquilidad sin agitación.", "La noche trajo sosiego."),
            ("lo efímero", "the ephemeral", "Aquello cuya duración es breve.", "La obra explora lo efímero."),
            ("lo insondable", "the unfathomable", "Aquello que no puede comprenderse o medirse plenamente.", "El personaje mira hacia lo insondable.")
        ])
    ]
}
