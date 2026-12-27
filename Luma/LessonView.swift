import SwiftUI

private enum GrammarContrast {
    static let items:[String:(word:String,distractors:[String])] = [
        "articles-0": ("El",["La", "Los", "Las"]),
        "articles-1": ("La",["El", "Los", "Las"]),
        "articles-2": ("Los",["El", "La", "Las"]),
        "articles-3": ("Las",["Los", "La", "El"]),
        "articles-4": ("Un",["Una", "Unos", "Unas"]),
        "articles-5": ("Una",["Un", "Unas", "Unos"]),
        "ser-0": ("soy",["eres", "es", "somos"]),
        "ser-1": ("eres",["soy", "es", "son"]),
        "ser-2": ("es",["soy", "eres", "somos"]),
        "ser-3": ("Somos",["Son", "Soy", "Eres"]),
        "ser-4": ("son",["soy", "es", "somos"]),
        "estar-0": ("Estoy",["Estamos", "Están", "Estás"]),
        "estar-1": ("Estás",["Estoy", "Está", "Están"]),
        "estar-2": ("está",["estoy", "están", "estamos"]),
        "estar-3": ("Estamos",["Estoy", "Están", "Estás"]),
        "estar-4": ("están",["está", "estamos", "estoy"]),
        "presentar-0": ("Trabajo",["Trabajas", "Trabajamos", "Trabajan"]),
        "presentar-1": ("Hablas",["Hablo", "Habla", "Hablan"]),
        "presentar-2": ("compra",["compro", "compras", "compran"]),
        "presentar-3": ("Estudiamos",["Estudio", "Estudias", "Estudian"]),
        "presentar-4": ("trabajan",["trabaja", "trabajamos", "trabajo"]),
        "presenter-0": ("Como",["Comes", "Comen", "Comemos"]),
        "presenter-1": ("Bebes",["Bebo", "Bebe", "Bebemos"]),
        "presenter-2": ("Lee",["Leo", "Lees", "Leen"]),
        "presenter-3": ("Vivimos",["Vivo", "Vives", "Viven"]),
        "presenter-4": ("Escriben",["Escribe", "Escribo", "Escribimos"]),
        "family-1": ("Mis",["Mi", "Tu", "Nuestra"]),
        "family-3": ("Nuestra",["Nuestro", "Nuestros", "Nuestras"]),
        "family-4": ("divertidas",["divertido", "divertida", "divertidos"]),
        "tener-0": ("Tengo",["Tienes", "Tiene", "Tenemos"]),
        "tener-2": ("Tienes",["Tengo", "Tenemos", "Tienen"]),
        "tener-3": ("Tenemos",["Tengo", "Tiene", "Tienen"]),
        "tener-4": ("que",["por", "para", "con"]),
        "ir-0": ("al",["a", "del", "en"]),
        "ir-1": ("Vas",["Voy", "Va", "Van"]),
        "ir-2": ("Vamos",["Voy", "Vas", "Van"]),
        "ir-3": ("Van",["Va", "Voy", "Vamos"]),
        "want-3": ("gustan",["gusta", "gustamos", "gustas"]),
        "want-4": ("gusta",["gustan", "gusto", "gustamos"]),
        "reflexive-0": ("Me",["Te", "Se", "Nos"]),
        "reflexive-1": ("Te",["Me", "Se", "Nos"]),
        "reflexive-3": ("Nos",["Me", "Te", "Se"]),
        "hay-0": ("Hay",["Está", "Están", "Soy"]),
        "hay-2": ("está",["hay", "están", "estamos"]),
        "object-0": ("Lo",["La", "Los", "Las"]),
        "object-1": ("La",["Lo", "Los", "Las"]),
        "object-2": ("Los",["Lo", "La", "Las"]),
        "preterite-0": ("trabajé",["trabajo", "trabajaba", "trabajaste"]),
        "preterite-1": ("Compraste",["Compré", "Compras", "Compraron"]),
        "preterite-2": ("llegó",["llega", "llegaste", "llegaron"]),
        "preterite-3": ("Comí",["Como", "Comiste", "Comieron"]),
        "preterite-5": ("escribieron",["escribimos", "escriben", "escribió"]),
        "pastirregular-0": ("Fui",["Voy", "Fue", "Fueron"]),
        "pastirregular-1": ("Hice",["Hago", "Hizo", "Hicieron"]),
        "pastirregular-2": ("Tuve",["Tengo", "Tuvo", "Tuvieron"]),
        "imperfect-1": ("Vivíamos",["Vivimos", "Vivían", "Vivías"]),
        "imperfect-3": ("Estudiabas",["Estudias", "Estudiaba", "Estudiaban"]),
        "imperfect-4": ("Iban",["Van", "Iba", "Íbamos"]),
        "comparison-0": ("que",["como", "de", "para"]),
        "comparison-2": ("como",["que", "para", "por"]),
        "comparison-5": ("tantas",["tanto", "tantos", "tan"]),
        "commands-2": ("hables",["habla", "hablar", "hablo"]),
        "commands-4": ("Pase",["Pasar", "Paso", "Pasan"]),
        "porpara-0": ("por",["para", "a", "de"]),
        "porpara-1": ("para",["por", "de", "con"]),
        "porpara-3": ("por",["para", "a", "de"]),
        "porpara-4": ("para",["por", "en", "de"]),
        "porpara-5": ("por",["para", "a", "con"]),
        "future-0": ("Trabajaré",["Trabajo", "Trabajaría", "Trabajaremos"]),
        "future-1": ("Llegarás",["Llegaré", "Llegaron", "Llegaría"]),
        "future-2": ("Viviremos",["Vivirán", "Vivíamos", "Vivirá"]),
        "future-3": ("Tendré",["Tengo", "Tendría", "Tendrán"]),
        "perfect-1": ("Has",["He", "Ha", "Han"]),
        "perfect-2": ("Hemos",["He", "Ha", "Han"]),
        "perfect-3": ("Han",["He", "Has", "Hemos"]),
        "perfect-5": ("escrito",["escribo", "escribir", "escribía"]),
        "conditional-0": ("gustaría",["gustan", "gustarás", "gustaríamos"]),
        "conditional-2": ("viajaría",["viajo", "viajaré", "viajábamos"]),
        "conditional-3": ("Tendríamos",["Tendremos", "Tienen", "Tuve"]),
        "subjunctive-0": ("estés",["estás", "estar", "estoy"]),
        "subjunctive-1": ("vengas",["vienes", "venir", "vengo"]),
        "subjunctive-2": ("estudies",["estudias", "estudiar", "estudio"]),
        "subjunctive-3": ("sea",["es", "ser", "son"]),
        "subjunctive-4": ("haga",["hace", "hacer", "hacen"]),
        "subjunctive-5": ("llegue",["llega", "llegar", "llegan"]),
        "passive_se-0": ("venden",["vende", "vendemos", "vendes"]),
        "passive_se-1": ("trabaja",["trabajan", "trabajamos", "trabajas"]),
        "passive_se-2": ("olvidaron",["olvidó", "olvidas", "olvidamos"]),
        "relative-3": ("cuyas",["cuyo", "cuya", "cuyos"]),
        "relative-4": ("estén",["están", "estar", "estamos"]),
        "register-3": ("tenga",["tengo", "tener", "tenemos"]),
        "subtle_subj-0": ("sepa",["sabe", "saber", "supieron"]),
        "subtle_subj-1": ("sea",["es", "ser", "son"]),
        "subtle_subj-2": ("quiera",["quiero", "querer", "quieren"]),
        "subtle_subj-3": ("parezca",["parece", "parecer", "parecen"]),
        "subtle_subj-5": ("haya",["ha", "haber", "han"]),
        "reported_speech-0": ("llegaría",["llegará", "llegó", "llegaba"]),
        "reported_speech-1": ("esperáramos",["esperamos", "esperaremos", "esperan"]),
        "reported_speech-2": ("había",["ha", "habrá", "hay"]),
        "reported_speech-5": ("revisáramos",["revisamos", "revisaremos", "revisan"]),
        "concession-1": ("insistas",["insistes", "insistir", "insisten"]),
        "concession-2": ("sabiendas",["conocido", "ignorado", "saber"]),
        "concession-4": ("agravó",["mejoró", "resolvió", "evitó"]),
        "evidence-1": ("sea",["es", "ser", "son"]),
        "evidence-2": ("falta",["favor", "medio", "pesar"]),
        "evidence-3": ("pendiente",["exenta", "libre", "firme"]),
        "evidence-4": ("matizar",["negar", "exagerar", "omitir"]),
        "hedging-1": ("ocurra",["ocurre", "ocurren", "ocurrir"]),
        "professional-1": ("supeditada",["ajena", "contraria", "anterior"]),
        "professional-2": ("consta",["duda", "olvida", "niega"]),
        "emotion-5": ("escucharan",["escucharon", "escuchan", "escuchar"]),
        "science-1": ("causalidad",["casualidad", "incertidumbre", "coincidencia"]),
        "rhetoric-5": ("Valga",["Vale", "Valer", "Valen"]),
        "polysemy-0": ("fallo",["testimonio", "demanda", "apelación"]),
        "polysemy-5": ("paliar",["agravar", "ignorar", "provocar"]),
        "irony-5": ("avisaras",["avisas", "avisar", "avisarán"]),
    ]
}

struct Exercise: Identifiable {
    enum Kind: Equatable { case meaning, reverse, listen, build, write, dictation, cloze, match, speak }
    let id=UUID()
    let phrase:Phrase
    var kind:Kind
    var options:[String]=[]
    var immersion=false
    var pairs:[Phrase]=[]
    var gap:String=""
    var missing:String=""
    var meaningText:String { immersion ? (phrase.gloss ?? phrase.english) : phrase.english }
    static func create(run:LessonRun)->[Exercise] {
        let items=run.phrases
        guard !items.isEmpty else { return [] }
        func make(_ p:Phrase,_ kind:Kind)->Exercise {
            let immersion=p.gloss != nil && (UserDefaults.standard.object(forKey:"luma.immersion") as? Bool ?? true)
            let meaning=immersion ? (p.gloss ?? p.english) : p.english
            let lex=LexiconBank.byID[p.id]
            let candidatePool=items+Curriculum.all
            let localTranslations=items.filter { $0.id != p.id }.compactMap { immersion ? $0.gloss : $0.english }.filter { normalized($0) != normalized(meaning) }
            let translations:[String]=lex.map { LexiconBank.distractors($0) } ?? Array(Set(candidatePool.compactMap { q -> String? in
                let value=immersion ? q.gloss : q.english
                return value == meaning ? nil : value
            })).shuffled()
            let spanishPool:[String]=lex.map { entry in Array((LexiconBank.posPools[entry.pos] ?? LexiconBank.entries).filter { $0.id != entry.id && $0.band == entry.band && $0.meaning != entry.meaning && !entry.more.contains($0.meaning) && !$0.more.contains(entry.meaning) }.shuffled().prefix(8)).map(\.word) } ?? candidatePool.filter { $0.id != p.id && normalized($0.english) != normalized(p.english) }.shuffled().map(\.spanish)
            let spanishOptions=([p.spanish]+Array(Set(spanishPool.filter { !TranslationVariants.matches($0,expected:p.spanish,id:p.id) }).shuffled().prefix(3))).shuffled()
            switch kind {
            case .meaning,.listen:
                var distractors:[String]=[]
                let nearby:[String]=lex == nil ? localTranslations.shuffled() : []
                for value in nearby+translations.shuffled() {
                    if normalized(value) != normalized(meaning) && !distractors.contains(where:{ normalized($0)==normalized(value) }) {
                        distractors.append(value)
                    }
                    if distractors.count==3 { break }
                }
                return Exercise(phrase:p,kind:kind,options:([meaning]+distractors).shuffled(),immersion:immersion)
            case .reverse:
                return Exercise(phrase:p,kind:kind,options:spanishOptions,immersion:immersion)
            case .cloze:
                // Only authored contrasts are used; unrelated random words do not teach grammar.
                guard let contrast=GrammarContrast.items[p.id] else { return make(p,.reverse) }
                var gap=p.spanish.split(separator:" ").map(String.init)
                guard let index=gap.firstIndex(where:{normalized($0)==normalized(contrast.word)}) else { return make(p,.reverse) }
                gap[index]="_____"
                let wrong=contrast.distractors.filter { normalized($0) != normalized(contrast.word) }
                return Exercise(phrase:p,kind:.cloze,options:([contrast.word]+wrong).shuffled(),immersion:immersion,gap:gap.joined(separator:" "),missing:contrast.word)
            case .build:
                if p.spanish.split(separator:" ").count<2 { return make(p,.reverse) }
                return Exercise(phrase:p,kind:kind,immersion:immersion)
            default:return Exercise(phrase:p,kind:kind,immersion:immersion)
            }
        }
        func reviewQuestion(_ p:Phrase,_ i:Int)->Exercise {
            let interval=run.strength[p.id] ?? 0
            if run.checkpointUnitID != nil || run.consolidationUnitID != nil {
                let kinds:[Kind]=[.reverse,.listen,.build,.cloze,.write,.dictation]
                if GrammarContrast.items[p.id] != nil && i%2==0 { return make(p,.cloze) }
                return make(p,kinds[i%kinds.count])
            }
            if interval>=4 { return make(p,i%2==0 ? .dictation : .write) }
            if interval>=1 {
                if GrammarContrast.items[p.id] != nil && i%2==0 { return make(p,.cloze) }
                return make(p,i%2==0 ? .listen : .reverse)
            }
            return make(p,i%2==0 ? .meaning : .build)
        }
        let focus=items.filter { !run.spiralIDs.contains($0.id) }
        let older=items.filter { run.spiralIDs.contains($0.id) }
        if run.review {
            var plan=focus.enumerated().map { reviewQuestion($0.element,$0.offset) }
            for (i,p) in older.enumerated() { plan.insert(reviewQuestion(p,i),at:min(plan.count,(i+1)*3)) }
            return plan
        }
        guard !focus.isEmpty else { return items.enumerated().map { reviewQuestion($0.element,$0.offset) } }
        // Guided recognition, effortful recall, and spaced retrieval of earlier topics.
        var result:[Exercise]=[]
        let kinds:[Kind]=[.reverse,.listen,.build,.meaning,.cloze,.write]
        func followup(_ p:Phrase,_ i:Int)->Exercise {
            if GrammarContrast.items[p.id] != nil && i%2==0 { return make(p,.cloze) }
            return make(p,kinds[i%kinds.count])
        }
        for (i,p) in focus.enumerated() {
            result.append(make(p,.meaning))
            if i>=1 { result.append(followup(focus[i-1],i-1)) }
        }
        if let last=focus.last { result.append(followup(last,focus.count-1)) }
        for (i,p) in older.enumerated() { result.insert(reviewQuestion(p,i),at:min(result.count,(i+1)*4)) }
        var distinct:[Phrase]=[];var english=Set<String>();var spanish=Set<String>()
        for p in focus where !english.contains(normalized(p.english)) && !spanish.contains(normalized(p.spanish)) {
            distinct.append(p); english.insert(normalized(p.english));spanish.insert(normalized(p.spanish))
        }
        if distinct.count>=3 {
            result.append(Exercise(phrase:distinct[0],kind:.match,pairs:Array(distinct.prefix(3))))
        }
        // Extra retrieval tasks provide a mix of listening, recall and speech.
        if let first=focus.first { result.append(make(first,.dictation)) }
        if let last=focus.last,focus.count>1 { result.append(make(last,.speak)) }
        return result
    }
}
struct LessonView:View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("luma.locale") private var locale="es-MX"
    @AppStorage("luma.motion") private var motion=true
    @StateObject private var speech=SpeechPractice()
    let run:LessonRun
    @State private var exercises:[Exercise]
    @State private var index=0
    @State private var started=false
    @State private var shakeProgress:CGFloat=0
    @State private var streakBurst=0
    @State private var spellingReminder=false
    @State private var picked:String?
    @State private var typed=""
    @State private var tokens:[String]=[]
    @State private var chosen:[Int]=[]
    @State private var result:Bool?
    @State private var missedPhrases:Set<String>=[]
    @State private var attempted:Set<UUID>=[]
    @State private var corrected:Set<UUID>=[]
    @State private var firstCorrect=0
    @State private var firstTotal=0
    @State private var earned=0
    @State private var combo=0
    @State private var bestCombo=0
    @State private var burst=0
    @State private var rewardTitle=""
    @State private var rewardSubtitle=""
    @State private var hint=false
    @State private var done=false
    @State private var writingInstead=false
    @State private var newMastered=0
    @State private var levelUps=0
    @State private var startBadges:Set<String>=[]
    @State private var completedNewBadges:[String]=[]
    @State private var startGardenPlants=0
    @State private var startGardenBloom=0
    @State private var startGardenTier=0
    @State private var startGardenWater=0
    @State private var matchLeft:String?
    @State private var matchRight:[Phrase]=[]
    @State private var matched:Set<String>=[]
    @State private var matchMissed:Set<String>=[]
    @State private var matchError=""
    @State private var exitConfirm=false
    init(run:LessonRun) {
        self.run=run
        _exercises=State(initialValue:Exercise.create(run:run))
    }
    private var exercise:Exercise { exercises[index] }
    private var accuracy:Int { JourneyRules.accuracy(correct:firstCorrect,total:firstTotal) }
    private var checkpointPassed:Bool { run.checkpointUnitID==nil || JourneyRules.passed(correct:firstCorrect,total:firstTotal) }
    var body:some View {
        Group {
            if exercises.isEmpty {
                VStack(spacing:14) { Text("No items available").font(.title2.bold()); LumaButton(title:"Back to path"){ dismiss() } }.padding(24)
            } else if done { complete }
            else if !started { lessonOverview }
            else { questionScreen }
        }.background(Color.paper)
            .background(TapSoundObserver().frame(width:0,height:0))
            .onAppear {
                startBadges=Set(store.collectibles.filter(\.unlocked).map(\.id))
                startGardenPlants=store.garden.plantCount;startGardenBloom=store.garden.bloomCount;startGardenTier=store.garden.tier;startGardenWater=store.garden.water
                // The overview is deliberately quiet until Start is tapped.
            }.onDisappear { speech.clear();voice.stop();RewardAudio.shared.stop() }
            .confirmationDialog("Leave this lesson?",isPresented:$exitConfirm,titleVisibility:.visible) {
                Button("Leave lesson",role:.destructive) { dismiss() }
                Button("Keep learning",role:.cancel) {}
            } message:{ Text("Your answered items and XP are saved. Finish the session to complete the path step.") }
    }
    private var lessonOverview:some View {
        VStack(spacing:0) {
            HStack {
                Button { dismiss() } label:{ Image(systemName:"xmark").font(.headline).frame(width:40,height:40).background(Color.panel,in:Circle()) }.accessibilityLabel("Close lesson")
                Spacer()
                Label(run.checkpointUnitID != nil ? "Checkpoint" : run.review ? "Practice" : "Lesson",systemImage:"book.closed.fill").font(.subheadline.bold()).foregroundStyle(Color.luma)
            }.padding(18)
            ScrollView {
                VStack(alignment:.leading,spacing:20) {
                    ZStack {
                        RoundedRectangle(cornerRadius:24).fill(Color.lavender)
                        Image(systemName:run.review ? "target" : run.phrases.first?.symbol ?? "book.fill").font(.system(size:48,weight:.medium)).foregroundStyle(Color.luma)
                    }.frame(width:88,height:88)
                    Text(run.title).font(.system(.largeTitle,design:.rounded,weight:.heavy))
                    Text("What you'll learn").font(.title2.bold())
                    Text(run.overview ?? (run.checkpointUnitID != nil ? "Recall the expressions from this topic and earlier material. Get at least 75% correct on the first try to unlock the next topic." : run.review ? "Strengthen previously learned expressions through active recall. Mistakes return for another try." : run.vocabularyBatch ? "Recognize and recall new Spanish words, their meanings and usage." : "Learn how to recognize, use and recall the expressions in this topic.")).font(.body).foregroundStyle(.secondary)
                    if !run.review {
                        VStack(alignment:.leading,spacing:13) {
                            Text("Examples").font(.headline)
                            ForEach(Array(run.phrases.prefix(2))) { phrase in
                                HStack(alignment:.top,spacing:12) {
                                    VStack(alignment:.leading,spacing:5) {
                                        Text(phrase.spanish).font(.title3.bold()).foregroundStyle(Color.luma)
                                        Text(phrase.english).font(.subheadline)
                                        Text(phrase.note).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength:0)
                                    Button { voice.say(phrase.spanish,locale:locale) } label:{ Image(systemName:"speaker.wave.2.fill").foregroundStyle(Color.luma).padding(10).background(Color.lavender,in:Circle()) }.accessibilityLabel("Listen to "+phrase.spanish)
                                }
                            }
                        }.padding(17).background(Color.panel,in:RoundedRectangle(cornerRadius:20))
                    }
                    Label(run.checkpointUnitID != nil ? "Mixed recall · first attempts count" : "Meaning, listening and active recall",systemImage:"checkmark.circle.fill").font(.subheadline.weight(.semibold)).foregroundStyle(Color.luma)
                    if !voice.errorMessage.isEmpty { Text(voice.errorMessage).font(.footnote).foregroundStyle(.orange) }
                }.padding(22)
            }
            LumaButton(title:run.checkpointUnitID != nil ? "Start checkpoint" : run.review ? "Start practice" : "Start lesson",icon:"play.fill") {
                voice.stop();started=true;prepare()
            }.padding(18)
        }
    }
    private var questionScreen:some View {
        VStack(spacing:0) {
            HStack(spacing:12) {
                Button { exitConfirm=true } label:{ Image(systemName:"xmark").font(.headline).frame(width:40,height:40).background(Color.panel,in:Circle()) }.accessibilityLabel("Leave lesson")
                ProgressView(value:Double(index+(result != nil ? 1 : 0)),total:Double(exercises.count)).tint(.luma)
                Text("\(index+1)/\(exercises.count)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            }.padding(.horizontal,18).padding(.vertical,12)
            HStack {
                Label("+\(earned) XP",systemImage:"bolt.fill").foregroundStyle(Color.luma).contentTransition(.numericText())
                Spacer()
                if combo>1 { Label("\(combo) streak",systemImage:"flame.fill").foregroundStyle(.orange).contentTransition(.numericText()) }
            }.font(.caption.weight(.bold)).padding(.horizontal,20).padding(.bottom,8)
            ScrollView {
                VStack(alignment:.leading,spacing:16) {
                    Text(run.spiralIDs.contains(exercise.phrase.id) ? "Quick review · from earlier lessons" : run.title).font(.caption.weight(.semibold)).foregroundStyle(Color.luma)
                    Text(instruction).font(.system(.title2,design:.rounded,weight:.heavy))
                    prompt
                    response
                    if !run.review && exercise.kind == .meaning && result == nil {
                        Button(hint ? "Hide clue" : "Need a clue?") { hint.toggle() }.font(.caption.bold())
                        if hint { Text(exercise.phrase.note+" · "+exercise.phrase.english).font(.subheadline).foregroundStyle(.secondary) }
                    }
                    if exercise.immersion && exercise.kind != .match && exercise.kind != .dictation && exercise.kind != .listen && exercise.kind != .meaning {
                        Button(hint ? "Ocultar traducción" : "Mostrar traducción") { hint.toggle() }.font(.caption.bold())
                        if hint { Text(exercise.phrase.english).font(.subheadline).foregroundStyle(.secondary) }
                    }
                }.padding(20)
            }.scrollDismissesKeyboard(.interactively)
            bottom
        }.modifier(AnswerShake(progress:shakeProgress))
            .overlay { StarShower(token:streakBurst,large:false).allowsHitTesting(false).accessibilityHidden(true) }
    }
    private var instruction:String {
        let es=exercise.immersion
        switch exercise.kind {
        case .meaning:return es ? "¿Qué significa?" : "Choose the meaning"
        case .reverse:return es ? "Elige la frase equivalente" : "Choose the Spanish"
        case .listen:return es ? "Escucha y elige" : "Listen and choose"
        case .build:return es ? "Construye la frase" : "Build the sentence"
        case .write:return es ? "Recuerda la frase estudiada" : "Recall the Spanish phrase"
        case .dictation:return es ? "Escucha y escribe" : "Type what you hear"
        case .cloze:return es ? "Completa la frase" : "Fill in the missing word"
        case .match:return "Match the pairs"
        case .speak:return writingInstead ? "Recall the Spanish phrase" : "Listen and repeat aloud"
        }
    }
    @ViewBuilder private var prompt:some View {
        switch exercise.kind {
        case .listen,.dictation:
            VStack(spacing:12) {
                Image(systemName:"waveform.circle.fill").font(.system(size:65)).foregroundStyle(Color.luma)
                audioButtons
                if result == nil {
                    Button("Can’t listen right now? Use text") { useTextInstead() }.font(.caption.bold())
                }
            }.frame(maxWidth:.infinity).padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:20))
        case .meaning:
            Text(exercise.phrase.spanish).font(.system(.title,design:.rounded,weight:.bold)).frame(maxWidth:.infinity,alignment:.leading).padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:19))
            audioButtons
        case .cloze:
            Text(exercise.meaningText).font(.subheadline).foregroundStyle(.secondary)
            Text(exercise.gap).font(.title2.bold()).frame(maxWidth:.infinity,alignment:.leading).padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:19))
        case .match: EmptyView()
        case .speak:
            Text(writingInstead ? exercise.meaningText : exercise.phrase.spanish).font(.title2.bold()).frame(maxWidth:.infinity,alignment:.leading).padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:19))
            if !writingInstead { audioButtons }
        default:
            Text(exercise.meaningText).font(.title2.bold()).frame(maxWidth:.infinity,alignment:.leading).padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:19))
        }
    }
    @ViewBuilder private var response:some View {
        switch exercise.kind {
        case .meaning,.reverse,.listen,.cloze:
            ForEach(exercise.options,id:\.self) { option in
                answerTile(option,selected:picked==option,marked:result != nil && picked==option) { picked=option;Feedback.tap() }
            }
        case .build: wordBuilder
        case .write,.dictation: writingField
        case .match: matchBoard
        case .speak:
            if writingInstead { writingField }
            else {
                LumaButton(title:speech.recording ? "Stop recording" : "Tap to speak",icon:speech.recording ? "stop.fill" : "mic.fill",enabled:result==nil) {
                    if speech.recording { speech.finish() } else { voice.stop();speech.start(locale:locale) }
                }
                if !speech.status.isEmpty { Text(speech.status).font(.caption).foregroundStyle(.secondary) }
                if !speech.transcript.isEmpty { Text(speech.transcript).font(.title3).padding(13).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:12)) }
                Text("Speech compares recognized words, not accent quality.").font(.caption).foregroundStyle(.secondary)
                Button("Practice with typing instead") { speech.clear();writingInstead=true }.font(.subheadline.bold()).disabled(result != nil)
            }
        }
    }
    private func answerTile(_ text:String,selected:Bool,marked:Bool=false,action:@escaping ()->Void)->some View {
        Button(action:action) {
            HStack(alignment:.center,spacing:12) {
                Text(text).font(.body.weight(.medium)).foregroundStyle(.primary).frame(maxWidth:.infinity,alignment:.leading)
                Image(systemName:marked ? (result==true ? "checkmark.circle.fill" : "xmark.circle.fill") : selected ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(marked && result==false ? Color.orange : selected ? Color.luma : Color.secondary)
            }.padding(15).frame(minHeight:57)
                .background(selected ? Color.lavender : Color.panel,in:RoundedRectangle(cornerRadius:15))
                .overlay(RoundedRectangle(cornerRadius:15).stroke(selected ? Color.luma : Color.secondary.opacity(0.17),lineWidth:selected ? 2 : 1))
        }.buttonStyle(.plain).disabled(result != nil)
    }
    private var audioButtons:some View {
        VStack(alignment:.leading,spacing:7) {
            HStack(spacing:12) {
                Button { speech.clear();voice.say(exercise.phrase.spanish,locale:locale) } label:{ Label("Listen",systemImage:"speaker.wave.2.fill").font(.subheadline.bold()).padding(11).background(Color.panel,in:Capsule()) }
                Button { speech.clear();voice.say(exercise.phrase.spanish,slow:true,locale:locale) } label:{ Label("Slow",systemImage:"tortoise").font(.subheadline.bold()).padding(11).background(Color.panel,in:Capsule()) }
            }.buttonStyle(.plain).foregroundStyle(Color.luma)
            if voice.isSpeaking { Label("Playing · "+voice.voiceName,systemImage:"waveform").font(.caption).foregroundStyle(.secondary) }
            if !voice.errorMessage.isEmpty { Text(voice.errorMessage).font(.caption).foregroundStyle(.orange) }
        }
    }
    private var writingField:some View {
        VStack(alignment:.leading,spacing:7) {
            TextField("Type in Spanish…",text:$typed,axis:.vertical).lineLimit(2...5).textInputAutocapitalization(.never).autocorrectionDisabled().padding(16).frame(minHeight:90,alignment:.topLeading).background(Color.panel,in:RoundedRectangle(cornerRadius:18)).disabled(result != nil)
            if exercise.kind == .write || writingInstead { Text("Recall the Spanish expression. Common accepted variations are recognized when available.").font(.caption).foregroundStyle(.secondary) }
            Text("Accents and capitalization are optional.").font(.caption).foregroundStyle(.secondary)
        }
    }
    private var wordBuilder:some View {
        VStack(alignment:.leading,spacing:13) {
            Text(chosen.isEmpty ? "Tap words to build your answer" : chosen.map { tokens[$0] }.joined(separator:" "))
                .font(.title3.weight(.medium)).frame(maxWidth:.infinity,minHeight:78,alignment:.leading).padding(13).background(Color.lavender,in:RoundedRectangle(cornerRadius:15))
            LazyVGrid(columns:[GridItem(.adaptive(minimum:87),spacing:8)],spacing:8) {
                ForEach(tokens.indices,id:\.self) { i in
                    Button(tokens[i]) { chosen.append(i);Feedback.tap() }
                        .font(.body.weight(.medium)).padding(10).frame(maxWidth:.infinity,minHeight:45).background(Color.panel,in:RoundedRectangle(cornerRadius:10))
                        .overlay(RoundedRectangle(cornerRadius:10).stroke(Color.secondary.opacity(0.2),lineWidth:1))
                        .disabled(chosen.contains(i) || result != nil).opacity(chosen.contains(i) ? 0.25 : 1)
                }
            }
            Button("Undo last word") { if !chosen.isEmpty { chosen.removeLast() } }.disabled(chosen.isEmpty || result != nil)
        }
    }
    private var matchBoard:some View {
        VStack(alignment:.leading,spacing:12) {
            Text("Select Spanish, then its English meaning.").font(.subheadline).foregroundStyle(.secondary)
            HStack(alignment:.top,spacing:10) {
                VStack(spacing:10) {
                    ForEach(exercise.pairs) { p in
                        matchTile(p.spanish,selected:matchLeft==p.id,finished:matched.contains(p.id)) { matchLeft=p.id;matchError="";Feedback.tap() }
                    }
                }.frame(maxWidth:.infinity)
                VStack(spacing:10) {
                    ForEach(matchRight) { p in
                        matchTile(p.english,selected:false,finished:matched.contains(p.id)) { selectMatch(p) }
                    }
                }.frame(maxWidth:.infinity)
            }
            if !matchError.isEmpty { Text(matchError).font(.subheadline.bold()).foregroundStyle(.orange) }
            Text("\(matched.count) / \(exercise.pairs.count) pairs").font(.caption.bold()).foregroundStyle(Color.luma)
        }
    }
    private func matchTile(_ text:String,selected:Bool,finished:Bool,action:@escaping ()->Void)->some View {
        Button(action:action) {
            Text(text).font(.subheadline.weight(.semibold)).multilineTextAlignment(.center).frame(maxWidth:.infinity,minHeight:75).padding(7)
                .foregroundStyle(finished ? Color.secondary : Color.primary)
                .background(selected ? Color.lavender : Color.panel,in:RoundedRectangle(cornerRadius:13))
                .overlay(RoundedRectangle(cornerRadius:13).stroke(selected ? Color.luma : Color.secondary.opacity(0.18),lineWidth:selected ? 2 : 1))
                .opacity(finished ? 0.36 : 1)
        }.buttonStyle(.plain).disabled(finished || result != nil)
    }
    private var bottom:some View {
        VStack(alignment:.leading,spacing:10) {
            if let value=result {
                HStack(alignment:.top,spacing:10) {
                    Image(systemName:value ? "checkmark.circle.fill" : "lightbulb.fill").font(.title2).symbolEffect(.bounce,value:motion && !reduceMotion && value ? burst : 0)
                    VStack(alignment:.leading,spacing:4) {
                        Text(value ? rewardTitle : "Not quite — learn from this").font(.headline)
                        if exercise.kind != .match {
                            Text(exercise.phrase.spanish+" · "+exercise.meaningText).font(.subheadline)
                            if !value || exercise.kind == .cloze { Text(exercise.phrase.note).font(.caption) }
                            if value && spellingReminder { Text("Correct! Notice the Spanish spelling above.").font(.caption) }
                        } else { Text("All pairs matched").font(.subheadline) }
                        if value { Text(rewardSubtitle).font(.caption.weight(.semibold)) }
                    }
                    Spacer(minLength:0)
                    if value && combo>0 && combo%3==0 { ZStack { Image(systemName:"sparkles").font(.title); RewardBurst(token:burst,large:false).scaleEffect(0.45) }.frame(width:42,height:42) }
                }.foregroundStyle(value ? Color.luma : Color.orange).padding(13).background(value ? Color.lavender : Color.orange.opacity(0.10),in:RoundedRectangle(cornerRadius:15))
            }
            LumaButton(title:result != nil ? "Continue" : exercise.kind == .match ? "Match all pairs" : "Check answer",icon:result != nil ? "arrow.right" : "checkmark",enabled:canSubmit) {
                if result != nil { advance() } else { check() }
            }
        }.padding(.horizontal,18).padding(.vertical,13).background(Color.paper).overlay(alignment:.top){ Divider() }
            .animation(motion && !reduceMotion ? .easeOut(duration:0.22) : nil,value:result)
    }
    private var canSubmit:Bool {
        if result != nil { return true }
        switch exercise.kind {
        case .meaning,.reverse,.listen,.cloze:return picked != nil
        case .build:return !chosen.isEmpty
        case .write,.dictation:return !typed.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty
        case .speak:return writingInstead ? !typed.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty : !speech.recording && !speech.transcript.isEmpty
        default:return false
        }
    }
    private func prepare() {
        picked=nil;typed="";chosen=[];result=nil;hint=false;writingInstead=false;spellingReminder=false;matched=[];matchLeft=nil;matchMissed=[];matchError=""
        speech.clear()
        let base=exercise.phrase.spanish.split(separator:" ").map(String.init)
        var extra:[String]=[]
        if exercise.kind == .build {
            extra=Array(["también","muy","aquí","ayer","ahora","no"].filter { token in !base.contains(where:{ normalized($0)==normalized(token) }) }.shuffled().prefix(2))
        }
        tokens=(base+extra).shuffled()
        matchRight=exercise.pairs.shuffled()
        if exercise.kind == .listen || exercise.kind == .dictation { voice.say(exercise.phrase.spanish,locale:locale) }
    }
    private func selectMatch(_ item:Phrase) {
        guard let selected=matchLeft,let p=exercise.pairs.first(where:{$0.id==selected}),!matched.contains(item.id) else { return }
        if selected==item.id {
            let first = !matchMissed.contains(selected)
            firstTotal += 1;if first { firstCorrect += 1 }
            matched.insert(selected);matchLeft=nil;matchError=""
            record(p,correct:true,first:first,schedule:true)
            if matched.count==exercise.pairs.count { result=true;rewardTitle="All matched!" }
        } else {
            matchMissed.insert(selected);matchLeft=nil;matchError="Try that pair again."
            record(p,correct:false,first:false,schedule:false)
        }
    }
    private func useTextInstead() {
        voice.stop();speech.clear()
        var replacement=exercise
        replacement.kind=exercise.kind == .listen ? .meaning : .write
        exercises[index]=replacement
        prepare()
    }
    private func check() {
        guard result==nil else { return }
        let p=exercise.phrase
        let correct:Bool
        switch exercise.kind {
        case .meaning,.listen:correct=picked==exercise.meaningText
        case .reverse:correct=picked==p.spanish
        case .cloze:correct=picked==exercise.missing
        case .build:correct=normalized(chosen.map{tokens[$0]}.joined(separator:" "))==normalized(p.spanish)
        case .dictation:correct=SpanishAnswers.matches(typed,p.spanish)
        case .write:correct=TranslationVariants.matches(typed,expected:p.spanish,id:p.id)
        case .speak:correct=SpanishAnswers.matches(writingInstead ? typed : speech.transcript,p.spanish)
        default:return
        }
        spellingReminder=correct && (exercise.kind == .write || exercise.kind == .dictation || (exercise.kind == .speak && writingInstead)) && SpanishAnswers.needsSpellingReminder(typed,p.spanish)
        voice.stop();speech.clear()
        let first=attempted.insert(exercise.id).inserted
        if first { firstTotal += 1;if correct { firstCorrect += 1 } }
        record(p,correct:correct,first:first,schedule:true)
        result=correct
        if !correct && corrected.insert(exercise.id).inserted {
            var retry=exercise;retry.options.shuffle()
            exercises.append(retry)
        }
    }
    private func record(_ p:Phrase,correct:Bool,first:Bool,schedule:Bool) {
        let oldLevel=store.level,oldMastered=store.crystalCount
        if !correct { missedPhrases.insert(p.id) }
        store.answer(p,correct:correct,firstTry:first,schedule:schedule,needsReview:missedPhrases.contains(p.id),gardenReview:run.review || run.spiralIDs.contains(p.id))
        if correct {
            let points=first ? 10 : 5;earned += points;combo += 1;bestCombo=max(bestCombo,combo)
            let levelChanged=store.level>oldLevel,mastered=store.crystalCount>oldMastered
            if levelChanged { levelUps += store.level-oldLevel }
            if mastered { newMastered += store.crystalCount-oldMastered }
            rewardTitle=levelChanged ? "Level \(store.level)!" : mastered ? "Crystal discovered" : combo%3==0 ? "\(combo) in a row!" : "¡Muy bien!"
            rewardSubtitle="+\(points) XP";burst += 1
            if combo%3==0 { streakBurst += 1 }
            Feedback.success(levelChanged ? .level : mastered ? .mastery : combo%3==0 ? (combo>=9 ? .comboPeak : combo>=6 ? .comboHigh : .combo) : .correct)
        } else {
            combo=0;rewardTitle="";Feedback.retry()
            if motion && !reduceMotion {
                withAnimation(.linear(duration:0.38)) { shakeProgress += 1 }
            }
        }
    }
    private func advance() {
        voice.stop();speech.clear()
        if index+1<exercises.count { index += 1;prepare();return }
        if run.vocabularyBatch { store.finishVocabulary(run.phrases.filter { !run.spiralIDs.contains($0.id) }.map(\.id)) }
        if let unit=run.unitID { store.finish(unit:unit,part:run.part,total:run.parts) }
        if let checkpoint=run.checkpointUnitID {
            if checkpointPassed { store.finishCheckpoint(checkpoint,accuracy:accuracy) }
        } else if let unit=run.consolidationUnitID { store.finishConsolidation(unit) }
        else if run.review || run.practiceOnly { store.finishPractice() }
        completedNewBadges=store.collectibles.filter { $0.unlocked && !startBadges.contains($0.id) }.map(\.title)
        if motion && !reduceMotion { withAnimation(.spring(response:0.45,dampingFraction:0.78)) { done=true } } else { done=true }
        burst += 1
        Feedback.success(!checkpointPassed ? .retry : store.garden.tier>startGardenTier || levelUps>0 || !completedNewBadges.isEmpty ? .level : store.garden.bloomCount>startGardenBloom ? .mastery : store.garden.plantCount>startGardenPlants ? .plant : store.garden.water>startGardenWater ? .water : .complete)
    }
    var complete: some View {
        VStack(spacing:16) {
            ScrollView {
                VStack(spacing:18) {
                    ZStack {
                        LumaCrystal(stage:store.crystalStage,size:140)
                        RewardBurst(token:burst,large:true)
                    }.padding(.top,30)
                    Text(checkpointPassed ? "¡Excelente!" : "Keep practicing!").font(.system(.largeTitle,design:.rounded,weight:.heavy))
                    Text(run.checkpointUnitID != nil ? (checkpointPassed ? "Checkpoint passed" : "Checkpoint needs 75% first-try accuracy") : run.consolidationUnitID != nil ? "Skills strengthened" : "Lesson complete").font(.title2)
                    Text("+\(earned) XP").font(.system(.largeTitle,design:.rounded,weight:.heavy)).foregroundStyle(Color.luma)
                    if store.garden.tier > startGardenTier {
                        RewardBanner(title:"Your garden expanded!",subtitle:GardenSnapshot.tiers[store.garden.tier].name,symbol:"leaf.fill",token:burst)
                    } else if store.garden.bloomCount > startGardenBloom {
                        RewardBanner(title:"Your garden is blooming!",subtitle:"\(store.garden.bloomCount-startGardenBloom) new flowers",symbol:"flower.fill",token:burst)
                    } else if store.garden.plantCount > startGardenPlants {
                        RewardBanner(title:"New seedlings!",subtitle:"\(store.garden.plantCount-startGardenPlants) added to your garden",symbol:"leaf.fill",token:burst)
                    } else if store.garden.water>startGardenWater {
                        RewardBanner(title:"Garden watered!",subtitle:"\(store.garden.water-startGardenWater) successful reviews",symbol:"drop.fill",token:burst)
                    }
                    HStack(spacing:10) {
                        summaryStat("target","\(accuracy)%","Accuracy")
                        summaryStat("flame.fill","\(bestCombo)","Best combo")
                        summaryStat("sparkles","\(newMastered)","Mastered")
                    }
                    if !missedPhrases.isEmpty {
                        VStack(alignment:.leading,spacing:12) {
                            Text("Remember for next time").font(.headline)
                            ForEach(Array(Set(run.phrases.map(\.id)).intersection(missedPhrases)).sorted().prefix(4),id:\.self) { id in
                                if let phrase=run.phrases.first(where:{$0.id==id}) {
                                    VStack(alignment:.leading,spacing:4) {
                                        Text(phrase.spanish).font(.subheadline.bold()).foregroundStyle(Color.luma)
                                        Text(phrase.english).font(.caption)
                                        Text(phrase.note).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }.frame(maxWidth:.infinity,alignment:.leading).padding(15).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
                    }
                    ForEach(completedNewBadges,id:\.self) { title in
                        RewardBanner(title:title,subtitle:"Milestone unlocked",symbol:"sparkles",token:burst)
                    }
                    if levelUps > 0 { Text("You gained \(levelUps) level\(levelUps == 1 ? "" : "s")!").font(.headline).foregroundStyle(Color.luma) }
                    Text(checkpointPassed ? "Your progress is saved. Continue along the path when you’re ready." : "Your XP and practice are saved. Revisit the lesson or mistakes and try the checkpoint again.").multilineTextAlignment(.center).foregroundStyle(.secondary)
                }.padding(24)
            }
            LumaButton(title:"Back to path",icon:"checkmark") { dismiss() }.padding(20)
        }.overlay { if checkpointPassed { StarShower(token:burst,large:true).allowsHitTesting(false).accessibilityHidden(true) } }
    }
    func summaryStat(_ icon:String,_ value:String,_ label:String)->some View {
        VStack(spacing:8) {
            Image(systemName:icon).foregroundStyle(Color.luma)
            Text(value).font(.title2.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth:.infinity).padding(12).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
    }

}
struct StoryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: LearningStore
    @EnvironmentObject var voice: Voice
    @AppStorage("luma.locale") var locale = "es-MX"
    let scene: Adventure
    @State private var index = 0
    @State private var choice: String?
    @State private var done = false
    @State private var reward = false
    @State private var sceneBurst = 0
    @State private var answeredTurn: Set<String> = []
    var turn: Turn { scene.turns[index] }
    var body: some View {
        VStack(spacing:16) {
            HStack {
                Button { dismiss() } label:{ Image(systemName:"xmark").padding(12).background(Color.panel,in:Circle()) }
                Spacer()
                Text(scene.place).font(.subheadline).foregroundStyle(.secondary)
                Spacer()
            }
            if done {
                Spacer()
                ZStack { LumaCrystal(stage:store.crystalStage,size:110); RewardBurst(token:sceneBurst,large:true) }
                Text("Adventure complete!").font(.largeTitle.bold()).multilineTextAlignment(.center)
                Text(reward ? "+30 XP" : "Great practice").foregroundStyle(Color.luma).font(.title.bold())
                Spacer()
                LumaButton(title:"Back to Explore") { dismiss() }
            } else {
                ProgressView(value:Double(index),total:Double(scene.turns.count)).tint(.luma)
                ScrollView {
                    VStack(alignment:.leading,spacing:20) {
                        Image(systemName:scene.symbol).font(.system(size:60)).foregroundStyle(.white)
                            .frame(maxWidth:.infinity,minHeight:120).background(LinearGradient(colors:[.luma,.softLuma],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:22))
                        Text(turn.speaker).font(.caption.bold()).foregroundStyle(Color.luma)
                        Text(turn.line).font(.title.bold())
                        if ["review_studio","museum","roundtable"].contains(scene.id) {
                            DisclosureGroup("English translation") { Text(turn.meaning).foregroundStyle(.secondary) }
                        } else { Text(turn.meaning).foregroundStyle(.secondary) }
                        Button { voice.say(turn.line,locale:locale) } label: { Label("Listen",systemImage:"speaker.wave.2.fill") }
                        Text(turn.question).font(.headline)
                        ForEach(turn.choices,id:\.self) { option in
                            Button {
                                voice.stop()
                                choice = option
                                if option == turn.answer {
                                    if answeredTurn.insert(turn.id).inserted { sceneBurst += 1; Feedback.success() }
                                } else { Feedback.retry() }
                            } label: {
                                Text(option).padding(15).frame(maxWidth:.infinity,alignment:.leading)
                                    .foregroundStyle(choice == option ? Color.luma : Color.primary)
                                    .background(choice == option ? Color.lavender : Color.panel,in:RoundedRectangle(cornerRadius:14))
                            }.buttonStyle(.plain)
                        }
                        if let choice {
                            if choice == turn.answer { RewardBanner(title:"¡Muy bien!",subtitle:turn.explanation,symbol:"checkmark",token:sceneBurst) }
                            else { Text("Try another response.").font(.subheadline).foregroundStyle(.secondary) }
                        }
                    }
                }
                LumaButton(title:"Continue",enabled:choice == turn.answer) {
                    if index+1 == scene.turns.count {
                        reward = !store.data.scenes.contains(scene.id); store.finish(scene:scene.id); done = true; sceneBurst += 1; voice.stop(); Feedback.success(.complete)
                    } else { index += 1; choice = nil; voice.say(turn.line,locale:locale) }
                }
            }
        }.padding(20).onDisappear { voice.stop() }
    }
}
