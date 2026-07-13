import SwiftUI

// そろばんの現在値を SwiftUI に橋渡しする。
final class SorobanState: ObservableObject {
    @Published var displayValue: String = "0"
    @Published var numericValue: Int64 = 0
}

extension Notification.Name {
    static let sorobanReset = Notification.Name("sorobanReset")
}
