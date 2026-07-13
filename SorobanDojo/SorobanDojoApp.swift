import SwiftUI

@main
struct SorobanDojoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var loc = LocalizationManager.shared
    @StateObject private var records = RecordStore.shared

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(loc)
                .environmentObject(records)
                .preferredColorScheme(.light)
        }
    }
}
