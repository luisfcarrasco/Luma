import SwiftUI

private enum GardenWeather:String,CaseIterable,Identifiable {
    case auto="Auto", day="Day", rain="Rain", night="Night"
    var id:String { rawValue }
}
private struct GardenDecoration:Identifiable {
    let slot:Int; let asset:String; let spanish:String; let english:String
    var id:Int { slot }
}
private extension GardenSnapshot {
    var decorations:[GardenDecoration] {
        // Permanent, edge-weighted locations keep landmarks visible and stable on expansion.
        let choices:[(String,String,String,Int,Int)] = [
            ("bench","el banco","Bench",0,3),
            ("pond","el estanque","Pond",3,51),
            ("bridge","el puente","Bridge",3,59),
            ("lantern","el farol","Lantern",3,27),
            ("greenhouse","el invernadero","Greenhouse",4,43),
            ("fountain","la fuente","Fountain",5,71)
        ]
        return choices.filter { $0.3 <= tier && $0.4%9 < dimension && $0.4/9 < dimension }.map { choice in
            GardenDecoration(slot:choice.4,asset:"garden_"+choice.0,spanish:choice.1,english:choice.2)
        }
    }
}
private struct GardenProjection {
    let size:CGSize,dimension:Int
    var tile:CGFloat { min((size.width-28)/CGFloat(dimension), (size.height-102)/(CGFloat(dimension)*0.5), 58) }
    var height:CGFloat { tile/2 }
    var center:CGPoint { CGPoint(x:size.width/2,y:(size.height-CGFloat(dimension)*height)/2+18) }
    func point(_ x:CGFloat,_ y:CGFloat)->CGPoint {
        CGPoint(x:center.x+(x-y)*tile/2,y:center.y+(x+y)*height/2)
    }
    func point(_ slot:Int)->CGPoint { point(CGFloat(slot%9)+0.5,CGFloat(slot/9)+0.5) }
    func tilePath(_ slot:Int,drop:CGFloat=0)->Path {
        let x=CGFloat(slot%9),y=CGFloat(slot/9)
        let p=[point(x,y),point(x+1,y),point(x+1,y+1),point(x,y+1)]
        return Path { path in
            path.move(to:CGPoint(x:p[0].x,y:p[0].y+drop))
            for q in p.dropFirst() { path.addLine(to:CGPoint(x:q.x,y:q.y+drop)) }; path.closeSubpath()
        }
    }
    func hit(_ p:CGPoint)->Int? {
        let dx=(p.x-center.x)/(tile/2),dy=(p.y-center.y)/(height/2)
        let x=Int(floor((dx+dy)/2)),y=Int(floor((dy-dx)/2))
        return x>=0 && y>=0 && x<dimension && y<dimension ? y*9+x : nil
    }
    func spriteRect(_ slot:Int,large:Bool=false)->CGRect {
        let p=point(slot),w=tile*(large ? 1.24 : 1.02),h=w*48/40
        return CGRect(x:p.x-w/2,y:p.y-h*42/48,width:w,height:h)
    }
}
private func gardenColor(_ hex:UInt32)->Color {
    Color(red:Double((hex>>16)&255)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255)
}
// Draw back to front, keeping row order for tiles at equal depth.
// Slot IDs always use the full nine-column grid, even in smaller gardens.
private func gardenDrawOrder(_ dimension: Int) -> [Int] {
    guard dimension > 0 else { return [] }
    var slots: [Int] = []
    slots.reserveCapacity(dimension * dimension)
    let last = dimension - 1
    for depth in 0...(2 * last) {
        let firstRow = max(0, depth - last)
        let lastRow = min(last, depth)
        for row in firstRow...lastRow {
            let column = depth - row
            slots.append(row * 9 + column)
        }
    }
    return slots
}

private struct GardenMap:View {
    let garden:GardenSnapshot
    var weather:GardenWeather = .auto
    var interactive=true
    var selected:Int? = nil
    var moveMode=false
    var growthStart:Double? = nil
    var tap:(Int)->Void = {_ in}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("luma.motion") private var motion=true
    private var active:Bool { motion && !reduceMotion && interactive }
    var body:some View {
        GeometryReader { proxy in
            let projection=GardenProjection(size:proxy.size,dimension:garden.dimension)
            let slots=garden.plots
            let decorations=garden.decorations
            TimelineView(.animation(minimumInterval:0.125,paused:!active)) { timeline in
                Canvas { context,size in
                    let time=active ? timeline.date.timeIntervalSinceReferenceDate : 0
                    let hour=Calendar.current.component(.hour,from:Date())
                    let night=weather == .night || (weather == .auto && (hour<6 || hour>=19))
                    let rain=weather == .rain
                    let month=Calendar.current.component(.month,from:Date())
                    let winter=(month==12 || month<=2)
                    let fall=(9...11).contains(month)
                    let spring=(3...5).contains(month)
                    let sky=night ? gardenColor(0x252744) : rain ? gardenColor(0xbacbd7) : gardenColor(0xe6def7)
                    context.fill(Path(CGRect(origin:.zero,size:size)),with:.color(sky))
                    // Distant stepped pixel hills and clouds give the island depth.
                    for layer in 0..<3 {
                        let col=night ? [0x343454,0x3d4561,0x435368][layer] : [0xd2c8e9,0xc0c9e2,0xacbfd2][layer]
                        var hill=Path(); hill.move(to:CGPoint(x:0,y:size.height))
                        for x in stride(from:0,through:Int(size.width)+12,by:8) {
                            let base=size.height*(0.48+CGFloat(layer)*0.11)
                            let y=base + CGFloat(sin(Double(x)/45+Double(layer)*2.6))*15 + CGFloat(cos(Double(x)/24+Double(layer)))*5
                            hill.addLine(to:CGPoint(x:CGFloat(x),y:floor(y/4)*4))
                        }
                        hill.addLine(to:CGPoint(x:size.width,y:size.height)); hill.closeSubpath()
                        context.fill(hill,with:.color(gardenColor(UInt32(col))))
                    }
                    let light=night ? gardenColor(0xf7e7bd) : gardenColor(0xfff4d4)
                    let sx=size.width-50.0,sy=34.0
                    context.fill(Path(roundedRect:CGRect(x:sx-14,y:sy-14,width:28,height:28),cornerRadius:7),with:.color(light.opacity(0.9)))
                    if night {
                        for i in 0..<20 {
                            let x=CGFloat((i*47+11)%max(1,Int(size.width))), y=CGFloat((i*19+7)%max(1,Int(size.height*0.35)))
                            context.fill(Path(CGRect(x:x,y:y,width:2,height:2)),with:.color(.white.opacity(0.55+0.3*sin(time*1.1+Double(i)))))
                        }
                    } else {
                        for i in 0..<3 {
                            let x=CGFloat(17+i*94),y=CGFloat(17+(i*13)%29)
                            context.fill(Path(CGRect(x:x,y:y,width:31,height:5)),with:.color(.white.opacity(0.55)))
                            context.fill(Path(CGRect(x:x+7,y:y-5,width:18,height:5)),with:.color(.white.opacity(0.55)))
                        }
                    }
                    let n=garden.dimension
                    let grass:[UInt32]=winter ? [0xa5b9a9,0xb5c7b3,0x9bb1a3] : fall ? [0xabb478,0xbac185,0x97ad79] : spring ? [0xa5c997,0xb5d9a3,0x8cbd91] : [0x8fba8c,0x9bc696,0x83b082]
                    let edge=night ? gardenColor(0x53635d) : gardenColor(0x725f73)
                    let soil=gardenColor(night ? 0x846b72 : 0xa88279)
                    let order: [Int] = gardenDrawOrder(n)
                    let a=projection.point(0,CGFloat(n)), b=projection.point(CGFloat(n),CGFloat(n)), c=projection.point(CGFloat(n),0)
                    let d=projection.height*0.54
                    func side(_ pts:[CGPoint],_ color:Color) {
                        let path=Path { p in
                            p.move(to:pts[0]); p.addLines(Array(pts.dropFirst())); p.closeSubpath()
                        };context.fill(path,with:.color(color))
                    }
                    side([a,b,CGPoint(x:b.x,y:b.y+d),CGPoint(x:a.x,y:a.y+d)],edge)
                    side([b,c,CGPoint(x:c.x,y:c.y+d),CGPoint(x:b.x,y:b.y+d)],gardenColor(night ? 0x414b54 : 0x635466))
                    let plotMap=Dictionary(uniqueKeysWithValues:slots.map { ($0.slot,$0) })
                    let decorMap=Dictionary(uniqueKeysWithValues:decorations.map { ($0.slot,$0) })
                    let available=Set(garden.availableSlots)
                    for slot in order {
                        let tile=projection.tilePath(slot)
                        let center=projection.point(slot)
                        let isPlot=plotMap[slot] != nil
                        let reserved=decorMap[slot] != nil
                        let base=grass[(slot*7+slot/9)%3]
                        context.fill(tile,with:.color(gardenColor(base)))
                        context.stroke(tile,with:.color(gardenColor(0x5c886e).opacity(0.42)),lineWidth:0.65)
                        if isPlot {
                            let w=projection.tile*0.68,h=projection.height*0.72
                            let bed=Path { p in
                                p.move(to:CGPoint(x:center.x,y:center.y-h/2));p.addLines([CGPoint(x:center.x+w/2,y:center.y),CGPoint(x:center.x,y:center.y+h/2),CGPoint(x:center.x-w/2,y:center.y)]);p.closeSubpath()
                            }
                            context.fill(bed,with:.color(soil));context.stroke(bed,with:.color(gardenColor(0xd0a48a)),lineWidth:1)
                        } else if !available.contains(slot) && !reserved {
                            let w=projection.tile*0.35
                            context.fill(Path(CGRect(x:center.x-w/2,y:center.y-2,width:w,height:4)),with:.color(gardenColor(0xded0ac).opacity(0.7)))
                        } else {
                            for i in 0..<2 {
                                let x=center.x+CGFloat((slot*13+i*11)%13-6),y=center.y+CGFloat((slot*7+i*3)%7-3)
                                context.fill(Path(CGRect(x:x,y:y,width:2,height:2)),with:.color(gardenColor(0xd4ddad).opacity(0.75)))
                            }
                        }
                        if selected==slot || (moveMode && available.contains(slot)) {
                            context.stroke(tile,with:.color(selected==slot ? .white : .white.opacity(0.6)),lineWidth:selected==slot ? 2 : 1)
                        }
                    }
                    // Depth-sorted pixel sprites use nearest-neighbor interpolation.
                    for slot in order {
                        if let plot=plotMap[slot] {
                            let img=Image(plot.image).interpolation(.none)
                            var rect=projection.spriteRect(slot,large:plot.variety == .orange || plot.variety == .olive)
                            if active && plot.stage != .seedling { rect.origin.y += CGFloat(sin(time*1.7+Double(slot))*0.55) }
                            if active,let start=growthStart {
                                let t=max(0,min(1,(time-start-Double(slot%4)*0.065)/0.8))
                                if t<1 {
                                    let factor=CGFloat(0.62+0.38*t+0.22*sin(Double.pi*t))
                                    let anchorY=rect.minY+rect.height*42/48
                                    rect=CGRect(x:rect.midX-rect.width*factor/2,y:anchorY-rect.height*factor*42/48,width:rect.width*factor,height:rect.height*factor)
                                }
                            }
                            context.draw(img,in:rect)
                        } else if let decor=decorMap[slot] {
                            context.draw(Image(decor.asset).interpolation(.none),in:projection.spriteRect(slot,large:true))
                            if decor.asset=="garden_pond" && active {
                                let p=projection.point(slot)
                                let phase=CGFloat((time*0.7).truncatingRemainder(dividingBy:1))
                                let r=2+phase*projection.tile*0.13
                                context.stroke(Path(ellipseIn:CGRect(x:p.x-r,y:p.y-r/2,width:r*2,height:r)),with:.color(.white.opacity(Double(1-phase)*0.65)),lineWidth:0.7)
                            }
                        }
                    }
                    if night {
                        context.fill(Path(CGRect(origin:.zero,size:size)),with:.color(gardenColor(0x29345d).opacity(0.22)))
                    }
                    if garden.tier>=1 {
                        for i in 0..<min(3,garden.tier) {
                            let x=size.width*0.5+CGFloat(sin(time*0.48+Double(i)*2))*size.width*0.27
                            let y=size.height*0.46+CGFloat(cos(time*0.75+Double(i)*1.9))*35
                            context.draw(Image("garden_butterfly").interpolation(.none),in:CGRect(x:x-14,y:y-18,width:28,height:34))
                        }
                    }
                    if garden.tier>=2 && !night {
                        let x=size.width*0.50+CGFloat(sin(time*0.25))*size.width*0.30
                        context.draw(Image("garden_bird").interpolation(.none),in:CGRect(x:x-14,y:24,width:44,height:53))
                    }
                    if garden.tier>=5 && night {
                        for i in 0..<14 {
                            let x=size.width*CGFloat(0.16+Double(i*17%67)/100)+CGFloat(sin(time*0.5+Double(i))*10)
                            let y=size.height*CGFloat(0.27+Double(i*13%45)/100)+CGFloat(cos(time*0.6+Double(i))*6)
                            context.fill(Path(CGRect(x:x,y:y,width:3,height:3)),with:.color(gardenColor(0xffe4a1).opacity(0.55+0.35*sin(time*1.8+Double(i)))))
                        }
                    }
                    if rain {
                        for i in 0..<48 {
                            let x=CGFloat((i*47)%max(1,Int(size.width)))
                            let y=CGFloat((Double(i*29)+time*85).truncatingRemainder(dividingBy:max(1,Double(size.height))))
                            let path=Path { p in p.move(to:CGPoint(x:x,y:y));p.addLine(to:CGPoint(x:x-3,y:y+8)) }
                            context.stroke(path,with:.color(.white.opacity(0.42)),lineWidth:1)
                        }
                    }
                }.gesture(SpatialTapGesture().onEnded { value in
                    guard interactive,let slot=projection.hit(value.location) else { return }; tap(slot)
                })
            }
        }.clipShape(RoundedRectangle(cornerRadius:23)).accessibilityLabel("Isometric garden, \(garden.plantCount) plants, \(garden.bloomCount) blooms").accessibilityHint("Use the plot list below to inspect or move plants.")
    }
}
struct GardenPreviewCard:View {
    @EnvironmentObject var store:LearningStore
    var body:some View {
        VStack(alignment:.leading,spacing:10) {
            GardenMap(garden:store.garden,interactive:false).frame(height:186).allowsHitTesting(false)
            HStack {
                VStack(alignment:.leading,spacing:3) {
                    Text("My garden").font(.headline)
                    Text("\(store.garden.plantCount) plants · \(store.garden.bloomCount) blooms").font(.caption).foregroundStyle(.secondary)
                }
                Spacer(); Image(systemName:"chevron.right").foregroundStyle(Color.luma)
            }
        }.padding(12).background(Color.panel,in:RoundedRectangle(cornerRadius:24))
    }
}
struct GardenView:View {
    @EnvironmentObject var store:LearningStore
    @EnvironmentObject var voice:Voice
    @AppStorage("luma.locale") private var locale="es-MX"
    @AppStorage("luma.garden.weather") private var weather=GardenWeather.auto.rawValue
    @AppStorage("luma.motion") private var motion=true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var chosen:GardenPlot?
    @State private var moving:Int?
    @State private var pickedSlot:Int?
    @State private var celebration:String?
    @State private var burst=0
    @State private var growthStart:Double?
    @State private var showCollection=false
    private var garden:GardenSnapshot { store.garden }
    private var season:String {
        switch Calendar.current.component(.month,from:.now) {
        case 3...5:return "Spring"
        case 6...8:return "Summer"
        case 9...11:return "Autumn"
        default:return "Winter"
        }
    }
    private var selected:GardenWeather { GardenWeather(rawValue:weather) ?? .auto }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:17) {
                HStack {
                    VStack(alignment:.leading,spacing:4) {
                        Text("Mi jardín").font(.system(.largeTitle,design:.rounded,weight:.heavy))
                        Text(GardenSnapshot.tiers[garden.tier].name+" · "+season).font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { voice.say("Mi jardín",locale:locale) } label:{ Image(systemName:"speaker.wave.2.fill").font(.title3).padding(12).background(Color.lavender,in:Circle()) }.accessibilityLabel("Listen to Mi jardín")
                }
                ZStack(alignment:.top) {
                    GardenMap(garden:garden,weather:selected,selected:pickedSlot,moveMode:moving != nil,growthStart:growthStart,tap:select).frame(height:300)
                    if let celebration {
                        RewardBanner(title:celebration,subtitle:GardenSnapshot.tiers[garden.tier].spanish,symbol:"leaf.fill",token:burst)
                            .padding(8).allowsHitTesting(false)
                    }
                }
                Picker("Garden weather",selection:$weather) {
                    ForEach(GardenWeather.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }.pickerStyle(.segmented)
                if let moving {
                    VStack(alignment:.leading,spacing:8) {
                        Text("Choose a highlighted plot to move or swap your plant.").font(.subheadline)
                        HStack { Button("Cancel") { self.moving=nil;pickedSlot=nil }; Spacer(); Menu("Choose plot") {
                            ForEach(garden.availableSlots,id:\.self) { slot in
                                Button("Row \(slot/9+1), column \(slot%9+1)") { store.gardenMove(moving,to:slot); self.moving=nil;pickedSlot=nil; Feedback.tap() }
                            }
                        } }
                    }.padding(13).background(Color.lavender,in:RoundedRectangle(cornerRadius:14))
                } else {
                    Text(garden.plantCount == 0 ? "Learn your first Spanish expression to plant a seed." : "Tap a plant for its Spanish name, pronunciation and customization.").font(.footnote).foregroundStyle(.secondary)
                }
                HStack(spacing:8) {
                    stat("leaf.fill","\(garden.plantCount)","Plants")
                    stat("drop.fill","\(garden.water)","Waterings")
                    stat("sun.max.fill","\(garden.bloomCount)","Blooms")
                }
                if let next=garden.nextSeed {
                    let last=GardenSnapshot.thresholds.last(where:{ $0<=garden.learned }) ?? 0
                    VStack(alignment:.leading,spacing:8) {
                        HStack { Text("Next seedling").font(.headline);Spacer();Text("\(max(0,next-garden.learned)) more study items").font(.caption).foregroundStyle(.secondary) }
                        ProgressView(value:Double(max(0,garden.learned-last)),total:Double(max(1,next-last))).tint(Color.luma)
                    }.padding(14).background(Color.panel,in:RoundedRectangle(cornerRadius:17))
                }
                if let next=garden.nextTier {
                    VStack(alignment:.leading,spacing:8) {
                        Text("Next expansion · "+next.name).font(.headline)
                        Text(next.detail).font(.subheadline).foregroundStyle(.secondary)
                        ProgressView(value:Double(min(garden.learned,next.required)),total:Double(next.required)).tint(Color.luma)
                        Text("\(garden.learned.formatted()) / \(next.required.formatted()) study items, or complete another course level").font(.caption).foregroundStyle(.secondary)
                    }.padding(14).background(Color.lavender,in:RoundedRectangle(cornerRadius:17))
                } else {
                    Text("Your sanctuary is fully expanded. Keep discovering seeds and bringing plants into bloom.").font(.subheadline).foregroundStyle(.secondary)
                }
                Button { showCollection=true } label:{ Tile(symbol:"square.grid.2x2.fill",title:"Garden collection",subtitle:"All six expansions and rare plants") }.buttonStyle(.plain)
                if !garden.plots.isEmpty {
                    Text("My plants").font(.headline)
                    LazyVGrid(columns:[GridItem(.adaptive(minimum:100),spacing:10)],spacing:10) {
                        ForEach(garden.plots) { plot in
                            Button { select(plot.slot) } label:{
                                VStack(spacing:4) {
                                    Image(plot.image).resizable().interpolation(.none).scaledToFit().frame(height:58)
                                    Text(plot.variety.spanish).font(.caption.weight(.medium)).foregroundStyle(.primary).multilineTextAlignment(.center)
                                    Text(plot.stage == .bloom ? "Blooming" : plot.stage == .leaf ? "Growing" : "Seedling").font(.caption2).foregroundStyle(.secondary)
                                }.frame(maxWidth:.infinity).padding(9).background(Color.panel,in:RoundedRectangle(cornerRadius:14))
                            }.buttonStyle(.plain)
                        }
                    }
                }
                if !garden.decorations.isEmpty {
                    Text("Garden discoveries").font(.headline)
                    ForEach(garden.decorations) { item in
                        Button { voice.say(item.spanish,locale:locale) } label:{
                            HStack { Image(item.asset).resizable().interpolation(.none).scaledToFit().frame(width:48,height:52)
                                VStack(alignment:.leading) { Text(item.spanish).bold();Text(item.english).font(.caption).foregroundStyle(.secondary) }
                                Spacer();Image(systemName:"speaker.wave.2").foregroundStyle(Color.luma)
                            }.padding(8).background(Color.panel,in:RoundedRectangle(cornerRadius:13))
                        }.buttonStyle(.plain)
                    }
                    if garden.tier>=1 { natureWord("garden_butterfly","la mariposa","Butterfly") }
                    if garden.tier>=2 { natureWord("garden_bird","el pájaro","Bird") }
                }
                Text("Nothing wilts. Your plants and garden expansions stay earned, even when you take a break.").font(.footnote).foregroundStyle(.secondary)
            }.padding(20)
        }.navigationTitle("Garden").navigationBarTitleDisplayMode(.inline)
            .onAppear { celebrateNew() }
            .onDisappear { voice.stop() }
            .sheet(item:$chosen) { plot in
                NavigationStack {
                    ScrollView {
                        VStack(alignment:.leading,spacing:15) {
                            HStack {
                                Image(plot.image).resizable().interpolation(.none).scaledToFit().frame(width:115,height:135)
                                VStack(alignment:.leading,spacing:7) {
                                    Text(plot.variety.spanish).font(.title2.bold())
                                    Text(plot.variety.english).foregroundStyle(.secondary)
                                    Button { voice.say(plot.variety.spanish,locale:locale) } label:{ Label("Listen",systemImage:"speaker.wave.2") }
                                }
                            }.frame(maxWidth:.infinity,alignment:.leading).padding(15).background(Color.lavender,in:RoundedRectangle(cornerRadius:20))
                            Text(plot.stage == .bloom ? "This flower has bloomed permanently." : plot.stage == .leaf ? "Keep reviewing to master expressions and bring more blooms into your garden." : "Successfully review due items to grow seedlings.").font(.subheadline).foregroundStyle(.secondary)
                            if plot.stage == .bloom {
                                if garden.saved.harvested?.contains(plot.id) == true {
                                    Label("Keepsake collected",systemImage:"checkmark.seal.fill").foregroundStyle(Color.luma)
                                } else {
                                    LumaButton(title:"Collect bloom keepsake",icon:"sparkles") {
                                        if store.gardenHarvest(plot.id) { chosen=nil; celebration="Keepsake collected!";burst += 1;Feedback.success(.mastery); clearCelebration() }
                                    }
                                }
                            }
                            Text("Choose a plant variety").font(.headline)
                            ForEach(garden.varieties) { plant in
                                Button {
                                    store.gardenChoose(plant,id:plot.id); chosen=nil; Feedback.success(.correct)
                                } label:{
                                    HStack { Image("garden_"+plant.rawValue).resizable().interpolation(.none).scaledToFit().frame(width:42,height:49)
                                        VStack(alignment:.leading) { Text(plant.spanish).bold();Text(plant.english).font(.caption).foregroundStyle(.secondary) }
                                        Spacer(); if plant==plot.variety { Image(systemName:"checkmark.circle.fill").foregroundStyle(Color.luma) }
                                    }.padding(9).background(Color.panel,in:RoundedRectangle(cornerRadius:15))
                                }.buttonStyle(.plain)
                            }
                            LumaButton(title:"Move this plant",icon:"arrow.up.and.down.and.arrow.left.and.right") { moving=plot.id;pickedSlot=plot.slot;chosen=nil }
                        }.padding(18)
                    }.navigationTitle("Plant details").navigationBarTitleDisplayMode(.inline)
                        .toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { chosen=nil } } }
                }.presentationDetents([.medium,.large])
            }.sheet(isPresented:$showCollection) { collection }
    }
    private func natureWord(_ asset:String,_ spanish:String,_ english:String)->some View {
        Button { voice.say(spanish,locale:locale) } label:{
            HStack { Image(asset).resizable().interpolation(.none).scaledToFit().frame(width:48,height:52)
                VStack(alignment:.leading) { Text(spanish).bold();Text(english).font(.caption).foregroundStyle(.secondary) }
                Spacer();Image(systemName:"speaker.wave.2").foregroundStyle(Color.luma)
            }.padding(8).background(Color.panel,in:RoundedRectangle(cornerRadius:13))
        }.buttonStyle(.plain)
    }
    private func stat(_ symbol:String,_ n:String,_ title:String)->some View {
        VStack(spacing:5) { Image(systemName:symbol).foregroundStyle(Color.luma);Text(n).font(.headline.monospacedDigit());Text(title).font(.caption2).foregroundStyle(.secondary) }
            .frame(maxWidth:.infinity).padding(10).background(Color.panel,in:RoundedRectangle(cornerRadius:14))
    }
    private func select(_ slot:Int) {
        if let moving {
            guard garden.availableSlots.contains(slot) else { return }
            store.gardenMove(moving,to:slot);self.moving=nil;pickedSlot=nil;Feedback.tap();return
        }
        if let plant=garden.plots.first(where:{ $0.slot==slot }) { voice.say(plant.variety.spanish,locale:locale);chosen=plant }
        else if let decor=garden.decorations.first(where:{ $0.slot==slot }) { voice.say(decor.spanish,locale:locale) }
    }
    private func celebrateNew() {
        let saved=garden.saved
        if garden.tier>saved.seenTier { celebration="Garden expanded!";Feedback.success(.level) }
        else if garden.bloomCount>saved.seenBloom { celebration="New blooms!";Feedback.success(.mastery) }
        else if garden.plantCount>saved.seenPlanted { celebration="New seedlings!";Feedback.success(.plant) }
        else if garden.water>(saved.seenWater ?? 0) { celebration="Garden watered!";Feedback.success(.water) }
        guard celebration != nil else { return }
        burst += 1; growthStart=Date().timeIntervalSinceReferenceDate; store.gardenAcknowledge();clearCelebration()
    }
    private func clearCelebration() {
        DispatchQueue.main.asyncAfter(deadline:.now()+3.1) {
            if motion && !reduceMotion { withAnimation(.easeOut(duration:0.3)) { celebration=nil } } else { celebration=nil }; growthStart=nil
        }
    }
    private var collection:some View {
        NavigationStack {
            List {
                Section("Garden expansions") {
                    ForEach(GardenSnapshot.tiers) { tier in
                        HStack(alignment:.top) {
                            Image(systemName:tier.id<=garden.tier ? "checkmark.seal.fill" : "lock.fill").foregroundStyle(Color.luma)
                            VStack(alignment:.leading,spacing:4) {
                                Text(tier.name).font(.headline);Text(tier.spanish).foregroundStyle(.secondary)
                                Text(tier.detail).font(.caption)
                                if tier.id>garden.tier { Text("\(tier.required.formatted()) study items").font(.caption2).foregroundStyle(.secondary) }
                            }
                        }.padding(.vertical,5)
                    }
                }
                Section("Plant varieties · \(garden.saved.harvested?.count ?? 0) keepsakes collected") {
                    ForEach(GardenPlant.allCases) { plant in
                        HStack {
                            Image("garden_"+plant.rawValue).resizable().interpolation(.none).scaledToFit().frame(width:50,height:59)
                            VStack(alignment:.leading) { Text(plant.spanish).font(.headline);Text(plant.english).font(.caption).foregroundStyle(.secondary) }
                            Spacer();Image(systemName:plant.tier<=garden.tier ? "checkmark.circle.fill" : "lock.fill").foregroundStyle(Color.luma)
                        }
                    }
                }
            }.navigationTitle("Collection").toolbar { ToolbarItem(placement:.confirmationAction) { Button("Done") { showCollection=false } } }
        }
    }
}
