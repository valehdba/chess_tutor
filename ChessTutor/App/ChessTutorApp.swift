import SwiftUI

@main
struct ChessTutorApp: App {
    @StateObject private var progress = ProgressStore()
    @StateObject private var account = AccountStore()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Lang.storageKey) private var lang = AppLang.az.rawValue

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .environmentObject(account)
                .id(lang)   // rebuild every screen when the language changes
                .onChange(of: scenePhase) { _, phase in if phase == .active { account.scheduleSync(after: 0) } }
        }
    }
}
