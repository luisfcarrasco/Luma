import SwiftUI

struct JourneyPathView: View {
    @EnvironmentObject var store:LearningStore
    @AppStorage("luma.goal") private var goal=50
    let start:(Unit)->Void
    let consolidate:(Unit)->Void
    let checkpoint:(Unit)->Void
    let review:()->Void
    let words:()->Void
    let story:(Adventure)->Void
    @State private var opened:String?
    @State private var showLevels=false
    private var level:CourseLevel { store.preferredCourse }
    private var units:[Unit] { Curriculum.levelUnits(level) }
    private var current:Unit? { units.first { !store.journeyChecks.contains($0.id) } }
    private var completed:Int { units.filter { store.journeyChecks.contains($0.id) }.count }
    private var nextWords:Int {
        guard let i=CourseLevel.allCases.firstIndex(of:level) else { return 0 }
        return min(6,LexiconBank.bands[i].filter { store.data.lexiconIntroduced?.contains($0.id) != true }.count)
    }
    var body:some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment:.leading,spacing:16) {
                    header
                    chapterHeader
                    if let current {
                        currentCard(current).id("active")
                    } else {
                        VStack(alignment:.leading,spacing:10) {
                            Label("Level completed!",systemImage:"checkmark.seal.fill").font(.title2.bold()).foregroundStyle(Color.luma)
                            Text("Keep practicing to strengthen your Spanish.").foregroundStyle(.secondary)
                            if let i=CourseLevel.allCases.firstIndex(of:level),i+1<CourseLevel.allCases.count {
                                LumaButton(title:"Continue to "+CourseLevel.allCases[i+1].rawValue) { store.chooseLevel(CourseLevel.allCases[i+1]);opened=nil }
                            }
                        }.padding(18).background(Color.lavender,in:RoundedRectangle(cornerRadius:22))
                    }
                    HStack {
                        if !store.due.isEmpty {
                            Button(action:review) { quickCard("arrow.clockwise","Review","\(store.due.count) due") }.buttonStyle(.plain)
                        }
                        if nextWords>0 {
                            Button(action:words) { quickCard("text.book.closed","Word trail","\(nextWords) new words") }.buttonStyle(.plain)
                        }
                    }
                    if let suggested=Curriculum.scenes.first(where:{store.journeyChecks.contains($0.prerequisite) && !store.data.scenes.contains($0.id)}) {
                        Button { story(suggested) } label: {
                            Tile(symbol:"book.closed.fill",title:"Story · "+suggested.title,subtitle:"Use what you learned in a conversation")
                        }.buttonStyle(.plain)
                    }
                    HStack {
                        Text("Your route").font(.title2.bold())
                        Spacer()
                        if current != nil { Button("Current lesson") { withAnimation(.easeInOut) { reader.scrollTo("active",anchor:.top) } }.font(.caption.weight(.semibold)) }
                    }.padding(.top,3)
                    ForEach(units.indices,id:\.self) { index in
                        routeCard(units[index],index:index)
                    }
                    NavigationLink { VocabularyPath() } label: {
                        Tile(symbol:"text.book.closed",title:"Full vocabulary journey",subtitle:"\(store.lexiconIntroducedCount.formatted()) / \(LexiconBank.entries.count.formatted()) words")
                    }.buttonStyle(.plain)
                }.padding(18)
            }.background(Color.paper)
        }.toolbar(.hidden,for:.navigationBar)
        .sheet(isPresented:$showLevels) { levelSheet }
        .onChange(of:level) { _,_ in opened=nil }
    }
    private var header:some View {
        HStack(alignment:.center,spacing:12) {
            Text("luma.").font(.system(size:34,weight:.heavy,design:.rounded)).tracking(-2).foregroundStyle(Color.luma)
            Spacer(minLength:5)
            Label("\(store.streak)",systemImage:"flame.fill").foregroundStyle(.orange).accessibilityLabel("\(store.streak) day streak")
            Label("\(store.todayXP)",systemImage:"bolt.fill").foregroundStyle(Color.luma).accessibilityLabel("\(store.todayXP) XP today")
            NavigationLink { ProgressViewScreen() } label:{ Image(systemName:"chart.bar.xaxis").font(.title3.weight(.semibold)).padding(9).background(Color.lavender,in:RoundedRectangle(cornerRadius:12)) }
                .accessibilityLabel("Progress")
        }.font(.subheadline.bold())
    }
    private var chapterHeader:some View {
        Button { showLevels=true } label: {
            VStack(alignment:.leading,spacing:13) {
                HStack {
                    VStack(alignment:.leading,spacing:4) {
                        Text("SPANISH COURSE").font(.caption.weight(.heavy)).tracking(1).foregroundStyle(.white.opacity(0.8))
                        Text(level.rawValue+" · "+level.name).font(.system(.title2,design:.rounded,weight:.bold)).foregroundStyle(.white)
                    }
                    Spacer()
                    Image(systemName:"chevron.up.chevron.down").font(.subheadline.bold()).foregroundStyle(.white).padding(11).background(.white.opacity(0.15),in:RoundedRectangle(cornerRadius:12))
                }
                ProgressView(value:Double(completed),total:Double(max(1,units.count))).tint(.white)
                Text("\(completed) of \(units.count) topics complete").font(.caption.weight(.medium)).foregroundStyle(.white)
            }.padding(18).background(LinearGradient(colors:[Color.luma,Color(red:0.36,green:0.19,blue:0.73)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:24))
        }.buttonStyle(.plain).accessibilityLabel("Course level "+level.rawValue+", choose level")
    }
    private func currentCard(_ unit:Unit)->some View {
        let currentStage=stage(unit)
        let checking=currentStage == .checkpoint
        let strengthening=currentStage == .practice
        return VStack(alignment:.leading,spacing:15) {
            HStack(spacing:14) {
                ZStack {
                    RoundedRectangle(cornerRadius:18).fill(Color.lavender)
                    Image(systemName:checking ? "flag.checkered" : strengthening ? "arrow.clockwise" : unit.symbol).font(.system(size:31,weight:.semibold)).foregroundStyle(Color.luma)
                }.frame(width:65,height:65)
                VStack(alignment:.leading,spacing:4) {
                    Text(checking ? "NEXT · CHECKPOINT" : strengthening ? "NEXT · STRENGTHEN" : "NEXT · LEARN").font(.caption2.weight(.heavy)).tracking(0.8).foregroundStyle(Color.luma)
                    Text(unit.title).font(.system(.title2,design:.rounded,weight:.bold)).foregroundStyle(.primary)
                    Text(strengthening ? "Recall and practice earlier expressions" : checking ? "Show what you remember" : unit.subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength:0)
            }
            LumaButton(title:checking ? "Take checkpoint" : strengthening ? "Strengthen skills" : "Start lesson",icon:checking ? "flag.checkered" : strengthening ? "arrow.clockwise" : "play.fill") {
                if checking { checkpoint(unit) } else if strengthening { consolidate(unit) } else { start(unit) }
            }
            HStack(spacing:7) {
                stepPill("Learn",done:store.data.units.contains(unit.id),current:currentStage == .learning)
                stepPill("Strengthen",done:store.consolidatedTopics.contains(unit.id),current:strengthening)
                stepPill("Checkpoint",done:store.journeyChecks.contains(unit.id),current:checking)
            }
            HStack {
                Text("Today's goal").font(.caption.weight(.medium))
                Spacer()
                Text("\(min(goal,store.todayXP)) / \(goal) XP").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            }
            ProgressView(value:Double(min(goal,store.todayXP)),total:Double(max(1,goal))).tint(.luma)
        }.padding(18).background(Color.panel,in:RoundedRectangle(cornerRadius:24))
    }
    private func stepPill(_ title:String,done:Bool,current:Bool)->some View {
        VStack(spacing:5) {
            RoundedRectangle(cornerRadius:5).fill(done ? Color.luma : current ? Color.softLuma : Color.secondary.opacity(0.14)).frame(height:6)
            Text(title).font(.caption2.weight(current ? .bold : .medium)).foregroundStyle(done || current ? Color.luma : Color.secondary)
        }.frame(maxWidth:.infinity).accessibilityLabel(title+(done ? ", completed" : current ? ", current" : ", locked"))
    }
    private func quickCard(_ symbol:String,_ title:String,_ detail:String)->some View {
        HStack(spacing:8) {
            Image(systemName:symbol).font(.title3).foregroundStyle(Color.luma)
            VStack(alignment:.leading,spacing:3) { Text(title).font(.subheadline.bold()); Text(detail).font(.caption).foregroundStyle(.secondary) }
            Spacer(minLength:0)
        }.padding(13).frame(maxWidth:.infinity,minHeight:65,alignment:.leading).background(Color.lavender,in:RoundedRectangle(cornerRadius:17))
    }
    private func stage(_ unit:Unit)->JourneyStage {
        JourneyRules.stage(id:unit.id,completed:store.journeyChecks,learned:store.data.units,next:current?.id,consolidated:store.consolidatedTopics)
    }
    private func routeCard(_ unit:Unit,index:Int)->some View {
        let state=stage(unit)
        let active=state == .learning || state == .practice || state == .checkpoint
        let open=opened==unit.id || active
        let total=max(1,(unit.phrases.count+5)/6)
        let completedParts=store.data.units.contains(unit.id) ? total : min(total,store.data.unitParts?[unit.id]?.count ?? 0)
        return HStack(alignment:.top,spacing:13) {
            VStack(spacing:4) {
                ZStack {
                    RoundedRectangle(cornerRadius:14).fill(state == .locked ? Color.panel : state == .complete ? Color.lavender : Color.luma)
                    Image(systemName:state == .complete ? "checkmark" : state == .locked ? "lock.fill" : unit.symbol).font(.headline.weight(.bold)).foregroundStyle(active ? Color.white : state == .complete ? Color.luma : Color.secondary)
                }.frame(width:45,height:45)
                if index+1<units.count { RoundedRectangle(cornerRadius:2).fill(state == .complete ? Color.luma.opacity(0.55) : Color.lavender).frame(width:3,height:open ? 96 : 24) }
            }
            VStack(alignment:.leading,spacing:9) {
                Button {
                    if state == .complete { opened=opened==unit.id ? nil : unit.id }
                } label: {
                    HStack(alignment:.center) {
                        VStack(alignment:.leading,spacing:4) {
                            Text("Topic \(index+1)").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            Text(unit.title).font(.headline).foregroundStyle(state == .locked ? Color.secondary : Color.primary)
                            Text(state == .complete ? "Completed" : state == .locked ? "Complete the previous topic" : unit.subtitle).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if state == .complete { Image(systemName:open ? "chevron.up" : "chevron.down").font(.caption).foregroundStyle(Color.luma) }
                    }
                }.buttonStyle(.plain).disabled(state != .complete)
                if open && state != .locked {
                    Divider()
                    HStack {
                        Label("Learn",systemImage:completedParts==total ? "checkmark.circle.fill" : "book")
                        Spacer()
                        Text("\(completedParts)/\(total)").foregroundStyle(.secondary)
                    }.font(.subheadline.weight(.medium)).foregroundStyle(Color.luma)
                    if state == .complete || state == .practice || state == .checkpoint {
                        Button("Replay lesson") { start(unit) }.font(.subheadline.bold())
                    } else if state == .learning {
                        Button("Continue learning") { start(unit) }.font(.subheadline.bold())
                    }
                    HStack {
                        Label("Strengthen",systemImage:store.consolidatedTopics.contains(unit.id) ? "checkmark.circle.fill" : state == .learning ? "lock" : "arrow.clockwise")
                        Spacer()
                        if state == .practice || state == .checkpoint || state == .complete {
                            Button(state == .practice ? "Start" : "Replay") { consolidate(unit) }.font(.subheadline.bold())
                        }
                    }.font(.subheadline).foregroundStyle(state == .learning ? Color.secondary : Color.luma)
                    HStack {
                        Label("Checkpoint",systemImage:state == .complete ? "checkmark.circle.fill" : (state == .learning || state == .practice) ? "lock" : "flag.checkered")
                        Spacer()
                        if state == .checkpoint || state == .complete {
                            Button(state == .complete ? "Replay" : "Start") { checkpoint(unit) }.font(.subheadline.bold())
                        }
                    }.font(.subheadline).foregroundStyle((state == .learning || state == .practice) ? Color.secondary : Color.luma)
                }
            }.padding(13).frame(maxWidth:.infinity,alignment:.leading)
                .background(Color.panel,in:RoundedRectangle(cornerRadius:18))
                .overlay(RoundedRectangle(cornerRadius:18).stroke(active ? Color.luma.opacity(0.55) : Color.clear,lineWidth:1.5))
        }
    }
    private var levelSheet:some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:12) {
                    ForEach(CourseLevel.allCases) { item in
                        Button {
                            store.chooseLevel(item);showLevels=false
                        } label: {
                            HStack {
                                Text(item.rawValue).font(.headline.bold()).foregroundStyle(Color.luma).frame(width:46,height:46).background(Color.lavender,in:RoundedRectangle(cornerRadius:12))
                                VStack(alignment:.leading,spacing:4) {
                                    Text(item.name).font(.headline)
                                    let count=Curriculum.levelUnits(item).filter { store.journeyChecks.contains($0.id) }.count
                                    Text("\(count)/\(Curriculum.levelUnits(item).count) topics completed").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if item==level { Image(systemName:"checkmark.circle.fill").foregroundStyle(Color.luma) }
                            }.padding(14).background(Color.panel,in:RoundedRectangle(cornerRadius:18))
                        }.buttonStyle(.plain)
                    }
                    NavigationLink { PlacementCheck() } label: { Tile(symbol:"checklist",title:"Find my level",subtitle:"Take a short placement check") }.buttonStyle(.plain)
                    Text("You can choose a starting level at any time. Topic completion does not certify CEFR proficiency.").font(.footnote).foregroundStyle(.secondary)
                }.padding(18)
            }.navigationTitle("Choose course level").toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { showLevels=false } } }
        }
    }
}
struct PracticeHubView:View {
    @EnvironmentObject var store:LearningStore
    let review:()->Void
    let mistakes:()->Void
    let words:()->Void
    private var hasWords:Bool {
        guard let i=CourseLevel.allCases.firstIndex(of:store.preferredCourse) else { return false }
        return LexiconBank.bands[i].contains { store.data.lexiconIntroduced?.contains($0.id) != true }
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                SectionHeading(title:"Make it stick",detail:"Recall first, then revisit what needs more attention.")
                Button(action:review) { Tile(symbol:"arrow.clockwise",title:"Spaced review",subtitle:store.due.isEmpty ? "You're caught up" : "\(store.due.count) items ready") }.buttonStyle(.plain).disabled(store.due.isEmpty)
                Button(action:mistakes) { Tile(symbol:"exclamationmark.bubble",title:"Practice mistakes",subtitle:store.mistakes.isEmpty ? "No saved mistakes" : "\(store.mistakes.count) items to revisit") }.buttonStyle(.plain).disabled(store.mistakes.isEmpty)
                Button(action:words) { Tile(symbol:"text.book.closed",title:"Next word trail session",subtitle:hasWords ? store.preferredCourse.rawValue+" · Learn up to six new words" : "Current band completed") }.buttonStyle(.plain).disabled(!hasWords)
                NavigationLink { VocabularyPath() } label:{ Tile(symbol:"books.vertical",title:"Vocabulary journey",subtitle:"All 10,518 words · six frequency bands") }.buttonStyle(.plain)
                NavigationLink { SpeakView() } label:{ Tile(symbol:"waveform",title:"Speaking practice",subtitle:"Listen and repeat") }.buttonStyle(.plain)
                NavigationLink { ReadingLibrary() } label:{ Tile(symbol:"headphones",title:"Read and listen",subtitle:"Graded stories and comprehension") }.buttonStyle(.plain)
                NavigationLink { GrammarGuide() } label:{ Tile(symbol:"text.book.closed",title:"Grammar",subtitle:"Tenses, patterns and examples") }.buttonStyle(.plain)
                NavigationLink { ExpressionLibrary() } label:{ Tile(symbol:"pencil.and.outline",title:"Free expression",subtitle:"Writing and self-review") }.buttonStyle(.plain)
            }.padding(20)
        }.navigationTitle("Practice").navigationBarTitleDisplayMode(.inline)
    }
}
