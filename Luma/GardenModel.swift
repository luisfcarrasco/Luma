import Foundation

// Stable IDs and optional progress fields allow migration from earlier releases.
struct GardenSave: Codable {
    var water = 0
    var highWater = 0
    var highTier = 0
    var placements:[Int:Int] = [:] // plant ID -> slot ID
    var varieties:[Int:String] = [:]
    var seenTier = 0
    var seenBloom = 0
    var seenPlanted = 0
    var seenWater: Int? = nil
    var harvested: Set<Int>? = nil
}
enum GardenPlant: String, CaseIterable, Identifiable {
    case lavender, daisy, sunflower, tomato, orange, olive, orchid, moonflower
    var id:String { rawValue }
    var english:String {
        switch self {
        case .lavender:return "Lavender"
        case .daisy:return "Daisy"
        case .sunflower:return "Sunflower"
        case .tomato:return "Tomato"
        case .orange:return "Orange tree"
        case .olive:return "Olive tree"
        case .orchid:return "Orchid"
        case .moonflower:return "Moonflower"
        }
    }
    var spanish:String {
        switch self {
        case .lavender:return "la lavanda"
        case .daisy:return "la margarita"
        case .sunflower:return "el girasol"
        case .tomato:return "el tomate"
        case .orange:return "el naranjo"
        case .olive:return "el olivo"
        case .orchid:return "la orquídea"
        case .moonflower:return "la flor de luna"
        }
    }
    var tier:Int {
        switch self {
        case .lavender,.daisy:return 0
        case .sunflower,.tomato:return 1
        case .orange,.olive:return 2
        case .orchid:return 4
        case .moonflower:return 5
        }
    }
}
enum GardenStage:Int { case seedling=0, leaf=1, bloom=2 }
struct GardenPlot: Identifiable {
    let id:Int
    let slot:Int
    let variety:GardenPlant
    let stage:GardenStage
    var image:String { stage == .seedling ? "garden_sprout" : stage == .leaf ? "garden_leaf" : "garden_"+variety.rawValue }
}
struct GardenTier: Identifiable {
    let id:Int
    let name:String
    let spanish:String
    let required:Int
    let dimensions:Int
    let detail:String
}
struct GardenSnapshot {
    static let tiers:[GardenTier] = [
        .init(id:0,name:"Little beginnings",spanish:"El brote",required:0,dimensions:4,detail:"Seedlings and lavender"),
        .init(id:1,name:"Flower meadow",spanish:"La pradera",required:20,dimensions:5,detail:"Sunflowers, tomatoes and butterflies"),
        .init(id:2,name:"Orchard",spanish:"El huerto",required:80,dimensions:6,detail:"Fruit trees, olive trees and birds"),
        .init(id:3,name:"Water garden",spanish:"El estanque",required:250,dimensions:7,detail:"A lily pond, bridge and lanterns"),
        .init(id:4,name:"Glasshouse",spanish:"El invernadero",required:750,dimensions:8,detail:"Greenhouse, orchids and stone paths"),
        .init(id:5,name:"Moon sanctuary",spanish:"El jardín lunar",required:2000,dimensions:9,detail:"Moonflowers, fountain and fireflies")
    ]
    // Increasing unique words/phrases, not repetitive XP farming. More rewards remain after tier 6.
    static let thresholds = [1,3,6,10,15,20,30,45,60,80,100,125,150,180,220,250,300,360,420,480,550,650,750,850,1000,1200,1400,1600,1800,2000,2250,2500,2800,3100,3450,3800,4200,4600,5000,5500,6000,6500,7000,7500,8000,8500,9000,9500,10000,10500]
    let learned:Int
    let mastered:Int // permanent earned mastery, not a fluctuating due count
    let saved:GardenSave
    let tier:Int
    let water:Int
    init(learned:Int,mastered:Int,completedLevels:Int,saved:GardenSave) {
        self.learned=max(0,learned); self.mastered=max(0,mastered); self.saved=saved
        let progress=Self.tiers.last(where:{ learned >= $0.required })?.id ?? 0
        tier=min(5,max(0,max(saved.highTier,max(progress,completedLevels))))
        water=max(saved.water,saved.highWater)
    }
    var dimension:Int { Self.tiers[tier].dimensions }
    var planted:Int { Self.thresholds.filter { learned >= $0 }.count }
    // A bloom needs both successfully reviewed items and permanent mastery awards.
    var blooming:Int { min(planted,min(mastered,water)) }
    var growing:Int { min(planted,max(blooming,water)) }
    var nextSeed:Int? { Self.thresholds.first(where:{ $0 > learned }) }
    var nextTier:GardenTier? { tier < 5 ? Self.tiers[tier+1] : nil }
    var varieties:[GardenPlant] { GardenPlant.allCases.filter { $0.tier <= tier } }
    // Slots use a fixed 9-wide coordinate system, so expansion cannot move existing plants.
    static let slots:[Int] = {
        var list:[Int]=[]
        for y in 0..<9 {
            for x in 0..<9 where (x+y)%2 == 0 || (x+y)%4 == 1 { list.append(y*9+x) }
        }
        return list.sorted { a,b in
            let ax=a%9,ay=a/9,bx=b%9,by=b/9
            let am=max(ax,ay),bm=max(bx,by)
            if am != bm { return am < bm }
            if ax+ay != bx+by { return ax+ay < bx+by }
            return a<b
        }
    }()
    var availableSlots:[Int] { Self.slots.filter { $0%9 < dimension && $0/9 < dimension } }
    var plots:[GardenPlot] {
        let count=min(planted,availableSlots.count)
        let allowed=Set(availableSlots)
        var used=Set<Int>()
        var result:[GardenPlot]=[]
        // Reserve valid custom placements first; then fill with deterministic defaults.
        var assigned:[Int:Int]=[:]
        for id in 0..<count {
            if let slot=saved.placements[id],allowed.contains(slot),used.insert(slot).inserted { assigned[id]=slot }
        }
        for id in 0..<count {
            if assigned[id] == nil,let slot=availableSlots.first(where:{ !used.contains($0) }) { used.insert(slot); assigned[id]=slot }
            guard let slot=assigned[id] else { continue }
            let choices=varieties
            let kind=saved.varieties[id].flatMap { GardenPlant(rawValue:$0) }.flatMap { choices.contains($0) ? $0 : nil }
            // Default species depend only on the plant's own milestone, not the current tier.
            let milestoneTier=Self.tiers.last(where:{ Self.thresholds[id] >= $0.required })?.id ?? 0
            let defaults=GardenPlant.allCases.filter { $0.tier <= min(tier,milestoneTier) }
            let variety=kind ?? defaults[id % defaults.count]
            let stage:GardenStage=id<blooming ? .bloom : id<growing ? .leaf : .seedling
            result.append(.init(id:id,slot:slot,variety:variety,stage:stage))
        }
        return result
    }
    var bloomCount:Int { plots.filter { $0.stage == .bloom }.count }
    var plantCount:Int { plots.count }
    var undisplayed:Int { max(0,planted-plantCount) }
}
