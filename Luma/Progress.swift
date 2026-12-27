import SwiftUI
import Foundation
import UIKit
import AVFoundation

struct WordRecord: Codable {
    var correct = 0
    var interval = 0
    var due = Date.distantPast
}
struct ProgressData: Codable {
    var xp = 0
    var days: [String: Int] = [:]
    var words: [String: WordRecord] = [:]
    var units: Set<String> = []
    var scenes: Set<String> = []
    var lessonDays: [String: Int]? = nil
    var unitParts: [String:Set<Int>]? = nil
    var earnedBadges: Set<String>? = nil
    var earnedCrystals: Set<String>? = nil
    var claimedChallenges: Set<String>? = nil
    var journal: [String:String]? = nil
    var completedReadings: Set<String>? = nil
    var preferredLevel: String? = nil
    var lexiconIntroduced: Set<String>? = nil
    var savedLexicon: Set<String>? = nil
    var garden: GardenSave? = nil
    // Optional additions: v0.4 saves decode without changing existing IDs or XP.
    var journeyChecks: Set<String>? = nil
    var journeyAccuracy: [String:Int]? = nil
    var mistakeIDs: Set<String>? = nil
    var practiceDays: [String:Int]? = nil
}
final class LearningStore: ObservableObject {
    @Published private(set) var data: ProgressData
    private let key = "luma.progress.v1"
    init() {
        let key="luma.progress.v1"
        let defaults=UserDefaults.standard
        let primary=defaults.data(forKey:key)
        let backup=defaults.data(forKey:key+".backup")
        let decoded=primary.flatMap { try? JSONDecoder().decode(ProgressData.self,from:$0) }
        let fallback=backup.flatMap { try? JSONDecoder().decode(ProgressData.self,from:$0) }
        if decoded == nil,let raw=primary { defaults.set(raw,forKey:key+".recovery") }
        if let saved=decoded ?? fallback {
            var migrated=saved
            var crystals=migrated.earnedCrystals ?? []
            crystals.formUnion(migrated.words.filter { $0.value.interval >= 7 }.keys)
            migrated.earnedCrystals=crystals
            if migrated.journeyChecks == nil { migrated.journeyChecks = migrated.units }
            if migrated.garden == nil {
                var g=GardenSave()
                g.water=migrated.words.values.filter { $0.interval >= 2 }.count
                g.highWater=g.water
                migrated.garden=g
            }
            data=migrated
            if let encoded=try? JSONEncoder().encode(migrated) {
                if decoded != nil,let raw=primary { defaults.set(raw,forKey:key+".backup") }
                defaults.set(encoded,forKey:key)
            }
        } else { var fresh=ProgressData(); fresh.journeyChecks=[]; data=fresh }
    }
    func dayKey(_ date: Date = .now) -> String {
        let parts = Calendar.current.dateComponents([.year,.month,.day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }
    var todayXP: Int { data.days[dayKey()] ?? 0 }
    var streak: Int {
        let calendar = Calendar.current
        var cursor = Date.now
        if todayXP == 0 { cursor = calendar.date(byAdding: .day,value: -1,to: cursor) ?? cursor }
        var count = 0
        while (data.days[dayKey(cursor)] ?? 0) > 0 {
            count += 1
            guard let previous = calendar.date(byAdding: .day,value: -1,to: cursor) else { break }
            cursor = previous
        }
        return count
    }
    var level: Int { 1 + data.xp / 200 }
    var mastered: Int { data.words.values.filter { $0.interval >= 7 }.count }
    var crystalCount: Int { (data.earnedCrystals ?? []).union(data.words.filter { $0.value.interval >= 7 }.keys).count + (data.claimedChallenges?.count ?? 0) }
    var crystalStage: Int { min(5,1 + crystalCount / 5) }
    var crystalName: String { ["Seed","Bloom","Cluster","Prism","Aurora"][crystalStage-1] }
    var learned: Int { data.words.values.filter { $0.correct > 0 }.count }
    var lexiconIntroducedCount:Int { data.lexiconIntroduced?.count ?? 0 }
    var lexiconMasteredCount:Int { data.words.filter { $0.key.hasPrefix("lex:") && $0.value.interval >= 7 }.count }
    var due: [Phrase] {
        data.words.filter { $0.value.due <= .now }.sorted { $0.value.due < $1.value.due }.compactMap { StudyCatalog.byID[$0.key] }
    }
    func finishVocabulary(_ ids:[String]) {
        var copy=data; var introduced=copy.lexiconIntroduced ?? []
        introduced.formUnion(ids.filter { LexiconBank.byID[$0] != nil }); copy.lexiconIntroduced=introduced
        var days=copy.lessonDays ?? [:]; days[dayKey(),default:0] += 1; copy.lessonDays=days; commit(copy)
    }
    func toggleSavedLexicon(_ id:String) {
        guard LexiconBank.byID[id] != nil else { return }
        var copy=data; var saved=copy.savedLexicon ?? []
        if !saved.insert(id).inserted { saved.remove(id) }
        copy.savedLexicon=saved; commit(copy)
    }

    var journeyChecks:Set<String> { data.journeyChecks ?? data.units }
    var mistakes:[Phrase] {
        (data.mistakeIDs ?? []).sorted().compactMap { StudyCatalog.byID[$0] }
    }
    var preferredCourse:CourseLevel {
        data.preferredLevel.flatMap { CourseLevel(rawValue:$0) } ?? .a1
    }
    var nextJourneyUnit:Unit? {
        Curriculum.levelUnits(preferredCourse).first { !journeyChecks.contains($0.id) }
    }
    func finishCheckpoint(_ id:String,accuracy:Int) {
        guard data.units.contains(id),accuracy >= 75 else { return }
        var c=data; var checks=c.journeyChecks ?? c.units
        checks.insert(id); c.journeyChecks=checks
        var scores=c.journeyAccuracy ?? [:]; scores[id]=max(scores[id] ?? 0,accuracy); c.journeyAccuracy=scores
        var days=c.lessonDays ?? [:]; days[dayKey(),default:0] += 1; c.lessonDays=days
        commit(c)
    }
    func finishPractice() {
        var c=data; var days=c.practiceDays ?? [:]; days[dayKey(),default:0] += 1; c.practiceDays=days
        var sessions=c.lessonDays ?? [:]; sessions[dayKey(),default:0] += 1; c.lessonDays=sessions;commit(c)
    }
    var next: Unit? {
        let preferred = data.preferredLevel.flatMap { CourseLevel(rawValue:$0) } ?? .a1
        let units = CourseLevel.allCases.drop(while: { $0 != preferred }).flatMap { Curriculum.levelUnits($0) }
        return units.first { !data.units.contains($0.id) }
    }
    func chooseLevel(_ level:CourseLevel) { var c = data; c.preferredLevel = level.rawValue; commit(c) }
    func answer(_ phrase: Phrase, correct: Bool, firstTry: Bool, schedule: Bool, needsReview: Bool, gardenReview: Bool = false) {
        var copy = data
        var record = copy.words[phrase.id] ?? WordRecord()
        var mistakes=copy.mistakeIDs ?? []
        if correct {
            if gardenReview && firstTry && !needsReview { mistakes.remove(phrase.id) }
            // Only successful scheduled review retrieval earns water, never repeated XP farming.
            if gardenReview && firstTry && record.due <= .now && record.correct > 0 {
                var garden = copy.garden ?? GardenSave()
                garden.water += 1
                garden.highWater = max(garden.highWater,garden.water)
                copy.garden = garden
            }
            record.correct += 1
            if schedule && (record.due <= .now || needsReview) {
                record.interval = needsReview ? 0 : min(30, max(1, record.interval * 2))
                record.due = needsReview ? Date.now.addingTimeInterval(600) : (Calendar.current.date(byAdding: .day, value: record.interval, to: .now) ?? .now)
            }
            copy.xp += firstTry ? 10 : 5
            copy.days[dayKey(), default:0] += firstTry ? 10 : 5
        } else {
            mistakes.insert(phrase.id)
            record.interval = 0
            record.due = .now
        }
        copy.words[phrase.id] = record
        copy.mistakeIDs=mistakes
        commit(copy)
    }
    func nextPart(_ unit:Unit) -> Int {
        let total = max(1,(unit.phrases.count+5)/6)
        let parts = data.unitParts?[unit.id] ?? []
        return (0..<total).first { !parts.contains($0) } ?? 0
    }
    func finish(unit: String,part:Int = 0,total:Int = 1) {
        var copy = data
        var parts = copy.unitParts ?? [:]; parts[unit,default:[]].insert(part); copy.unitParts = parts
        if (parts[unit]?.count ?? 0) >= total { copy.units.insert(unit) }
        var days = copy.lessonDays ?? [:]; days[dayKey(),default:0] += 1; copy.lessonDays = days; commit(copy)
    }
    func finish(scene: String) {
        var copy = data
        if copy.scenes.insert(scene).inserted {
            copy.xp += 30; copy.days[dayKey(), default:0] += 30
        }
        commit(copy)
    }
    var dayChallengeID: String { "daily-" + dayKey() }
    var weekChallengeID: String {
        let p = Calendar.current.dateComponents([.yearForWeekOfYear,.weekOfYear],from:.now)
        return "weekly-\(p.yearForWeekOfYear ?? 0)-\(p.weekOfYear ?? 0)"
    }
    var weeklyLessons:Int {
        guard let interval = Calendar.current.dateInterval(of:.weekOfYear,for:.now) else { return 0 }
        return (0..<7).compactMap { Calendar.current.date(byAdding:.day,value:$0,to:interval.start) }.reduce(0) { $0 + (data.lessonDays?[dayKey($1)] ?? 0) }
    }
    func hasClaimed(_ id:String)->Bool { data.claimedChallenges?.contains(id) ?? false }
    func claim(_ id:String, goal:Int) -> Bool {
        guard !hasClaimed(id), (id == dayChallengeID && todayXP >= goal) || (id == weekChallengeID && weeklyLessons >= 3) else { return false }
        var c = data; var claimed = c.claimedChallenges ?? []; claimed.insert(id); c.claimedChallenges = claimed
        c.xp += 25; c.days[dayKey(),default:0] += 25; commit(c); return true
    }
    struct Collectible:Identifiable { let id:String; let title:String; let detail:String; let unlocked:Bool }
    var collectibles:[Collectible] {
        let items:[(String,String,String,Bool)] = [
            ("first","First light","Answer your first question",learned > 0),
            ("ten","Curious mind","Practice 10 phrases",learned >= 10),
            ("master","Memory keeper","Master 5 phrases through review",mastered >= 5),
            ("garden","Crystal garden","Earn 20 crystals",crystalCount >= 20),
            ("adventure","City explorer","Finish an adventure",!data.scenes.isEmpty),
            ("streak","Steady learner","Practice three consecutive days",streak >= 3),
            ("b2","Beyond basics","Complete a B2 lesson",Curriculum.levelUnits(.b2).contains { data.units.contains($0.id) }),
            ("c1","Advanced expression","Complete a C1 lesson",Curriculum.levelUnits(.c1).contains { data.units.contains($0.id) }),
            ("c2","Nuanced communicator","Complete a C2 lesson",Curriculum.levelUnits(.c2).contains { data.units.contains($0.id) })
        ]
        return items.map { Collectible(id:$0.0,title:$0.1,detail:$0.2,unlocked:$0.3 || (data.earnedBadges?.contains($0.0) ?? false)) }
    }
    func finishReading(_ id:String)->Bool {
        var c = data; var finished = c.completedReadings ?? []
        guard finished.insert(id).inserted else { return false }
        c.completedReadings = finished; c.xp += 20; c.days[dayKey(),default:0] += 20; commit(c); return true
    }
    func journalEntry(_ id:String)->String { data.journal?[id] ?? "" }
    func saveJournal(_ id:String, text:String) { var c = data; var j = c.journal ?? [:]; j[id]=text; c.journal=j; commit(c) }
    var garden:GardenSnapshot {
        let completed=CourseLevel.allCases.filter { level in
            let units=Curriculum.levelUnits(level)
            return !units.isEmpty && units.allSatisfy { data.units.contains($0.id) }
        }.count
        return GardenSnapshot(learned:learned,mastered:(data.earnedCrystals ?? []).union(data.words.filter { $0.value.interval >= 7 }.keys).count,completedLevels:completed,saved:data.garden ?? GardenSave())
    }
    func gardenAcknowledge() {
        var copy=data; var save=copy.garden ?? GardenSave()
        save.seenTier=garden.tier; save.seenBloom=garden.bloomCount; save.seenPlanted=garden.plantCount; save.seenWater=garden.water
        save.highTier=max(save.highTier,garden.tier)
        copy.garden=save; commit(copy)
    }
    func gardenHarvest(_ id:Int)->Bool {
        guard garden.plots.contains(where:{ $0.id==id && $0.stage == .bloom }) else { return false }
        var c=data; var g=c.garden ?? GardenSave(); var harvested=g.harvested ?? []
        guard harvested.insert(id).inserted else { return false }
        g.harvested=harvested;c.garden=g;commit(c);return true
    }
    func gardenChoose(_ plant:GardenPlant,id:Int) {
        guard garden.varieties.contains(plant),garden.plots.contains(where:{ $0.id==id }) else { return }
        var c=data; var g=c.garden ?? GardenSave(); g.varieties[id]=plant.rawValue; c.garden=g; commit(c)
    }
    func gardenMove(_ id:Int,to slot:Int) {
        let current=garden
        guard current.availableSlots.contains(slot),let moving=current.plots.first(where:{ $0.id==id }),moving.slot != slot else { return }
        // Persist all visible positions so swapping never reshuffles other plants.
        var c=data; var g=c.garden ?? GardenSave()
        for plot in current.plots { g.placements[plot.id]=plot.slot }
        if let other=current.plots.first(where:{ $0.slot==slot }) { g.placements[other.id]=moving.slot }
        g.placements[id]=slot; c.garden=g; commit(c)
    }
    private func commit(_ copy: ProgressData) {
        data = copy
        var saved = copy
        var crystals = saved.earnedCrystals ?? []; crystals.formUnion(saved.words.filter { $0.value.interval >= 7 }.keys); saved.earnedCrystals = crystals
        var g=saved.garden ?? GardenSave(); g.highTier=max(g.highTier,garden.tier); saved.garden=g
        var unlocked = saved.earnedBadges ?? []; unlocked.formUnion(collectibles.filter(\.unlocked).map(\.id)); saved.earnedBadges = unlocked; data = saved
        if let encoded=try? JSONEncoder().encode(saved) {
            let defaults=UserDefaults.standard
            if let prior=defaults.data(forKey:key), (try? JSONDecoder().decode(ProgressData.self,from:prior)) != nil {
                defaults.set(prior,forKey:key+".backup")
            }
            defaults.set(encoded,forKey:key)
        }
    }
}
final class Voice: ObservableObject {
    private let synth = AVSpeechSynthesizer()
    func say(_ text: String, slow: Bool = false, locale: String = "es-MX") {
        RewardAudio.shared.stop()
        synth.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        let utterance = AVSpeechUtterance(string:text)
        utterance.voice = AVSpeechSynthesisVoice(language:locale) ?? AVSpeechSynthesisVoice(language:"es-ES")
        utterance.rate = slow ? 0.36 : 0.48
        synth.speak(utterance)
    }
    func stop() { synth.stopSpeaking(at: .immediate) }
}
enum Feedback {
    static var haptics:Bool { UserDefaults.standard.object(forKey:"luma.haptics") as? Bool ?? true }
    static func tap() { if haptics { UIImpactFeedbackGenerator(style: .soft).impactOccurred() } }
    static func success(_ cue:RewardCue = .correct) {
        if haptics { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        RewardAudio.shared.play(cue)
    }
    static func retry() { if haptics { UIImpactFeedbackGenerator(style:.light).impactOccurred() }; RewardAudio.shared.play(.retry) }
}
