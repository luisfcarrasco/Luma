import SwiftUI
struct Exercise: Identifiable {
    enum Kind: Equatable { case flash, meaning, listen, build, write, dictation }
    let id = UUID()
    let phrase: Phrase
    let kind: Kind
    let options: [String]
    var immersion: Bool
    var meaningText: String { immersion ? (phrase.gloss ?? phrase.english) : phrase.english }
    static func create(run: LessonRun) -> [Exercise] {
        run.phrases.flatMap { p -> [Exercise] in
            if let entry = LexiconBank.byID[p.id] {
                let options = ([entry.meaning] + LexiconBank.distractors(entry)).shuffled()
                let flash = Exercise(phrase:p,kind:.flash,options:[],immersion:false)
                let meaning = Exercise(phrase:p,kind:.meaning,options:options,immersion:false)
                let listening = Exercise(phrase:p,kind:.listen,options:options.shuffled(),immersion:false)
                let dictation = Exercise(phrase:p,kind:.dictation,options:[],immersion:false)
                if run.review {
                    let interval = run.strength[p.id] ?? 0
                    return [interval >= 4 ? dictation : interval >= 1 ? listening : meaning]
                }
                return [flash, meaning, listening, dictation]
            }
            let immersion = p.gloss != nil && (UserDefaults.standard.object(forKey:"luma.immersion") as? Bool ?? true)
            let meaning = immersion ? (p.gloss ?? p.english) : p.english
            let pool = immersion ? Curriculum.all.compactMap(\.gloss) : Curriculum.all.map(\.english)
            let wrong = Array(Set(pool.filter { $0 != meaning })).shuffled()
            let options = ([meaning] + Array(wrong.prefix(3))).shuffled()
            let practice = [
                Exercise(phrase:p,kind:.meaning,options:options,immersion:immersion),
                Exercise(phrase:p,kind:.listen,options:options.shuffled(),immersion:immersion),
                Exercise(phrase:p,kind:immersion ? .write : (p.spanish.split(separator:" ").count > 1 ? .build : .write),options:[],immersion:immersion)
            ]
            if run.review {
                let interval = run.strength[p.id] ?? 0
                if interval >= 4 {
                    return [Exercise(phrase:p,kind:.write,options:[],immersion:immersion)]
                }
                if interval >= 1 { return [practice[1]] }
                return [practice[0]]
            }
            return [Exercise(phrase:p,kind:.flash,options:[],immersion:immersion)] + practice
        }
    }
}
func normalized(_ value:String) -> String {
    value.lowercased().replacingOccurrences(of:"ñ",with:"§").folding(options:[.diacriticInsensitive],locale:Locale(identifier:"es")).replacingOccurrences(of:"§",with:"ñ").components(separatedBy:CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator:" ")
}
func exactSpanish(_ value:String)->String {
    value.precomposedStringWithCanonicalMapping.lowercased().components(separatedBy:CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator:" ")
}
struct LessonView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: LearningStore
    @EnvironmentObject var voice: Voice
    @AppStorage("luma.locale") var locale = "es-MX"
    let run: LessonRun
    @State private var exercises: [Exercise]
    @State private var index = 0
    @State private var picked: String?
    @State private var typed = ""
    @State private var tokens: [String] = []
    @State private var chosen: [Int] = []
    @State private var result: Bool? = nil
    @State private var missed = false
    @State private var missedPhrases: Set<String> = []
    @State private var earned = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("luma.motion") private var motion = true
    @State private var done = false
    @State private var combo = 0
    @State private var bestCombo = 0
    @State private var burst = 0
    @State private var rewardTitle = ""
    @State private var rewardSubtitle = ""
    @State private var hint = false
    @State private var newMastered = 0
    @State private var levelUps = 0
    @State private var startBadges: Set<String> = []
    @State private var startGardenPlants=0
    @State private var startGardenBloom=0
    @State private var startGardenTier=0
    @State private var startGardenWater=0
    @State private var completedNewBadges: [String] = []
    init(run: LessonRun) {
        self.run = run
        _exercises = State(initialValue:Exercise.create(run:run))
    }
    var exercise: Exercise { exercises[index] }
    var body: some View {
        Group {
            if done { complete }
            else {
                VStack(spacing:0) {
                    HStack(spacing:16) {
                        Button { dismiss() } label: { Image(systemName:"xmark").font(.headline).padding(12).background(Color.panel,in:Circle()) }.accessibilityLabel("Close lesson")
                        ProgressView(value:Double(index),total:Double(exercises.count)).tint(.luma)
                        Text("\(index+1)/\(exercises.count)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    }.padding(18)
                    HStack {
                        Label("+\(earned) XP",systemImage:"sparkles").foregroundStyle(Color.luma)
                            .contentTransition(.numericText())
                        Spacer()
                        if combo > 1 { Label("\(combo) in a row",systemImage:"flame.fill").foregroundStyle(Color.luma).contentTransition(.numericText()) }
                    }.font(.subheadline.weight(.semibold)).padding(.horizontal,22)
                    .animation(reduceMotion || !motion ? nil : .spring(),value:combo)
                    ScrollView {
                        VStack(alignment:.leading,spacing:20) {
                            Text(run.title).font(.caption.weight(.semibold)).foregroundStyle(Color.luma)
                            Text(instruction).font(.system(.title,design:.rounded,weight:.bold))
                            if exercise.kind != .listen && exercise.kind != .dictation {
                                ZStack {
                                    RoundedRectangle(cornerRadius:24).fill(Color.lavender)
                                    Image(systemName:exercise.phrase.symbol).font(.system(size:64,weight:.light)).foregroundStyle(Color.luma)
                                }.frame(height:126).accessibilityHidden(true)
                            }
                            if exercise.kind == .flash || exercise.kind == .meaning {
                                Text(exercise.phrase.spanish).font(.system(.largeTitle,design:.rounded,weight:.bold))
                            } else if exercise.kind != .listen && exercise.kind != .dictation {
                                Text(exercise.meaningText).font(.title2.bold())
                            }
                            if exercise.kind == .flash || exercise.kind == .meaning || exercise.kind == .listen || exercise.kind == .dictation {
                                HStack {
                                    audioButton(false)
                                    audioButton(true)
                                }
                            }
                            switch exercise.kind {
                            case .flash:
                                Text(exercise.meaningText).font(.title2)
                                Text(exercise.phrase.note).font(.body).foregroundStyle(.secondary)
                            case .meaning,.listen:
                                ForEach(exercise.options,id:\.self) { option in
                                    Button { picked = option; Feedback.tap() } label: {
                                        HStack {
                                            Text(option).font(.body.weight(.medium))
                                            Spacer()
                                            Image(systemName:picked == option ? "largecircle.fill.circle" : "circle")
                                        }.padding(16).foregroundStyle(picked == option ? Color.luma : Color.primary)
                                            .background(picked == option ? Color.lavender : Color.panel,in:RoundedRectangle(cornerRadius:14))
                                    }.buttonStyle(.plain).disabled(result == true)
                                }
                            case .build:
                                VStack(alignment:.leading,spacing:12) {
                                    Text(chosen.isEmpty ? "Tap words to build the sentence" : chosen.map { tokens[$0] }.joined(separator:" "))
                                        .font(.title3.weight(.medium)).frame(maxWidth:.infinity,minHeight:60,alignment:.leading).padding(12).background(Color.lavender,in:RoundedRectangle(cornerRadius:16))
                                    LazyVGrid(columns:[GridItem(.adaptive(minimum:85))],spacing:8) {
                                        ForEach(tokens.indices,id:\.self) { i in
                                            Button(tokens[i]) { chosen.append(i); Feedback.tap() }
                                                .font(.body.weight(.medium)).padding(10).frame(maxWidth:.infinity)
                                                .background(Color.panel,in:RoundedRectangle(cornerRadius:10))
                                                .disabled(chosen.contains(i) || result == true).opacity(chosen.contains(i) ? 0.25 : 1)
                                        }
                                    }
                                    Button("Undo last word") { if !chosen.isEmpty { chosen.removeLast() } }.disabled(chosen.isEmpty || result == true)
                                }
                            case .write,.dictation:
                                TextField(exercise.immersion ? "Escribe la frase modelo" : "Type in Spanish",text:$typed,axis:.vertical).lineLimit(3...6).textInputAutocapitalization(.never).autocorrectionDisabled().padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:14)).disabled(result == true)
                                if exercise.immersion { Text("Recuerda la frase estudiada. Puede haber otras formas válidas de expresar la misma idea.").font(.caption).foregroundStyle(.secondary) }
                            }
                            if exercise.immersion {
                                Button(hint ? "Ocultar traducción" : "Mostrar traducción") { hint.toggle() }.font(.subheadline)
                                if hint { Text(exercise.phrase.english).foregroundStyle(.secondary) }
                            }
                            if let result {
                                if result && !rewardTitle.isEmpty {
                                    RewardBanner(title:rewardTitle,subtitle:rewardSubtitle,symbol:combo >= 3 ? "flame.fill" : "checkmark",token:burst)
                                        .transition(.opacity.combined(with:.scale(scale:0.97)))
                                }
                                VStack(alignment:.leading,spacing:5) {
                                    Label(result ? "¡Muy bien!" : (exercise.immersion ? "Compara con el modelo" : "Not quite — try again"),systemImage:result ? "checkmark.circle.fill" : "lightbulb")
                                        .font(.headline)
                                    Text(exercise.phrase.spanish + " · " + exercise.meaningText).font(.subheadline)
                                    Text(exercise.phrase.note).font(.subheadline)
                                }.padding(14).frame(maxWidth:.infinity,alignment:.leading).background(Color.lavender,in:RoundedRectangle(cornerRadius:16))
                            }
                        }.padding(22)
                    }.scrollDismissesKeyboard(.interactively)
                    LumaButton(title:exercise.kind == .flash || result == true ? (exercise.immersion ? "Continuar" : "Continue") : (exercise.immersion ? "Comprobar" : "Check answer"),enabled: canSubmit) {
                        if exercise.kind == .flash || result == true { advance() } else { check() }
                    }.padding(18)
                }
            }
        }.background(Color.paper).onAppear { startBadges = Set(store.collectibles.filter(\.unlocked).map(\.id)); startGardenPlants=store.garden.plantCount; startGardenBloom=store.garden.bloomCount; startGardenTier=store.garden.tier; startGardenWater=store.garden.water; prepare() }.onDisappear { voice.stop(); RewardAudio.shared.stop() }
    }
    var instruction:String {
        if exercise.immersion {
            switch exercise.kind {
            case .flash: return "Explora la expresión"
            case .meaning: return "¿Qué significa?"
            case .listen: return "Escucha y elige"
            case .build: return "Construye la frase"
            case .write: return "Recuerda la expresión"
            case .dictation: return "Escucha y escribe"
            }
        }
        switch exercise.kind {
        case .flash: return "Learn the phrase"
        case .meaning: return "What does this mean?"
        case .listen: return "Listen and choose"
        case .build: return "Build the Spanish phrase"
        case .write: return "Write it in Spanish"
        case .dictation: return "Listen and spell the word"
        }
    }
    var canSubmit:Bool {
        if result == true || exercise.kind == .flash { return true }
        switch exercise.kind {
        case .meaning,.listen: return picked != nil
        case .build: return !chosen.isEmpty
        case .write,.dictation: return !typed.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty
        case .flash: return true
        }
    }
    func audioButton(_ slow:Bool) -> some View {
        Button { voice.say(exercise.phrase.spanish,slow:slow,locale:locale) } label: {
            Label(slow ? "Slow" : "Listen",systemImage:slow ? "tortoise" : "speaker.wave.2.fill")
                .font(.subheadline.weight(.semibold)).padding(12).background(Color.lavender,in:Capsule())
        }.buttonStyle(.plain).foregroundStyle(Color.luma)
    }
    func prepare() {
        tokens = exercise.phrase.spanish.split(separator:" ").map(String.init).shuffled()
        if exercise.kind == .listen || exercise.kind == .dictation { voice.say(exercise.phrase.spanish,locale:locale) }
    }
    func check() {
        let p = exercise.phrase
        let correct:Bool
        switch exercise.kind {
        case .meaning,.listen: correct = picked == exercise.meaningText
        case .build: correct = normalized(chosen.map { tokens[$0] }.joined(separator:" ")) == normalized(p.spanish)
        case .write: correct = exercise.immersion ? exactSpanish(typed) == exactSpanish(p.spanish) : normalized(typed) == normalized(p.spanish)
        case .dictation: correct = exactSpanish(typed) == exactSpanish(p.spanish)
        case .flash: return
        }
        voice.stop()
        let oldLevel = store.level
        let oldMastered = store.crystalCount
        result = correct
        if !correct { missedPhrases.insert(p.id) }
        store.answer(p,correct:correct,firstTry:!missed,schedule:run.review || exercise.kind == .build || exercise.kind == .write || exercise.kind == .dictation,needsReview:missedPhrases.contains(p.id),gardenReview:run.review)
        if correct {
            let points = missed ? 5 : 10
            earned += points; combo = missed ? 0 : combo+1; bestCombo = max(bestCombo,combo)
            let levelChanged = store.level > oldLevel
            let mastered = store.crystalCount > oldMastered
            if levelChanged { levelUps += store.level-oldLevel }
            if mastered { newMastered += store.crystalCount-oldMastered }
            rewardTitle = levelChanged ? "Level \(store.level)!" : mastered ? "Crystal discovered" : combo > 0 && combo%3 == 0 ? "\(combo) correct in a row!" : "¡Muy bien!"
            rewardSubtitle = "+\(points) XP" + (mastered ? " · Phrase mastered" : "")
            burst += 1
            let cue:RewardCue
            if levelChanged { cue = .level }
            else if mastered { cue = .mastery }
            else if combo > 0 && combo%3 == 0 { cue = combo >= 9 ? .comboPeak : combo >= 6 ? .comboHigh : .combo }
            else { cue = .correct }
            Feedback.success(cue)
        } else { missed = true; combo = 0; rewardTitle = ""; Feedback.retry() }
    }
    func advance() {
        voice.stop()
        if index + 1 == exercises.count {
            if run.vocabularyBatch { store.finishVocabulary(run.phrases.map(\.id)) }
            if let unit = run.unitID { store.finish(unit:unit,part:run.part,total:run.parts) }
            completedNewBadges = store.collectibles.filter { $0.unlocked && !startBadges.contains($0.id) }.map(\.title)
            if reduceMotion || !motion { done = true } else { withAnimation(.spring(response:0.45,dampingFraction:0.77)) { done = true } }
            burst += 1
            if store.garden.tier>startGardenTier || levelUps>0 || !completedNewBadges.isEmpty { Feedback.success(.level) }
            else if store.garden.bloomCount>startGardenBloom { Feedback.success(.mastery) }
            else if store.garden.plantCount>startGardenPlants { Feedback.success(.plant) }
            else if store.garden.water>startGardenWater { Feedback.success(.water) }
            else { Feedback.success(.complete) }
        } else {
            index += 1; picked = nil; typed = ""; chosen = []; result = nil; missed = false; hint = false; rewardTitle = ""; prepare()
        }
    }
    var complete: some View {
        VStack(spacing:16) {
            ScrollView {
                VStack(spacing:18) {
                    ZStack {
                        LumaCrystal(stage:store.crystalStage,size:140)
                        RewardBurst(token:burst,large:true)
                    }.padding(.top,30)
                    Text("¡Excelente!").font(.system(.largeTitle,design:.rounded,weight:.heavy))
                    Text(run.parts > 1 && run.part+1 < run.parts ? "Practice session complete" : "Lesson complete").font(.title2)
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
                        summaryStat("flame.fill","\(bestCombo)","Best combo")
                        summaryStat("sparkles","\(newMastered)","Mastered")
                        summaryStat("chart.line.uptrend.xyaxis","\(store.level)","Level")
                    }
                    ForEach(completedNewBadges,id:\.self) { title in
                        RewardBanner(title:title,subtitle:"Milestone unlocked",symbol:"sparkles",token:burst)
                    }
                    if levelUps > 0 { Text("You gained \(levelUps) level\(levelUps == 1 ? "" : "s")!").font(.headline).foregroundStyle(Color.luma) }
                    Text("Your progress is saved. Take a break or come back for a quick review when you're ready.").multilineTextAlignment(.center).foregroundStyle(.secondary)
                }.padding(24)
            }
            LumaButton(title:"Back to Luma",icon:"checkmark") { dismiss() }.padding(20)
        }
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
