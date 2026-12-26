import Foundation
enum CourseLevel: String, CaseIterable, Identifiable, Hashable {
    case a1 = "A1", a2 = "A2", b1 = "B1", b2 = "B2", c1 = "C1", c2 = "C2"
    var id:String { rawValue }
    var name:String {
        switch self {
        case .a1: return "Foundations"
        case .a2: return "Everyday conversation"
        case .b1: return "Independent Spanish"
        case .b2: return "Confident expression"
        case .c1: return "Advanced Spanish"
        case .c2: return "Nuance & mastery"
        }
    }
}
extension Curriculum {
    static func advancedUnit(_ id:String,_ title:String,_ subtitle:String,_ symbol:String,_ rows:[(String,String,String,String)]) -> Unit {
        Unit(id:id,title:title,subtitle:subtitle,symbol:symbol,phrases:rows.enumerated().map { i,r in
            Phrase(id:"\(id)-\(i)",spanish:r.0,english:r.1,symbol:symbol,note:r.3,gloss:r.2)
        })
    }
    static func levelUnits(_ level:CourseLevel)->[Unit] {
        switch level {
        case .a1: return foundations + Array(grammarA.prefix(6)) + vocabulary(.a1)
        case .a2: return Array(grammarA.dropFirst(6)) + Array(grammarB.prefix(6)) + intermediate.filter { ["health","household"].contains($0.id) } + vocabulary(.a2)
        case .b1: return Array(grammarB.dropFirst(6)) + intermediate.filter { !["health","household"].contains($0.id) } + b1Extra + vocabulary(.b1)
        case .b2: return b2Extra + vocabulary(.b2)
        case .c1: return c1Extra + vocabulary(.c1)
        case .c2: return c2Extra + vocabulary(.c2)
        }
    }
    static let b1Extra: [Unit] = [
        advancedUnit("transitions", "Conectar ideas", "Organizar argumentos y relatos", "text.alignleft", [
            ("En primer lugar, conviene definir el problema.", "First of all, it is worth defining the problem.", "Antes de abordar otros puntos, es recomendable delimitar la cuestión.", "En primer lugar introduce el primer paso de una exposición."),
            ("Por un lado me interesa; por otro, me preocupa.", "On the one hand I am interested; on the other, I am concerned.", "Expreso dos perspectivas diferentes sobre el mismo asunto.", "Por un lado y por otro equilibran dos ideas."),
            ("Sin embargo, no todos están de acuerdo.", "However, not everyone agrees.", "A pesar de lo dicho, hay personas que discrepan.", "Sin embargo marca contraste."),
            ("En consecuencia, habrá que cambiar el plan.", "Consequently, the plan will have to change.", "Como resultado, será necesario modificar lo previsto.", "En consecuencia introduce un efecto."),
            ("Por lo tanto, no podemos descartarlo.", "Therefore, we cannot rule it out.", "De lo anterior se deduce que aún es una posibilidad.", "Por lo tanto expresa una deducción."),
            ("En resumen, necesitamos más información.", "In summary, we need more information.", "En pocas palabras, nos hacen falta más datos.", "En resumen sintetiza una exposición.")
        ]),
        advancedUnit("narration", "Narrar con precisión", "Relatos, recuerdos y secuencias", "book.closed", [
            ("Apenas había salido cuando empezó a llover.", "I had barely left when it started raining.", "La lluvia comenzó inmediatamente después de que me fui.", "El pluscuamperfecto presenta una acción anterior a otra pasada."),
            ("Solía dibujar antes de acostarme.", "I used to draw before going to bed.", "Tenía la costumbre de dibujar antes de dormir.", "Soler + infinitivo expresa hábito."),
            ("Mientras tanto, los demás esperaban fuera.", "Meanwhile, the others were waiting outside.", "Durante ese mismo tiempo, el resto aguardaba en el exterior.", "Mientras tanto conecta acciones simultáneas."),
            ("De repente, se apagaron todas las luces.", "Suddenly, all the lights went out.", "Sin aviso, todo quedó a oscuras.", "De repente introduce un cambio inesperado."),
            ("Al cabo de una hora, volvió a funcionar.", "After an hour, it started working again.", "Transcurridos sesenta minutos, recuperó su funcionamiento.", "Al cabo de indica tiempo transcurrido."),
            ("Resultó que habíamos tomado el camino equivocado.", "It turned out we had taken the wrong route.", "Descubrimos que nos habíamos desviado.", "Resultar que introduce un descubrimiento.")
        ]),
        advancedUnit("service", "Resolver problemas", "Incidencias, acuerdos y solicitudes", "wrench.and.screwdriver", [
            ("Me temo que ha habido un malentendido.", "I'm afraid there has been a misunderstanding.", "Creo que no nos hemos entendido bien.", "Me temo que suaviza una mala noticia."),
            ("¿Podría ponerse en contacto conmigo?", "Could you get in touch with me?", "Le pido que me contacte de manera cortés.", "Ponerse en contacto es una expresión fija."),
            ("Quisiera presentar una reclamación.", "I would like to file a complaint.", "Deseo expresar formalmente mi disconformidad.", "Quisiera es una fórmula cortés."),
            ("¿En qué consiste la garantía?", "What does the warranty cover?", "Pregunto qué incluye el compromiso de reparación.", "Consistir en introduce el contenido esencial."),
            ("Llegamos a un acuerdo razonable.", "We reached a reasonable agreement.", "Encontramos una solución aceptable para ambas partes.", "Llegar a un acuerdo es una colocación frecuente."),
            ("Agradecería que me enviaran el comprobante.", "I would appreciate it if you sent me the receipt.", "Solicito amablemente una prueba del pago.", "Agradecería que + imperfecto de subjuntivo.")
        ]),
        advancedUnit("personalities", "Describir el carácter", "Matices en las relaciones", "person.2", [
            ("Es una persona de confianza.", "They are a trustworthy person.", "Se puede contar con esa persona.", "De confianza expresa fiabilidad."),
            ("Me cuesta tomar decisiones bajo presión.", "I find it hard to make decisions under pressure.", "Me resulta difícil decidir cuando hay mucha tensión.", "Costar + infinitivo indica dificultad."),
            ("Se lleva bien con sus compañeros.", "They get along well with their colleagues.", "Tiene una buena relación con quienes trabajan a su lado.", "Llevarse bien con expresa relación."),
            ("Tiende a preocuparse demasiado.", "They tend to worry too much.", "Suele sentir más preocupación de la necesaria.", "Tender a señala una inclinación."),
            ("No le gusta llamar la atención.", "They don't like drawing attention to themselves.", "Prefiere no destacar delante de los demás.", "Llamar la atención significa atraer interés."),
            ("Sabe ponerse en el lugar de los demás.", "They know how to put themselves in others' shoes.", "Intenta comprender cómo se sienten otras personas.", "Ponerse en el lugar de expresa empatía.")
        ]),
        advancedUnit("environment", "El entorno", "Naturaleza, hábitos y ciudades", "leaf", [
            ("La sequía afecta a toda la región.", "The drought affects the whole region.", "La falta prolongada de lluvia perjudica a la zona.", "Sequía: período prolongado con escasez de agua."),
            ("Hay que reducir el desperdicio de agua.", "We need to reduce water waste.", "Es necesario evitar gastar agua sin aprovecharla.", "Desperdicio se refiere a un uso inútil."),
            ("El barrio cuenta con zonas verdes.", "The neighborhood has green spaces.", "La zona dispone de parques y vegetación.", "Contar con significa disponer de."),
            ("El transporte público facilita los desplazamientos.", "Public transport makes getting around easier.", "Viajar por la ciudad resulta más sencillo gracias al servicio colectivo.", "Desplazamiento: traslado de un lugar a otro."),
            ("El aire ha mejorado desde que se restringió el tráfico.", "The air has improved since traffic was restricted.", "La calidad atmosférica aumentó tras limitar los vehículos.", "Desde que introduce el inicio de un cambio."),
            ("Conviene aprovechar la luz natural.", "It is worth making use of natural light.", "Es aconsejable utilizar la iluminación que viene del sol.", "Aprovechar significa sacar beneficio de algo.")
        ]),
        advancedUnit("media", "Información cotidiana", "Noticias y fuentes de información", "newspaper", [
            ("Según el informe, los precios han subido.", "According to the report, prices have risen.", "El documento indica que ahora cuesta más comprar.", "Según atribuye información a una fuente."),
            ("La noticia se difundió rápidamente.", "The news spread quickly.", "La información llegó a muchas personas en poco tiempo.", "Difundir es propagar información."),
            ("No he podido comprobar si es cierto.", "I haven't been able to verify whether it is true.", "Todavía no sé si la afirmación es verdadera.", "Comprobar significa verificar."),
            ("Conviene consultar varias fuentes.", "It is worth consulting several sources.", "Es recomendable contrastar distintos orígenes de información.", "Fuente: origen de un dato."),
            ("El titular no refleja todo el contenido.", "The headline doesn't reflect the entire content.", "El encabezado no resume fielmente todo lo que se explica.", "Titular: título de una noticia."),
            ("El artículo plantea una pregunta interesante.", "The article raises an interesting question.", "El texto propone una cuestión que merece atención.", "Plantear significa formular o proponer.")
        ])
    ]
    static let b2Extra: [Unit] = [
        advancedUnit("subtle_subj", "El subjuntivo: matices", "Certeza, hipótesis y concesión", "sparkles", [
            ("Busco a alguien que sepa retocar imágenes.", "I am looking for someone who knows how to retouch images.", "Necesito una persona aún no identificada con esa habilidad.", "Se usa el subjuntivo al referirse a alguien no identificado."),
            ("Aunque sea difícil, lo intentaré.", "Even if it is difficult, I will try.", "La posible dificultad no me impedirá hacer el intento.", "Aunque + subjuntivo presenta una dificultad hipotética o no afirmada."),
            ("No es que no quiera, sino que no puedo.", "It is not that I don't want to; rather, I can't.", "Rechazo una interpretación y ofrezco otra explicación.", "No es que + subjuntivo niega una interpretación."),
            ("Hazlo como mejor te parezca.", "Do it however you think best.", "Realízalo del modo que juzgues más conveniente.", "Como + subjuntivo indica una manera no especificada."),
            ("Sea como sea, habrá que resolverlo.", "Either way, we will have to solve it.", "Independientemente de cómo ocurra, debemos encontrar una solución.", "La reduplicación concesiva expresa indiferencia ante alternativas."),
            ("No creo que haya sido intencionado.", "I don't think it was intentional.", "Dudo que se haya hecho a propósito.", "Haya sido es perfecto de subjuntivo.")
        ]),
        advancedUnit("reported_speech", "Estilo indirecto", "Transmitir lo que otros dijeron", "quote.bubble", [
            ("Me dijo que llegaría al día siguiente.", "They told me they would arrive the following day.", "Transmito desde el pasado una promesa de llegada futura.", "Futuro pasa a condicional en este contexto."),
            ("Nos pidió que esperáramos fuera.", "They asked us to wait outside.", "Relato una petición que recibimos de permanecer en el exterior.", "Pedir que en pasado suele llevar imperfecto de subjuntivo."),
            ("Aseguró que ya había terminado.", "They assured us they had already finished.", "Según esa persona, la tarea estaba concluida antes de hablar.", "El pluscuamperfecto marca anterioridad respecto al pasado."),
            ("Preguntó si podía acompañarnos.", "They asked whether they could come with us.", "Reproduzco una pregunta cerrada sobre acompañar al grupo.", "Si introduce preguntas indirectas de sí/no."),
            ("Negó haber recibido el mensaje.", "They denied having received the message.", "Afirmó que el mensaje no había llegado a sus manos.", "Negar + infinitivo compuesto permite un sujeto compartido."),
            ("Insistió en que revisáramos los datos.", "They insisted that we check the data.", "Nos solicitó repetidamente que verificáramos la información.", "Insistir en que puede expresar una petición.")
        ]),
        advancedUnit("argument", "Argumentar y discrepar", "Debate respetuoso y razonamiento", "bubble.left.and.bubble.right", [
            ("Hasta cierto punto, comparto tu opinión.", "To some extent, I share your opinion.", "Estoy parcialmente de acuerdo, pero no del todo.", "Hasta cierto punto limita el alcance del acuerdo."),
            ("No necesariamente se desprende de los datos.", "That does not necessarily follow from the data.", "La conclusión no se deduce de forma inevitable de la evidencia.", "Desprenderse de significa deducirse de."),
            ("Cabe considerar una alternativa.", "An alternative is worth considering.", "Existe la posibilidad de examinar otra opción.", "Caber + infinitivo es frecuente en registros formales."),
            ("El argumento parte de una premisa discutible.", "The argument starts from a debatable premise.", "El razonamiento se basa en una idea inicial que puede cuestionarse.", "Premisa es una base de razonamiento."),
            ("Eso no invalida el resto de la propuesta.", "That does not invalidate the rest of the proposal.", "El problema señalado no vuelve incorrectos todos los demás aspectos.", "Invalidar significa dejar sin validez."),
            ("En definitiva, el desacuerdo es de fondo.", "Ultimately, the disagreement is fundamental.", "La diferencia de opinión afecta a lo esencial.", "De fondo se opone a superficial.")
        ]),
        advancedUnit("negotiation", "Negociar sin imponerse", "Peticiones, límites y concesiones", "handshake", [
            ("Estaría dispuesto a reconsiderar la fecha.", "I would be willing to reconsider the date.", "Aceptaría volver a valorar cuándo hacerlo.", "Estar dispuesto a expresa voluntad."),
            ("¿Te parecería razonable dividir el trabajo?", "Would it seem reasonable to you to split the work?", "Propongo repartir las tareas de manera consultiva.", "Parecería suaviza una propuesta."),
            ("Siempre y cuando se respeten los plazos.", "Provided that the deadlines are respected.", "Acepto con la condición de cumplir las fechas límite.", "Siempre y cuando suele introducir subjuntivo."),
            ("Podríamos llegar a un punto intermedio.", "We could reach a middle ground.", "Tal vez encontremos un compromiso entre ambas posiciones.", "Punto intermedio expresa una solución conciliadora."),
            ("No me gustaría comprometerme sin más detalles.", "I wouldn't like to commit without more details.", "Prefiero no asumir la obligación antes de tener información adicional.", "Comprometerse significa asumir un compromiso."),
            ("Dejemos constancia de lo acordado.", "Let's put what we agreed on in writing.", "Propongo dejar un registro de nuestro acuerdo.", "Dejar constancia significa documentar.")
        ]),
        advancedUnit("collocations", "Colocaciones naturales", "Combinaciones frecuentes de palabras", "link", [
            ("Tomar una decisión no siempre es fácil.", "Making a decision is not always easy.", "Elegir entre distintas opciones puede resultar difícil.", "En español se dice tomar una decisión."),
            ("El equipo puso en marcha el proyecto.", "The team set the project in motion.", "El grupo inició la ejecución del plan.", "Poner en marcha significa iniciar."),
            ("Conviene tener en cuenta el presupuesto.", "The budget should be taken into account.", "Es aconsejable considerar el dinero disponible.", "Tener en cuenta significa considerar."),
            ("La medida surtió efecto.", "The measure had the intended effect.", "La acción produjo el resultado buscado.", "Surtir efecto significa funcionar."),
            ("La investigación arroja nueva luz sobre el tema.", "The research sheds new light on the subject.", "El estudio permite entender la cuestión de una forma distinta.", "Arrojar luz significa aclarar."),
            ("El problema dio lugar a una larga discusión.", "The problem gave rise to a long discussion.", "La dificultad provocó un debate prolongado.", "Dar lugar a significa originar.")
        ]),
        advancedUnit("passive_se", "Construcciones con se", "Impersonalidad, pasiva y accidentes", "arrow.triangle.branch", [
            ("Se venden entradas por internet.", "Tickets are sold online.", "Es posible comprar boletos en línea.", "Pasiva refleja: venden concuerda con entradas."),
            ("Aquí se trabaja mucho.", "People work a lot here.", "La gente de este lugar dedica mucho esfuerzo al trabajo.", "Se impersonal lleva verbo en singular."),
            ("Se me olvidaron las llaves.", "I forgot my keys.", "Por descuido, dejé las llaves.", "Se accidental presenta el olvido como involuntario."),
            ("Se busca personal con experiencia.", "Experienced staff are wanted.", "La empresa desea contratar trabajadores experimentados.", "Se busca puede ser impersonal o pasiva según el complemento."),
            ("Se nos hizo tarde.", "We ended up running late.", "El tiempo se nos fue sin darnos cuenta.", "Hacerse tarde expresa que se pasó la hora."),
            ("Se ha llegado a una solución provisional.", "A temporary solution has been reached.", "Alguien ha encontrado una respuesta por ahora.", "Se impersonal evita nombrar al agente.")
        ]),
        advancedUnit("relative", "Oraciones de relativo", "Referencias y especificidad", "text.magnifyingglass", [
            ("La persona con la que hablé fue muy amable.", "The person I spoke with was very kind.", "Quien conversó conmigo me trató muy bien.", "La que sigue a la preposición con."),
            ("Lo que me interesa es la iluminación.", "What interests me is the lighting.", "Mi interés principal es cómo se ilumina algo.", "Lo que introduce un contenido no nominal."),
            ("Ese es el motivo por el cual cambié de opinión.", "That is the reason why I changed my mind.", "Esa es la causa de mi cambio de parecer.", "Por el cual es relativo con preposición."),
            ("Es una autora cuyas novelas admiro.", "She is an author whose novels I admire.", "Admiro las obras de esa escritora.", "Cuyo concuerda con lo poseído: novelas."),
            ("Quienes estén interesados pueden apuntarse.", "Those who are interested can sign up.", "Las personas que quieran participar pueden inscribirse.", "El subjuntivo presenta un grupo no identificado."),
            ("Hay detalles de los que no me acuerdo.", "There are details I do not remember.", "No recuerdo todos los aspectos.", "Acordarse rige la preposición de.")
        ]),
        advancedUnit("register", "Cambiar de registro", "Del trato informal al profesional", "person.crop.circle", [
            ("¿Me puedes pasar el archivo?", "Can you send me the file?", "Pido informalmente que me compartan el documento.", "Tú es adecuado entre colegas que se tutean."),
            ("Le agradecería que adjuntara el documento.", "I would appreciate it if you attached the document.", "Solicito de forma formal el envío del archivo.", "El condicional y el subjuntivo aportan cortesía."),
            ("Quedo a su disposición para cualquier consulta.", "I remain available for any questions.", "Ofrezco formalmente responder dudas.", "Fórmula de cierre de correspondencia."),
            ("Te aviso en cuanto tenga novedades.", "I'll let you know as soon as I have news.", "Daré información cuando sepa algo nuevo.", "En cuanto + subjuntivo para un hecho futuro."),
            ("Lamento las molestias ocasionadas.", "I apologize for the inconvenience caused.", "Expreso pesar por los inconvenientes producidos.", "Registro formal de disculpa."),
            ("Nos vemos al rato.", "See you in a little while.", "Me despido hasta dentro de poco.", "Al rato es habitual en México; el contexto determina la duración.")
        ]),
        advancedUnit("art_direction", "Dirección artística", "Composición, iluminación y crítica", "paintpalette", [
            ("La silueta debería leerse a primera vista.", "The silhouette should read at first glance.", "La forma exterior tiene que reconocerse inmediatamente.", "A primera vista expresa percepción inicial."),
            ("El contraste guía la mirada hacia el punto focal.", "Contrast guides the eye toward the focal point.", "La diferencia visual dirige la atención a la zona principal.", "Punto focal es el centro de atención."),
            ("La escena transmite una sensación de escala.", "The scene conveys a sense of scale.", "La imagen hace perceptible el tamaño del entorno.", "Transmitir una sensación expresa comunicar una impresión."),
            ("Podríamos simplificar la jerarquía visual.", "We could simplify the visual hierarchy.", "Sería posible ordenar mejor la importancia de los elementos.", "Jerarquía visual organiza prioridades perceptivas."),
            ("La iluminación aporta profundidad atmosférica.", "The lighting adds atmospheric depth.", "La luz contribuye a que la distancia se perciba mejor.", "Aportar significa contribuir."),
            ("No perdería de vista la intención narrativa.", "I wouldn't lose sight of the narrative intention.", "Recomiendo no olvidar lo que la escena cuenta.", "Perder de vista tiene un sentido literal y figurado.")
        ]),
        advancedUnit("design_review", "Revisar un diseño", "Feedback, alcance y entregables", "rectangle.3.group", [
            ("El boceto aún admite varias interpretaciones.", "The sketch still allows several interpretations.", "La propuesta inicial puede entenderse de distintas maneras.", "Admitir significa permitir o aceptar."),
            ("Habría que ajustar las proporciones.", "The proportions would need to be adjusted.", "Sería necesario modificar la relación entre los tamaños.", "Habría que expresa necesidad con menor contundencia."),
            ("Me inclino por la segunda variante.", "I lean toward the second variation.", "Prefiero por ahora la segunda opción.", "Inclinarse por expresa preferencia."),
            ("Conviene acotar el alcance de la entrega.", "It is worth narrowing the scope of the deliverable.", "Debemos delimitar qué se incluye en el trabajo final.", "Acotar significa establecer límites."),
            ("El cambio supone una revisión del planteamiento.", "The change entails revisiting the approach.", "Modificarlo exige reconsiderar la idea de partida.", "Suponer significa implicar."),
            ("Si te parece, lo pulimos en la siguiente iteración.", "If that works for you, we can polish it in the next iteration.", "Propongo refinarlo durante la próxima revisión.", "Pulir significa mejorar detalles.")
        ]),
        advancedUnit("technology", "Tecnología y privacidad", "Herramientas, archivos y datos", "laptopcomputer", [
            ("El sistema realiza copias de seguridad automáticas.", "The system performs automatic backups.", "El programa guarda versiones de respaldo sin intervención.", "Copia de seguridad es backup."),
            ("Los datos se cifran antes de enviarse.", "The data is encrypted before being sent.", "La información se codifica para impedir su lectura sin autorización.", "Cifrar significa codificar con protección."),
            ("Se produjo un fallo al sincronizar los archivos.", "An error occurred while syncing the files.", "Hubo un problema al mantener los documentos actualizados.", "Fallo puede significar error técnico."),
            ("La actualización es compatible con la versión anterior.", "The update is compatible with the previous version.", "La nueva edición funciona con la que ya existía.", "Compatible con lleva la preposición con."),
            ("Es preferible limitar los permisos de acceso.", "It is preferable to limit access permissions.", "Conviene restringir quién puede consultar o modificar datos.", "Permiso de acceso es una autorización."),
            ("La herramienta agiliza tareas repetitivas.", "The tool speeds up repetitive tasks.", "El instrumento hace más rápidos los procesos que se repiten.", "Agilizar significa hacer más ágil.")
        ])
    ]
    static let c1Extra: [Unit] = [
        advancedUnit("concession", "Concesión y contraste", "Reconocer objeciones sin ceder el argumento", "scale.3d", [
            ("Si bien la propuesta es viable, resulta costosa.", "While the proposal is feasible, it is costly.", "Reconozco que puede llevarse a cabo, aunque tiene un precio elevado.", "Si bien suele introducir una concesión con indicativo."),
            ("Por más que insistas, no cambiará de opinión.", "No matter how much you insist, they won't change their mind.", "Aunque sigas intentando convencerle, mantendrá su postura.", "Por más que + subjuntivo expresa una concesión."),
            ("Aun a sabiendas del riesgo, prosiguió.", "Even knowing the risk, they continued.", "Continuó aunque era consciente del peligro.", "A sabiendas significa con conocimiento pleno."),
            ("Con todo, merece la pena intentarlo.", "All the same, it is worth trying.", "Pese a las dificultades, el intento tiene valor.", "Con todo introduce un contraste global."),
            ("Lejos de resolver el problema, lo agravó.", "Far from solving the problem, it made it worse.", "En vez de solucionarlo, aumentó su gravedad.", "Lejos de + infinitivo contrasta lo esperado con lo ocurrido."),
            ("No obstante lo anterior, seguimos abiertos al diálogo.", "Notwithstanding the foregoing, we remain open to dialogue.", "A pesar de todo lo expuesto, todavía queremos conversar.", "No obstante lo anterior es formal.")
        ]),
        advancedUnit("evidence", "Evidencia y cautela", "Distinguir hechos, indicios y conclusiones", "magnifyingglass", [
            ("Los indicios apuntan a una causa distinta.", "The indications point to a different cause.", "Las señales sugieren otro origen del fenómeno.", "Indicio es evidencia indirecta, no prueba definitiva."),
            ("No cabe afirmar que sea concluyente.", "It cannot be claimed that it is conclusive.", "No hay base suficiente para decir que resuelva la cuestión.", "No cabe afirmar limita una conclusión."),
            ("A falta de pruebas, conviene ser prudente.", "In the absence of evidence, it is best to be cautious.", "Sin datos que lo demuestren, es aconsejable evitar certezas.", "A falta de indica ausencia."),
            ("La hipótesis queda pendiente de verificación.", "The hypothesis still needs verification.", "La explicación propuesta todavía debe comprobarse.", "Quedar pendiente de deja una tarea sin concluir."),
            ("Es preciso matizar esa afirmación.", "That statement needs qualification.", "Conviene introducir precisiones para evitar generalizar.", "Matizar significa añadir distinciones."),
            ("Los resultados son compatibles con varias explicaciones.", "The results are consistent with several explanations.", "Los datos pueden encajar con hipótesis diferentes.", "Compatible no implica demostrar una explicación.")
        ]),
        advancedUnit("hedging", "Certeza y reservas", "Expresar postura con precisión", "brain", [
            ("A juzgar por lo ocurrido, no parece casual.", "Judging by what happened, it does not seem accidental.", "A partir de los hechos, sospecho que no fue azar.", "A juzgar por introduce una inferencia."),
            ("No deja de ser llamativo que ocurra tan a menudo.", "It is still striking that it happens so often.", "Resulta notable que suceda con tanta frecuencia.", "No dejar de ser enfatiza una valoración."),
            ("Conviene tomar esa cifra con cautela.", "That figure should be treated with caution.", "No es aconsejable aceptar el número sin reservas.", "Con cautela indica prudencia."),
            ("Dicho de otro modo, la cuestión sigue abierta.", "Put differently, the question remains open.", "Reformulo: todavía no existe una respuesta definitiva.", "Dicho de otro modo introduce una reformulación."),
            ("Me atrevería a decir que ha mejorado.", "I would venture to say it has improved.", "Expreso una valoración favorable con modestia.", "Me atrevería a atenúa una afirmación."),
            ("No por ello deja de ser relevante.", "That does not make it any less relevant.", "A pesar de ese hecho, conserva su importancia.", "No por ello señala que una consecuencia no se deriva.")
        ]),
        advancedUnit("time_relationships", "Relaciones temporales finas", "Simultaneidad, anterioridad y límite", "clock.arrow.circlepath", [
            ("Para cuando llegamos, ya se habían marchado.", "By the time we arrived, they had already left.", "Su salida ocurrió antes de nuestra llegada.", "Para cuando + anterioridad."),
            ("Tan pronto como dispongamos de los datos, avisaremos.", "As soon as we have the data, we will let you know.", "Comunicaremos la información inmediatamente después de obtenerla.", "La subordinada temporal futura lleva subjuntivo."),
            ("De haberlo sabido antes, habría actuado de otro modo.", "Had I known earlier, I would have acted differently.", "Si hubiera tenido conocimiento previo, mi acción habría sido distinta.", "De + infinitivo compuesto equivale aquí a si hubiera."),
            ("Una vez resueltas las dudas, procederemos.", "Once the doubts have been resolved, we will proceed.", "Cuando las cuestiones pendientes estén aclaradas, continuaremos.", "Participio absoluto expresa una circunstancia previa."),
            ("A medida que avance el proyecto, revisaremos el plan.", "As the project progresses, we will revise the plan.", "Iremos modificando lo previsto conforme progrese el trabajo.", "A medida que expresa progresión simultánea."),
            ("No bien terminó la reunión, sonó el teléfono.", "No sooner had the meeting ended than the phone rang.", "El teléfono sonó inmediatamente tras finalizar la reunión.", "No bien es un conector temporal, frecuente en América.")
        ]),
        advancedUnit("nominalization", "Estilo escrito formal", "Nominalizaciones, precisión y concisión", "doc.text", [
            ("La puesta en marcha requiere recursos adicionales.", "Implementation requires additional resources.", "Iniciar el funcionamiento exige más medios.", "Puesta en marcha nominaliza poner en marcha."),
            ("El incumplimiento del plazo tendrá consecuencias.", "Failure to meet the deadline will have consequences.", "No respetar la fecha prevista provocará efectos.", "Incumplimiento es nombre de incumplir."),
            ("La mejora de la accesibilidad beneficia a todos.", "Improving accessibility benefits everyone.", "Hacer algo más accesible ayuda al conjunto de personas.", "Mejora de transforma una acción en sustantivo."),
            ("La falta de coordinación retrasó la entrega.", "Lack of coordination delayed delivery.", "El equipo entregó más tarde porque no se organizó adecuadamente.", "La nominalización concentra la causa."),
            ("La revisión de los criterios sigue pendiente.", "Review of the criteria is still pending.", "Todavía queda por reconsiderar las pautas utilizadas.", "Revisión de convierte revisar en nombre."),
            ("Es imprescindible una justificación detallada.", "A detailed justification is essential.", "Se necesita una explicación completa de las razones.", "Justificación deriva de justificar.")
        ]),
        advancedUnit("idioms", "Locuciones y expresiones", "Uso figurado natural", "quote.bubble", [
            ("No hay que tirar la toalla.", "We shouldn't throw in the towel.", "No debemos abandonar el esfuerzo.", "Tirar la toalla significa rendirse."),
            ("Le dio muchas vueltas antes de decidir.", "They thought it over a lot before deciding.", "Reflexionó repetidamente sobre el asunto.", "Darle vueltas significa pensar mucho en algo."),
            ("El asunto sigue en el aire.", "The matter is still up in the air.", "La cuestión continúa sin resolución.", "Estar en el aire significa estar sin decidir."),
            ("No quiero meter la pata.", "I don't want to put my foot in it.", "Quiero evitar cometer un error inoportuno.", "Meter la pata es informal."),
            ("Lo dejó todo en manos del equipo.", "They left everything in the team's hands.", "Delegó toda la responsabilidad en el grupo.", "Dejar en manos de significa confiar o delegar."),
            ("Hay que poner los pies en la tierra.", "We need to be realistic.", "Debemos afrontar la situación con realismo.", "Poner los pies en la tierra es una metáfora establecida.")
        ]),
        advancedUnit("regional", "Español regional", "México, España y otros usos", "globe.americas", [
            ("Ahorita te marco.", "I'll call you in a bit.", "En México, prometo llamarte pronto; el momento exacto depende del contexto.", "Ahorita es flexible y marcar puede significar llamar por teléfono."),
            ("La neta, estuvo buenísimo.", "Honestly, it was really great.", "En un registro mexicano informal, digo que de verdad fue excelente.", "La neta es coloquial en México."),
            ("Me quedé de piedra.", "I was stunned.", "La sorpresa me dejó sin reacción.", "Quedarse de piedra expresa asombro."),
            ("¿Me pasas el ordenador?", "Can you pass me the computer?", "En España, pido informalmente que me acerquen la computadora.", "Ordenador es común en España."),
            ("Nos tomamos un café en cuanto puedas.", "We'll have coffee as soon as you can.", "Propongo reunirnos cuando tengas disponibilidad.", "Una invitación informal flexible."),
            ("¡Qué lío se ha armado!", "What a mess has arisen!", "La situación se ha vuelto muy complicada.", "Lío y armarse un lío son coloquiales.")
        ]),
        advancedUnit("culture_discussion", "Cultura y sociedad", "Analizar perspectivas y pertenencia", "globe", [
            ("La identidad no se reduce al lugar de nacimiento.", "Identity cannot be reduced to place of birth.", "El origen geográfico no explica por sí solo quién es una persona.", "Reducirse a limita algo a un único aspecto."),
            ("La tradición se ha ido transformando con el tiempo.", "Tradition has gradually changed over time.", "Las costumbres se han modificado de manera progresiva.", "Ir + gerundio expresa cambio gradual."),
            ("Las experiencias migratorias son muy diversas.", "Migration experiences are highly varied.", "Las vivencias de quienes se trasladan a otro país difieren mucho.", "Migratorio se relaciona con migración."),
            ("La convivencia exige reconocer otras perspectivas.", "Coexistence requires acknowledging other perspectives.", "Vivir juntos supone aceptar distintos puntos de vista.", "Convivencia significa vida compartida."),
            ("El patrimonio cultural refleja una memoria colectiva.", "Cultural heritage reflects a collective memory.", "Los bienes y prácticas culturales expresan recuerdos de la comunidad.", "Patrimonio cultural abarca manifestaciones materiales e inmateriales."),
            ("Resulta difícil generalizar sin perder matices.", "It is hard to generalize without losing nuance.", "Al formular una regla amplia, pueden omitirse diferencias importantes.", "Matiz es una distinción sutil.")
        ]),
        advancedUnit("professional", "Interlocución profesional", "Gestionar desacuerdos y responsabilidades", "briefcase", [
            ("Quisiera retomar un punto que quedó pendiente.", "I'd like to revisit a point that remained unresolved.", "Deseo volver a tratar una cuestión no concluida.", "Retomar significa volver a ocuparse de algo."),
            ("La propuesta está supeditada a la aprobación final.", "The proposal is subject to final approval.", "Solo podrá avanzar si recibe la autorización definitiva.", "Supeditar a significa hacer depender de."),
            ("Nos consta que se enviaron los archivos.", "We have confirmation that the files were sent.", "Tenemos certeza documentada del envío.", "Constar expresa conocimiento establecido."),
            ("Sería oportuno aclarar las responsabilidades.", "It would be appropriate to clarify responsibilities.", "Conviene definir a quién corresponde cada obligación.", "Oportuno significa adecuado a la circunstancia."),
            ("Daremos seguimiento a las tareas acordadas.", "We will follow up on the agreed tasks.", "Supervisaremos cómo avanzan los compromisos.", "Dar seguimiento es muy común en América."),
            ("Queda por concretar el presupuesto definitivo.", "The final budget still needs to be settled.", "Todavía debemos determinar el coste exacto acordado.", "Quedar por + infinitivo marca una acción pendiente.")
        ]),
        advancedUnit("emotion", "Emociones y relatos", "Expresión precisa de estados interiores", "heart", [
            ("Me embargó una mezcla de alivio y tristeza.", "I was overcome by a mixture of relief and sadness.", "Sentí intensamente dos emociones, una de descanso y otra de pesar.", "Embargar puede significar dominar emocionalmente."),
            ("No pude evitar sentir cierta nostalgia.", "I couldn't help feeling somewhat nostalgic.", "Me resultó inevitable echar de menos el pasado.", "No poder evitar + infinitivo expresa inevitabilidad."),
            ("Me desconcertó su reacción inesperada.", "Their unexpected reaction bewildered me.", "Su respuesta me dejó confundido.", "Desconcertar significa causar perplejidad."),
            ("Me reconfortó saber que no estaba solo.", "It comforted me to know I was not alone.", "El saber que tenía compañía me dio consuelo.", "Reconfortar significa aliviar o dar ánimo."),
            ("Me daba reparo sacar el tema.", "I was reluctant to bring the subject up.", "Sentía cierta incomodidad al introducir esa cuestión.", "Dar reparo expresa reserva o vergüenza."),
            ("Agradecí que me escucharan sin juzgarme.", "I appreciated being listened to without judgment.", "Valoré que atendieran a mis palabras sin condenarme.", "Agradecer que suele llevar subjuntivo.")
        ]),
        advancedUnit("science", "Comunicar conceptos complejos", "Causas, mecanismos y limitaciones", "atom", [
            ("El mecanismo subyacente aún no se comprende del todo.", "The underlying mechanism is not yet fully understood.", "Todavía no se entiende completamente el proceso que origina el fenómeno.", "Subyacente significa que está en la base."),
            ("La correlación no implica causalidad.", "Correlation does not imply causation.", "Que dos variables cambien juntas no prueba que una cause la otra.", "Implicar significa entrañar una consecuencia."),
            ("El modelo simplifica deliberadamente la realidad.", "The model deliberately simplifies reality.", "La representación omite conscientemente ciertos detalles.", "Deliberadamente significa de propósito."),
            ("Los datos requieren un análisis más exhaustivo.", "The data requires a more thorough analysis.", "Hace falta examinar la información con mayor profundidad.", "Exhaustivo implica tratar todos los aspectos pertinentes."),
            ("Se ha propuesto un enfoque complementario.", "A complementary approach has been proposed.", "Se sugiere otro método que puede aportar algo al anterior.", "Complementario añade sin sustituir necesariamente."),
            ("Toda conclusión debe interpretarse en su contexto.", "Every conclusion must be interpreted in its context.", "Es necesario entender los resultados según las condiciones que los rodean.", "Contexto delimita el significado de una afirmación.")
        ])
    ]
    static let c2Extra: [Unit] = [
        advancedUnit("rhetoric", "Retórica y énfasis", "Recursos para persuadir y reformular", "text.quote", [
            ("No es tanto una cuestión de cantidad como de calidad.", "It is less a question of quantity than of quality.", "Lo esencial no es cuánto hay, sino qué tan bueno es.", "No tanto… como contrapone grados de importancia."),
            ("Si algo queda claro, es que no basta con improvisar.", "If anything is clear, it is that improvising is not enough.", "Lo que resulta especialmente evidente es la insuficiencia de actuar sin preparación.", "La construcción hendida focaliza la conclusión."),
            ("Qué duda cabe de que la situación ha cambiado.", "There can be no doubt that the situation has changed.", "Subrayo que el cambio es indiscutible.", "Qué duda cabe es una expresión enfática."),
            ("Ni que decir tiene que agradezco la ayuda.", "Needless to say, I appreciate the help.", "Considero evidente mi agradecimiento.", "Ni que decir tiene presupone algo manifiesto."),
            ("Bien mirado, el problema es otro.", "On closer inspection, the problem is something else.", "Tras examinarlo mejor, descubro que la cuestión principal es distinta.", "Bien mirado introduce reconsideración."),
            ("Valga como ejemplo lo ocurrido ayer.", "Let what happened yesterday serve as an example.", "Propongo el hecho de ayer para ilustrar la idea.", "Valga es subjuntivo de valor exhortativo.")
        ]),
        advancedUnit("polysemy", "Polisemia y precisión léxica", "Elegir el sentido adecuado al contexto", "character.book.closed", [
            ("El fallo del tribunal sorprendió a todos.", "The court's ruling surprised everyone.", "La resolución judicial produjo sorpresa general.", "Fallo puede ser sentencia judicial o error técnico."),
            ("El cuadro que describe el informe es preocupante.", "The picture described in the report is worrying.", "La situación global representada en el documento causa inquietud.", "Cuadro puede designar pintura, tabla o situación."),
            ("La empresa acusa una caída de ventas.", "The company is experiencing a drop in sales.", "La organización muestra señales de una disminución comercial.", "Acusar puede significar manifestar o experimentar."),
            ("El asunto reviste especial importancia.", "The matter is especially important.", "La cuestión posee una relevancia particular.", "Revestir puede significar presentar una cualidad."),
            ("Su intervención fue sumamente oportuna.", "Their intervention was extremely timely.", "Actuó o habló en un momento muy adecuado.", "Oportuno no equivale siempre a oportunista."),
            ("La medida pretende paliar los efectos.", "The measure aims to mitigate the effects.", "La acción intenta reducir las consecuencias negativas.", "Paliar es atenuar, no necesariamente eliminar.")
        ]),
        advancedUnit("irony", "Ironía y lectura implícita", "Interpretar el tono según el contexto", "theatermasks", [
            ("¡Menuda puntualidad!", "Some punctuality!", "Si alguien acaba de llegar tarde, esto puede ser un reproche irónico.", "Menudo intensifica; la ironía depende del contexto."),
            ("Pues sí que hemos avanzado.", "Well, we certainly have made progress.", "Si nada ha cambiado, puede insinuar frustración irónica.", "Pues sí que puede reforzar una ironía o un énfasis literal."),
            ("No es precisamente lo que esperaba.", "It isn't exactly what I was expecting.", "Sugiero de forma contenida que la realidad me ha decepcionado.", "Precisamente en negación atenúa una crítica."),
            ("Se nota que lo has pensado mucho.", "I can tell you've given it a lot of thought.", "Ante una decisión precipitada, podría ser un comentario sarcástico.", "La intención depende de la entonación y los hechos."),
            ("Digamos que tiene margen de mejora.", "Let's say it has room for improvement.", "Formulo una crítica sin decir directamente que algo está mal.", "Digamos que introduce una valoración suavizada."),
            ("No estaría de más que avisaras la próxima vez.", "It wouldn't hurt if you let us know next time.", "Pido que se informe con antelación y quizá expreso una queja leve.", "No estaría de más es una sugerencia mitigada.")
        ]),
        advancedUnit("advanced_condition", "Hipótesis complejas", "Contrafactuales, condiciones y consecuencias", "arrow.triangle.branch", [
            ("De no ser por tu ayuda, no lo habría logrado.", "Had it not been for your help, I wouldn't have succeeded.", "Sin tu apoyo, el resultado positivo no habría ocurrido.", "De no ser por expresa condición contrafactual."),
            ("Aun si se confirmara, quedaría mucho por explicar.", "Even if it were confirmed, much would remain to explain.", "La confirmación hipotética no resolvería todas las dudas.", "Aun si + subjuntivo presenta una concesión hipotética."),
            ("Salvo que surja un imprevisto, seguiremos adelante.", "Unless something unexpected comes up, we'll proceed.", "Continuaremos con el plan excepto si ocurre algo inesperado.", "Salvo que exige normalmente subjuntivo."),
            ("Con tal de que funcione, podemos modificar el diseño.", "Provided it works, we can change the design.", "Aceptamos alterar la propuesta si se cumple esa única condición.", "Con tal de que introduce una condición suficiente."),
            ("Si hubiera más tiempo, quizá lo habríamos revisado mejor.", "If there were more time, perhaps we would have reviewed it more thoroughly.", "Una limitación temporal persistente pudo afectar una revisión pasada.", "La hipótesis mixta combina condición y resultado en tiempos distintos."),
            ("En caso de que se aplace, habrá que reorganizarlo todo.", "Should it be postponed, everything will have to be reorganized.", "Si se modifica la fecha, será necesario ajustar todos los planes.", "En caso de que lleva subjuntivo.")
        ]),
        advancedUnit("literary", "Narrativa y prosa literaria", "Perspectiva, imágenes y ritmo", "book.pages", [
            ("La ciudad despertaba entre brumas.", "The city was waking amid mists.", "La mañana se describe como si el espacio urbano cobrara vida.", "Personificación: atribuir a la ciudad una acción humana."),
            ("A cada paso, el silencio se hacía más denso.", "With each step, the silence grew heavier.", "La ausencia de ruido parecía intensificarse progresivamente.", "Denso se usa metafóricamente para dar peso al silencio."),
            ("Apenas quedaba un vestigio de lo que había sido.", "Barely a trace remained of what it had once been.", "Casi nada sobrevivía de su estado anterior.", "Vestigio es una huella o resto."),
            ("El recuerdo, lejos de disiparse, cobraba fuerza.", "The memory, far from fading, was growing stronger.", "En vez de desaparecer, la memoria se volvía más intensa.", "Cobrar fuerza significa intensificarse."),
            ("Sin saber por qué, volvió la vista atrás.", "Without knowing why, they looked back.", "Miró hacia lo que dejaba, sin comprender el motivo.", "Volver la vista puede ser literal o evocativo."),
            ("El tiempo parecía haberse detenido.", "Time seemed to have stopped.", "La percepción del transcurso temporal era la de una pausa absoluta.", "Infinitivo compuesto tras parecer expresa anterioridad aparente.")
        ]),
        advancedUnit("discourse", "Marcadores discursivos finos", "Organizar y modular el discurso", "text.alignleft", [
            ("Ahora bien, eso no resuelve la cuestión de fondo.", "That said, it does not address the fundamental issue.", "Introduzco una reserva ante lo expuesto anteriormente.", "Ahora bien introduce un contraste argumentativo."),
            ("Dicho sea de paso, nadie había previsto ese resultado.", "Incidentally, nobody had anticipated that outcome.", "Añado un comentario secundario a la exposición.", "Dicho sea de paso marca una digresión."),
            ("A decir verdad, nunca me convenció del todo.", "Truth be told, it never fully convinced me.", "Reconozco con franqueza que mantuve reservas.", "A decir verdad expresa sinceridad."),
            ("En buena medida, el éxito se debe al equipo.", "To a large extent, the success is due to the team.", "Una parte importante del logro corresponde al grupo.", "En buena medida expresa alcance parcial amplio."),
            ("Sea dicho sin ánimo de ofender.", "I say this with no intention of causing offense.", "Aclaro que el comentario no pretende resultar insultante.", "Sea dicho es una fórmula mitigadora."),
            ("A fin de cuentas, lo importante es el resultado.", "At the end of the day, what matters is the result.", "Tras considerar todo, la prioridad es lo que se consigue.", "A fin de cuentas introduce una valoración final.")
        ]),
        advancedUnit("abstract", "Pensamiento abstracto", "Conceptos, límites y perspectivas", "brain", [
            ("La distinción resulta más bien conceptual que práctica.", "The distinction is more conceptual than practical.", "La diferencia afecta sobre todo al modo de entender las ideas, no a su aplicación.", "Más bien corrige o precisa una caracterización."),
            ("El planteamiento adolece de una falta de coherencia.", "The approach suffers from a lack of coherence.", "La propuesta presenta una deficiencia en la relación entre sus ideas.", "Adolecer de significa tener un defecto o padecerlo."),
            ("La aparente contradicción se disipa al definir los términos.", "The apparent contradiction vanishes when the terms are defined.", "La oposición deja de existir una vez que se aclaran los conceptos.", "Disiparse significa desaparecer gradualmente."),
            ("La propuesta presupone una concepción determinada del progreso.", "The proposal presupposes a particular conception of progress.", "La idea parte implícitamente de una definición concreta de avanzar.", "Presuponer significa dar por sentado previamente."),
            ("La cuestión trasciende el ámbito estrictamente individual.", "The question goes beyond the strictly individual sphere.", "El asunto tiene implicaciones que superan a una sola persona.", "Trascender significa rebasar un límite."),
            ("El alcance de la afirmación debe circunscribirse al caso analizado.", "The scope of the statement must be limited to the case studied.", "La conclusión solo debe aplicarse al ejemplo investigado.", "Circunscribir significa delimitar.")
        ]),
        advancedUnit("editing", "Revisión y concisión", "Redactar con precisión y evitar redundancias", "pencil.and.outline", [
            ("Conviene prescindir de los detalles superfluos.", "It is worth omitting superfluous details.", "Es recomendable eliminar datos que no aportan nada necesario.", "Prescindir de significa no utilizar; superfluo es innecesario."),
            ("La formulación da pie a interpretaciones ambiguas.", "The wording lends itself to ambiguous interpretations.", "La frase puede entenderse de varias formas poco claras.", "Dar pie a significa propiciar."),
            ("El segundo párrafo redunda en lo ya expuesto.", "The second paragraph repeats what has already been said.", "La parte siguiente insiste sin añadir contenido sustancial.", "Redundar en puede significar volver sobre algo."),
            ("Una reformulación evitaría la falsa equivalencia.", "Rephrasing would avoid the false equivalence.", "Expresar la idea de otro modo impediría equiparar cosas distintas.", "Reformular significa expresar nuevamente con otra forma."),
            ("La conclusión se desprende de las premisas, no al revés.", "The conclusion follows from the premises, not the other way round.", "El razonamiento debe llevar de las bases al resultado.", "Al revés indica orden o relación invertida."),
            ("Sería preferible explicitar el supuesto de partida.", "It would be preferable to make the initial assumption explicit.", "Conviene expresar claramente la idea que se da por sentada.", "Explicitar significa hacer explícito.")
        ]),
        advancedUnit("mediation", "Mediación y síntesis", "Reformular perspectivas enfrentadas", "person.3", [
            ("Si te he entendido bien, cuestionas el procedimiento, no el objetivo.", "If I understand you correctly, you're questioning the procedure, not the goal.", "Compruebo que la objeción se dirige al método y no a la finalidad.", "Si te he entendido bien verifica la interpretación."),
            ("Ambas posturas coinciden en lo esencial, aunque difieran en los medios.", "Both positions agree on essentials, although they differ on the means.", "Los dos puntos de vista comparten el objetivo, pero no el camino.", "Diferir en significa discrepar respecto de algo."),
            ("La discrepancia radica en cómo se distribuye la responsabilidad.", "The disagreement lies in how responsibility is distributed.", "La causa de la divergencia es el reparto de obligaciones.", "Radicar en significa residir en."),
            ("Cabe formular el problema en términos menos polarizados.", "The problem could be framed in less polarized terms.", "Es posible presentar la cuestión evitando posiciones extremas.", "Formular en términos indica cómo expresar."),
            ("Propongo distinguir entre lo negociable y lo irrenunciable.", "I propose distinguishing between what is negotiable and what is non-negotiable.", "Sugiero separar aquello que admite concesiones de lo que no puede abandonarse.", "Irrenunciable es aquello a lo que no se quiere o no se puede renunciar."),
            ("Podemos discrepar sin atribuirnos malas intenciones.", "We can disagree without attributing bad intentions to each other.", "Es posible mantener opiniones distintas sin sospechar motivos negativos.", "Atribuir a alguien implica asignarle algo.")
        ])
    ]
}
