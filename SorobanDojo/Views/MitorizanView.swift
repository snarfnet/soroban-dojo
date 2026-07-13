import SwiftUI

struct MitorizanView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    enum Phase { case setup, solving, result }

    @State private var phase: Phase = .setup
    @State private var levelId = 2
    @State private var problem = AnzanProblem(terms: [])
    @State private var answer = ""
    @State private var isCorrect = false

    private var level: DojoLevel { DojoLevel.by(id: levelId) }

    var body: some View {
        ZStack {
            WashiBackground()
            switch phase {
            case .setup: setupView
            case .solving: solvingView
            case .result: resultView
            }
        }
        .navigationTitle(loc.t("mitori.title"))
        .navigationBarTitleDisplayMode(.inline)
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
            L10nText("mitori.instr")
                .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
            Button { start() } label: { L10nText("common.start") }
                .buttonStyle(SealButtonStyle())
        }
        .padding(20)
    }

    private var solvingView: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(alignment: .trailing, spacing: 6) {
                    ForEach(Array(problem.termStrings().enumerated()), id: \.offset) { _, s in
                        Text(s)
                            .font(.system(size: 30, weight: .medium, design: .monospaced))
                            .foregroundColor(DojoTheme.ink)
                    }
                    Rectangle().fill(DojoTheme.ink).frame(height: 2).padding(.vertical, 4)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 40)
            }
            .frame(maxHeight: 220)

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
                HStack {
                    L10nText("common.answer").foregroundColor(DojoTheme.inkSoft)
                    Spacer()
                    Text("\(problem.answer)")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(DojoTheme.ink)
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
        withAnimation { phase = .solving }
    }

    private func submit() {
        isCorrect = (Int(answer) == problem.answer)
        records.record(problems: 1, correct: isCorrect ? 1 : 0)
        withAnimation { phase = .result }
    }
}
