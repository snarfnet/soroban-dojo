import SwiftUI

struct RecordsView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    var body: some View {
        ZStack {
            WashiBackground()
            ScrollView {
                VStack(spacing: 16) {
                    statRow
                    accuracyCard
                    chartCard
                    rankCard
                }
                .padding(20)
            }
        }
        .navigationTitle(loc.t("menu.records"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statRow: some View {
        HStack(spacing: 14) {
            statTile("records.streak", value: "\(records.data.streakDays)", unit: loc.t("records.days"), color: DojoTheme.vermillion)
            statTile("records.total", value: "\(records.data.totalProblems)", unit: loc.t("records.problems"), color: DojoTheme.indigo)
        }
    }

    private func statTile(_ key: String, value: String, unit: String, color: Color) -> some View {
        WashiCard {
            VStack(alignment: .leading, spacing: 6) {
                L10nText(key)
                    .font(.system(size: 13, weight: .medium, design: .serif))
                    .foregroundColor(DojoTheme.inkSoft)
                HStack(alignment: .lastTextBaseline, spacing: 3) {
                    Text(value)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(color)
                    Text(unit)
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(DojoTheme.inkSoft)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var accuracyCard: some View {
        WashiCard {
            VStack(alignment: .leading, spacing: 10) {
                L10nText("records.accuracy")
                    .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
                let acc = records.data.accuracy
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(DojoTheme.washiDeep)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(DojoTheme.matcha)
                            .frame(width: geo.size.width * acc)
                    }
                }
                .frame(height: 18)
                Text(String(format: "%.0f%%", acc * 100))
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(DojoTheme.ink)
            }
        }
    }

    private var chartCard: some View {
        WashiCard {
            VStack(alignment: .leading, spacing: 12) {
                L10nText("records.total")
                    .font(DojoTheme.body).foregroundColor(DojoTheme.inkSoft)
                let data = records.recentDaily()
                let maxVal = max(data.map { $0.count }.max() ?? 1, 1)
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(data.enumerated()), id: \.offset) { _, item in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(item.count > 0 ? DojoTheme.vermillion : DojoTheme.washiDeep)
                                .frame(height: max(4, CGFloat(item.count) / CGFloat(maxVal) * 90))
                            Text(item.label)
                                .font(.system(size: 8, design: .monospaced))
                                .foregroundColor(DojoTheme.inkSoft)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120)
            }
        }
    }

    private var rankCard: some View {
        WashiCard {
            HStack {
                Image(systemName: "rosette")
                    .font(.system(size: 30))
                    .foregroundColor(DojoTheme.gold)
                VStack(alignment: .leading, spacing: 3) {
                    L10nText("records.currentrank")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(DojoTheme.inkSoft)
                    Text(DojoLevel.by(id: records.data.rankId).name(loc.lang))
                        .font(DojoTheme.heading)
                        .foregroundColor(DojoTheme.ink)
                }
                Spacer()
            }
        }
    }
}
