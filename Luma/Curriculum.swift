import Foundation

struct Phrase: Identifiable, Hashable {
    let id: String
    let spanish: String
    let english: String
    let symbol: String
    let note: String
    var gloss: String? = nil
}
struct Unit: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let phrases: [Phrase]
}
struct Adventure: Identifiable {
    let id: String
    let title: String
    let place: String
    let symbol: String
    let prerequisite: String
    let turns: [Turn]
}
struct Turn: Identifiable {
    let id: String
    let speaker: String
    let line: String
    let meaning: String
    let question: String
    let answer: String
    let choices: [String]
    let explanation: String
}
enum Curriculum {
    static func unit(_ id: String, _ title: String, _ subtitle: String, _ symbol: String, _ rows: [(String,String,String,String)]) -> Unit {
        Unit(id: id, title: title, subtitle: subtitle, symbol: symbol, phrases: rows.enumerated().map { i, r in
            Phrase(id: "\(id)-\(i)", spanish: r.0, english: r.1, symbol: r.2, note: r.3)
        })
    }
    static let foundations: [Unit] = [
        unit("hello", "First words", "Greetings & introductions", "hand.wave", [
            ("Hola","Hello","hand.wave","Use hola at any time of day."),
            ("Buenos días","Good morning","sunrise","Use before midday."),
            ("Buenas tardes","Good afternoon","sun.max","A common afternoon greeting."),
            ("Muchas gracias","Thank you very much","heart","Gracias means thank you."),
            ("Por favor","Please","hands.clap","Add this to a request."),
            ("Mucho gusto","Nice to meet you","person.2","A friendly introduction.")
        ]),
        unit("cafe", "At the café", "Order something delicious", "cup.and.saucer", [
            ("El café","The coffee","cup.and.saucer","El is the masculine form of 'the'."),
            ("El agua","The water","drop","Agua is feminine, but uses el in the singular."),
            ("Quiero un café","I want a coffee","cup.and.saucer.fill","Quiero comes from querer, to want."),
            ("Sin leche","Without milk","carton","Sin means without."),
            ("La cuenta, por favor","The bill, please","receipt","A polite way to ask for the check."),
            ("¿Cuánto cuesta?","How much does it cost?","tag","Use for a single item.")
        ]),
        unit("people", "Meet someone", "Make a connection", "person.2", [
            ("¿Cómo te llamas?","What's your name?","person.crop.circle.badge.questionmark","Informal, friendly speech."),
            ("Me llamo Luis","My name is Luis","person.text.rectangle","Literally, I call myself Luis."),
            ("¿De dónde eres?","Where are you from?","globe","Use eres when speaking informally."),
            ("Soy de Estados Unidos","I'm from the United States","globe.americas","Soy is from ser, used for identity."),
            ("Estoy bien","I'm fine","face.smiling","Estoy is from estar, used for states."),
            ("Hasta luego","See you later","hand.wave","A common farewell.")
        ]),
        unit("city", "Find your way", "Navigate a new city", "map", [
            ("¿Dónde está el baño?","Where is the bathroom?","location","Dónde asks where."),
            ("A la izquierda","To the left","arrow.left","Use a la before izquierda."),
            ("A la derecha","To the right","arrow.right","Derecha means right."),
            ("Todo recto","Straight ahead","arrow.up","A common way to give directions."),
            ("La estación","The station","tram","Estación is feminine."),
            ("Estoy perdido","I'm lost","map","Say perdida if you use feminine agreement.")
        ]),
        unit("food", "At the market", "Food & everyday shopping", "basket", [
            ("La manzana","The apple","leaf.fill","La is the feminine form of 'the'."),
            ("El pan","The bread","birthday.cake","Pan is masculine."),
            ("El arroz","The rice","bowl","Arroz is masculine."),
            ("Una botella de agua","A bottle of water","waterbottle","Una agrees with botella."),
            ("¿Tiene huevos?","Do you have eggs?","cart","Tiene is polite/formal here."),
            ("No, gracias","No, thank you","hand.raised","A polite way to decline.")
        ]),
        unit("time", "Make plans", "Days, time & invitations", "calendar", [
            ("Hoy","Today","calendar","Use hoy for the current day."),
            ("Mañana","Tomorrow","sun.horizon","Mañana can also mean morning."),
            ("Ahora","Now","clock","Use ahora for right now."),
            ("¿Qué hora es?","What time is it?","clock","Use es, even though the answer may be plural."),
            ("A las tres","At three o'clock","clock.badge","Use a las with most hours."),
            ("Nos vemos mañana","See you tomorrow","calendar.badge.clock","Nos vemos is a friendly goodbye.")
        ]),
        unit("help", "Travel essentials", "Ask for help confidently", "suitcase", [
            ("Necesito ayuda","I need help","hand.raised","Necesito is from necesitar."),
            ("No entiendo","I don't understand","questionmark.bubble","Useful when someone speaks too quickly."),
            ("¿Puede repetir?","Can you repeat that?","repeat","A polite request."),
            ("Más despacio, por favor","More slowly, please","tortoise","Más means more."),
            ("¿Habla inglés?","Do you speak English?","bubble.left.and.bubble.right","Formal address."),
            ("¿Dónde está el hotel?","Where is the hotel?","building.2","Está locates a place.")
        ]),
        unit("art", "Talk about art", "Creative work & interests", "paintpalette", [
            ("Soy artista","I'm an artist","paintpalette","Artista works for masculine or feminine speakers."),
            ("Me gusta dibujar","I like drawing","pencil.tip","Me gusta expresses what you like."),
            ("El color","The color","circle.lefthalf.filled","Color is masculine."),
            ("La luz","The light","sun.max","Luz is feminine."),
            ("Estoy trabajando","I'm working","laptopcomputer","Estar + gerund describes an ongoing action."),
            ("Es muy interesante","It's very interesting","sparkles","Muy means very.")
        ]),
        unit("numbers", "Numbers & prices", "Count, ask prices and quantities", "number", [
            ("Uno, dos, tres", "One, two, three", "number", "Numbers take no article when counting."),
            ("Diez", "Ten", "number", "Ten is diez."),
            ("Veinte", "Twenty", "number", "Twenty-one is veintiuno."),
            ("Cien pesos", "One hundred pesos", "banknote", "Use cien for exactly 100."),
            ("Doscientos pesos", "Two hundred pesos", "banknote", "Hundreds agree in gender where needed."),
            ("¿Cuántos necesitas?", "How many do you need?", "questionmark.circle", "Cuántos agrees with the noun understood.")
        ]),
        unit("articles", "Gender & articles", "El, la, los and las", "textformat", [
            ("El libro", "The book", "book", "Many nouns ending in -o are masculine."),
            ("La mesa", "The table", "table.furniture", "Many nouns ending in -a are feminine."),
            ("Los libros", "The books", "books.vertical", "Masculine plural uses los."),
            ("Las mesas", "The tables", "table.furniture", "Feminine plural uses las."),
            ("Un problema", "A problem", "exclamationmark.circle", "Problema is masculine despite -a."),
            ("Una ciudad", "A city", "building.2", "Learn noun gender with its article.")
        ])
    ]
    static let grammarA: [Unit] = [
        unit("ser", "Identity with ser", "Describe people, origins and things", "person.crop.circle", [
            ("Yo soy mexicano", "I am Mexican", "person", "Soy is first-person singular."),
            ("Tú eres amable", "You are kind", "person.2", "Eres is informal singular."),
            ("Ella es médica", "She is a doctor", "cross.case", "Es serves él, ella and usted."),
            ("Somos amigos", "We are friends", "person.2", "Somos is first-person plural."),
            ("Ellos son estudiantes", "They are students", "graduationcap", "Son is third-person plural."),
            ("La mesa es grande", "The table is big", "table.furniture", "Ser describes an identifying quality.")
        ]),
        unit("estar", "States & locations", "Feelings, locations and conditions", "location", [
            ("Estoy cansado", "I am tired", "moon", "Use estar for many temporary states."),
            ("Estás aquí", "You are here", "location", "Estás is informal singular."),
            ("Ella está contenta", "She is happy", "face.smiling", "Adjectives agree with the person."),
            ("Estamos en casa", "We are at home", "house", "Estar expresses location."),
            ("Los libros están allí", "The books are over there", "books.vertical", "Están is third-person plural."),
            ("La puerta está abierta", "The door is open", "door.left.hand.open", "Estar can describe a resultant state.")
        ]),
        unit("presentar", "Present tense: -ar", "Regular verbs and daily routines", "sunrise", [
            ("Trabajo en casa", "I work at home", "laptopcomputer", "Yo: -ar verbs normally end in -o."),
            ("Hablas español", "You speak Spanish", "bubble.left", "Tú: -as."),
            ("Ella compra pan", "She buys bread", "basket", "Él/ella/usted: -a."),
            ("Estudiamos juntos", "We study together", "book", "Nosotros: -amos."),
            ("Ellos trabajan mucho", "They work a lot", "person.2", "Ellos/ustedes: -an."),
            ("No necesito café", "I do not need coffee", "cup.and.saucer", "Place no before the conjugated verb.")
        ]),
        unit("presenter", "Present tense: -er and -ir", "Eat, live, read and write", "book", [
            ("Como arroz", "I eat rice", "fork.knife", "Regular -er yo ends in -o."),
            ("Bebes agua", "You drink water", "drop", "Regular -er tú ends in -es."),
            ("Lee un libro", "He reads a book", "book", "Third-person -er ends in -e."),
            ("Vivimos en México", "We live in Mexico", "house", "Regular -ir nosotros ends in -imos."),
            ("Escriben mensajes", "They write messages", "message", "Third-person plural -ir ends in -en."),
            ("Comemos juntos", "We eat together", "fork.knife", "Regular -er nosotros ends in -emos.")
        ]),
        unit("questions", "Ask better questions", "Qué, quién, cuándo, dónde and por qué", "questionmark.bubble", [
            ("¿Qué haces?", "What are you doing?", "questionmark", "Qué asks what."),
            ("¿Quién es?", "Who is it?", "person.crop.circle", "Quién asks who."),
            ("¿Cuándo llegas?", "When do you arrive?", "calendar", "Cuándo asks when."),
            ("¿Por qué estudias español?", "Why do you study Spanish?", "questionmark.circle", "Por qué is written as two words in questions."),
            ("¿Cómo funciona?", "How does it work?", "gearshape", "Cómo asks how."),
            ("¿Cuál prefieres?", "Which one do you prefer?", "list.bullet", "Cuál asks which one.")
        ]),
        unit("family", "Family & descriptions", "Possessives and adjective agreement", "person.3", [
            ("Mi madre es amable", "My mother is kind", "heart", "Mi means my before singular nouns."),
            ("Mis padres viven aquí", "My parents live here", "house", "Mis before plural nouns."),
            ("Tu hermano es alto", "Your brother is tall", "person", "Tu without an accent is possessive."),
            ("Nuestra casa es pequeña", "Our house is small", "house", "Nuestra agrees with casa."),
            ("Mis amigas son divertidas", "My female friends are fun", "person.2", "Plural feminine adjective ends in -as."),
            ("Su familia es grande", "Their family is big", "person.3", "Su can mean his, her, your formal or their.")
        ]),
        unit("tener", "Have & need", "Tener, tener que and common expressions", "hand.raised", [
            ("Tengo hambre", "I am hungry", "fork.knife", "Spanish literally says I have hunger."),
            ("Tengo sed", "I am thirsty", "drop", "Tener sed expresses thirst."),
            ("Tienes razón", "You are right", "checkmark.circle", "Tener razón is a fixed expression."),
            ("Tenemos tiempo", "We have time", "clock", "Tenemos is regular for nosotros."),
            ("Tengo que trabajar", "I have to work", "laptopcomputer", "Tener que + infinitive expresses obligation."),
            ("¿Cuántos años tienes?", "How old are you?", "calendar", "Spanish uses tener for age.")
        ]),
        unit("ir", "Going places & plans", "Ir and the near future", "airplane", [
            ("Voy al centro", "I am going downtown", "building.2", "A + el becomes al."),
            ("Vas a la playa", "You are going to the beach", "sun.max", "Vas is informal singular."),
            ("Vamos a comer", "We are going to eat", "fork.knife", "Ir a + infinitive expresses future plans."),
            ("Van a llegar mañana", "They are going to arrive tomorrow", "calendar", "Van is third-person plural."),
            ("Voy a estudiar español", "I am going to study Spanish", "book", "Use infinitive after a."),
            ("¿Adónde vamos?", "Where are we going?", "map", "Adónde asks destination.")
        ]),
        unit("want", "Preferences & ability", "Querer, poder and gustar", "heart", [
            ("Quiero aprender", "I want to learn", "book", "Querer changes e to ie in many forms."),
            ("Puedes hablar", "You can speak", "mic", "Poder changes o to ue in many forms."),
            ("No puedo ir", "I cannot go", "xmark.circle", "Puedo + infinitive."),
            ("Me gustan los libros", "I like books", "books.vertical", "Gustan agrees with plural libros."),
            ("Me gusta viajar", "I like traveling", "airplane", "Gusta is singular with an infinitive."),
            ("¿Te gusta cocinar?", "Do you like cooking?", "fork.knife", "Te refers to the person who likes something.")
        ]),
        unit("reflexive", "Daily routines", "Reflexive verbs and habits", "alarm", [
            ("Me levanto temprano", "I get up early", "sunrise", "Me marks a reflexive yo action."),
            ("Te duchas por la mañana", "You shower in the morning", "drop", "Te marks tú."),
            ("Se viste rápido", "She gets dressed quickly", "tshirt", "Vestirse changes e to i here."),
            ("Nos acostamos tarde", "We go to bed late", "bed.double", "Nos with nosotros."),
            ("Me cepillo los dientes", "I brush my teeth", "mouth", "Use the definite article with body parts here."),
            ("Se levantan a las siete", "They get up at seven", "alarm", "Se is used with third-person plural.")
        ]),
        unit("hay", "Describe a place", "Hay, estar and location words", "house", [
            ("Hay una farmacia cerca", "There is a pharmacy nearby", "cross.case", "Hay means there is or there are."),
            ("Hay dos hoteles", "There are two hotels", "building.2", "Hay does not change for plural."),
            ("El hotel está lejos", "The hotel is far away", "building.2", "Use estar for a specific location."),
            ("La silla está junto a la mesa", "The chair is next to the table", "chair", "Junto a means next to."),
            ("El gato está debajo de la cama", "The cat is under the bed", "cat", "Debajo de means under."),
            ("No hay problema", "There is no problem", "checkmark.circle", "No precedes hay.")
        ]),
        unit("object", "Object pronouns", "Lo, la, los, las, le and me", "arrow.left.arrow.right", [
            ("Lo veo", "I see him", "eye", "Lo can replace a masculine direct object."),
            ("La conozco", "I know her", "person", "La replaces a feminine direct object."),
            ("Los compro", "I buy them", "cart", "Los replaces masculine plural objects."),
            ("Le doy el libro", "I give him the book", "book", "Le is indirect; it can also mean her or you formal."),
            ("Me llama", "She calls me", "phone", "Me can be a direct or indirect object."),
            ("Te lo digo", "I tell it to you", "bubble.left", "Indirect object precedes direct object.")
        ])
    ]
    static let grammarB: [Unit] = [
        unit("preterite", "Past events: regular verbs", "Completed actions in the past", "clock.arrow.circlepath", [
            ("Ayer trabajé", "Yesterday I worked", "laptopcomputer", "Regular -ar yo uses -é."),
            ("Compraste pan", "You bought bread", "basket", "Tú -ar uses -aste."),
            ("Ella llegó tarde", "She arrived late", "clock", "Third-person -ar uses -ó."),
            ("Comí en casa", "I ate at home", "fork.knife", "Regular -er/-ir yo uses -í."),
            ("Vivimos allí dos años", "We lived there two years", "house", "Vivimos can be present or preterite; context matters."),
            ("Ellos escribieron cartas", "They wrote letters", "envelope", "Third-person plural -er/-ir uses -ieron.")
        ]),
        unit("pastirregular", "Past events: irregular verbs", "Fui, hice, tuve and pude", "clock.arrow.circlepath", [
            ("Fui al mercado", "I went to the market", "basket", "Fui is the preterite of ir or ser."),
            ("Hice la tarea", "I did the homework", "pencil", "Hacer has the stem hic- in most preterite forms."),
            ("Tuve una reunión", "I had a meeting", "person.2", "Tener becomes tuv-."),
            ("Pude terminar", "I was able to finish", "checkmark.circle", "Poder becomes pud-."),
            ("Dijo la verdad", "He told the truth", "bubble.left", "Decir has a special stem and endings."),
            ("Vine temprano", "I came early", "sunrise", "Venir becomes vin-.")
        ]),
        unit("imperfect", "Past habits & descriptions", "The imperfect tense", "clock", [
            ("Cuando era niño, dibujaba", "When I was a child, I used to draw", "pencil", "Era describes background; dibujaba a repeated habit."),
            ("Vivíamos cerca del mar", "We used to live near the sea", "water.waves", "Regular -ir nosotros uses -íamos."),
            ("Hacía frío", "It was cold", "snowflake", "The imperfect describes past conditions."),
            ("Estudiabas cada día", "You used to study every day", "book", "Regular -ar tú uses -abas."),
            ("Iban a la escuela", "They used to go to school", "graduationcap", "Ir uses iba, ibas, iba, íbamos, iban."),
            ("Dormía cuando llamaste", "I was sleeping when you called", "bed.double", "Imperfect background, preterite interruption.")
        ]),
        unit("comparison", "Compare & describe", "Más, menos, tan and superlatives", "scale.3d", [
            ("Es más grande que el otro", "It is bigger than the other one", "arrow.up", "Más ... que expresses more than."),
            ("Es menos caro", "It is less expensive", "tag", "Menos + adjective expresses less."),
            ("Es tan bonito como el otro", "It is as beautiful as the other one", "sparkles", "Tan ... como expresses equality."),
            ("Este café es mejor", "This coffee is better", "cup.and.saucer", "Mejor means better, not más bueno."),
            ("Es el más barato", "It is the cheapest", "tag", "Article + más + adjective forms relative superlative."),
            ("Hay tantas sillas como mesas", "There are as many chairs as tables", "chair", "Tantas agrees with sillas.")
        ]),
        unit("commands", "Give directions & requests", "Informal and formal commands", "hand.point.right", [
            ("Escucha con atención", "Listen carefully", "ear", "Positive tú command of escuchar."),
            ("Habla más despacio", "Speak more slowly", "waveform", "Positive tú command."),
            ("No hables tan rápido", "Do not speak so fast", "tortoise", "Negative tú uses present subjunctive."),
            ("Dime la verdad", "Tell me the truth", "bubble.left", "Di is an irregular tú command; attach me."),
            ("Pase, por favor", "Come in, please", "door.left.hand.open", "Pase is a polite usted command."),
            ("No se preocupe", "Do not worry", "heart", "Negative usted command with se.")
        ]),
        unit("porpara", "Por and para", "Reasons, purposes and destinations", "arrow.triangle.branch", [
            ("Gracias por venir", "Thank you for coming", "heart", "Por introduces a reason."),
            ("Estudio para aprender", "I study in order to learn", "book", "Para introduces purpose."),
            ("Salimos para Madrid", "We leave for Madrid", "airplane", "Para can indicate destination."),
            ("Camino por el parque", "I walk through the park", "figure.walk", "Por indicates movement through a place."),
            ("Es para ti", "It is for you", "gift", "Para marks a recipient."),
            ("Lo compré por diez euros", "I bought it for ten euros", "banknote", "Por expresses exchange or price.")
        ]),
        unit("future", "Talking about the future", "Simple future and predictions", "calendar", [
            ("Trabajaré mañana", "I will work tomorrow", "laptopcomputer", "Add -é to the infinitive."),
            ("Llegarás tarde", "You will arrive late", "clock", "Add -ás for tú."),
            ("Viviremos en España", "We will live in Spain", "house", "Add -emos for nosotros."),
            ("Tendré más tiempo", "I will have more time", "clock", "Tener uses tendr-."),
            ("Podrás hacerlo", "You will be able to do it", "checkmark.circle", "Poder uses podr-."),
            ("Habrá mucha gente", "There will be many people", "person.3", "Hay becomes habrá in future.")
        ]),
        unit("perfect", "Recent experiences", "Present perfect with haber", "clock.badge.checkmark", [
            ("He terminado", "I have finished", "checkmark.circle", "He + past participle."),
            ("Has visto la película", "You have seen the film", "film", "Ver has irregular participle visto."),
            ("Hemos comido", "We have eaten", "fork.knife", "Hemos + comido."),
            ("Han llegado", "They have arrived", "airplane", "Han + llegado."),
            ("Nunca he estado allí", "I have never been there", "map", "Nunca usually precedes haber."),
            ("He escrito un mensaje", "I have written a message", "message", "Escribir has irregular participle escrito.")
        ]),
        unit("conditional", "Politeness & possibilities", "Conditional forms and requests", "bubble.left.and.bubble.right", [
            ("Me gustaría un café", "I would like a coffee", "cup.and.saucer", "Gustaría is a polite request."),
            ("¿Podrías ayudarme?", "Could you help me?", "hand.raised", "Conditional poder: podrías."),
            ("Yo viajaría más", "I would travel more", "airplane", "Regular conditional adds -ía."),
            ("Tendríamos tiempo", "We would have time", "clock", "Tener has irregular stem tendr-."),
            ("Sería interesante", "It would be interesting", "sparkles", "Sería is conditional of ser."),
            ("¿Le importaría repetir?", "Would you mind repeating?", "repeat", "A polite formal request.")
        ]),
        unit("subjunctive", "Wishes & uncertainty", "Present subjunctive introduction", "sparkles", [
            ("Espero que estés bien", "I hope you are well", "heart", "Espero que often triggers subjunctive."),
            ("Quiero que vengas", "I want you to come", "person.2", "Different subjects: querer que + subjunctive."),
            ("Es importante que estudies", "It is important that you study", "book", "Impersonal evaluation uses subjunctive."),
            ("No creo que sea fácil", "I do not think it is easy", "brain", "Negative belief often uses subjunctive."),
            ("Ojalá haga sol", "I hope it is sunny", "sun.max", "Ojalá takes subjunctive."),
            ("Te llamo cuando llegue", "I will call you when I arrive", "phone", "Future event after cuando uses subjunctive.")
        ])
    ]
    static let intermediate: [Unit] = [
        unit("connect", "Explain opinions & ideas", "Connectors for longer conversations", "bubble.left.and.bubble.right", [
            ("Creo que es útil", "I think it is useful", "brain", "Affirmative creer que normally takes indicative."),
            ("Estoy de acuerdo", "I agree", "hand.thumbsup", "Estar de acuerdo is a fixed phrase."),
            ("No estoy de acuerdo", "I disagree", "hand.thumbsdown", "No comes before estoy."),
            ("Aunque es difícil, me gusta", "Although it is difficult, I like it", "heart", "Indicative after aunque for a known fact."),
            ("Por eso estudio cada día", "That is why I study every day", "calendar", "Por eso expresses a consequence."),
            ("Además, es divertido", "Besides, it is fun", "sparkles", "Además adds an argument.")
        ]),
        unit("stories", "Tell a story", "Narrate events and connect tenses", "text.book.closed", [
            ("Al principio no entendía", "At first I did not understand", "book", "Imperfect describes an ongoing past state."),
            ("Mientras caminaba, vi un perro", "While I was walking, I saw a dog", "dog", "Background imperfect, event preterite."),
            ("De repente empezó a llover", "Suddenly it started raining", "cloud.rain", "De repente introduces a sudden event."),
            ("Después fuimos a casa", "Afterward we went home", "house", "Fuimos indicates a completed action."),
            ("Ya había comido", "I had already eaten", "fork.knife", "Había + participle expresses earlier past."),
            ("Al final todo salió bien", "In the end everything turned out fine", "checkmark.seal", "Salió is preterite of salir.")
        ]),
        unit("work", "Professional conversations", "Meetings, requests and creative feedback", "briefcase", [
            ("¿Podemos hablar del proyecto?", "Can we talk about the project?", "briefcase", "Podemos + infinitive."),
            ("Me gustaría cambiar la composición", "I would like to change the composition", "paintpalette", "Conditional softens a suggestion."),
            ("La iluminación es demasiado oscura", "The lighting is too dark", "lightbulb", "Demasiado here modifies the adjective."),
            ("¿Puedes enviarme el archivo?", "Can you send me the file?", "doc", "Me can attach to the infinitive."),
            ("Ya he hecho los cambios", "I have already made the changes", "checkmark.circle", "Hecho is the participle of hacer."),
            ("Avísame si tienes preguntas", "Let me know if you have questions", "message", "Avísame attaches me to the positive command.")
        ]),
        unit("health", "Everyday health & appointments", "Explain symptoms and arrange help", "cross.case", [
            ("Me duele la garganta", "My throat hurts", "cross.case", "Duele agrees with singular garganta."),
            ("Me duelen las piernas", "My legs hurt", "figure.walk", "Duelen agrees with plural piernas."),
            ("Necesito una cita", "I need an appointment", "calendar", "Cita means appointment."),
            ("Desde ayer me siento mal", "I have felt unwell since yesterday", "heart", "Desde indicates a beginning point."),
            ("¿Hay una farmacia cerca?", "Is there a pharmacy nearby?", "cross.case", "Hay asks about existence."),
            ("Soy alérgico a la penicilina", "I am allergic to penicillin", "cross.case", "Use alérgica with feminine agreement.")
        ]),
        unit("household", "Life abroad", "Renting, services and daily problems", "house", [
            ("Busco un apartamento", "I am looking for an apartment", "house", "Buscar requires no por before its object."),
            ("¿Cuánto cuesta al mes?", "How much does it cost per month?", "banknote", "Al mes means per month."),
            ("¿Está incluido el internet?", "Is internet included?", "wifi", "Estar + past participle describes state."),
            ("No funciona el agua caliente", "The hot water is not working", "drop", "The subject can follow the verb."),
            ("¿Lo puede arreglar?", "Can you fix it?", "wrench", "Lo refers to the problem or object."),
            ("Quisiera renovar el contrato", "I would like to renew the contract", "doc", "Quisiera is a polite request form.")
        ]),
        unit("culture", "Culture & informal conversation", "Natural expressions and regional words", "globe", [
            ("¿Qué onda?", "What's up?", "hand.wave", "Informal Mexican greeting."),
            ("¡Qué padre!", "How cool!", "sparkles", "Common informal Mexican expression."),
            ("Vale, nos vemos", "Okay, see you", "hand.wave", "Vale is especially common in Spain."),
            ("¿Me echas una mano?", "Can you give me a hand?", "hand.raised", "An idiomatic request for help."),
            ("No pasa nada", "It's no big deal", "heart", "Common reassurance."),
            ("Cuéntame más", "Tell me more", "bubble.left", "Positive command with attached me.")
        ]),
        unit("advanced", "Hypothetical situations", "If clauses and conditional reasoning", "lightbulb", [
            ("Si tengo tiempo, te llamo", "If I have time, I will call you", "phone", "Real condition uses present indicative after si."),
            ("Si tuviera tiempo, viajaría más", "If I had time, I would travel more", "airplane", "Imperfect subjunctive + conditional."),
            ("Me encantaría que vinieras", "I would love for you to come", "heart", "Conditional main clause + imperfect subjunctive."),
            ("Si hubiera sabido, habría ido", "If I had known, I would have gone", "clock", "Past contrary-to-fact uses pluperfect subjunctive."),
            ("No sabía que venías", "I did not know that you were coming", "person.2", "Indicative for a factual event."),
            ("Dudo que hayan llegado", "I doubt they have arrived", "airplane", "Present perfect subjunctive after doubt.")
        ])
    ]
    static let units = CourseLevel.allCases.flatMap { levelUnits($0) }
    static var all: [Phrase] { units.flatMap(\.phrases) }
    static let baseScenes: [Adventure] = [
        Adventure(id: "coffee", title: "A morning in Mexico City", place: "Café · Ciudad de México", symbol: "cup.and.saucer.fill", prerequisite: "hello", turns: [
            Turn(id:"c1",speaker:"Barista",line:"¡Buenos días!",meaning:"Good morning!",question:"Greet the barista.",answer:"Buenos días",choices:["Buenos días","Hasta luego","No entiendo"],explanation:"Buenos días matches the morning greeting."),
            Turn(id:"c2",speaker:"Barista",line:"¿Qué le gustaría?",meaning:"What would you like?",question:"Ask for coffee.",answer:"Quiero un café",choices:["La cuenta, por favor","Quiero un café","Estoy perdido"],explanation:"Quiero un café is a direct request for coffee."),
            Turn(id:"c3",speaker:"Barista",line:"¿Con leche?",meaning:"With milk?",question:"Ask for it without milk.",answer:"Sin leche, por favor",choices:["Sin leche, por favor","Muchas gracias","A la derecha"],explanation:"Sin means without; por favor makes the request polite."),
            Turn(id:"c4",speaker:"Barista",line:"Aquí tiene.",meaning:"Here you are.",question:"Say thank you.",answer:"Muchas gracias",choices:["Hasta luego","¿De dónde eres?","Muchas gracias"],explanation:"Muchas gracias means thank you very much.")
        ]),
        Adventure(id: "directions", title: "A walk through the city", place: "Centro histórico", symbol: "map.fill", prerequisite: "city", turns: [
            Turn(id:"d1",speaker:"Local",line:"¿Necesita ayuda?",meaning:"Do you need help?",question:"Say that you are lost.",answer:"Estoy perdido",choices:["Estoy perdido","Estoy trabajando","Quiero un café"],explanation:"Estoy perdido means I am lost."),
            Turn(id:"d2",speaker:"Local",line:"¿Adónde va?",meaning:"Where are you going?",question:"Ask where the hotel is.",answer:"¿Dónde está el hotel?",choices:["¿Qué hora es?","¿Dónde está el hotel?","¿Cuánto cuesta?"],explanation:"Dónde asks where."),
            Turn(id:"d3",speaker:"Local",line:"Todo recto y a la derecha.",meaning:"Straight ahead and to the right.",question:"Ask them to repeat.",answer:"¿Puede repetir?",choices:["¿Tiene huevos?","¿Puede repetir?","Mucho gusto"],explanation:"¿Puede repetir? is a polite way to ask for repetition.")
        ]),
        Adventure(id: "studio", title: "Meet a local artist", place: "Art studio · Coyoacán", symbol: "paintpalette.fill", prerequisite: "art", turns: [
            Turn(id:"a1",speaker:"Artist",line:"¿A qué te dedicas?",meaning:"What do you do?",question:"Say you're an artist.",answer:"Soy artista",choices:["Estoy perdido","Soy artista","Nos vemos mañana"],explanation:"Soy artista describes your profession."),
            Turn(id:"a2",speaker:"Artist",line:"¿Qué te gusta hacer?",meaning:"What do you like to do?",question:"Say you like drawing.",answer:"Me gusta dibujar",choices:["Me gusta dibujar","La cuenta, por favor","No entiendo"],explanation:"Me gusta + infinitive expresses an activity you enjoy."),
            Turn(id:"a3",speaker:"Artist",line:"Mira esta pintura.",meaning:"Look at this painting.",question:"Say it is very interesting.",answer:"Es muy interesante",choices:["Sin leche","Es muy interesante","A las tres"],explanation:"Muy intensifies interesante.")
        ])
    ]
    static let scenes = baseScenes + moreScenes
}
