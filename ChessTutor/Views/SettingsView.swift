import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var progress: ProgressStore
    @AppStorage(Lang.storageKey) private var lang = AppLang.az.rawValue
    @AppStorage("boardTheme") private var theme = 0
    @AppStorage("coachOn") private var coachOn = true
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                AccountSection()
                Section(tr("Language")) {
                    Picker(tr("Language"), selection: $lang) {
                        ForEach(AppLang.allCases) { Text($0.label).tag($0.rawValue) }
                    }.pickerStyle(.segmented)
                }
                Section(tr("Board theme")) {
                    Picker(tr("Board theme"), selection: $theme) {
                        ForEach(BoardTheme.allCases) { Text($0.title).tag($0.rawValue) }
                    }.pickerStyle(.segmented)
                    HStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { i in
                            Rectangle().fill(i % 2 == 0 ? (BoardTheme(rawValue: theme) ?? .classic).light : (BoardTheme(rawValue: theme) ?? .classic).dark)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }.clipShape(RoundedRectangle(cornerRadius: 6))
                }
                Section(tr("Play")) {
                    Toggle(tr("Show coach comments"), isOn: $coachOn)
                }
                Section {
                    Button(tr("Reset progress"), role: .destructive) { confirmReset = true }
                }
                Section {
                    Text(tr("Chess Tutor teaches openings, tactics, checkmates and endgames. Play against the engine and train tactics with Puzzle Rush."))
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(tr("Settings"))
            .confirmationDialog(tr("Erase all lessons, puzzles and openings progress?"), isPresented: $confirmReset, titleVisibility: .visible) {
                Button(tr("Reset progress"), role: .destructive) { progress.resetAll() }
            }
        }
    }
}
