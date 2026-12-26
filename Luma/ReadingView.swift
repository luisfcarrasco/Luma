import SwiftUI
struct Reading: Identifiable {
    var id:String { title }
    let title:String
    let level:String
    let spanish:String
    let translation:String
    let questions:[ReadingQuestion]
}
struct ReadingQuestion: Identifiable {
    var id:String { prompt }
    let prompt:String
    let options:[String]
    let correct:Int
}
struct ReadingLibrary: View {
    static let readings: [Reading] = [
        .init(title:"El desayuno",level:"A1",spanish:"Hola, me llamo Ana. Vivo en México. Cada mañana desayuno en una cafetería cerca de mi casa. Pido un café sin leche y pan. Después voy al trabajo.",translation:"Hello, my name is Ana. I live in Mexico. Every morning I have breakfast at a café near my home. I order a coffee without milk and bread. Afterward I go to work.",questions:[
            .init(prompt:"Where does Ana have breakfast?",options:["At work","At a café","At a market"],correct:1),
            .init(prompt:"What does she drink?",options:["Milk","Tea","Coffee without milk"],correct:2),
            .init(prompt:"What does she do afterward?",options:["Goes to work","Goes to the gym","Returns to bed"],correct:0)
        ]),
        .init(title:"Una nueva ciudad",level:"A1",spanish:"Luis llega a una ciudad nueva. Su hotel está cerca de la estación. Quiere visitar un museo, pero no sabe dónde está. Una mujer le dice: sigue todo recto y gira a la izquierda. Luis le da las gracias.",translation:"Luis arrives in a new city. His hotel is near the station. He wants to visit a museum, but he doesn't know where it is. A woman tells him: go straight and turn left. Luis thanks her.",questions:[
            .init(prompt:"Where is the hotel?",options:["Near the beach","Near the station","Inside the museum"],correct:1),
            .init(prompt:"Where does Luis want to go?",options:["A museum","A school","A supermarket"],correct:0),
            .init(prompt:"Which direction does he turn?",options:["Right","He goes back","Left"],correct:2)
        ]),
        .init(title:"Un día de trabajo",level:"A2",spanish:"Trabajo desde casa como artista. Por la mañana reviso mis mensajes y preparo algunos bocetos. Después de comer tengo una reunión con el equipo. Hoy necesitamos cambiar los colores de una ilustración. Si termino temprano, saldré a caminar.",translation:"I work from home as an artist. In the morning I check my messages and prepare some sketches. After eating I have a meeting with the team. Today we need to change the colors of an illustration. If I finish early, I'll go out for a walk.",questions:[
            .init(prompt:"What is the narrator's job?",options:["Chef","Doctor","Artist"],correct:2),
            .init(prompt:"What needs to change today?",options:["Colors","The meeting time","The computer"],correct:0),
            .init(prompt:"What will they do if they finish early?",options:["Draw another sketch","Walk outside","Sleep"],correct:1)
        ]),
        .init(title:"El viaje de ayer",level:"A2",spanish:"Ayer fuimos a la playa. Hacía sol y había poca gente. Mientras caminábamos por la arena, vimos a un perro que jugaba con una pelota. Más tarde empezó a llover, así que entramos en un restaurante. Aunque el tiempo cambió, lo pasamos muy bien.",translation:"Yesterday we went to the beach. It was sunny and there were few people. While we were walking on the sand, we saw a dog playing with a ball. Later it started to rain, so we went into a restaurant. Although the weather changed, we had a great time.",questions:[
            .init(prompt:"How was the weather at first?",options:["Sunny","Rainy","Cold"],correct:0),
            .init(prompt:"What did they see?",options:["A cat","A dog playing","A boat"],correct:1),
            .init(prompt:"Why did they enter a restaurant?",options:["It was closed","They were lost","It began to rain"],correct:2)
        ]),
        .init(title:"Un apartamento en España",level:"A2",spanish:"Estoy buscando un apartamento para vivir seis meses en España. Me gustaría que estuviera cerca del metro, porque no tengo coche. He encontrado dos opciones: una es más barata, pero la otra tiene mucha luz natural. Como trabajo en casa, prefiero la segunda. Mañana voy a hablar con el propietario.",translation:"I'm looking for an apartment to live in for six months in Spain. I'd like it to be near the metro because I don't have a car. I've found two options: one is cheaper, but the other has lots of natural light. Since I work from home, I prefer the second. Tomorrow I'll talk to the owner.",questions:[
            .init(prompt:"Why is being near the metro important?",options:["They have no car","They work on the metro","They want to buy a car"],correct:0),
            .init(prompt:"Why do they prefer the second apartment?",options:["It is cheaper","It has natural light","It is larger"],correct:1),
            .init(prompt:"Who will they speak to tomorrow?",options:["A doctor","A neighbor","The owner"],correct:2)
        ]),
        .init(title:"La exposición",level:"B1",spanish:"La semana pasada visité una exposición de arte contemporáneo. Al principio no entendía algunas obras, pero una guía explicó cómo los artistas utilizaban los materiales para expresar sus ideas. Me impresionó especialmente una instalación que cambiaba de color según la hora del día. Creo que habría disfrutado aún más de la visita si hubiera tenido tiempo para hablar con los artistas.",translation:"Last week I visited a contemporary art exhibition. At first I didn't understand some of the works, but a guide explained how the artists used materials to express their ideas. I was especially impressed by an installation that changed color depending on the time of day. I think I would have enjoyed the visit even more if I had had time to talk to the artists.",questions:[
            .init(prompt:"Who explained the works?",options:["A friend","A painter","A guide"],correct:2),
            .init(prompt:"What was special about the installation?",options:["It changed color","It made loud sounds","It was very old"],correct:0),
            .init(prompt:"What would have made the visit better?",options:["A cheaper ticket","Speaking with the artists","A bigger gallery"],correct:1)
        ]),
        .init(title:"Aprender a través de los errores",level:"B1",spanish:"Cuando empecé a aprender español, me daba vergüenza equivocarme. Preparaba frases antes de hablar, pero a menudo me quedaba en blanco. Un amigo me aconsejó que hablara aunque cometiera errores. Poco a poco descubrí que preguntar y escuchar eran más útiles que memorizar listas sin contexto. Todavía tengo mucho que aprender, pero ahora disfruto del proceso.",translation:"When I began learning Spanish, I was embarrassed to make mistakes. I prepared sentences before speaking, but I often went blank. A friend advised me to speak even if I made mistakes. Little by little I discovered that asking questions and listening were more useful than memorizing lists without context. I still have a lot to learn, but now I enjoy the process.",questions:[
            .init(prompt:"What worried the learner at first?",options:["Making mistakes","Losing a book","Traveling"],correct:0),
            .init(prompt:"What did the friend advise?",options:["Avoid conversations","Only read","Speak despite mistakes"],correct:2),
            .init(prompt:"What helped more than isolated lists?",options:["Taking exams","Asking and listening","Writing translations only"],correct:1)
        ]),
        .init(title:"El futuro del trabajo creativo",level:"B1+",spanish:"Las nuevas herramientas digitales están transformando la manera en que trabajamos. Algunos artistas temen que se pierdan ciertas habilidades, mientras que otros creen que habrá más oportunidades para experimentar. En mi opinión, lo importante es que sepamos elegir las herramientas adecuadas sin perder nuestra propia voz. Si tuviéramos más tiempo para explorar ideas, quizá crearíamos obras más originales.",translation:"New digital tools are transforming how we work. Some artists fear that certain skills will be lost, while others think there will be more opportunities to experiment. In my opinion, what matters is that we know how to choose the right tools without losing our own voice. If we had more time to explore ideas, perhaps we would create more original works.",questions:[
            .init(prompt:"What are some artists afraid of?",options:["Losing skills","Buying computers","Having too many clients"],correct:0),
            .init(prompt:"What does the narrator think is important?",options:["Using every new tool","Choosing tools without losing one's voice","Avoiding all technology"],correct:1),
            .init(prompt:"What might more exploration time produce?",options:["Less work","More mistakes only","More original works"],correct:2)
        ])
    ]
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12) {
                SectionHeading(title:"Read & listen",detail:"Short stories with comprehension questions.")
                ForEach(Self.readings + Self.advancedReadings) { reading in
                    NavigationLink { ReadingDetail(reading:reading) } label: {
                        Tile(symbol:"text.book.closed",title:reading.title,subtitle:reading.level + " · 3 questions")
                    }.buttonStyle(.plain)
                }
                NavigationLink { PhraseLibrary() } label: {
                    Tile(symbol:"magnifyingglass",title:"Phrase library",subtitle:"Search and listen to all course phrases")
                }.buttonStyle(.plain)
            }.padding(22)
        }.navigationTitle("Reading").navigationBarTitleDisplayMode(.inline)
    }
}
struct ReadingDetail: View {
    let reading:Reading
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.locale") var locale = "es-MX"
    @State private var showing = false
    @State private var showPassage = true
    @State private var rewarded = false
    @State private var readingXP = false
    @State private var burst = 0
    @State private var answers:[String:Int] = [:]
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                SectionHeading(title:reading.title,detail:reading.level)
                Toggle("Show text (off for listening-only practice)",isOn:$showPassage).font(.subheadline)
                if showPassage {
                    Text(reading.spanish).font(.title3).lineSpacing(7)
                        .padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:18))
                }
                HStack {
                    Button { voice.say(reading.spanish,locale:locale) } label:{ Label("Listen",systemImage:"speaker.wave.2") }
                    Spacer()
                    Button { voice.say(reading.spanish,slow:true,locale:locale) } label:{ Label("Slow",systemImage:"tortoise") }
                }
                DisclosureGroup("English translation",isExpanded:$showing) { Text(reading.translation).padding(.vertical,8) }
                Text("Check your understanding").font(.title2.bold())
                if rewarded { RewardBanner(title:"¡Excelente!",subtitle:readingXP ? "Reading challenge complete · +20 XP" : "Reading challenge complete",symbol:"book.fill",token:burst) }
                ForEach(reading.questions) { q in
                    Text(q.prompt).font(.headline)
                    ForEach(q.options.indices,id:\.self) { i in
                        Button { voice.stop(); answers[q.id] = i
                            if i == q.correct {
                                if !rewarded && reading.questions.allSatisfy({ answers[$0.id] == $0.correct }) {
                                    rewarded = true; readingXP = store.finishReading(reading.id); burst += 1; Feedback.success(.complete)
                                } else { Feedback.success() }
                            } else { Feedback.retry() }
                        } label:{
                            HStack {
                                Text(q.options[i]); Spacer()
                                if answers[q.id] == i { Image(systemName:i == q.correct ? "checkmark.circle.fill" : "xmark.circle") }
                            }.padding(14).foregroundStyle(answers[q.id] == i ? Color.luma : Color.primary)
                                .background(Color.panel,in:RoundedRectangle(cornerRadius:14))
                        }.buttonStyle(.plain)
                    }
                    if let a = answers[q.id] { Text(a == q.correct ? "Correct!" : "Try again; read the story for clues.").font(.subheadline).foregroundStyle(.secondary) }
                }
            }.padding(22)
        }.navigationTitle("Reading practice").navigationBarTitleDisplayMode(.inline).onDisappear { voice.stop() }
    }
}
struct PhraseLibrary: View {
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.locale") var locale = "es-MX"
    @State private var query = ""
    var matches:[Phrase] {
        query.isEmpty ? Curriculum.all : Curriculum.all.filter { normalized($0.english).contains(normalized(query)) || normalized($0.spanish).contains(normalized(query)) }
    }
    var body: some View {
        List(matches) { p in
            Button { voice.say(p.spanish,locale:locale) } label: {
                HStack {
                    VStack(alignment:.leading,spacing:5) {
                        Text(p.spanish).font(.headline).foregroundStyle(.primary)
                        Text(p.english).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName:"speaker.wave.2").foregroundStyle(Color.luma)
                }.padding(.vertical,6)
            }
        }.searchable(text:$query,prompt:"English or Spanish").navigationTitle("Phrase library").onDisappear { voice.stop() }
    }
}
