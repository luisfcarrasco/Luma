import Foundation

@main struct GardenModelChecks {
    static func main() throws {
        func snap(_ learned:Int,_ mastered:Int=0,_ water:Int=0,_ completed:Int=0,_ save:GardenSave?=nil)->GardenSnapshot {
            var s=save ?? GardenSave();s.water=water;s.highWater=max(s.highWater,water)
            return GardenSnapshot(learned:learned,mastered:mastered,completedLevels:completed,saved:s)
        }
        let empty=snap(0)
        precondition(empty.tier==0 && empty.plots.isEmpty)
        let first=snap(1)
        precondition(first.plots.count==1 && first.plots[0].stage == .seedling)
        precondition(snap(1,0,1).plots[0].stage == .leaf)
        precondition(snap(1,1,1).plots[0].stage == .bloom)
        precondition(snap(1,1,0).plots[0].stage == .seedling)
        precondition(snap(20).tier == 1)
        precondition(snap(80).tier == 2)
        precondition(snap(250).tier == 3)
        precondition(snap(750).tier == 4)
        precondition(snap(2000).tier == 5)
        precondition(snap(0,0,0,2).tier==2)
        let mature=snap(10518,100,100)
        precondition(mature.plots.count==50 && mature.bloomCount==50)
        precondition(Set(mature.plots.map(\.slot)).count==50)
        precondition(mature.nextSeed==nil && mature.nextTier==nil)
        let initial=snap(10)
        let expanded=snap(80)
        for p in initial.plots {
            precondition(expanded.plots.first(where:{$0.id==p.id})?.slot==p.slot)
            precondition(expanded.plots.first(where:{$0.id==p.id})?.variety==p.variety)
        }
        var save=GardenSave()
        save.placements[0]=initial.plots[1].slot
        save.placements[1]=initial.plots[0].slot
        save.varieties[0]="daisy"; save.highTier=3; save.highWater=40;save.harvested=[0]
        let restored=try JSONDecoder().decode(GardenSave.self,from:JSONEncoder().encode(save))
        let moved=snap(10,5,0,0,restored)
        precondition(moved.tier==3 && moved.water==40 && moved.bloomCount==4)
        precondition(moved.plots.first(where:{$0.id==0})?.slot==initial.plots[1].slot)
        precondition(moved.plots.first(where:{$0.id==0})?.variety == .daisy)
        precondition(restored.harvested?.contains(0)==true)
        let invalid=snap(10,0,0,0,{ var s=GardenSave();s.placements[0]=99;s.placements[1]=99;s.varieties[0]="moonflower";return s }())
        precondition(invalid.plots.count==4 && Set(invalid.plots.map(\.slot)).count==4)
        precondition(invalid.plots[0].variety != .moonflower)
        print("PASS: garden growth, mastery, six expansions, stable plots, customization, migration round-trip.")
    }
}
