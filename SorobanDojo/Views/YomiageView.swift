import SwiftUI
import AVFoundation

struct YomiageView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    enum Phase { case setup, reading, answering, result }

    @State private var phase: Phase = .setup
    @State private var levelId = 2
    @State private var problem = AnzanProblem(terms: [])
    @State private var answer = ""
    @State private var isCorrect = false
    @StateObject private var reader = SorobanReader()

    private var level: DojoLevel { DojoLevel.by(id: levelId) }

    var body: some View {
        ZStack {
            WashiBackground()
            switch phase {
            case .setup: setupView
            case .reading: readingView
            case .answering: answeringView
            case .result: resultView
            }
        }
        .navigationTitle(loc.t("yomiage.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { reader.stop() }
    }

    private var setupView: some View {
        VStack(spacing: 20) {
            WashiCard {
                VStack(alignment: .leading, spacing: 12) {
                    L10nText("level.select")
                        .font(DojoTheme.body).foregroundColor(DojoTheme.ink)
                    Picker("", selection: $levelId) {
                        ForEach(DojoLevel.all) { lv in
                            Text(lv.name(loc.lang)).tag(lv.id)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 120)
                }
            }
            Button { start() } label: { L10nText("yomiage.tap") }
                .buttonStyle(SealButtonStyle())
        }
        .padding(20)
    }

    private var readingView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(DojoTheme.gold.opacity(0.18))
                    .frame(width: 180, height: 180)
                    .scaleEffect(reader.isSpeaking ? 1.08 : 0.92)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: reader.isSpeaking)
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(DojoTheme.gold)
            }
            L10nText("flash.watch")
                .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
        }
    }

    private var answeringView: some View {
        VStack(spacing: 16) {
            Button { reader.readProblem(problem, lang: loc.lang) } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    L10nText("yomiage.replay")
                }
                .font(DojoTheme.body)
                .foregroundColor(DojoTheme.indigo)
            }
            Text(answer.isEmpty ? "?" : answer)
                .font(DojoTheme.mono)
                .foregroundColor(DojoTheme.vermillion)
                .frame(height: 50)
            Keypad(text: $answer, maxDigits: 9) { submit() }
                .padding(.horizontal, 20)
        }
        .padding(.vertical, 12)
    }

    private var resultView: some View {
        VStack(spacing: 20) {
            Image(systemName: isCorrect ? "checkmark.seal.fill" : "xmark.seal.fill")
                .font(.system(size: 72))
                .foregroundColor(isCorrect ? DojoTheme.matcha : DojoTheme.vermillion)
            L10nText(isCorrect ? "common.correct" : "common.wrong")
                .font(DojoTheme.title).foregroundColor(DojoTheme.ink)
            WashiCard {
                VStack(spacing: 8) {
                    Text(problem.termStrings().joined(separator: "  "))
                        .font(.system(size: 17, design: .monospaced))
                        .foregroundColor(DojoTheme.inkSoft)
                        .multilineTextAlignment(.center)
                    Divider()
                    HStack {
                        L10nText("common.answer").foregroundColor(DojoTheme.inkSoft)
                        Spacer()
                        Text("\(problem.answer)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(DojoTheme.ink)
                    }
                }
            }
            Button { start() } label: { L10nText("common.retry") }
                .buttonStyle(SealButtonStyle())
        }
        .padding(20)
    }

    private func start() {
        problem = AnzanEngine.make(level: level)
        answer = ""
        withAnimation { phase = .reading }
        reader.readProblem(problem, lang: loc.lang) {
            withAnimation { phase = .answering }
        }
    }

    private func submit() {
        isCorrect = (Int(answer) == problem.answer)
        records.record(problems: 1, correct: isCorrect ? 1 : 0)
        withAnimation { phase = .result }
    }
}

// 読み上げ算スタイルの音声合成。「願いましては〜」の掛け声つき。
final class SorobanReader: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isSpeaking = false
    private let synth = AVSpeechSynthesizer()
    private var onFinish: (() -> Void)?

    override init() {
        super.init()
        synth.delegate = self
    }

    func readProblem(_ problem: AnzanProblem, lang: AppLang, onFinish: (() -> Void)? = nil) {
        stop()
        self.onFinish = onFinish
        // マナーモードでも声が出るよう .playback にし、他アプリの音は絞る。
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true, options: [])

        let voiceLang = lang == .ja ? "ja-JP" : "en-US"
        let voice = AVSpeechSynthesisVoice(language: voiceLang)

        func utter(_ text: String, rate: Float, pre: TimeInterval = 0, post: TimeInterval = 0.15) -> AVSpeechUtterance {
            let u = AVSpeechUtterance(string: text)
            u.voice = voice
            u.rate = rate
            u.preUtteranceDelay = pre
            u.postUtteranceDelay = post
            return u
        }

        // 掛け声
        let opener = lang == .ja ? "願いましては" : "Ready. Add these up."
        synth.speak(utter(opener, rate: 0.46, post: 0.35))

        for (i, term) in problem.terms.enumerated() {
            let text = phrase(for: term, first: i == 0, lang: lang)
            synth.speak(utter(text, rate: 0.44, post: 0.4))
        }

        let closer = lang == .ja ? "では" : "How much?"
        synth.speak(utter(closer, rate: 0.46, pre: 0.2, post: 0.1))
        isSpeaking = true
    }

    // 「〜円なり」「〜円では」風の読み上げ文を作る。
    private func phrase(for term: Int, first: Bool, lang: AppLang) -> String {
        let n = abs(term)
        if lang == .ja {
            if first { return "\(n)円なり" }
            return term >= 0 ? "\(n)円加えては" : "\(n)円引いては"
        } else {
            if first { return "\(n)." }
            return term >= 0 ? "plus \(n)." : "minus \(n)."
        }
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
        onFinish = nil
    }

    func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if !s.isSpeaking {
            isSpeaking = false
            let cb = onFinish
            onFinish = nil
            DispatchQueue.main.async { cb?() }
        }
    }
}
