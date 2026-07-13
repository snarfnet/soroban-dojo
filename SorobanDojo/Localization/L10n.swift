import SwiftUI

enum AppLang: String {
    case ja, en
}

final class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    @Published var lang: AppLang {
        didSet { UserDefaults.standard.set(lang.rawValue, forKey: "appLanguage") }
    }

    private init() {
        if let saved = UserDefaults.standard.string(forKey: "appLanguage"),
           let l = AppLang(rawValue: saved) {
            lang = l
        } else {
            let sys = Locale.preferredLanguages.first ?? "en"
            lang = sys.hasPrefix("ja") ? .ja : .en
        }
    }

    func toggle() {
        lang = (lang == .ja) ? .en : .ja
    }

    func t(_ key: String) -> String {
        let table = (lang == .ja) ? L10n.ja : L10n.en
        return table[key] ?? L10n.en[key] ?? key
    }
}

// SwiftUI helper
struct L10nText: View {
    @EnvironmentObject var loc: LocalizationManager
    let key: String
    init(_ key: String) { self.key = key }
    var body: some View { Text(loc.t(key)) }
}

enum L10n {
    static let ja: [String: String] = [
        "app.title": "そろばん道場",
        "home.subtitle": "毎日の稽古で暗算の達人に",
        "menu.practice": "そろばん稽古",
        "menu.practice.desc": "本物のそろばんで珠を弾く",
        "menu.flash": "フラッシュ暗算",
        "menu.flash.desc": "光る数字を足し上げる",
        "menu.mitori": "見取り算",
        "menu.mitori.desc": "並んだ数を加減する",
        "menu.yomiage": "読み上げ算",
        "menu.yomiage.desc": "耳で聞いて計算する",
        "menu.kentei": "級・段検定",
        "menu.kentei.desc": "実力を試して昇級する",
        "menu.records": "成長記録",
        "menu.records.desc": "稽古の歩みを振り返る",
        "common.start": "はじめる",
        "common.back": "もどる",
        "common.next": "つぎへ",
        "common.answer": "こたえ",
        "common.correct": "正解",
        "common.wrong": "不正解",
        "common.clear": "クリア",
        "common.retry": "もう一度",
        "common.finish": "おわる",
        "common.score": "得点",
        "common.time": "時間",
        "common.rank": "段級位",
        "common.seconds": "秒",
        "common.settings": "設定",
        "settings.language": "言語",
        "flash.speed": "表示速度",
        "flash.digits": "けた数",
        "flash.count": "口数",
        "flash.ready": "用意はいいですか",
        "flash.watch": "数字を見て足してください",
        "flash.result.title": "答えは？",
        "mitori.title": "見取り算",
        "mitori.instr": "上から順に加減してください",
        "yomiage.title": "読み上げ算",
        "yomiage.tap": "タップで読み上げ開始",
        "yomiage.replay": "もう一度聞く",
        "kentei.title": "級・段検定",
        "kentei.desc": "10問を制限時間内に解く",
        "kentei.pass": "合格",
        "kentei.fail": "不合格",
        "kentei.promoted": "昇級しました",
        "records.streak": "連続稽古",
        "records.total": "総問題数",
        "records.accuracy": "正答率",
        "records.bestflash": "フラッシュ最速",
        "records.currentrank": "現在の段級位",
        "records.days": "日",
        "records.problems": "問",
        "level.select": "級を選ぶ",
        "speed.slow": "ゆっくり",
        "speed.normal": "ふつう",
        "speed.fast": "はやい",
        "result.perfect": "全問正解、見事な腕前です",
        "result.good": "よくできました",
        "result.keep": "稽古を続けましょう",
    ]

    static let en: [String: String] = [
        "app.title": "Soroban Dojo",
        "home.subtitle": "Master mental math through daily practice",
        "menu.practice": "Soroban Practice",
        "menu.practice.desc": "Flick beads on a real abacus",
        "menu.flash": "Flash Anzan",
        "menu.flash.desc": "Add up the flashing numbers",
        "menu.mitori": "Mitori-zan",
        "menu.mitori.desc": "Add and subtract a column",
        "menu.yomiage": "Read-Aloud",
        "menu.yomiage.desc": "Calculate by ear",
        "menu.kentei": "Grade Test",
        "menu.kentei.desc": "Test your skill and rank up",
        "menu.records": "Progress",
        "menu.records.desc": "Look back on your training",
        "common.start": "Start",
        "common.back": "Back",
        "common.next": "Next",
        "common.answer": "Answer",
        "common.correct": "Correct",
        "common.wrong": "Wrong",
        "common.clear": "Clear",
        "common.retry": "Retry",
        "common.finish": "Finish",
        "common.score": "Score",
        "common.time": "Time",
        "common.rank": "Rank",
        "common.seconds": "s",
        "common.settings": "Settings",
        "settings.language": "Language",
        "flash.speed": "Speed",
        "flash.digits": "Digits",
        "flash.count": "Terms",
        "flash.ready": "Ready?",
        "flash.watch": "Watch and add the numbers",
        "flash.result.title": "Your answer?",
        "mitori.title": "Mitori-zan",
        "mitori.instr": "Add and subtract top to bottom",
        "yomiage.title": "Read-Aloud",
        "yomiage.tap": "Tap to start reading",
        "yomiage.replay": "Listen again",
        "kentei.title": "Grade Test",
        "kentei.desc": "Solve 10 problems in time",
        "kentei.pass": "Passed",
        "kentei.fail": "Not yet",
        "kentei.promoted": "You ranked up",
        "records.streak": "Streak",
        "records.total": "Total problems",
        "records.accuracy": "Accuracy",
        "records.bestflash": "Best flash speed",
        "records.currentrank": "Current rank",
        "records.days": "days",
        "records.problems": "",
        "level.select": "Select grade",
        "speed.slow": "Slow",
        "speed.normal": "Normal",
        "speed.fast": "Fast",
        "result.perfect": "Perfect score, masterful.",
        "result.good": "Well done.",
        "result.keep": "Keep practicing.",
    ]
}
