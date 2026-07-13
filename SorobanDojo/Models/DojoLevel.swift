import Foundation

// 段級位。数字が大きいほど下位（10級が入門）、1級の上が初段〜。
struct DojoLevel: Identifiable, Equatable {
    let id: Int          // ソート用の連番（大きいほど上位）
    let jaName: String
    let enName: String
    let digits: Int      // 各項のけた数
    let terms: Int       // 口数（項の数）
    let timeLimit: Int   // 検定の制限時間（秒）

    static let all: [DojoLevel] = [
        DojoLevel(id: 0,  jaName: "10級", enName: "Grade 10", digits: 1, terms: 3, timeLimit: 120),
        DojoLevel(id: 1,  jaName: "9級",  enName: "Grade 9",  digits: 1, terms: 5, timeLimit: 120),
        DojoLevel(id: 2,  jaName: "8級",  enName: "Grade 8",  digits: 2, terms: 4, timeLimit: 120),
        DojoLevel(id: 3,  jaName: "7級",  enName: "Grade 7",  digits: 2, terms: 5, timeLimit: 110),
        DojoLevel(id: 4,  jaName: "6級",  enName: "Grade 6",  digits: 2, terms: 6, timeLimit: 110),
        DojoLevel(id: 5,  jaName: "5級",  enName: "Grade 5",  digits: 3, terms: 5, timeLimit: 100),
        DojoLevel(id: 6,  jaName: "4級",  enName: "Grade 4",  digits: 3, terms: 6, timeLimit: 100),
        DojoLevel(id: 7,  jaName: "3級",  enName: "Grade 3",  digits: 3, terms: 8, timeLimit: 90),
        DojoLevel(id: 8,  jaName: "2級",  enName: "Grade 2",  digits: 4, terms: 7, timeLimit: 90),
        DojoLevel(id: 9,  jaName: "1級",  enName: "Grade 1",  digits: 4, terms: 9, timeLimit: 80),
        DojoLevel(id: 10, jaName: "初段",  enName: "Dan 1",    digits: 5, terms: 8, timeLimit: 80),
        DojoLevel(id: 11, jaName: "二段",  enName: "Dan 2",    digits: 5, terms: 10, timeLimit: 70),
        DojoLevel(id: 12, jaName: "三段",  enName: "Dan 3",    digits: 6, terms: 10, timeLimit: 70),
    ]

    static func by(id: Int) -> DojoLevel {
        all.first { $0.id == id } ?? all[0]
    }

    func name(_ lang: AppLang) -> String {
        lang == .ja ? jaName : enName
    }
}
