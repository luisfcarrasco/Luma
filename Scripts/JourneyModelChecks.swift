import Foundation
@main struct JourneyModelChecks {
    static func main() {
        precondition(JourneyRules.stage(id:"a",completed:[],learned:[],next:"a") == .learning)
        precondition(JourneyRules.stage(id:"b",completed:[],learned:[],next:"a") == .locked)
        precondition(JourneyRules.stage(id:"a",completed:[],learned:["a"],next:"a") == .checkpoint)
        precondition(JourneyRules.stage(id:"a",completed:["a"],learned:["a"],next:"b") == .complete)
        precondition(JourneyRules.stage(id:"b",completed:["a"],learned:["a"],next:"b") == .learning)
        precondition(JourneyRules.passed(correct:6,total:8))
        precondition(!JourneyRules.passed(correct:5,total:8))
        precondition(!JourneyRules.passed(correct:0,total:0))
        precondition(JourneyRules.passed(correct:5,total:6))
        precondition(!JourneyRules.passed(correct:4,total:6))
        precondition(JourneyRules.accuracy(correct:5,total:6)==83)
        print("PASS: journey sequence and checkpoint scoring")
    }
}
