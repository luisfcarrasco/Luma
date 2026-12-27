import SwiftUI

extension Color {
    static let luma = Color(red: 0.47, green: 0.27, blue: 0.93)
    static let softLuma = Color(red: 0.67, green: 0.55, blue: 0.98)
    static let lavender = Color.luma.opacity(0.10)
    static let paper = Color(uiColor: .systemBackground)
    static let panel = Color(uiColor: .secondarySystemBackground)
}
struct LumaButton: View {
    let title: String
    var icon: String = "arrow.right"
    var enabled = true
    let action: () -> Void
    var body: some View {
        Button {
            Feedback.tap(); action()
        } label: {
            HStack { Spacer(); Text(title).font(.headline); Spacer(); Image(systemName:icon) }
                .padding(18).foregroundStyle(.white)
                .background(enabled ? Color.luma : Color.gray, in: RoundedRectangle(cornerRadius:18))
        }.buttonStyle(.plain).disabled(!enabled)
    }
}
struct SectionHeading: View {
    let title: String
    var detail: String? = nil
    var body: some View {
        VStack(alignment:.leading,spacing:5) {
            Text(title).font(.system(.title, design:.rounded, weight:.bold))
            if let detail { Text(detail).font(.subheadline).foregroundStyle(.secondary) }
        }.frame(maxWidth:.infinity,alignment:.leading)
    }
}
struct Tile: View {
    let symbol: String
    let title: String
    let subtitle: String
    var trailing: String = "chevron.right"
    var body: some View {
        HStack(spacing:14) {
            Image(systemName:symbol).font(.title2).foregroundStyle(Color.luma)
                .frame(width:54,height:54).background(Color.lavender,in:RoundedRectangle(cornerRadius:16))
                .accessibilityHidden(true)
            VStack(alignment:.leading,spacing:5) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName:trailing).font(.subheadline.weight(.semibold)).foregroundStyle(Color.luma).accessibilityHidden(true)
        }.padding(14).frame(maxWidth:.infinity,alignment:.leading)
            .background(Color.panel,in:RoundedRectangle(cornerRadius:22))
    }
}
struct LessonRun: Identifiable {
    let id = UUID()
    let title: String
    let phrases: [Phrase]
    var unitID: String? = nil
    var review = false
    var part = 0
    var parts = 1
    var strength: [String:Int] = [:]
    var vocabularyBatch = false
    var checkpointUnitID: String? = nil
    var practiceOnly = false
    var overview:String? = nil
    var spiralIDs:Set<String> = []
    var consolidationUnitID:String? = nil
}
@main struct LumaApp: App {
    @StateObject private var store = LearningStore()
    @StateObject private var voice = Voice()
    @AppStorage("luma.appearance") private var appearance = "Light"
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).environmentObject(voice)
                .background(TapSoundObserver().frame(width:0,height:0))
                .tint(.luma).preferredColorScheme(appearance == "Light" ? .light : appearance == "Dark" ? .dark : nil)
        }
    }
}
struct RootView: View {
    @EnvironmentObject var store: LearningStore
    @EnvironmentObject var voice: Voice
    @AppStorage("luma.goal") var goal = 50
    @State private var run: LessonRun?
    @State private var scene: CurriculumScene?
    @State private var settings = false
    @State private var tab = 0
    @State private var showingChallengeReward = false
    @State private var challengeBurst = 0
    var body: some View {
        TabView(selection:$tab) {
            NavigationStack { JourneyPathView(start:start,consolidate:startConsolidation,checkpoint:startCheckpoint,review:startReview,words:startWords,story:{ scene=CurriculumScene(value:$0) }) }
                .tabItem { Label("Path",systemImage:"map.fill") }.tag(0)
            NavigationStack { PracticeHubView(review:startReview,mistakes:startMistakes,words:startWords) }
                .tabItem { Label("Practice",systemImage:"scope") }.tag(1)
            NavigationStack { explore }.tabItem { Label("Stories",systemImage:"book.fill") }.tag(2)
            NavigationStack { profile }.tabItem { Label("Me",systemImage:"person.crop.circle") }.tag(3)
        }
        .fullScreenCover(item:$run) { r in LessonView(run:r).environmentObject(store).environmentObject(voice) }
        .fullScreenCover(item:$scene) { s in StoryView(scene:s.value).environmentObject(store).environmentObject(voice).background(TapSoundObserver().frame(width:0,height:0)) }
        .sheet(isPresented:$settings) { SettingsView().background(TapSoundObserver().frame(width:0,height:0)) }
    }
    private func start(_ unit: Unit) {
        let total = max(1,(unit.phrases.count+5)/6)
        let part = store.nextPart(unit)
        let slice = Array(unit.phrases.dropFirst(part*6).prefix(6))
        let older=store.spiralReview(excluding:Set(unit.phrases.map(\.id)),limit:2)
        let all=slice+older
        let strengths=Dictionary(uniqueKeysWithValues:all.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
        run = LessonRun(title:unit.title + (total > 1 ? " · \(part+1)/\(total)" : ""),phrases:all,unitID:unit.id,part:part,parts:total,strength:strengths,overview:unit.subtitle,spiralIDs:Set(older.map(\.id)))
    }
    private func startReview() {
        let due = store.spiralReview(excluding:[],limit:8,dueOnly:true)
        guard !due.isEmpty else { return }
        let strengths = Dictionary(uniqueKeysWithValues:due.map { ($0.id, store.data.words[$0.id]?.interval ?? 0) })
        run = LessonRun(title:"Review",phrases:due,review:true,strength:strengths,practiceOnly:true)
    }
    private func startConsolidation(_ unit:Unit) {
        guard store.data.units.contains(unit.id) else { return }
        let weak=unit.phrases.sorted { a,b in
            let av=store.data.words[a.id]?.interval ?? 0,bv=store.data.words[b.id]?.interval ?? 0
            return av==bv ? a.id<b.id : av<bv
        }
        let focus=Array(weak.prefix(8))
        let older=store.spiralReview(excluding:Set(unit.phrases.map(\.id)),limit:2)
        let all=focus+older
        let strengths=Dictionary(uniqueKeysWithValues:all.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
        run=LessonRun(title:"Strengthen · "+unit.title,phrases:all,review:true,strength:strengths,overview:"Recall what you learned with harder questions. A little older material returns, too.",spiralIDs:Set(older.map(\.id)),consolidationUnitID:unit.id)
    }
    private func startCheckpoint(_ unit:Unit) {
        guard store.data.units.contains(unit.id),store.consolidatedTopics.contains(unit.id) else { return }
        let current=Array(unit.phrases.shuffled().prefix(6))
        let other=store.spiralReview(excluding:Set(unit.phrases.map(\.id)),limit:2)
        let phrases=current+other
        guard !phrases.isEmpty else { return }
        let strength=Dictionary(uniqueKeysWithValues:phrases.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
        run=LessonRun(title:"Checkpoint · "+unit.title,phrases:phrases,review:true,strength:strength,checkpointUnitID:unit.id)
    }
    private func startMistakes() {
        let phrases=Array(store.mistakes.prefix(8))
        guard !phrases.isEmpty else { return }
        let strength=Dictionary(uniqueKeysWithValues:phrases.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
        run=LessonRun(title:"Mistake practice",phrases:phrases,review:true,strength:strength,practiceOnly:true)
    }
    private func startWords() {
        guard let index=CourseLevel.allCases.firstIndex(of:store.preferredCourse) else { return }
        let batch=Array(LexiconBank.bands[index].filter { store.data.lexiconIntroduced?.contains($0.id) != true }.prefix(6))
        guard !batch.isEmpty else { return }
        let focus=batch.map(\.phrase)
        let older=store.spiralReview(excluding:Set(focus.map(\.id)),limit:2)
        let all=focus+older
        let strengths=Dictionary(uniqueKeysWithValues:all.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
        run=LessonRun(title:"Word trail · "+store.preferredCourse.rawValue,phrases:all,strength:strengths,vocabularyBatch:true,spiralIDs:Set(older.map(\.id)))
    }
    var profile: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                HStack {
                    SectionHeading(title:"Mi perfil",detail:"A little better every day.")
                    Button { settings=true } label: { Image(systemName:"gearshape").font(.title2).padding(12).background(Color.panel,in:Circle()) }.accessibilityLabel("Settings")
                }
                HStack(spacing:12) {
                    stat("flame.fill","\(store.streak)","Day streak")
                    stat("bolt.fill","\(store.data.xp)","Total XP")
                }
                NavigationLink { ProgressViewScreen() } label: { Tile(symbol:"chart.bar.xaxis",title:"Progress",subtitle:"Learning history and mastery") }.buttonStyle(.plain)
                NavigationLink { GardenView() } label: { GardenPreviewCard() }.buttonStyle(.plain)
                NavigationLink { CollectionScreen() } label: { Tile(symbol:"sparkles",title:"Collection",subtitle:"\(store.crystalCount) crystals · Level \(store.level)") }.buttonStyle(.plain)
                SectionHeading(title:"Challenges")
                ChallengeCard(title:"Daily practice",subtitle:"Earn your chosen daily XP goal",value:store.todayXP,target:goal,claimed:store.hasClaimed(store.dayChallengeID)) {
                    if store.claim(store.dayChallengeID,goal:goal) { Feedback.success(.mastery) }
                }
                ChallengeCard(title:"Weekly explorer",subtitle:"Complete three sessions this week",value:store.weeklyLessons,target:3,claimed:store.hasClaimed(store.weekChallengeID)) {
                    if store.claim(store.weekChallengeID,goal:goal) { Feedback.success(.mastery) }
                }
            }.padding(20)
        }.navigationTitle("Me").navigationBarTitleDisplayMode(.inline)
    }
    func stat(_ symbol:String,_ value:String,_ label:String) -> some View {
        VStack(alignment:.leading,spacing:8) {
            Image(systemName:symbol).foregroundStyle(Color.luma).font(.title3)
            Text(value).font(.system(.title2,design:.rounded,weight:.bold))
            Text(label).font(.subheadline).foregroundStyle(.secondary)
        }.padding(16).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:20))
    }
    var explore: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:17) {
                SectionHeading(title:"Explore Mexico City",detail:"Use what you learn in real-life conversations.")
                Image("LumaWorld").resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius:26))
                    .accessibilityLabel("Illustrated neighborhood with cafes, plazas and galleries")
                HStack {
                    Label("\(store.data.scenes.count) / \(Curriculum.scenes.count) adventures completed",systemImage:"map.fill").font(.subheadline.bold()).foregroundStyle(Color.luma)
                    Spacer()
                }
                ForEach(Curriculum.scenes) { s in
                    let unlocked = store.data.units.contains(s.prerequisite)
                    Button { if unlocked { scene = CurriculumScene(value:s) } } label: {
                        VStack(alignment:.leading,spacing:12) {
                            ZStack {
                                RoundedRectangle(cornerRadius:20).fill(LinearGradient(colors:[.luma,.softLuma],startPoint:.topLeading,endPoint:.bottomTrailing))
                                Image(systemName:s.symbol).font(.system(size:67,weight:.light)).foregroundStyle(.white)
                            }.frame(height:140)
                            Text(s.place).font(.caption.weight(.semibold)).foregroundStyle(Color.luma)
                            Text(s.title).font(.title3.bold())
                            Label(unlocked ? (store.data.scenes.contains(s.id) ? "Completed · Replay" : "Start conversation") : "Complete \(Curriculum.units.first { $0.id == s.prerequisite }?.title ?? "lesson")",systemImage:unlocked ? "arrow.right.circle" : "lock")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }.padding(14).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:24))
                    }.buttonStyle(.plain).disabled(!unlocked)
                }
            }.padding(22)
        }.navigationTitle("Explore").navigationBarTitleDisplayMode(.inline)
    }
}
struct CurriculumScene: Identifiable {
    let value: Adventure
    var id: String { value.id }
}
struct ProgressViewScreen: View {
    @EnvironmentObject var store: LearningStore
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:22) {
                SectionHeading(title:"Look how far you've come",detail:"Every small step counts.")
                NavigationLink { CollectionScreen() } label: {
                    HStack {
                        LumaCrystal(stage:store.crystalStage,size:70)
                        VStack(alignment:.leading) {
                            Text("Crystal garden").font(.headline)
                            Text("\(store.crystalCount) crystals earned").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName:"chevron.right").foregroundStyle(Color.luma)
                    }.padding(14).background(Color.lavender,in:RoundedRectangle(cornerRadius:22))
                }.buttonStyle(.plain)
                VStack(alignment:.leading,spacing:12) {
                    Text("Level \(store.level)").font(.system(.largeTitle,design:.rounded,weight:.bold))
                    ProgressView(value:Double(store.data.xp % 200),total:200).tint(.luma)
                    Text("\(200 - store.data.xp % 200) XP to the next level").font(.subheadline).foregroundStyle(.secondary)
                }.padding(20).background(Color.lavender,in:RoundedRectangle(cornerRadius:22))
                Text("Last 7 days").font(.headline)
                let days = (0..<7).reversed().compactMap { Calendar.current.date(byAdding:.day,value:-$0,to:.now) }
                HStack(alignment:.bottom,spacing:8) {
                    ForEach(days,id:\.self) { day in
                        let xp = store.data.days[store.dayKey(day)] ?? 0
                        VStack(spacing:7) {
                            Text("\(xp)").font(.caption2).foregroundStyle(.secondary)
                            RoundedRectangle(cornerRadius:7).fill(xp > 0 ? Color.luma : Color.lavender)
                                .frame(height: max(8, CGFloat(min(xp,100))*0.8))
                            Text(day.formatted(.dateTime.weekday(.abbreviated))).font(.caption2)
                        }.frame(maxWidth:.infinity)
                    }
                }.padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:18))
                Tile(symbol:"text.book.closed",title:"\(store.learned) of \(StudyCatalog.phrases.count) study items",subtitle:"Practiced successfully",trailing:"checkmark")
                Tile(symbol:"square.stack",title:"\(store.data.units.count) of \(Curriculum.units.count) lessons",subtitle:"Completed",trailing:"checkmark")
                Text("Milestones").font(.headline)
                Tile(symbol:"sparkles",title:"\(store.mastered) phrases mastered",subtitle:"Successful spaced review (7+ day interval)",trailing:"checkmark")
                ForEach(store.collectibles) { item in
                    Tile(symbol:item.unlocked ? "sparkles" : "lock",title:item.title,subtitle:item.detail,trailing:item.unlocked ? "checkmark.seal.fill" : "lock")
                }
            }.padding(22)
        }.navigationTitle("Progress").navigationBarTitleDisplayMode(.inline)
    }
}
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("luma.goal") var goal = 50
    @AppStorage("luma.appearance") var appearance = "Light"
    @AppStorage("luma.locale") var locale = "es-MX"
    @AppStorage("luma.rewardSounds") var rewardSounds = true
    @AppStorage("luma.tapSounds") var tapSounds = true
    @AppStorage("luma.voiceStyle") var voiceStyle = "Alternate"
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.rewardVolume") var rewardVolume = 0.65
    @AppStorage("luma.haptics") var haptics = true
    @AppStorage("luma.motion") var motion = true
    @AppStorage("luma.immersion") var immersion = true
    var body: some View {
        NavigationStack {
            Form {
                Section("Daily goal") {
                    Picker("XP per day",selection:$goal) {
                        Text("Easy · 30 XP").tag(30)
                        Text("Steady · 50 XP").tag(50)
                        Text("Focused · 100 XP").tag(100)
                    }
                }
                Section("Appearance") {
                    Picker("Theme",selection:$appearance) { ForEach(["System","Light","Dark"],id:\.self) { Text($0) } }
                }
                Section("Rewards") {
                    Toggle("Reward sounds",isOn:$rewardSounds)
                    Toggle("Tap sounds",isOn:$tapSounds)
                    if rewardSounds || tapSounds {
                        HStack { Image(systemName:"speaker.fill"); Slider(value:$rewardVolume,in:0...1); Image(systemName:"speaker.wave.3.fill") }
                        if rewardSounds { Button("Preview reward sound") { Feedback.success(.complete) } }
                    }
                    Toggle("Haptic feedback",isOn:$haptics)
                    Toggle("Reward animations",isOn:$motion)
                    Text("Animations respect iOS Reduce Motion. Tap and reward sounds honor Silent Mode and pause during Spanish speech or microphone recording.").font(.footnote)
                }
                Section("Learning") {
                    Toggle("Spanish-first advanced lessons",isOn:$immersion)
                    Text("B1–C2 expansion lessons use Spanish paraphrases and explanations. An English translation remains available.").font(.footnote)
                }
                Section("Audio") {
                    Picker("Spanish voice",selection:$locale) {
                        Text("Mexico").tag("es-MX")
                        Text("Spain").tag("es-ES")
                    }
                    Picker("Voice style",selection:$voiceStyle) {
                        ForEach(["Alternate","Woman","Man"],id:\.self) { Text($0) }
                    }
                    Button("Preview voices") { voice.say("¡Hola! Qué gusto verte. Vamos a aprender español.",locale:locale) }
                    Text(voice.availableVoiceSummary(locale:locale)).font(.footnote)
                    Text("For more natural speech, download Enhanced or Premium Spanish voices in iPhone Settings → Accessibility → Read & Speak (or Spoken Content) → Voices. Luma selects the best available voices and alternates when both are installed.").font(.footnote)
                    if !voice.errorMessage.isEmpty { Text(voice.errorMessage).font(.footnote).foregroundStyle(.orange) }
                }
                Section("Privacy") {
                    Text("Learning progress is saved on this device. Speaking practice uses on-device recognition when supported. No account or subscription is required.").font(.footnote)
                }
            }.onDisappear { voice.stop() }.navigationTitle("Settings").toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

struct LevelCourseScreen:View {
    let level:CourseLevel
    let start:(Unit)->Void
    @EnvironmentObject var store:LearningStore
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                let units = Curriculum.levelUnits(level)
                let completed = units.filter { store.data.units.contains($0.id) }.count
                SectionHeading(title:level.rawValue + " · " + level.name,detail:"\(completed) of \(units.count) lessons completed.")
                ProgressView(value:Double(completed),total:Double(max(1,units.count))).tint(.luma)
                if store.data.preferredLevel != level.rawValue {
                    LumaButton(title:"Set as my focus",icon:"scope") { store.chooseLevel(level) }
                }
                ForEach(units) { unit in
                    Button { start(unit) } label: {
                        Tile(symbol:unit.symbol,title:unit.title,subtitle:unit.subtitle,trailing:store.data.units.contains(unit.id) ? "checkmark.circle.fill" : "chevron.right")
                    }.buttonStyle(.plain)
                }
            }.padding(22)
        }.navigationTitle(level.rawValue).navigationBarTitleDisplayMode(.inline)
    }
}
