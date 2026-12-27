import SwiftUI
import Speech
import AVFoundation

final class SpeechPractice: ObservableObject {
    @Published private(set) var transcript = ""
    @Published private(set) var recording = false
    @Published private(set) var status = ""
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var installed = false
    private var ownsAudioSession=false
    private var generation = UUID()
    func start(locale:String) {
        stop()
        transcript = ""; status = "Checking microphone access…"
        let token = UUID(); generation = token
        SFSpeechRecognizer.requestAuthorization { auth in
            DispatchQueue.main.async {
                guard self.generation == token else { return }
                guard auth == .authorized else { self.status = "Speech recognition is not authorized. You can still listen and repeat."; return }
                AVAudioApplication.requestRecordPermission { granted in
                    DispatchQueue.main.async {
                        guard self.generation == token else { return }
                        guard granted else { self.status = "Microphone access is disabled."; return }
                        self.begin(locale:locale,token:token)
                    }
                }
            }
        }
    }
    private func begin(locale:String,token:UUID) {
        guard let recognizer = SFSpeechRecognizer(locale:Locale(identifier:locale)), recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            status = "On-device speech recognition is unavailable for this voice. Listen and practice aloud instead."; return
        }
        do {
            let audio = AVAudioSession.sharedInstance()
            RewardAudio.shared.stop()
            RewardAudio.shared.recordingActive=true;ownsAudioSession=true
            try audio.setCategory(.record,mode:.measurement,options:[])
            try audio.setActive(true)
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.requiresOnDeviceRecognition = true
            req.shouldReportPartialResults = true
            let input = engine.inputNode
            let format = input.outputFormat(forBus:0)
            guard format.sampleRate > 0 && format.channelCount > 0 else { status = "No microphone available."; stop(); return }
            request = req
            input.installTap(onBus:0,bufferSize:1024,format:format) { buffer,_ in req.append(buffer) }
            installed = true
            engine.prepare()
            try engine.start()
            recording = true; status = "Listening…"
            task = recognizer.recognitionTask(with:req) { result,error in
                DispatchQueue.main.async {
                    guard self.generation == token else { return }
                    if let result { self.transcript = result.bestTranscription.formattedString }
                    if result?.isFinal == true || error != nil {
                        self.stop(); self.status = self.transcript.isEmpty ? "Didn't catch that. Try again." : "Compare what we heard with the phrase."
                    }
                }
            }
        } catch { stop(); status = "Microphone could not start. Try again." }
    }
    func stop() {
        generation = UUID()
        engine.stop()
        if installed { engine.inputNode.removeTap(onBus:0); installed = false }
        request?.endAudio(); task?.cancel()
        request = nil; task = nil; recording = false
        if ownsAudioSession {
            ownsAudioSession=false
            try? AVAudioSession.sharedInstance().setActive(false,options:.notifyOthersOnDeactivation)
            RewardAudio.shared.recordingActive=false
            RewardAudio.shared.restoreEffectsSession()
        }
    }
    func clear() { stop(); transcript = ""; status = "" }
    func finish() {
        engine.stop()
        if installed { engine.inputNode.removeTap(onBus:0); installed = false }
        request?.endAudio(); recording = false
        status = "Finishing…"
        let token = generation
        DispatchQueue.main.asyncAfter(deadline:.now()+2.5) { [weak self] in
            guard let self, self.generation == token else { return }
            self.stop(); self.status = self.transcript.isEmpty ? "Didn't catch that. Try again." : "Compare what we heard with the phrase."
        }
    }
}
struct SpeakView: View {
    @EnvironmentObject var store: LearningStore
    @EnvironmentObject var voice: Voice
    @AppStorage("luma.locale") var locale = "es-MX"
    @StateObject private var speech = SpeechPractice()
    @State private var index = 0
    @State private var speechBurst = 0
    private var phrases: [Phrase] {
        let learned = StudyCatalog.phrases.filter { (store.data.words[$0.id]?.correct ?? 0) > 0 }
        return learned.isEmpty ? Curriculum.units[0].phrases : learned
    }
    var phrase: Phrase { phrases[index % phrases.count] }
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                SectionHeading(title:"Find your voice",detail:"Listen, say the phrase, then compare what Luma heard.")
                VStack(spacing:16) {
                    Image(systemName:phrase.symbol).font(.system(size:62)).foregroundStyle(Color.luma)
                    Text(phrase.spanish).font(.system(.largeTitle,design:.rounded,weight:.bold)).multilineTextAlignment(.center)
                    Text(phrase.english).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    HStack {
                        Button { speech.clear(); voice.say(phrase.spanish,locale:locale) } label: { Label("Listen",systemImage:"speaker.wave.2") }
                        Spacer()
                        Button { speech.clear(); voice.say(phrase.spanish,slow:true,locale:locale) } label: { Label("Slow",systemImage:"tortoise") }
                    }.font(.subheadline.bold()).padding(8)
                }.padding(24).frame(maxWidth:.infinity).background(Color.lavender,in:RoundedRectangle(cornerRadius:24))
                LumaButton(title:speech.recording ? "Stop recording" : "Speak now",icon:speech.recording ? "stop.fill" : "mic.fill") {
                    if speech.recording { speech.finish() } else { voice.stop(); speech.start(locale:locale) }
                }
                if !speech.status.isEmpty { Text(speech.status).font(.subheadline).foregroundStyle(.secondary) }
                if !voice.errorMessage.isEmpty { Text(voice.errorMessage).font(.footnote).foregroundStyle(.orange) }
                if !speech.transcript.isEmpty {
                    VStack(alignment:.leading,spacing:8) {
                        Text("What Luma heard").font(.caption.bold()).foregroundStyle(.secondary)
                        Text(speech.transcript).font(.title2)
                        if !speech.recording {
                            if normalized(speech.transcript) == normalized(phrase.spanish) {
                                RewardBanner(title:"The words match!",subtitle:"Great speaking practice",symbol:"waveform",token:speechBurst)
                            } else { Text("Listen again and compare the words.").font(.subheadline).foregroundStyle(Color.luma) }
                        }
                    }.padding(18).frame(maxWidth:.infinity,alignment:.leading).background(Color.panel,in:RoundedRectangle(cornerRadius:18))
                }
                Text("Speech recognition checks recognized words, not accent quality. Recording stays on your device when supported.").font(.footnote).foregroundStyle(.secondary)
                LumaButton(title:"Next phrase") { voice.stop(); speech.clear(); index += 1 }
            }.padding(22)
        }.navigationTitle("Speak").navigationBarTitleDisplayMode(.inline)
        .onChange(of:speech.status) { _, status in
            if status == "Compare what we heard with the phrase." && normalized(speech.transcript) == normalized(phrase.spanish) {
                speechBurst += 1; Feedback.success()
            }
        }
        .onDisappear { voice.stop(); speech.clear() }
    }
}
