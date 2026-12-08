import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LearnView().tabItem { Label(tr("Learn"), systemImage: "book.fill") }
            OpeningsView().tabItem { Label(tr("Openings"), systemImage: "square.grid.3x3.fill") }
            PuzzlesView().tabItem { Label(tr("Puzzles"), systemImage: "puzzlepiece.extension.fill") }
            PlayView().tabItem { Label(tr("Play"), systemImage: "play.fill") }
            SettingsView().tabItem { Label(tr("Settings"), systemImage: "gearshape.fill") }
        }
    }
}
