import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LearnView().tabItem { Label("Learn", systemImage: "book.fill") }
            OpeningsView().tabItem { Label("Openings", systemImage: "square.grid.3x3.fill") }
            PuzzlesView().tabItem { Label("Puzzles", systemImage: "puzzlepiece.extension.fill") }
            PlayView().tabItem { Label("Play", systemImage: "play.fill") }
        }
    }
}
