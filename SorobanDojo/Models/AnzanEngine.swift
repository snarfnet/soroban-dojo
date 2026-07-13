import Foundation

// 加減算の問題。項は符号付き、累計は常に0以上を保つ。
struct AnzanProblem {
    let terms: [Int]     // 符号付きの各項
    var answer: Int { terms.reduce(0, +) }

    // 表示用の文字列（+123 / -45 など）
    func termStrings() -> [String] {
        terms.enumerated().map { i, v in
            if i == 0 { return "\(v)" }
            return v >= 0 ? "+\(v)" : "\(v)"
        }
    }
}

enum AnzanEngine {
    // レベルに応じた加減算問題を生成する。
    static func make(level: DojoLevel) -> AnzanProblem {
        let lower = Int(pow(10.0, Double(level.digits - 1)))
        let upper = Int(pow(10.0, Double(level.digits))) - 1
        let range = (level.digits == 1) ? (1...9) : (lower...upper)

        var terms: [Int] = []
        var running = 0

        for i in 0..<level.terms {
            let magnitude = Int.random(in: range)
            if i == 0 {
                terms.append(magnitude)
                running += magnitude
                continue
            }
            // 引き算を混ぜる。ただし累計がマイナスにならない範囲で。
            let canSubtract = running - magnitude >= 0
            let subtract = canSubtract && Bool.random()
            if subtract {
                terms.append(-magnitude)
                running -= magnitude
            } else {
                terms.append(magnitude)
                running += magnitude
            }
        }
        return AnzanProblem(terms: terms)
    }

    // 誤答も含めた選択肢を作る（4択）。
    static func choices(for answer: Int, spread: Int) -> [Int] {
        var set = Set<Int>([answer])
        while set.count < 4 {
            let delta = Int.random(in: -spread...spread)
            let candidate = answer + delta
            if candidate >= 0 && candidate != answer {
                set.insert(candidate)
            }
        }
        return set.shuffled()
    }
}
