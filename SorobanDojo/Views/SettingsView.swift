import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var loc: LocalizationManager

    var body: some View {
        ZStack {
            WashiBackground()
            VStack(spacing: 20) {
                WashiCard {
                    VStack(alignment: .leading, spacing: 14) {
                        L10nText("settings.language")
                            .font(DojoTheme.heading)
                            .foregroundColor(DojoTheme.ink)
                        HStack(spacing: 12) {
                            langButton("日本語", lang: .ja)
                            langButton("English", lang: .en)
                        }
                    }
                }
                Spacer()
            }
            .padding(20)
        }
        .navigationTitle(loc.t("common.settings"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func langButton(_ title: String, lang: AppLang) -> some View {
        Button {
            loc.lang = lang
        } label: {
            Text(title)
                .font(DojoTheme.body)
                .foregroundColor(loc.lang == lang ? DojoTheme.washi : DojoTheme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(loc.lang == lang ? DojoTheme.vermillion : DojoTheme.washiDeep)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(DojoTheme.ink.opacity(0.12), lineWidth: 1)
                )
        }
    }
}
