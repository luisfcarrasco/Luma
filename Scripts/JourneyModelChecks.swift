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
        precondition(JourneyRules.stage(id:"a",completed:[],learned:["a"],next:"a",consolidated:[]) == .practice)
        precondition(JourneyRules.stage(id:"a",completed:[],learned:["a"],next:"a",consolidated:["a"]) == .checkpoint)
        let now=Date(timeIntervalSince1970:1000)
        let candidates=[
            ReviewCandidate(id:"future",correct:2,interval:7,due:now.addingTimeInterval(100),mistake:false),
            ReviewCandidate(id:"due",correct:1,interval:1,due:now.addingTimeInterval(-10),mistake:false),
            ReviewCandidate(id:"mistake",correct:0,interval:0,due:now,mistake:true),
            ReviewCandidate(id:"unseen",correct:0,interval:0,due:now,mistake:false)
        ]
        precondition(SpiralPlanner.reviewIDs(candidates,excluding:[],limit:3,now:now)==["mistake","due","future"])
        precondition(SpiralPlanner.reviewIDs(candidates,excluding:["mistake"],limit:5,now:now,dueOnly:true)==["due"])
        precondition(SpiralPlanner.reviewIDs(candidates,excluding:[],limit:0,now:now).isEmpty)
        print("PASS: path, reinforcement, review priorities, exclusions and checkpoint scoring")
    }
}
