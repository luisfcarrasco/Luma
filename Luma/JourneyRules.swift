import Foundation

enum JourneyStage: Equatable { case locked, learning, practice, checkpoint, complete }

enum JourneyRules {
    static func stage(id:String, completed:Set<String>, learned:Set<String>, next:String?, consolidated:Set<String>?=nil) -> JourneyStage {
        if completed.contains(id) { return .complete }
        guard id == next else { return .locked }
        guard learned.contains(id) else { return .learning }
        return (consolidated ?? learned).contains(id) ? .checkpoint : .practice
    }
    static func passed(correct:Int,total:Int)->Bool {
        total > 0 && correct >= 0 && correct <= total && correct*4 >= total*3
    }
    static func accuracy(correct:Int,total:Int)->Int {
        guard total>0 else { return 0 }
        return Int((Double(correct)*100/Double(total)).rounded())
    }
}

// Deterministic review selection; overdue mistakes are first, then due items, then weak older items.
// IDs are stable across app releases. Unlearned items are never mixed in as review.
struct ReviewCandidate {
    let id:String
    let correct:Int
    let interval:Int
    let due:Date
    let mistake:Bool
}
enum SpiralPlanner {
    static func reviewIDs(_ candidates:[ReviewCandidate], excluding:Set<String>, limit:Int, now:Date, dueOnly:Bool=false)->[String] {
        guard limit>0 else { return [] }
        func bucket(_ c:ReviewCandidate)->Int { c.mistake ? 0 : c.due<=now ? 1 : 2 }
        let filtered=candidates.filter { !excluding.contains($0.id) && ($0.correct>0 || $0.mistake) && (!dueOnly || $0.due<=now || $0.mistake) }
        return Array(filtered.sorted { a,b in
            if bucket(a) != bucket(b) { return bucket(a)<bucket(b) }
            if a.due != b.due { return a.due<b.due }
            if a.interval != b.interval { return a.interval<b.interval }
            return a.id<b.id
        }.prefix(limit).map(\.id))
    }
}
