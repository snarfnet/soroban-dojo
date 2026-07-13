import Foundation

struct RecordData: Codable {
    var totalProblems: Int = 0
    var correctCount: Int = 0
    var streakDays: Int = 0
    var lastPracticeDay: String = ""   // "yyyy-MM-dd"
    var bestFlashSeconds: Double = 0   // 1問あたりの最速表示速度（小さいほど速い）
    var rankId: Int = 0                // 到達した最上位の段級位
    var dailyCounts: [String: Int] = [:] // 日付→問題数（直近を記録）

    var accuracy: Double {
        totalProblems == 0 ? 0 : Double(correctCount) / Double(totalProblems)
    }
}

final class RecordStore: ObservableObject {
    static let shared = RecordStore()
    @Published private(set) var data: RecordData

    private let key = "dojo.records.v1"

    private init() {
        if let raw = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(RecordData.self, from: raw) {
            data = decoded
        } else {
            data = RecordData()
        }
    }

    private func save() {
        if let raw = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(raw, forKey: key)
        }
    }

    private static func today() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: Date())
    }

    // 稽古を1回分記録する。
    func record(problems: Int, correct: Int) {
        data.totalProblems += problems
        data.correctCount += correct

        let today = Self.today()
        data.dailyCounts[today, default: 0] += problems

        if data.lastPracticeDay != today {
            if isYesterday(data.lastPracticeDay, comparedTo: today) {
                data.streakDays += 1
            } else {
                data.streakDays = 1
            }
            data.lastPracticeDay = today
        } else if data.streakDays == 0 {
            data.streakDays = 1
        }
        save()
    }

    func updateFlashBest(secondsPerTerm: Double) {
        if data.bestFlashSeconds == 0 || secondsPerTerm < data.bestFlashSeconds {
            data.bestFlashSeconds = secondsPerTerm
            save()
        }
    }

    // 検定合格時に段級位を更新する。
    func promoteIfHigher(rankId: Int) {
        if rankId > data.rankId {
            data.rankId = rankId
            save()
        }
    }

    // 直近14日の日別問題数（グラフ用）。
    func recentDaily(days: Int = 14) -> [(label: String, count: Int)] {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        var out: [(String, Int)] = []
        for i in stride(from: days - 1, through: 0, by: -1) {
            if let d = Calendar.current.date(byAdding: .day, value: -i, to: Date()) {
                let k = f.string(from: d)
                out.append((String(k.suffix(2)), data.dailyCounts[k] ?? 0))
            }
        }
        return out
    }

    private func isYesterday(_ prev: String, comparedTo today: String) -> Bool {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        guard let p = f.date(from: prev), let t = f.date(from: today) else { return false }
        let diff = Calendar.current.dateComponents([.day], from: p, to: t).day ?? 0
        return diff == 1
    }
}
