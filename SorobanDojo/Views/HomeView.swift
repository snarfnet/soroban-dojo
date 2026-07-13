import SwiftUI

struct HomeView: View {
    @EnvironmentObject var loc: LocalizationManager
    @EnvironmentObject var records: RecordStore

    var body: some View {
        NavigationStack {
            ZStack {
                WashiBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        header
                        streakBanner
                        menuGrid
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundColor(DojoTheme.ink)
                    }
                }
            }
        }
        .tint(DojoTheme.vermillion)
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                sealMark
                L10nText("app.title")
                    .font(DojoTheme.title)
                    .foregroundColor(DojoTheme.ink)
            }
            L10nText("home.subtitle")
                .font(DojoTheme.body)
                .foregroundColor(DojoTheme.inkSoft)
        }
        .padding(.top, 8)
    }

    private var sealMark: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(DojoTheme.vermillion)
                .frame(width: 44, height: 44)
            Text("算")
                .font(.system(size: 26, weight: .bold, design: .serif))
                .foregroundColor(DojoTheme.washi)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(DojoTheme.washi.opacity(0.4), lineWidth: 1.5)
                .padding(3)
        )
    }

    private var streakBanner: some View {
        WashiCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    L10nText("records.streak")
                        .font(.system(size: 14, weight: .medium, design: .serif))
                        .foregroundColor(DojoTheme.inkSoft)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text("\(records.data.streakDays)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(DojoTheme.vermillion)
                        L10nText("records.days")
                            .font(DojoTheme.body)
                            .foregroundColor(DojoTheme.inkSoft)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    L10nText("records.currentrank")
                        .font(.system(size: 14, weight: .medium, design: .serif))
                        .foregroundColor(DojoTheme.inkSoft)
                    Text(DojoLevel.by(id: records.data.rankId).name(loc.lang))
                        .font(DojoTheme.heading)
                        .foregroundColor(DojoTheme.ink)
                }
            }
        }
    }

    private var menuGrid: some View {
        VStack(spacing: 14) {
            menuTile("menu.practice", "menu.practice.desc", icon: "square.grid.3x3.fill", fill: DojoTheme.indigo) {
                PracticeView()
            }
            menuTile("menu.flash", "menu.flash.desc", icon: "bolt.fill", fill: DojoTheme.vermillion) {
                FlashAnzanView()
            }
            menuTile("menu.mitori", "menu.mitori.desc", icon: "list.number", fill: DojoTheme.matcha) {
                MitorizanView()
            }
            menuTile("menu.yomiage", "menu.yomiage.desc", icon: "speaker.wave.2.fill", fill: DojoTheme.gold) {
                YomiageView()
            }
            menuTile("menu.kentei", "menu.kentei.desc", icon: "rosette", fill: DojoTheme.vermillionDeep) {
                KenteiView()
            }
            menuTile("menu.records", "menu.records.desc", icon: "chart.bar.fill", fill: DojoTheme.inkSoft) {
                RecordsView()
            }
        }
    }

    private func menuTile<Destination: View>(
        _ titleKey: String,
        _ descKey: String,
        icon: String,
        fill: Color,
        @ViewBuilder destination: @escaping () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(fill)
                        .frame(width: 54, height: 54)
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(DojoTheme.washi)
                }
                VStack(alignment: .leading, spacing: 3) {
                    L10nText(titleKey)
                        .font(DojoTheme.heading)
                        .foregroundColor(DojoTheme.ink)
                    L10nText(descKey)
                        .font(.system(size: 14, design: .serif))
                        .foregroundColor(DojoTheme.inkSoft)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(DojoTheme.inkSoft.opacity(0.6))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(DojoTheme.washi)
                    .shadow(color: DojoTheme.ink.opacity(0.10), radius: 5, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(DojoTheme.ink.opacity(0.12), lineWidth: 1)
            )
        }
    }
}
