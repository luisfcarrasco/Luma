import Foundation

enum JourneyStage: Equatable { case locked, learning, checkpoint, complete }

enum JourneyRules {
    static func stage(id:String, completed:Set<String>, learned:Set<String>, next:String?) -> JourneyStage {
        if completed.contains(id) { return .complete }
        guard id == next else { return .locked }
        return learned.contains(id) ? .checkpoint : .learning
    }
    static func passed(correct:Int,total:Int)->Bool {
        total > 0 && correct >= 0 && correct <= total && correct*4 >= total*3
    }
    static func accuracy(correct:Int,total:Int)->Int {
        guard total>0 else { return 0 }
        return Int((Double(correct)*100/Double(total)).rounded())
    }
}
