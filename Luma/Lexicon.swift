import SwiftUI
import Foundation

struct LexiconEntry: Codable, Identifiable, Hashable {
    let word:String
    let pos:String
    let gender:String
    let meaning:String
    let more:[String]
    let rank:Int
    let band:Int
    var id:String { "lex:" + word }
    var partOfSpeech:String {
        ["n":"Noun","v":"Verb","adj":"Adjective","adv":"Adverb","prep":"Preposition","conj":"Conjunction","pron":"Pronoun","det":"Determiner","intj":"Interjection","art":"Article","num":"Number"][pos] ?? pos
    }
    var genderText:String {
        ["m":"masculine","f":"feminine","m-p":"masculine plural","f-p":"feminine plural","mfbysense":"gender depends on sense","mf":"masculine or feminine","m-f":"masculine or feminine"][gender] ?? ""
    }
    var detail:String {
        let label = [partOfSpeech,genderText].filter { !$0.isEmpty }.joined(separator:" · ")
        return more.isEmpty ? label : label + "\nOther senses: " + more.joined(separator:"; ")
    }
    var phrase:Phrase {
        Phrase(id:id,spanish:word,english:meaning,symbol:pos == "v" ? "figure.walk" : pos == "adj" ? "paintpalette" : "character.book.closed",note:detail)
    }
    var sourceURL:URL? {
        var components = URLComponents()
        components.scheme = "https"; components.host = "en.wiktionary.org"; components.path = "/wiki/" + word
        return components.url
    }
}
enum LexiconBank {
    static let entries:[LexiconEntry] = {
        guard let url = Bundle.main.url(forResource:"words",withExtension:"json",subdirectory:"Lexicon"),
              let data = try? Data(contentsOf:url),
              let entries = try? JSONDecoder().decode([LexiconEntry].self,from:data) else { return [] }
        return entries
    }()
    static let byID = Dictionary(uniqueKeysWithValues:entries.map { ($0.id,$0) })
    static let byWord = Dictionary(uniqueKeysWithValues:entries.map { ($0.word,$0) })
    static let bands = (0..<6).map { band in entries.filter { $0.band == band } }
    static let meanings = Array(Set(entries.map(\.meaning)))
    static let posPools = Dictionary(grouping:entries,by:\.pos)
    static func lookup(_ text:String)->LexiconEntry? {
        let raw = text.trimmingCharacters(in:.whitespacesAndNewlines).precomposedStringWithCanonicalMapping.lowercased()
        if let e = byWord[raw] { return e }
        for prefix in ["el ","la ","los ","las ","un ","una "] {
            if raw.hasPrefix(prefix), let result = byWord[String(raw.dropFirst(prefix.count))] { return result }
        }
        return nil
    }
    static func distractors(_ entry:LexiconEntry)->[String] {
        // Stay near the same frequency band and part of speech when possible.
        let pool = (posPools[entry.pos] ?? entries).filter { abs($0.band-entry.band) <= 1 }
        let forbidden = Set([entry.meaning]+entry.more)
        var picked:Set<String> = []
        for e in pool.shuffled() {
            guard e.id != entry.id, !forbidden.contains(e.meaning),
                  !e.more.contains(entry.meaning), !entry.more.contains(e.meaning) else { continue }
            picked.insert(e.meaning)
            if picked.count == 3 { break }
        }
        if picked.count < 3 {
            for meaning in meanings.shuffled() where !forbidden.contains(meaning) {
                picked.insert(meaning); if picked.count == 3 { break }
            }
        }
        return Array(picked)
    }
}
enum StudyCatalog {
    static let original = Curriculum.all
    static let phrases = original + LexiconBank.entries.map(\.phrase)
    static let byID = Dictionary(uniqueKeysWithValues:phrases.map { ($0.id,$0) })
    static let english = Array(Set(original.map(\.english)))
    static let spanish = Array(Set(original.compactMap(\.gloss)))
}
struct VocabularyPath:View {
    @EnvironmentObject var store:LearningStore
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                SectionHeading(title:"Vocabulary path",detail:"\(LexiconBank.entries.count.formatted()) distinct Spanish headwords. Learn six at a time, then revisit them through spaced practice.")
                if LexiconBank.entries.isEmpty {
                    Text("Vocabulary data could not load. The original lessons are still available.").foregroundStyle(.secondary)
                } else {
                    HStack {
                        LumaCrystal(stage:store.crystalStage,size:70)
                        VStack(alignment:.leading,spacing:5) {
                            Text("\(store.lexiconIntroducedCount.formatted()) introduced").font(.title2.bold())
                            Text("\(store.lexiconMasteredCount.formatted()) currently mastered").font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                    }.padding(17).background(Color.lavender,in:RoundedRectangle(cornerRadius:20))
                    NavigationLink { VocabularyBrowser() } label:{ Tile(symbol:"magnifyingglass",title:"Search the word bank",subtitle:"Definitions, related senses and audio") }.buttonStyle(.plain)
                    NavigationLink { SavedVocabularyView() } label:{ Tile(symbol:"bookmark.fill",title:"My words",subtitle:"\(store.data.savedLexicon?.count ?? 0) saved for practice") }.buttonStyle(.plain)
                    ForEach(CourseLevel.allCases.indices,id:\.self) { index in
                        let level = CourseLevel.allCases[index]
                        let words = LexiconBank.bands[index]
                        let done = words.filter { store.data.lexiconIntroduced?.contains($0.id) == true }.count
                        NavigationLink {
                            VocabularyBandScreen(band:index,level:level)
                        } label:{
                            VStack(alignment:.leading,spacing:9) {
                                HStack {
                                    Text(level.rawValue).font(.headline).foregroundStyle(Color.luma).frame(width:45,height:45).background(Color.lavender,in:Circle())
                                    VStack(alignment:.leading,spacing:4) {
                                        Text(level.name).font(.headline)
                                        Text("\(done.formatted()) / \(words.count.formatted()) words").font(.subheadline).foregroundStyle(.secondary)
                                    }
                                    Spacer(); Image(systemName:"chevron.right").foregroundStyle(Color.luma)
                                }
                                ProgressView(value:Double(done),total:Double(max(1,words.count))).tint(.luma)
                            }.padding(15).background(Color.panel,in:RoundedRectangle(cornerRadius:18))
                        }.buttonStyle(.plain)
                    }
                    Text("Vocabulary bands are approximate frequency tiers, not officially validated CEFR word lists. Use the authored grammar, readings and conversations alongside them.").font(.footnote).foregroundStyle(.secondary)
                    NavigationLink("Dictionary credits & license") { LexiconCredits() }.font(.footnote)
                }
            }.padding(20)
        }.navigationTitle("Vocabulary").navigationBarTitleDisplayMode(.inline)
    }
}
struct VocabularyBandScreen:View {
    let band:Int
    let level:CourseLevel
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @State private var run:LessonRun?
    var words:[LexiconEntry] { LexiconBank.bands[band] }
    var introduced:[LexiconEntry] { words.filter { store.data.lexiconIntroduced?.contains($0.id) == true } }
    var next:[LexiconEntry] { Array(words.filter { store.data.lexiconIntroduced?.contains($0.id) != true }.prefix(6)) }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                SectionHeading(title:level.rawValue + " · Word bank",detail:"\(introduced.count.formatted()) of \(words.count.formatted()) words introduced")
                ProgressView(value:Double(introduced.count),total:Double(max(1,words.count))).tint(.luma)
                if !next.isEmpty {
                    Text("Your next six").font(.title3.bold())
                    ForEach(next) { e in
                        HStack {
                            VStack(alignment:.leading,spacing:4) { Text(e.word).font(.headline); Text(e.meaning).font(.subheadline).foregroundStyle(.secondary) }
                            Spacer(); Image(systemName:"sparkle").foregroundStyle(Color.luma)
                        }.padding(13).background(Color.panel,in:RoundedRectangle(cornerRadius:15))
                    }
                    LumaButton(title:"Learn these words") { run = LessonRun(title:level.rawValue + " · Vocabulary",phrases:next.map(\.phrase),vocabularyBatch:true) }
                } else { Text("You've introduced every word in this band. Keep reviewing them.").foregroundStyle(.secondary) }
                let due = store.due.filter { LexiconBank.byID[$0.id]?.band == band }
                if !due.isEmpty {
                    LumaButton(title:"Review \(due.count) due words",icon:"arrow.clockwise") {
                        let slice = Array(due.prefix(8))
                        let strength = Dictionary(uniqueKeysWithValues:slice.map { ($0.id,store.data.words[$0.id]?.interval ?? 0) })
                        run = LessonRun(title:"Vocabulary review",phrases:slice,review:true,strength:strength)
                    }
                }
                NavigationLink { VocabularyBrowser(filterBand:band) } label:{ Tile(symbol:"list.bullet",title:"Browse this band",subtitle:"Search and practice any word") }.buttonStyle(.plain)
            }.padding(20)
        }.navigationTitle(level.rawValue).navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item:$run) { LessonView(run:$0).environmentObject(store).environmentObject(voice) }
    }
}
struct VocabularyBrowser:View {
    var filterBand:Int? = nil
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @State private var query = ""
    @State private var limit = 100
    @State private var run:LessonRun?
    private var matching:[LexiconEntry] {
        let source = filterBand.map { LexiconBank.bands[$0] } ?? LexiconBank.entries
        let term = normalized(query)
        guard !term.isEmpty else { return source }
        return source.filter { normalized($0.word).contains(term) || normalized($0.meaning).contains(term) }
    }
    var body:some View {
        List {
            Text("\(matching.count.formatted()) entries").font(.caption).foregroundStyle(.secondary)
            ForEach(matching.prefix(limit)) { entry in
                NavigationLink { VocabularyWordDetail(entry:entry) } label: {
                    HStack {
                        VStack(alignment:.leading,spacing:5) {
                            Text(entry.word).font(.headline)
                            Text(entry.meaning).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                        }
                        Spacer()
                        if store.data.savedLexicon?.contains(entry.id) == true { Image(systemName:"bookmark.fill").foregroundStyle(Color.luma) }
                    }
                }
            }
            if limit < matching.count { Button("Show more") { limit += 100 } }
        }.searchable(text:$query,prompt:"Search Spanish or English").navigationTitle("Word bank")
            .onChange(of:query) { _,_ in limit = 100 }
    }
}
struct VocabularyWordDetail:View {
    let entry:LexiconEntry
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.locale") private var locale = "es-MX"
    @State private var run:LessonRun?
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                VStack(alignment:.leading,spacing:10) {
                    Text(entry.partOfSpeech + (entry.genderText.isEmpty ? "" : " · " + entry.genderText)).font(.subheadline).foregroundStyle(.secondary)
                    Text(entry.word).font(.system(.largeTitle,design:.rounded,weight:.bold))
                    Text(entry.meaning).font(.title3)
                    HStack {
                        Button { voice.say(entry.word,locale:locale) } label:{ Label("Listen",systemImage:"speaker.wave.2") }
                        Button { voice.say(entry.word,slow:true,locale:locale) } label:{ Label("Slow",systemImage:"tortoise") }
                    }
                }.frame(maxWidth:.infinity,alignment:.leading).padding(22).background(Color.lavender,in:RoundedRectangle(cornerRadius:22))
                if !entry.more.isEmpty {
                    Text("Other meanings").font(.headline)
                    ForEach(entry.more,id:\.self) { Text($0).padding(12).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:12)) }
                }
                LumaButton(title:store.data.savedLexicon?.contains(entry.id) == true ? "Remove from my words" : "Save to my words",icon:"bookmark") { store.toggleSavedLexicon(entry.id) }
                LumaButton(title:"Practice this word",icon:"book") { run = LessonRun(title:"Word practice",phrases:[entry.phrase],vocabularyBatch:true) }
                if let url = entry.sourceURL { Link("Dictionary source: Wiktionary",destination:url).font(.footnote) }
                Text("Dictionary senses vary by context and region.").font(.footnote).foregroundStyle(.secondary)
            }.padding(22)
        }.navigationTitle("Word detail")
            .fullScreenCover(item:$run) { LessonView(run:$0).environmentObject(store).environmentObject(voice) }
            .onDisappear { voice.stop() }
    }
}
struct SavedVocabularyView:View {
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @State private var run:LessonRun?
    var words:[LexiconEntry] { (store.data.savedLexicon ?? []).compactMap { LexiconBank.byID[$0] }.sorted { $0.rank < $1.rank } }
    var body:some View {
        List {
            if words.isEmpty { Text("Save words from the bank to build your personal practice list.").foregroundStyle(.secondary) }
            else {
                Button("Practice saved words") {
                    let due = words.filter { (store.data.words[$0.id]?.due ?? .distantPast) <= .now }
                    let batch = Array((due.isEmpty ? words.shuffled() : due).prefix(6))
                    run = LessonRun(title:"My words",phrases:batch.map(\.phrase),vocabularyBatch:true)
                }
                ForEach(words) { entry in
                    NavigationLink { VocabularyWordDetail(entry:entry) } label:{ VStack(alignment:.leading) { Text(entry.word).font(.headline); Text(entry.meaning).font(.subheadline).foregroundStyle(.secondary) } }
                }
            }
        }.navigationTitle("My words").fullScreenCover(item:$run) { LessonView(run:$0).environmentObject(store).environmentObject(voice) }
    }
}
struct LexiconCredits:View {
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                SectionHeading(title:"Dictionary credits",detail:"Openly licensed lexical data, independent of Luma's original lessons and software.")
                if let url=Bundle.main.url(forResource:"ATTRIBUTION",withExtension:"txt",subdirectory:"Lexicon"),
                   let credits=try? String(contentsOf:url,encoding:.utf8) { Text(credits).font(.subheadline).textSelection(.enabled) }
                Link("Wiktionary",destination:URL(string:"https://en.wiktionary.org")!)
                Link("Source dictionary and frequency data",destination:URL(string:"https://github.com/doozan/spanish_data")!)
                Link("CC BY-SA 4.0 license",destination:URL(string:"https://creativecommons.org/licenses/by-sa/4.0/")!)
            }.padding(22)
        }.navigationTitle("Credits")
    }
}
