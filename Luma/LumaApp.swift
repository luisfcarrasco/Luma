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
}
@main struct LumaApp: App {
    @StateObject private var store = LearningStore()
    @StateObject private var voice = Voice()
    @AppStorage("luma.appearance") private var appearance = "System"
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).environmentObject(voice)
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
            NavigationStack { today }.tabItem { Label("Today",systemImage:"sun.max") }.tag(0)
            NavigationStack { learn }.tabItem { Label("Learn",systemImage:"square.stack") }.tag(1)
            NavigationStack { SpeakView() }.tabItem { Label("Speak",systemImage:"waveform") }.tag(2)
            NavigationStack { explore }.tabItem { Label("Explore",systemImage:"map") }.tag(3)
            NavigationStack { GardenView() }.tabItem { Label("Garden",systemImage:"leaf.fill") }.tag(4)
        }
        .fullScreenCover(item:$run) { r in LessonView(run:r).environmentObject(store).environmentObject(voice) }
        .fullScreenCover(item:$scene) { s in StoryView(scene:s.value).environmentObject(store).environmentObject(voice) }
        .sheet(isPresented:$settings) { SettingsView() }
    }
    private func start(_ unit: Unit) {
        let total = max(1,(unit.phrases.count+5)/6)
        let part = store.nextPart(unit)
        let slice = Array(unit.phrases.dropFirst(part*6).prefix(6))
        run = LessonRun(title:unit.title + (total > 1 ? " · \(part+1)/\(total)" : ""),phrases:slice,unitID:unit.id,part:part,parts:total)
    }
    private func startReview() {
        let due = Array(store.due.prefix(8))
        guard !due.isEmpty else { return }
        let strengths = Dictionary(uniqueKeysWithValues:due.map { ($0.id, store.data.words[$0.id]?.interval ?? 0) })
        run = LessonRun(title:"Review",phrases:due,review:true,strength:strengths)
    }
    var today: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:22) {
                HStack {
                    HStack(spacing:4) {
                        Text("luma.").font(.system(size:35,weight:.heavy,design:.rounded)).tracking(-2).foregroundStyle(Color.luma)
                        Image(systemName:"sparkle").foregroundStyle(Color.softLuma).font(.title3)
                    }.accessibilityLabel("Luma")
                    Spacer()
                    Button { settings = true } label: {
                        Image(systemName:"gearshape").font(.title3).padding(12).background(Color.panel,in:Circle())
                    }.accessibilityLabel("Settings")
                }
                SectionHeading(title:"¡Hola!",detail:store.todayXP == 0 && store.data.xp > 0 ? "Welcome back. Every return is a fresh start." : "A little better, every day.")
                VStack(spacing:18) {
                    ZStack {
                        Circle().stroke(Color.lavender,lineWidth:16)
                        Circle().trim(from:0,to:min(1,Double(store.todayXP)/Double(max(goal,1))))
                            .stroke(AngularGradient(colors:[.softLuma,.luma,.softLuma],center:.center),style:StrokeStyle(lineWidth:16,lineCap:.round))
                            .rotationEffect(.degrees(-90)).animation(.easeInOut,value:store.todayXP)
                        VStack(spacing:4) {
                            Image(systemName:store.todayXP >= goal ? "checkmark.seal.fill" : "sparkle").font(.title2).foregroundStyle(Color.luma)
                            Text("\(store.todayXP)").font(.system(size:48,weight:.bold,design:.rounded)).monospacedDigit()
                            Text("of \(goal) XP today").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }.frame(width:190,height:190).padding(8)
                    Text(store.todayXP >= goal ? "Daily goal complete!" : "Your daily goal").font(.headline)
                    LumaButton(title:store.next == nil ? "Practice again" : "Continue learning") {
                        start(store.next ?? Curriculum.units[0])
                    }
                }.padding(22).background(Color.lavender,in:RoundedRectangle(cornerRadius:30))
                    .accessibilityElement(children:.contain)
                HStack(spacing:12) {
                    stat("flame", "\(store.streak)", "Day streak")
                    stat("sparkles", "\(store.data.xp)", "Total XP")
                }
                NavigationLink { CollectionScreen() } label: {
                    HStack(spacing:16) {
                        LumaCrystal(stage:store.crystalStage,size:65)
                        VStack(alignment:.leading,spacing:5) {
                            Text(store.crystalName).font(.title3.bold())
                            Text("\(store.crystalCount) crystals · Level \(store.level)").font(.subheadline).foregroundStyle(.secondary)
                            Text("View your collection").font(.caption.bold()).foregroundStyle(Color.luma)
                        }
                        Spacer()
                        Image(systemName:"chevron.right").foregroundStyle(Color.luma)
                    }.padding(15).frame(maxWidth:.infinity,alignment:.leading).background(Color.lavender,in:RoundedRectangle(cornerRadius:22))
                }.buttonStyle(.plain)
                Button { tab=4 } label:{ GardenPreviewCard() }.buttonStyle(.plain)
                NavigationLink { ProgressViewScreen() } label:{ Tile(symbol:"chart.bar.xaxis",title:"Your progress",subtitle:"Mastery, milestones and learning history") }.buttonStyle(.plain)
                SectionHeading(title:"Challenges",detail:"Optional goals. No penalties if you take a break.")
                ChallengeCard(title:"Daily practice",subtitle:"Earn your chosen daily XP goal",value:store.todayXP,target:goal,claimed:store.hasClaimed(store.dayChallengeID)) {
                    if store.claim(store.dayChallengeID,goal:goal) { challengeBurst += 1; showingChallengeReward = true; Feedback.success(.mastery) }
                }
                ChallengeCard(title:"Weekly explorer",subtitle:"Complete three lesson sessions this week",value:store.weeklyLessons,target:3,claimed:store.hasClaimed(store.weekChallengeID)) {
                    if store.claim(store.weekChallengeID,goal:goal) { challengeBurst += 1; showingChallengeReward = true; Feedback.success(.mastery) }
                }
                SectionHeading(title:"Your next step")
                NavigationLink { VocabularyPath() } label:{
                    Tile(symbol:"text.book.closed",title:"Grow your vocabulary",subtitle:"\(store.lexiconIntroducedCount.formatted()) of \(LexiconBank.entries.count.formatted()) words introduced")
                }.buttonStyle(.plain)
                if !store.due.isEmpty {
                    Button { startReview() } label: {
                        Tile(symbol:"arrow.clockwise",title:"Review time",subtitle:"\(store.due.count) phrases ready to practice")
                    }.buttonStyle(.plain)
                }
                if let next = store.next {
                    Button { start(next) } label: { Tile(symbol:next.symbol,title:next.title,subtitle:next.subtitle) }.buttonStyle(.plain)
                } else {
                    Button { tab = 3 } label: { Tile(symbol:"map",title:"Explore Mexico City",subtitle:"Put your Spanish to work") }.buttonStyle(.plain)
                }
            }.padding(22)
        }.toolbar(.hidden,for:.navigationBar)
        .sheet(isPresented:$showingChallengeReward) {
            VStack(spacing:20) {
                ZStack { LumaCrystal(stage:store.crystalStage,size:140); RewardBurst(token:challengeBurst,large:true) }
                Text("Crystal unlocked!").font(.largeTitle.bold())
                Text("+25 XP").font(.title.bold()).foregroundStyle(Color.luma)
                Text("Your consistent practice earned this reward.").foregroundStyle(.secondary).multilineTextAlignment(.center)
                LumaButton(title:"Collect",icon:"checkmark") { showingChallengeReward = false }
            }.padding(28).presentationDetents([.medium,.large])
        }
    }
    func stat(_ symbol:String,_ value:String,_ label:String) -> some View {
        VStack(alignment:.leading,spacing:8) {
            Image(systemName:symbol).foregroundStyle(Color.luma).font(.title3)
            Text(value).font(.system(.title2,design:.rounded,weight:.bold))
            Text(label).font(.subheadline).foregroundStyle(.secondary)
        }.padding(16).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:20))
    }
    var learn: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:15) {
                SectionHeading(title:"Your learning path",detail:"Start at any level, from A1 through advanced C2 practice.")
                if !store.due.isEmpty {
                    Button { startReview() } label: {
                        Tile(symbol:"arrow.clockwise",title:"Practice review",subtitle:"\(store.due.count) phrases due")
                    }.buttonStyle(.plain)
                }
                NavigationLink { VocabularyPath() } label:{
                    Tile(symbol:"text.book.closed",title:"10,000+ vocabulary path",subtitle:"Six bands · short sessions · adaptive recall")
                }.buttonStyle(.plain)
                NavigationLink { ReadingLibrary() } label: {
                    Tile(symbol:"headphones",title:"Read & listen",subtitle:"Graded stories and comprehension")
                }.buttonStyle(.plain)
                NavigationLink { GrammarGuide() } label: {
                    Tile(symbol:"book.closed",title:"Grammar reference",subtitle:"Conjugation patterns and key rules")
                }.buttonStyle(.plain)
                NavigationLink { PlacementCheck() } label:{
                    Tile(symbol:"checklist",title:"Find your starting level",subtitle:"18-question placement check")
                }.buttonStyle(.plain)
                NavigationLink { ExpressionLibrary() } label:{
                    Tile(symbol:"pencil.and.outline",title:"Speak & write freely",subtitle:"Open-ended prompts and self-review")
                }.buttonStyle(.plain)
                SectionHeading(title:"Skill path")
                ForEach(CourseLevel.allCases) { level in
                    let units = Curriculum.levelUnits(level)
                    let count = units.filter { store.data.units.contains($0.id) }.count
                    NavigationLink {
                        LevelCourseScreen(level:level,start:start)
                    } label: {
                        HStack(spacing:14) {
                            ZStack {
                                Circle().stroke(Color.lavender,lineWidth:6)
                                Circle().trim(from:0,to:CGFloat(count)/CGFloat(max(1,units.count))).stroke(Color.luma,style:StrokeStyle(lineWidth:6,lineCap:.round)).rotationEffect(.degrees(-90))
                                Text(level.rawValue).font(.headline).foregroundStyle(Color.luma)
                            }.frame(width:62,height:62)
                            VStack(alignment:.leading,spacing:5) {
                                Text(level.name).font(.headline)
                                Text("\(count) / \(units.count) lessons").font(.subheadline).foregroundStyle(.secondary)
                                if store.data.preferredLevel == level.rawValue { Text("Your focus").font(.caption.bold()).foregroundStyle(Color.luma) }
                            }
                            Spacer()
                            Image(systemName:"chevron.right").foregroundStyle(Color.luma)
                        }.padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:20))
                    }.buttonStyle(.plain)
                }
            }.padding(22)
        }.navigationTitle("Learn").navigationBarTitleDisplayMode(.inline)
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
    @AppStorage("luma.appearance") var appearance = "System"
    @AppStorage("luma.locale") var locale = "es-MX"
    @AppStorage("luma.rewardSounds") var rewardSounds = true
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
                    if rewardSounds {
                        HStack { Image(systemName:"speaker.fill"); Slider(value:$rewardVolume,in:0...1); Image(systemName:"speaker.wave.3.fill") }
                        Button("Preview reward sound") { Feedback.success(.complete) }
                    }
                    Toggle("Haptic feedback",isOn:$haptics)
                    Toggle("Reward animations",isOn:$motion)
                    Text("Animations also respect iOS Reduce Motion. Rewards sound quietly and honor Silent Mode.").font(.footnote)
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
                    Text("Uses the voices installed on your iPhone. Vocabulary is primarily Latin American Spanish.").font(.footnote)
                }
                Section("Privacy") {
                    Text("Learning progress is saved on this device. Speaking practice uses on-device recognition when supported. No account or subscription is required.").font(.footnote)
                }
            }.navigationTitle("Settings").toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { dismiss() } } }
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
