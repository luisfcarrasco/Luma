import SwiftUI
struct PlacementQuestion {
    let level:CourseLevel
    let prompt:String
    let options:[String]
    let answer:Int
    let explanation:String
}
struct PlacementCheck:View {
    @EnvironmentObject var store:LearningStore
    @Environment(\.dismiss) var dismiss
    @State private var index = 0
    @State private var choice:Int?
    @State private var scores:[CourseLevel:Int] = [:]
    @State private var done = false
    static let questions:[PlacementQuestion] = [
        .init(level:.a1,prompt:"Choose the greeting for morning.",options:["Buenas noches","Buenos días","Hasta luego"],answer:1,explanation:"Buenos días is used in the morning."),
        .init(level:.a1,prompt:"Yo ___ de México.",options:["es","eres","soy"],answer:2,explanation:"Soy is first-person singular of ser."),
        .init(level:.a1,prompt:"¿Dónde está el baño?",options:["Where is the bathroom?","How much is the bill?","What time is it?"],answer:0,explanation:"Dónde asks about location."),
        .init(level:.a2,prompt:"Ayer ___ una película.",options:["veo","vi","veré"],answer:1,explanation:"Vi is preterite of ver."),
        .init(level:.a2,prompt:"El libro es ___ que el otro.",options:["más interesante","muy interesante","tan interesante"],answer:0,explanation:"Más... que is a comparison of inequality."),
        .init(level:.a2,prompt:"¿Puedes darme el mensaje? Sí, ___ doy.",options:["lo te","te la","te lo"],answer:2,explanation:"The indirect object precedes the direct object."),
        .init(level:.b1,prompt:"Mientras ___, sonó el teléfono.",options:["dormía","dormí","dormiré"],answer:0,explanation:"The imperfect describes background action."),
        .init(level:.b1,prompt:"Espero que todo ___ bien mañana.",options:["sale","salga","salió"],answer:1,explanation:"Esperar que calls for subjunctive here."),
        .init(level:.b1,prompt:"Si tuviera tiempo, ___ más.",options:["viajo","viajaré","viajaría"],answer:2,explanation:"Imperfect subjunctive with conditional."),
        .init(level:.b2,prompt:"Busco un piso que ___ dos habitaciones.",options:["tiene","tenga","tenía"],answer:1,explanation:"El referente no está identificado: subjuntivo."),
        .init(level:.b2,prompt:"¿Qué significa «tener en cuenta»?",options:["Considerar algo","Pagar una factura","Contar objetos"],answer:0,explanation:"Es tomar algo en consideración."),
        .init(level:.b2,prompt:"La empresa ___ el proyecto la semana pasada.",options:["puso sobre marcha","hizo la marcha","puso en marcha"],answer:2,explanation:"Poner en marcha significa iniciar."),
        .init(level:.c1,prompt:"___ los indicios disponibles, parece una hipótesis razonable.",options:["A juzgar por","A falta de","A pesar que"],answer:0,explanation:"A juzgar por introduce una inferencia basada en lo observado."),
        .init(level:.c1,prompt:"De haberlo sabido, ___ de otro modo.",options:["actúo","habría actuado","actuaré"],answer:1,explanation:"La construcción introduce una condición pasada contrafactual."),
        .init(level:.c1,prompt:"«No deja de ser llamativo» expresa...",options:["Una prohibición","Una duda absoluta","Una valoración que destaca algo"],answer:2,explanation:"La locución enfatiza una valoración."),
        .init(level:.c2,prompt:"«Aduce motivos de peso» significa...",options:["Alega razones importantes","Mide el peso","Rechaza argumentos"],answer:0,explanation:"Aducir es presentar razones o pruebas."),
        .init(level:.c2,prompt:"¿Qué expresa «ahora bien» al comenzar una objeción?",options:["Un orden temporal","Una reserva argumentativa","Una conclusión idéntica"],answer:1,explanation:"Introduce contraste o una precisión."),
        .init(level:.c2,prompt:"«No por ello deja de ser válido» implica que...",options:["Ha perdido toda validez","Es necesariamente falso","Conserva su validez a pesar de lo anterior"],answer:2,explanation:"Niega que se siga esa consecuencia.")
    ]
    private var recommendation:CourseLevel {
        CourseLevel.allCases.first { (scores[$0] ?? 0) < 2 } ?? .c2
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                if done {
                    LumaCrystal(stage:2,size:100).frame(maxWidth:.infinity)
                    SectionHeading(title:"Recommended starting point: " + recommendation.rawValue,detail:"This is a brief recognition check, not a formal CEFR assessment. Choose any level; speaking and writing may be at a different level.")
                    ForEach(CourseLevel.allCases) { level in
                        HStack { Text(level.rawValue + " · " + level.name); Spacer(); Text("\(scores[level] ?? 0)/3").monospacedDigit() }.padding(12).background(Color.panel,in:RoundedRectangle(cornerRadius:12))
                    }
                    LumaButton(title:"Start at " + recommendation.rawValue) { store.chooseLevel(recommendation); dismiss() }
                } else {
                    let q = Self.questions[index]
                    ProgressView(value:Double(index),total:Double(Self.questions.count)).tint(.luma)
                    Text("\(q.level.rawValue) · \(index+1)/\(Self.questions.count)").font(.caption.bold()).foregroundStyle(Color.luma)
                    Text(q.prompt).font(.title2.bold())
                    ForEach(q.options.indices,id:\.self) { i in
                        Button { choice = i } label: {
                            HStack { Text(q.options[i]); Spacer(); Image(systemName:choice == i ? "largecircle.fill.circle" : "circle") }
                                .padding(16).foregroundStyle(choice == i ? Color.luma : Color.primary).background(choice == i ? Color.lavender : Color.panel,in:RoundedRectangle(cornerRadius:14))
                        }.buttonStyle(.plain)
                    }
                    LumaButton(title:"Next",enabled:choice != nil) { advance(correct:choice == q.answer) }
                    Button("I don't know — skip") { advance(correct:false) }.font(.subheadline)
                }
            }.padding(22)
        }.navigationTitle("Placement check").navigationBarTitleDisplayMode(.inline)
    }
    func advance(correct:Bool) {
        if correct { scores[Self.questions[index].level,default:0] += 1 }
        if index == Self.questions.count-1 { done = true; Feedback.success(.complete) }
        else { index += 1; choice = nil }
    }
}
struct CompositionTask:Identifiable {
    let id:String
    let level:CourseLevel
    let title:String
    let prompt:String
    let checklist:[String]
    let model:String
}
struct ExpressionLibrary:View {
    static let tasks:[CompositionTask] = [
        .init(id:"intro",level:.a1,title:"Preséntate",prompt:"Describe quién eres y de dónde eres. Say three sentences about yourself.",checklist:["Use ser for identity","Use tener or vivir","Say something you enjoy"],model:"Hola, soy Luis. Soy de Estados Unidos y vivo en Vietnam. Me gusta dibujar."),
        .init(id:"routine",level:.a2,title:"Una rutina diaria",prompt:"Describe tu rutina, lo que haces antes del trabajo y tus planes para mañana.",checklist:["Usa el presente","Incluye un verbo reflexivo","Incluye ir a + infinitivo"],model:"Me levanto temprano y preparo café. Después trabajo en casa. Mañana voy a visitar un museo."),
        .init(id:"memory",level:.b1,title:"Un recuerdo especial",prompt:"Cuenta un recuerdo de un viaje. Describe el contexto, un imprevisto y cómo acabó.",checklist:["Usa imperfecto para el contexto","Usa pretérito para los hechos","Conecta al menos tres acontecimientos"],model:"Hacía calor cuando llegamos a la estación. Mientras esperábamos, descubrimos que habíamos perdido los billetes. Al final el personal nos ayudó y pudimos viajar."),
        .init(id:"creative",level:.b2,title:"Defiende una propuesta creativa",prompt:"Imagina que presentas un diseño al director artístico. Explica la intención, una decisión técnica y una alternativa si rechazan tu propuesta.",checklist:["Justifica una decisión","Usa un conector de contraste","Incluye una hipótesis con si"],model:"La composición dirige la mirada hacia la figura principal mediante el contraste. Sin embargo, podemos simplificar los detalles del fondo. Si prefirieran un tono más íntimo, reduciría la escala y suavizaría la iluminación."),
        .init(id:"negotiation",level:.b2,title:"Negocia un plazo",prompt:"Escribe un mensaje cordial a un cliente que pide una revisión adicional. Explica el límite, ofrece otra opción y solicita confirmación.",checklist:["Mantén un registro profesional","Usa una fórmula de cortesía","Propón un acuerdo concreto"],model:"Gracias por las observaciones. La revisión excede el alcance acordado, de modo que agradecería que valoráramos un día adicional. Si les parece bien, puedo enviar la nueva versión el jueves. Quedo pendiente de su confirmación."),
        .init(id:"opinion",level:.c1,title:"Una opinión matizada",prompt:"Argumenta a favor o en contra de utilizar nuevas herramientas digitales en la creación artística. Reconoce un argumento contrario y evita generalizaciones.",checklist:["Introduce una concesión","Distingue evidencia y opinión","Formula una conclusión matizada"],model:"Si bien las herramientas digitales agilizan ciertos procesos, no cabe afirmar que toda mejora técnica se traduzca en creatividad. A falta de pruebas concluyentes, conviene distinguir entre eficiencia y calidad artística. En definitiva, su valor depende de cómo las integre cada artista."),
        .init(id:"mediation",level:.c2,title:"Media en una discusión",prompt:"Dos colegas discrepan sobre la estética de un proyecto: uno prioriza claridad, otro originalidad. Reformula ambas posturas, identifica el punto de encuentro y propone una solución.",checklist:["Reformula sin caricaturizar","Haz explícita la discrepancia de fondo","Usa registros y conectores apropiados"],model:"Si os he entendido bien, ambas posturas coinciden en que el diseño debe comunicar una identidad reconocible. La discrepancia radica en cómo equilibrar la legibilidad y la singularidad. Ahora bien, no son objetivos necesariamente incompatibles: propongo preservar la silueta y explorar materiales más inesperados."),
        .init(id:"literature",level:.c2,title:"Escribe una escena",prompt:"Escribe una escena de 120 a 180 palabras en la que un lugar familiar adquiere un significado inesperado. Controla el ritmo y evita clichés.",checklist:["Mantén una perspectiva narrativa","Integra una imagen concreta y un cambio","Revisa precisión léxica, ritmo y coherencia"],model:"La estación permanecía casi intacta, pero el reloj había perdido sus agujas. De niño, aquel círculo blanco me había parecido una promesa: bastaba con esperar y alguien llegaría. Ahora, en cambio, el andén vacío no ofrecía ninguna certeza. Me detuve delante del antiguo quiosco y, por un instante, reconocí el olor a papel húmedo. No era el tiempo lo que había cambiado tanto, sino mi manera de medirlo.")
    ]
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12) {
                SectionHeading(title:"Speak & write freely",detail:"Open-ended practice. Compare with a model and assess yourself; no automatic fluency grade.")
                ForEach(Self.tasks) { task in
                    NavigationLink { ExpressionDetail(task:task) } label: { Tile(symbol:"pencil.and.outline",title:task.title,subtitle:task.level.rawValue + " · Writing & speaking") }.buttonStyle(.plain)
                }
            }.padding(22)
        }.navigationTitle("Expression")
    }
}
struct ExpressionDetail:View {
    let task:CompositionTask
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.locale") private var locale = "es-MX"
    @StateObject private var speech = SpeechPractice()
    @State private var writing = ""
    @State private var checked:Set<String> = []
    @State private var model = false
    @State private var saved = false
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                SectionHeading(title:task.title,detail:task.level.rawValue)
                Text(task.prompt).font(.title3)
                TextEditor(text:$writing).frame(minHeight:180).padding(10).scrollContentBackground(.hidden).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
                Text("\(writing.split(whereSeparator: { $0.isWhitespace }).count) words").font(.caption).foregroundStyle(.secondary)
                LumaButton(title:speech.recording ? "Stop and transcribe" : "Practice aloud",icon:speech.recording ? "stop.fill" : "mic") {
                    if speech.recording { speech.finish() } else { voice.stop(); speech.start(locale:locale) }
                }
                if !speech.status.isEmpty { Text(speech.status).font(.caption).foregroundStyle(.secondary) }
                if !speech.transcript.isEmpty {
                    Text(speech.transcript).padding(12).background(Color.lavender,in:RoundedRectangle(cornerRadius:12))
                    Button("Use transcript as draft") { writing = speech.transcript; saved = false }
                }
                Text("Self-review").font(.title2.bold())
                ForEach(task.checklist,id:\.self) { item in
                    Button {
                        if checked.contains(item) { checked.remove(item) } else { checked.insert(item) }
                    } label: { HStack { Image(systemName:checked.contains(item) ? "checkmark.circle.fill" : "circle"); Text(item); Spacer() }.padding(13).foregroundStyle(Color.primary).background(Color.panel,in:RoundedRectangle(cornerRadius:14)) }.buttonStyle(.plain)
                }
                DisclosureGroup("Example response",isExpanded:$model) {
                    Text(task.model).padding(.vertical,8)
                    Button { speech.clear(); voice.say(task.model,locale:locale) } label:{ Label("Listen to model",systemImage:"speaker.wave.2") }
                }
                LumaButton(title:saved ? "Saved" : "Save reflection",icon:"checkmark",enabled:!writing.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && !saved) {
                    store.saveJournal(task.id,text:writing); saved = true; Feedback.success(.complete)
                }
                Text("Your draft stays here on this device. Model responses are examples, not the only correct answers. No automated grade is provided.").font(.footnote).foregroundStyle(.secondary)
            }.padding(22)
        }.navigationTitle("Expression practice").onAppear { writing = store.journalEntry(task.id) }.onChange(of:writing) { _,_ in saved = false }.onDisappear { speech.clear(); voice.stop() }
    }
}
