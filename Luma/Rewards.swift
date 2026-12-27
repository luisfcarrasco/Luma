import SwiftUI
import UIKit
import AVFoundation

enum RewardCue: String {
    case correct, retry, combo, comboHigh, comboPeak, mastery, complete, level, plant, water
}
final class RewardAudio {
    static let shared = RewardAudio()
    private var player:AVAudioPlayer?
    private var tapPlayer:AVAudioPlayer?
    private var lastTap=Date.distantPast
    private var lastReward=Date.distantPast
    var speechActive=false
    var recordingActive=false
    private var volume:Float { Float(UserDefaults.standard.object(forKey:"luma.rewardVolume") as? Double ?? 0.65) }
    // Do not reconfigure the shared session while a voice or the microphone owns it.
    func restoreEffectsSession() {
        guard !speechActive,!recordingActive else { return }
        let session=AVAudioSession.sharedInstance()
        do {
            if session.category != .ambient { try session.setCategory(.ambient,mode:.default,options:[]) }
            try session.setActive(true)
        } catch { }
    }
    func play(_ cue:RewardCue) {
        guard !speechActive,!recordingActive,
              UserDefaults.standard.object(forKey:"luma.rewardSounds") as? Bool ?? true,
              let url=Bundle.main.url(forResource:cue.rawValue,withExtension:"wav",subdirectory:"Sounds") else { return }
        restoreEffectsSession()
        tapPlayer?.stop();player?.stop()
        player=try? AVAudioPlayer(contentsOf:url)
        player?.volume=volume
        player?.prepareToPlay();player?.play()
        lastReward=Date()
    }
    func tap() {
        guard !speechActive,!recordingActive,
              UserDefaults.standard.object(forKey:"luma.tapSounds") as? Bool ?? true,
              Date().timeIntervalSince(lastTap)>0.075,
              Date().timeIntervalSince(lastReward)>0.15 else { return }
        lastTap=Date()
        restoreEffectsSession()
        if tapPlayer==nil,let url=Bundle.main.url(forResource:"tap",withExtension:"wav",subdirectory:"Sounds") {
            tapPlayer=try? AVAudioPlayer(contentsOf:url)
            tapPlayer?.prepareToPlay()
        }
        tapPlayer?.volume=volume*0.55
        tapPlayer?.currentTime=0;tapPlayer?.play()
    }
    func stop() { player?.stop();tapPlayer?.stop() }
}
// Observe genuine taps without consuming touches, interfering with scrolling or replacing SwiftUI button styles.
struct TapSoundObserver:UIViewRepresentable {
    func makeUIView(context:Context)->TapObserverView { TapObserverView() }
    func updateUIView(_ uiView:TapObserverView,context:Context) {}
    static func dismantleUIView(_ uiView:TapObserverView,coordinator:()) { uiView.detach() }
}
final class TapObserverView:UIView,UIGestureRecognizerDelegate {
    private weak var installedWindow:UIWindow?
    private lazy var tapGesture:UITapGestureRecognizer = {
        let recognizer=UITapGestureRecognizer(target:self,action:#selector(observedTap(_:)))
        recognizer.cancelsTouchesInView=false
        recognizer.delaysTouchesBegan=false;recognizer.delaysTouchesEnded=false
        recognizer.delegate=self
        return recognizer
    }()
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if installedWindow !== window {
            detach()
            if let window { window.addGestureRecognizer(tapGesture);installedWindow=window }
        }
    }
    func detach() { installedWindow?.removeGestureRecognizer(tapGesture);installedWindow=nil }
    @objc private func observedTap(_ gesture:UITapGestureRecognizer) {
        if gesture.state == .ended { RewardAudio.shared.tap() }
    }
    func gestureRecognizer(_ gestureRecognizer:UIGestureRecognizer,shouldRecognizeSimultaneouslyWith otherGestureRecognizer:UIGestureRecognizer)->Bool { true }
}
struct CrystalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        return Path { p in
            p.move(to: CGPoint(x:w*0.5,y:0))
            p.addLines([CGPoint(x:w*0.87,y:h*0.28),CGPoint(x:w*0.79,y:h*0.72),CGPoint(x:w*0.5,y:h),CGPoint(x:w*0.18,y:h*0.72),CGPoint(x:w*0.12,y:h*0.28),CGPoint(x:w*0.5,y:0)])
            p.closeSubpath()
        }
    }
}
struct CrystalFacet: Shape {
    let points:[CGPoint]
    func path(in rect:CGRect) -> Path {
        Path { p in
            guard let first = points.first else { return }
            p.move(to:CGPoint(x:first.x*rect.width,y:first.y*rect.height))
            p.addLines(points.dropFirst().map { CGPoint(x:$0.x*rect.width,y:$0.y*rect.height) })
            p.closeSubpath()
        }
    }
}
struct LumaCrystal: View {
    let stage:Int
    var size:CGFloat = 95
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("luma.motion") private var motion = true
    @State private var floating = false
    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors:[Color.softLuma.opacity(0.32),.clear],center:.center,startRadius:5,endRadius:size*0.66))
                .frame(width:size*1.65,height:size*1.65)
            if stage >= 2 {
                crystal.frame(width:size*0.38,height:size*0.68)
                    .rotationEffect(.degrees(-27)).offset(x:-size*0.35,y:size*0.17).opacity(0.8)
            }
            if stage >= 3 {
                crystal.frame(width:size*0.35,height:size*0.60)
                    .rotationEffect(.degrees(27)).offset(x:size*0.35,y:size*0.13).opacity(0.8)
            }
            crystal.frame(width:size*0.72,height:size)
            if stage >= 5 {
                Circle().stroke(Color.softLuma.opacity(0.38),style:StrokeStyle(lineWidth:2,dash:[3,6])).frame(width:size*1.22,height:size*1.22)
                Image(systemName:"sparkle").foregroundStyle(Color.luma).font(.system(size:size*0.13)).offset(x:0,y:-size*0.62)
            }
            if stage >= 4 {
                Image(systemName:"sparkle").foregroundStyle(Color.luma).font(.system(size:size*0.17)).offset(x:size*0.45,y:-size*0.38)
                Image(systemName:"sparkle").foregroundStyle(Color.softLuma).font(.system(size:size*0.13)).offset(x:-size*0.43,y:-size*0.23)
            }
        }.frame(width:size*1.45,height:size*1.25)
            .offset(y:floating ? -4 : 4)
            .animation(!reduceMotion && motion ? .easeInOut(duration:2.6).repeatForever(autoreverses:true) : nil,value:floating)
            .onAppear { floating = !reduceMotion && motion }
            .accessibilityHidden(true)
    }
    private var crystal:some View {
        ZStack {
            CrystalShape().fill(LinearGradient(colors:[Color(red:0.88,green:0.82,blue:1),.softLuma,.luma,Color(red:0.31,green:0.12,blue:0.66)],startPoint:.topLeading,endPoint:.bottomTrailing))
            CrystalFacet(points:[.init(x:0.5,y:0),.init(x:0.29,y:0.45),.init(x:0.5,y:1),.init(x:0.12,y:0.28),.init(x:0.18,y:0.72)]).fill(Color.white.opacity(0.21))
            CrystalFacet(points:[.init(x:0.5,y:0),.init(x:0.87,y:0.28),.init(x:0.65,y:0.48)]).fill(Color.white.opacity(0.40))
            CrystalFacet(points:[.init(x:0.65,y:0.48),.init(x:0.79,y:0.72),.init(x:0.5,y:1)]).fill(Color.purple.opacity(0.25))
            CrystalShape().strokeBorderCompatible()
        }
    }
}
private extension CrystalShape {
    func strokeBorderCompatible() -> some View { stroke(Color.white.opacity(0.55),lineWidth:1) }
}
struct RewardBurst: View {
    let token:Int
    var large = false
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @AppStorage("luma.motion") var motion = true
    @State private var expanded = false
    var body: some View {
        ZStack {
            Circle().stroke(Color.luma.opacity(expanded ? 0 : 0.7),lineWidth:3)
                .frame(width:large ? 175 : 55,height:large ? 175 : 55)
                .scaleEffect(expanded ? 1.75 : 0.2)
            ForEach(0..<(large ? 28 : 16),id:\.self) { i in
                let angle = Double(i) * 2 * .pi / Double(large ? 28 : 16)
                Image(systemName:i%3 == 0 ? "star.fill" : i%3 == 1 ? "sparkle" : "circle.fill")
                    .foregroundStyle(i%3 == 0 ? Color(red:1,green:0.72,blue:0.16) : i%2 == 0 ? Color.luma : Color.softLuma)
                    .font(.system(size: i%3 != 2 ? (large ? 22 : 13) : (large ? 8 : 5)))
                    .offset(x:CGFloat(cos(angle))*(expanded ? (large ? 150 : 72) : 5),
                            y:CGFloat(sin(angle))*(expanded ? (large ? 150 : 72) : 5))
                    .opacity(expanded ? 0 : 1)
                    .rotationEffect(.degrees(expanded ? 90 : 0))
            }
        }.opacity(token == 0 || reduceMotion || !motion ? 0 : 1)
            .allowsHitTesting(false).accessibilityHidden(true)
            .task(id:token) {
                expanded = false
                guard token > 0 && !reduceMotion && motion else { return }
                try? await Task.sleep(nanoseconds:40_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration:1.15)) { expanded = true }
            }
    }
}
struct RewardBanner: View {
    let title:String
    let subtitle:String
    let symbol:String
    let token:Int
    var body:some View {
        HStack(spacing:12) {
            ZStack {
                Circle().fill(Color.luma).frame(width:44,height:44)
                Image(systemName:symbol).foregroundStyle(.white).font(.title3.weight(.semibold))
                RewardBurst(token:token)
            }
            VStack(alignment:.leading,spacing:3) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
        }.padding(15).background(Color.lavender,in:RoundedRectangle(cornerRadius:18))
    }
}
struct ChallengeCard:View {
    let title:String
    let subtitle:String
    let value:Int
    let target:Int
    let claimed:Bool
    let claim:()->Void
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Image(systemName:claimed ? "checkmark.seal.fill" : "flag.checkered").foregroundStyle(Color.luma)
                Text(title).font(.headline)
                Spacer()
                Text("\(min(value,target))/\(target)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            }
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            ProgressView(value:Double(min(value,target)),total:Double(max(1,target))).tint(.luma)
            if claimed { Label("Crystal earned",systemImage:"checkmark.circle").foregroundStyle(Color.luma).font(.subheadline.bold()) }
            else if value >= target { LumaButton(title:"Collect reward",icon:"sparkles",action:claim) }
        }.padding(16).background(Color.panel,in:RoundedRectangle(cornerRadius:20))
    }
}
struct CollectionScreen:View {
    @EnvironmentObject var store:LearningStore
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                SectionHeading(title:"Your crystal garden",detail:"Crystals grow as skills are earned, never disappear, and don't cost anything.")
                VStack(spacing:8) {
                    LumaCrystal(stage:store.crystalStage,size:130)
                    Text(store.crystalName).font(.title2.bold())
                    Text("\(store.mastered) mastered · \(store.crystalCount) crystals").font(.subheadline).foregroundStyle(.secondary)
                }.frame(maxWidth:.infinity).padding(24).background(Color.lavender,in:RoundedRectangle(cornerRadius:26))
                if !store.data.scenes.isEmpty {
                    Text("World artwork unlocked").font(.headline)
                    Image("LumaWorld").resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius:20)).accessibilityLabel("Illustrated Luma neighborhood")
                }
                ForEach(store.collectibles) { c in
                    Tile(symbol:c.unlocked ? "sparkles" : "lock",title:c.title,subtitle:c.detail,trailing:c.unlocked ? "checkmark.seal.fill" : "lock")
                }
            }.padding(22)
        }.navigationTitle("Collection")
    }
}

// A short error wobble with no permanent offset, including question text and feedback.
struct AnswerShake:GeometryEffect {
    var progress:CGFloat
    var animatableData:CGFloat {
        get { progress }
        set { progress=newValue }
    }
    func effectValue(size:CGSize)->ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX:8*sin(progress*CGFloat.pi*6),y:0))
    }
}
struct StarShower:View {
    let token:Int
    var large:Bool=false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("luma.motion") private var motion=true
    @State private var launched=false
    private var colors:[Color] { [Color(red:1,green:0.72,blue:0.10),.luma,.softLuma,.pink,.orange] }
    var body:some View {
        GeometryReader { geo in
            ZStack {
                if token>0 && motion && !reduceMotion {
                    ForEach(0..<(large ? 34 : 18),id:\.self) { index in
                        let x=CGFloat((index*67+13)%100)/100*geo.size.width
                        let height=geo.size.height
                        let offset=CGFloat((index*31)%100)/100
                        Image(systemName:index%4==0 ? "sparkles" : "star.fill")
                            .font(.system(size:CGFloat(large ? 14 : 10)+CGFloat(index%5)*3,weight:.bold))
                            .foregroundStyle(colors[index%colors.count])
                            .rotationEffect(.degrees(launched ? Double(index%2==0 ? 160 : -160) : Double(index*23%100)))
                            .position(x:launched ? x : geo.size.width/2,
                                      y:launched ? height*(large ? 0.40+offset*0.53 : 0.08+offset*0.45) : height*(large ? 0.30 : 0.12))
                            .scaleEffect(launched ? 0.7 : 1.2)
                            .opacity(launched ? 0 : 1)
                    }
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.allowsHitTesting(false).accessibilityHidden(true)
            .task(id:token) {
                var transaction=Transaction();transaction.disablesAnimations=true
                withTransaction(transaction) { launched=false }
                guard token>0,motion,!reduceMotion else { return }
                try? await Task.sleep(nanoseconds:60_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration:large ? 1.85 : 1.05)) { launched=true }
            }
    }
}
