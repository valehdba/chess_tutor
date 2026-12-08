import SwiftUI

@main
struct ChessTutorApp: App {
    @StateObject private var progress = ProgressStore()
    @AppStorage(Lang.storageKey) private var lang = AppLang.az.rawValue

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .id(lang)   // rebuild every screen when the language changes
        }
    }
}
