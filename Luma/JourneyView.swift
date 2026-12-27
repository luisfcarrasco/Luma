import SwiftUI

struct JourneyPathView: View {
    @EnvironmentObject var store:LearningStore
    @AppStorage("luma.goal") private var goal=50
    let start:(Unit)->Void
    let consolidate:(Unit)->Void
    let checkpoint:(Unit)->Void
    let strengthen:()->Void
    @State private var opened:String?
    @State private var showLevels=false
    @State private var lessonFilter=0

    private var level:CourseLevel { store.preferredCourse }
    private var units:[Unit] { Curriculum.levelUnits(level) }
    private var current:Unit? { store.nextJourneyUnit }
    private var completed:Int { units.filter { store.journeyChecks.contains($0.id) }.count }

    var body:some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment:.leading,spacing:14) {
                    header.id("homeTop")
                    if let current {
                        currentCard(current)
                    } else {
                        completedCard
                    }
                    StrengthenCard(action:strengthen)
                    allLessonsLink
                    dailyGoal
                }.padding(.horizontal,20).padding(.vertical,18)
            }.background(Color.paper.ignoresSafeArea())
                .onAppear { reader.scrollTo("homeTop",anchor:.top) }
        }
        .toolbar(.hidden,for:.navigationBar)
        .sheet(isPresented:$showLevels) { levelSheet }
        .onChange(of:level) { _,_ in opened=nil;lessonFilter=0 }
    }

    private var header:some View {
        VStack(alignment:.leading,spacing:5) {
            HStack(alignment:.center,spacing:8) {
                Text("Luma").font(.system(.largeTitle,design:.default,weight:.heavy))
                    .tracking(-1.3).accessibilityAddTraits(.isHeader)
                Spacer(minLength:4)
                Label("\(store.streak)-day streak",systemImage:"flame.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.luma)
                    .padding(.horizontal,12).padding(.vertical,9)
                    .background(Color.lavender,in:Capsule())
                    .accessibilityLabel("\(store.streak) day streak")
            }
            Button { showLevels=true } label: {
                HStack(spacing:7) {
                    Text("Spanish").font(.title2.weight(.bold))
                    Image(systemName:"chevron.down").font(.caption.weight(.bold))
                }.foregroundStyle(Color.primary).frame(minHeight:44,alignment:.leading)
            }.buttonStyle(.plain).accessibilityLabel("Spanish, \(level.rawValue). Change level")
        }.frame(maxWidth:.infinity,alignment:.leading)
    }

    private func stage(_ unit:Unit)->JourneyStage {
        JourneyRules.stage(id:unit.id,completed:store.journeyChecks,learned:store.data.units,next:current?.id,consolidated:store.consolidatedTopics)
    }

    private func currentCard(_ unit:Unit)->some View {
        let state=stage(unit)
        let checking=state == .checkpoint
        let strengthening=state == .practice
        let total=max(1,(unit.phrases.count+5)/6)
        let partsDone=store.data.units.contains(unit.id) ? total : min(total,store.data.unitParts?[unit.id]?.count ?? 0)
        let stepsDone=partsDone + (store.consolidatedTopics.contains(unit.id) ? 1 : 0) + (store.journeyChecks.contains(unit.id) ? 1 : 0)
        let stepsTotal=total+2
        let index=(units.firstIndex(where:{$0.id==unit.id}) ?? 0)+1
        let buttonTitle=checking ? "Take checkpoint" : strengthening ? "Strengthen this topic" : store.learned==0 ? "Start first lesson" : "Continue lesson"
        return VStack(alignment:.leading,spacing:16) {
            Text("\(level.rawValue) · Topic \(index) of \(units.count)")
                .font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            Text(unit.title).font(.system(.largeTitle,design:.default,weight:.heavy))
                .tracking(-0.8).foregroundStyle(.primary).fixedSize(horizontal:false,vertical:true)
                .accessibilityAddTraits(.isHeader)
            Text(checking ? "Checkpoint · show what you know" : strengthening ? "Strengthen what you've learned" : unit.subtitle)
                .font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            VStack(alignment:.leading,spacing:9) {
                Text("\(stepsDone) of \(stepsTotal) topic steps complete")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                GeometryReader { geometry in
                    ZStack(alignment:.leading) {
                        Capsule().fill(Color.luma.opacity(0.12))
                        if stepsDone > 0 {
                            Capsule().fill(LinearGradient(colors:[Color.luma,Color.softLuma],startPoint:.leading,endPoint:.trailing))
                                .frame(width:geometry.size.width * CGFloat(stepsDone)/CGFloat(stepsTotal))
                        }
                    }
                }.frame(height:12).accessibilityHidden(true)
            }
            LumaButton(title:buttonTitle,icon:checking ? "flag.checkered" : "arrow.right") {
                if checking { checkpoint(unit) } else if strengthening { consolidate(unit) } else { start(unit) }
            }
        }.padding(20).frame(maxWidth:.infinity,alignment:.leading)
            .background {
                ZStack(alignment:.topTrailing) {
                    Color.panel
                    Circle().fill(LinearGradient(colors:[Color.luma.opacity(0.22),Color.luma.opacity(0.025)],startPoint:.topTrailing,endPoint:.bottomLeading))
                        .frame(width:165,height:165).offset(x:48,y:-70)
                    Circle().fill(LinearGradient(colors:[Color.luma.opacity(0.13),Color.luma.opacity(0.015)],startPoint:.topTrailing,endPoint:.bottomLeading))
                        .frame(width:150,height:150).offset(x:105,y:20)
                }.clipShape(RoundedRectangle(cornerRadius:24))
            }
            .overlay(RoundedRectangle(cornerRadius:24).strokeBorder(Color.luma.opacity(0.09),lineWidth:1))
            .shadow(color:Color.black.opacity(0.055),radius:9,x:0,y:4)
    }

    private var completedCard:some View {
        VStack(alignment:.leading,spacing:12) {
            Label("Level completed!",systemImage:"checkmark.seal.fill").font(.title2.bold()).foregroundStyle(Color.luma)
            Text("Review your lessons or begin the next level.").foregroundStyle(.secondary)
            if let i=CourseLevel.allCases.firstIndex(of:level),i+1<CourseLevel.allCases.count {
                LumaButton(title:"Continue to "+CourseLevel.allCases[i+1].rawValue) { store.chooseLevel(CourseLevel.allCases[i+1]);opened=nil }
            }
        }.frame(maxWidth:.infinity,alignment:.leading).padding(18).background(Color.panel,in:RoundedRectangle(cornerRadius:23))
    }

    private var allLessonsLink:some View {
        NavigationLink {
            lessonList
        } label: {
            HStack(spacing:8) {
                Text("All lessons").font(.headline)
                Image(systemName:"arrow.right").font(.subheadline.weight(.bold))
            }.foregroundStyle(Color.luma).frame(maxWidth:.infinity,minHeight:44)
        }.buttonStyle(.plain)
    }

    private var dailyGoal:some View {
        HStack(spacing:12) {
            Image(systemName:store.todayXP>=goal ? "checkmark.seal.fill" : "target").font(.title2).foregroundStyle(Color.luma)
            VStack(alignment:.leading,spacing:6) {
                HStack {
                    Text(store.todayXP>=goal ? "Daily goal reached!" : "Today's goal").font(.subheadline.bold())
                    Spacer()
                    Text("\(min(goal,store.todayXP)) / \(goal) XP").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
                ProgressView(value:Double(min(goal,store.todayXP)),total:Double(max(1,goal))).tint(.luma)
            }
        }.padding(14).background(Color.panel,in:RoundedRectangle(cornerRadius:19))
    }

    private var lessonList:some View {
        ScrollView {
            LazyVStack(alignment:.leading,spacing:12) {
                Text(level.rawValue+" · "+level.name).font(.title2.bold())
                Text("\(completed) of \(units.count) topics completed").font(.subheadline).foregroundStyle(.secondary)
                Picker("Lesson filter",selection:$lessonFilter) {
                    Text("All").tag(0)
                    Text("Completed").tag(1)
                    Text("Upcoming").tag(2)
                }.pickerStyle(.segmented)
                if lessonFilter == 0,let current,let index=units.firstIndex(where:{$0.id==current.id}) {
                    Text("In progress").font(.headline).foregroundStyle(Color.luma).padding(.top,5)
                    routeCard(current,index:index)
                }
                if lessonFilter != 2 {
                    Text("Completed lessons").font(.headline).padding(.top,5)
                    if completed==0 {
                        Text("Your completed topics will appear here.").font(.subheadline).foregroundStyle(.secondary).padding(14)
                            .frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:16))
                    } else {
                        ForEach(units.indices.filter { store.journeyChecks.contains(units[$0].id) },id:\.self) { index in
                            routeCard(units[index],index:index)
                        }
                    }
                }
                if lessonFilter != 1 {
                    Text("Upcoming lessons").font(.headline).padding(.top,5)
                    let future=units.indices.filter { !store.journeyChecks.contains(units[$0].id) && units[$0].id != current?.id }
                    if future.isEmpty { Text("Nothing else is locked in this level.").font(.subheadline).foregroundStyle(.secondary) }
                    ForEach(future,id:\.self) { index in routeCard(units[index],index:index) }
                }
            }.padding(18)
        }.background(Color.paper.ignoresSafeArea()).navigationTitle("All lessons").navigationBarTitleDisplayMode(.inline).toolbar(.visible,for:.navigationBar)
    }

    private func routeCard(_ unit:Unit,index:Int)->some View {
        let state=stage(unit)
        let active=state == .learning || state == .practice || state == .checkpoint
        let open=opened==unit.id || active
        let total=max(1,(unit.phrases.count+5)/6)
        let completedParts=store.data.units.contains(unit.id) ? total : min(total,store.data.unitParts?[unit.id]?.count ?? 0)
        return VStack(alignment:.leading,spacing:11) {
            Button {
                if state == .complete { opened=opened==unit.id ? nil : unit.id }
            } label:{
                HStack(spacing:12) {
                    Image(systemName:state == .complete ? "checkmark" : state == .locked ? "lock.fill" : unit.symbol)
                        .font(.headline.bold()).foregroundStyle(active ? Color.white : state == .complete ? Color.luma : Color.secondary)
                        .frame(width:45,height:45).background(active ? Color.luma : Color.lavender,in:RoundedRectangle(cornerRadius:13))
                    VStack(alignment:.leading,spacing:4) {
                        Text("Topic \(index+1)").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        Text(unit.title).font(.headline).foregroundStyle(state == .locked ? Color.secondary : Color.primary)
                        Text(state == .complete ? "Completed · tap to review" : state == .locked ? "Locked" : unit.subtitle).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if state == .complete { Image(systemName:open ? "chevron.up" : "chevron.down").foregroundStyle(Color.luma) }
                }
            }.buttonStyle(.plain).disabled(state != .complete)
            if open && state != .locked {
                Divider()
                HStack {
                    Label("Learn",systemImage:completedParts==total ? "checkmark.circle.fill" : "book")
                    Spacer()
                    Button(state == .learning ? "Continue \(completedParts)/\(total)" : "Replay") { start(unit) }.font(.subheadline.bold())
                }.font(.subheadline).foregroundStyle(Color.luma)
                HStack {
                    Label("Strengthen",systemImage:store.consolidatedTopics.contains(unit.id) ? "checkmark.circle.fill" : state == .learning ? "lock" : "arrow.clockwise")
                    Spacer()
                    if state != .learning { Button(state == .practice ? "Start" : "Replay") { consolidate(unit) }.font(.subheadline.bold()) }
                }.font(.subheadline).foregroundStyle(state == .learning ? Color.secondary : Color.luma)
                HStack {
                    Label("Checkpoint",systemImage:state == .complete ? "checkmark.circle.fill" : (state == .learning || state == .practice) ? "lock" : "flag.checkered")
                    Spacer()
                    if state == .checkpoint || state == .complete { Button(state == .complete ? "Replay" : "Start") { checkpoint(unit) }.font(.subheadline.bold()) }
                }.font(.subheadline).foregroundStyle((state == .learning || state == .practice) ? Color.secondary : Color.luma)
            }
        }.padding(14).background(Color.panel,in:RoundedRectangle(cornerRadius:18))
            .overlay(RoundedRectangle(cornerRadius:18).stroke(active ? Color.luma.opacity(0.55) : Color.clear,lineWidth:1.5))
    }

    private var levelSheet:some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:12) {
                    ForEach(CourseLevel.allCases) { item in
                        Button {
                            store.chooseLevel(item);showLevels=false
                        } label:{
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
                    NavigationLink { PlacementCheck() } label:{ Tile(symbol:"checklist",title:"Find my level",subtitle:"Take a short placement check") }.buttonStyle(.plain)
                    Text("Changing levels keeps your progress.").font(.footnote).foregroundStyle(.secondary)
                }.padding(18)
            }.background(Color.paper.ignoresSafeArea()).navigationTitle("Choose course level")
                .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { showLevels=false } } }
        }
    }
}

struct StrengthenCard:View {
    @EnvironmentObject var store:LearningStore
    let action:()->Void
    private var available:Bool { store.learned>0 || !store.mistakes.isEmpty }
    private var subtitle:String {
        if !available { return "Unlock after your first study session" }
        if !store.mistakes.isEmpty { return "\(store.mistakes.count) mistakes to revisit" }
        if !store.due.isEmpty { return "\(store.due.count) expressions ready for review" }
        return "Keep previously learned skills fresh"
    }
    var body:some View {
        Button(action:action) {
            HStack(spacing:12) {
                Image(systemName:"book").font(.system(size:23,weight:.semibold)).foregroundStyle(Color.luma)
                    .frame(width:51,height:51).background(Color.lavender,in:RoundedRectangle(cornerRadius:15))
                VStack(alignment:.leading,spacing:4) {
                    Text("Strengthen skills").font(.headline).foregroundStyle(.primary)
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength:4)
                Image(systemName:available ? "chevron.right" : "lock.fill").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            }.frame(maxWidth:.infinity,alignment:.leading).padding(15).studioSurface()
        }.buttonStyle(.plain).disabled(!available)
    }
}

struct PracticeHubView:View {
    @EnvironmentObject var store:LearningStore
    let strengthen:()->Void
    let review:()->Void
    let mistakes:()->Void
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                SectionHeading(title:"Strengthen your Spanish",detail:"Focus on expressions you find difficult.")
                StrengthenCard(action:strengthen)
                Button(action:mistakes) { Tile(symbol:"exclamationmark.bubble",title:"Practice mistakes",subtitle:store.mistakes.isEmpty ? "No saved mistakes" : "\(store.mistakes.count) items to revisit") }.buttonStyle(.plain).disabled(store.mistakes.isEmpty)
                Button(action:review) { Tile(symbol:"clock.arrow.circlepath",title:"Spaced review",subtitle:store.due.isEmpty ? "You're caught up" : "\(store.due.count) items ready") }.buttonStyle(.plain).disabled(store.due.isEmpty)
                SectionHeading(title:"Reference")
                NavigationLink { GrammarGuide() } label:{ Tile(symbol:"text.book.closed",title:"Grammar",subtitle:"Tenses, patterns and examples") }.buttonStyle(.plain)
                NavigationLink { ExpressionLibrary() } label:{ Tile(symbol:"pencil.and.outline",title:"Writing practice",subtitle:"Free expression and self-review") }.buttonStyle(.plain)
            }.padding(18)
        }.background(Color.paper.ignoresSafeArea()).navigationTitle("Practice").navigationBarTitleDisplayMode(.inline)
    }
}
