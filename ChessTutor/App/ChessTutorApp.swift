import SwiftUI

@main
struct ChessTutorApp: App {
    @StateObject private var progress = ProgressStore()

    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(progress)
        }
    }
}
