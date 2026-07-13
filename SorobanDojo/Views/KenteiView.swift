import SwiftUI

struct KenteiView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    enum Phase { case setup, testing, result }

    private let questionCount = 10
    private let passLine = 7   // 10問中7問で合格

    @State private var phase: Phase = .setup
    @State private var levelId = 2
    @State private var problems: [AnzanProblem] = []
    @State private var current = 0
    @State private var answer = ""
    @State private var correctCount = 0
    @State private var timeLeft = 0
    @State private var timer: Timer?
    @State private var passed = false
    @State private var promoted = false

    private var level: DojoLevel { DojoLevel.by(id: levelId) }

    var body: some View {
        ZStack {
            WashiBackground()
            switch phase {
            case .setup: setupView
            case .testing: testingView
            case .result: resultView
            }
        }
        .navigationTitle(loc.t("kentei.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { timer?.invalidate() }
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
                    HStack {
                        L10nText("common.time").foregroundColor(DojoTheme.inkSoft)
                        Spacer()
                        Text("\(level.timeLimit)\(loc.t("common.seconds"))")
                            .foregroundColor(DojoTheme.ink)
                    }
                }
            }
            L10nText("kentei.desc")
                .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
            Button { start() } label: { L10nText("common.start") }
                .buttonStyle(SealButtonStyle())
        }
        .padding(20)
    }

    private var testingView: some View {
        VStack(spacing: 14) {
            HStack {
                Text("\(current + 1) / \(questionCount)")
                    .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "timer").foregroundColor(timeLeft <= 10 ? DojoTheme.vermillion : DojoTheme.inkSoft)
                    Text("\(timeLeft)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(timeLeft <= 10 ? DojoTheme.vermillion : DojoTheme.ink)
                }
            }
            .padding(.horizontal, 20)

            ScrollView {
                VStack(alignment: .trailing, spacing: 4) {
                    ForEach(Array(currentProblem.termStrings().enumerated()), id: \.offset) { _, s in
                        Text(s)
                            .font(.system(size: 26, weight: .medium, design: .monospaced))
                            .foregroundColor(DojoTheme.ink)
                    }
                    Rectangle().fill(DojoTheme.ink).frame(height: 2).padding(.vertical, 2)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 44)
            }
            .frame(maxHeight: 180)

            Text(answer.isEmpty ? "?" : answer)
                .font(DojoTheme.mono)
                .foregroundColor(DojoTheme.vermillion)
                .frame(height: 46)

            Keypad(text: $answer, maxDigits: 9) { next() }
                .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
    }

    private var currentProblem: AnzanProblem {
        current < problems.count ? problems[current] : AnzanProblem(terms: [])
    }

    private var resultView: some View {
        VStack(spacing: 20) {
            Image(systemName: passed ? "rosette" : "arrow.counterclockwise.circle")
                .font(.system(size: 76))
                .foregroundColor(passed ? DojoTheme.gold : DojoTheme.inkSoft)
            L10nText(passed ? "kentei.pass" : "kentei.fail")
                .font(DojoTheme.title).foregroundColor(DojoTheme.ink)
            if promoted {
                L10nText("kentei.promoted")
                    .font(DojoTheme.heading).foregroundColor(DojoTheme.vermillion)
            }
            WashiCard {
                VStack(spacing: 10) {
                    HStack {
                        L10nText("common.score").foregroundColor(DojoTheme.inkSoft)
                        Spacer()
                        Text("\(correctCount) / \(questionCount)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(DojoTheme.ink)
                    }
                    HStack {
                        L10nText("common.rank").foregroundColor(DojoTheme.inkSoft)
                        Spacer()
                        Text(level.name(loc.lang)).foregroundColor(DojoTheme.ink)
                    }
                }
            }
            Button { start() } label: { L10nText("common.retry") }
                .buttonStyle(SealButtonStyle())
        }
        .padding(20)
    }

    private func start() {
        problems = (0..<questionCount).map { _ in AnzanEngine.make(level: level) }
        current = 0
        answer = ""
        correctCount = 0
        promoted = false
        timeLeft = level.timeLimit
        withAnimation { phase = .testing }
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeLeft > 0 {
                timeLeft -= 1
            } else {
                finish()
            }
        }
    }

    private func next() {
        if Int(answer) == currentProblem.answer { correctCount += 1 }
        answer = ""
        if current + 1 < questionCount {
            current += 1
        } else {
            finish()
        }
    }

    private func finish() {
        timer?.invalidate()
        records.record(problems: questionCount, correct: correctCount)
        passed = correctCount >= passLine
        if passed && level.id > records.data.rankId {
            records.promoteIfHigher(rankId: level.id)
            promoted = true
        }
        withAnimation { phase = .result }
    }
}
