import SwiftUI

struct FlashAnzanView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    enum Phase { case setup, countdown, flashing, answering, result }

    @State private var phase: Phase = .setup
    @State private var digits = 1
    @State private var terms = 5
    @State private var speed = 1.0        // 1項あたりの秒数
    @State private var problem = AnzanProblem(terms: [])
    @State private var flashIndex = 0
    @State private var currentText = ""
    @State private var answer = ""
    @State private var isCorrect = false
    @State private var countdownNum = 3

    var body: some View {
        ZStack {
            WashiBackground()
            switch phase {
            case .setup: setupView
            case .countdown: countdownView
            case .flashing: flashingView
            case .answering: answeringView
            case .result: resultView
            }
        }
        .navigationTitle(loc.t("menu.flash"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: setup
    private var setupView: some View {
        ScrollView {
            VStack(spacing: 20) {
                WashiCard {
                    VStack(alignment: .leading, spacing: 18) {
                        stepper("flash.digits", value: $digits, range: 1...4)
                        stepper("flash.count", value: $terms, range: 2...15)
                        VStack(alignment: .leading, spacing: 8) {
                            L10nText("flash.speed")
                                .font(DojoTheme.body).foregroundColor(DojoTheme.ink)
                            HStack(spacing: 10) {
                                speedButton("speed.slow", value: 1.4)
                                speedButton("speed.normal", value: 0.9)
                                speedButton("speed.fast", value: 0.5)
                            }
                        }
                    }
                }
                Button { start() } label: { L10nText("common.start") }
                    .buttonStyle(SealButtonStyle())
            }
            .padding(20)
        }
    }

    private func stepper(_ key: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            L10nText(key).font(DojoTheme.body).foregroundColor(DojoTheme.ink)
            Spacer()
            Stepper("\(value.wrappedValue)", value: value, in: range)
                .fixedSize()
                .tint(DojoTheme.vermillion)
        }
    }

    private func speedButton(_ key: String, value: Double) -> some View {
        Button { speed = value } label: {
            L10nText(key)
                .font(.system(size: 15, design: .serif))
                .foregroundColor(speed == value ? DojoTheme.washi : DojoTheme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 9)
                        .fill(speed == value ? DojoTheme.vermillion : DojoTheme.washiDeep)
                )
        }
    }

    // MARK: countdown
    private var countdownView: some View {
        Text("\(countdownNum)")
            .font(.system(size: 120, weight: .bold, design: .rounded))
            .foregroundColor(DojoTheme.vermillion)
            .transition(.scale.combined(with: .opacity))
            .id(countdownNum)
    }

    // MARK: flashing
    private var flashingView: some View {
        Text(currentText)
            .font(.system(size: 96, weight: .bold, design: .rounded))
            .foregroundColor(DojoTheme.ink)
            .id(flashIndex)
            .transition(.opacity)
    }

    // MARK: answering
    private var answeringView: some View {
        VStack(spacing: 18) {
            L10nText("flash.result.title")
                .font(DojoTheme.heading).foregroundColor(DojoTheme.ink)
            Text(answer.isEmpty ? "?" : answer)
                .font(DojoTheme.mono)
                .foregroundColor(DojoTheme.vermillion)
                .frame(height: 54)
            Keypad(text: $answer, maxDigits: 8) { submit() }
                .padding(.horizontal, 20)
        }
        .padding(.vertical, 20)
    }

    // MARK: result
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
                        .font(.system(size: 18, design: .monospaced))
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

    // MARK: logic
    private func start() {
        let level = DojoLevel(id: 0, jaName: "", enName: "", digits: digits, terms: terms, timeLimit: 0)
        problem = AnzanEngine.make(level: level)
        answer = ""
        flashIndex = 0
        countdownNum = 3
        withAnimation { phase = .countdown }
        runCountdown()
    }

    private func runCountdown() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            if countdownNum > 1 {
                withAnimation { countdownNum -= 1 }
                runCountdown()
            } else {
                withAnimation { phase = .flashing }
                flashNext()
            }
        }
    }

    private func flashNext() {
        guard flashIndex < problem.terms.count else {
            currentText = ""
            withAnimation { phase = .answering }
            return
        }
        let term = problem.terms[flashIndex]
        currentText = flashIndex == 0 ? "\(term)" : (term >= 0 ? "+\(term)" : "\(term)")
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + speed * 0.7) {
            withAnimation(.easeOut(duration: speed * 0.25)) { currentText = "" }
            DispatchQueue.main.asyncAfter(deadline: .now() + speed * 0.3) {
                flashIndex += 1
                withAnimation { flashNext() }
            }
        }
    }

    private func submit() {
        isCorrect = (Int(answer) == problem.answer)
        records.record(problems: 1, correct: isCorrect ? 1 : 0)
        records.updateFlashBest(secondsPerTerm: speed)
        withAnimation { phase = .result }
    }
}
