import SwiftUI

final class ProgressStore: ObservableObject {
    @AppStorage("completedLessons") private var lessonsRaw = ""
    @AppStorage("solvedPuzzles") private var puzzlesRaw = ""
    @AppStorage("studiedOpenings") private var openingsRaw = ""

    private func ids(_ raw: String) -> Set<String> { Set(raw.split(separator: ",").map(String.init)) }

    func isLessonDone(_ id: String) -> Bool { ids(lessonsRaw).contains(id) }
    func isPuzzleSolved(_ id: String) -> Bool { ids(puzzlesRaw).contains(id) }
    func isOpeningDone(_ id: String) -> Bool { ids(openingsRaw).contains(id) }

    func completeLesson(_ id: String) { objectWillChange.send(); lessonsRaw = (ids(lessonsRaw).union([id])).sorted().joined(separator: ",") }
    func solvePuzzle(_ id: String) { objectWillChange.send(); puzzlesRaw = (ids(puzzlesRaw).union([id])).sorted().joined(separator: ",") }
    func completeOpening(_ id: String) { objectWillChange.send(); openingsRaw = (ids(openingsRaw).union([id])).sorted().joined(separator: ",") }

    func resetAll() {
        objectWillChange.send(); lessonsRaw = ""; puzzlesRaw = ""; openingsRaw = ""
        NotificationCenter.default.post(name: .progressWasReset, object: nil)
    }

    private var observer: NSObjectProtocol?
    init() {
        // Cloud sync writes merged progress straight to UserDefaults; refresh the UI when that happens.
        observer = NotificationCenter.default.addObserver(forName: .progressChangedExternally, object: nil, queue: .main) { [weak self] _ in
            self?.objectWillChange.send()
        }
    }

    var lessonCount: Int { ids(lessonsRaw).count }
    var puzzleCount: Int { ids(puzzlesRaw).count }
}

extension View {
    func inlineTitle() -> some View {
        #if os(iOS)
        return self.navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }
}

func courseColor(_ name: String) -> Color {
    switch name {
    case "green": return .green
    case "orange": return .orange
    case "purple": return .purple
    case "blue": return .blue
    case "red": return .red
    case "teal": return .teal
    default: return .accentColor
    }
}
