import SwiftUI

struct PuzzlesView: View {
    @EnvironmentObject var progress: ProgressStore
    @AppStorage("rushBest") private var best = 0

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink(value: "rush") {
                        HStack(spacing: 14) {
                            Image(systemName: "bolt.fill").font(.title2).foregroundColor(.white)
                                .frame(width: 46, height: 46)
                                .background(Color.orange.gradient, in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(tr("Puzzle Rush")).font(.headline)
                                Text(tr("3-minute sprint: solve as many as you can. 3 mistakes and it's over.")).font(.footnote).foregroundStyle(.secondary)
                                Text(trf("Best: %d", best)).font(.caption.bold()).foregroundColor(.orange)
                            }
                        }.padding(.vertical, 4)
                    }
                }
                Section(tr("All puzzles")) {
                    ForEach(PuzzleBank.all) { pz in
                        NavigationLink(value: pz.id) {
                            HStack {
                                Image(systemName: progress.isPuzzleSolved(pz.id) ? "checkmark.circle.fill" : "puzzlepiece.extension")
                                    .foregroundColor(progress.isPuzzleSolved(pz.id) ? .green : .accentColor)
                                VStack(alignment: .leading) {
                                    Text(pz.title).font(.headline)
                                    Text("\(pz.theme) · \(pz.goal)").font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(tr("Puzzles"))
            .navigationDestination(for: String.self) { id in
                if id == "rush" { RushView() }
                else if let idx = PuzzleBank.all.firstIndex(where: { $0.id == id }) { PuzzleView(index: idx) }
            }
        }
    }
}

struct PuzzleView: View {
    @State var index: Int
    @EnvironmentObject var progress: ProgressStore
    @StateObject private var model = BoardModel()
    @State private var session = PuzzleSession(PuzzleBank.all[0])
    @State private var message = ""
    @State private var solved = false
    @State private var showHint = false

    private var puzzle: Puzzle { PuzzleBank.all[index] }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(puzzle.goal).font(.headline)
                BoardView(model: model, flipped: puzzle.side == .black, highlights: [], arrows: [])
                VStack(alignment: .leading, spacing: 8) {
                    if showHint && !solved { Label(puzzle.hint, systemImage: "lightbulb.fill").foregroundColor(.orange) }
                    if !message.isEmpty {
                        Text(message).font(.body.bold()).foregroundColor(solved ? .green : .primary)
                    }
                    if solved { Text(puzzle.explanation) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                HStack {
                    Button(tr("Hint")) { showHint = true }.disabled(solved)
                    Button(tr("Restart")) { load() }
                    Spacer()
                    if index + 1 < PuzzleBank.all.count {
                        Button(tr("Next puzzle")) { index += 1; load() }.buttonStyle(.borderedProminent).disabled(!solved)
                    }
                }.buttonStyle(.bordered)
            }.padding()
        }
        .navigationTitle(puzzle.title).inlineTitle()
        .onAppear { load() }
    }

    private func load() {
        session = PuzzleSession(puzzle)
        message = ""; solved = false; showHint = false
        model.reset(fen: puzzle.fen, interactive: true, userSide: puzzle.side)
        model.onUserMove = { move in attempt(move) }
    }

    private func attempt(_ move: Move) {
        let before = model.position
        switch session.attempt(move, from: before) {
        case .wrong:
            message = tr("That's not it. Take another look — or use the hint.")
            Haptics.error()
        case .solved:
            model.apply(move)
            solved = true; message = tr("Solved!")
            model.interactive = false
            progress.solvePuzzle(puzzle.id); Haptics.success()
        case .continues(let reply):
            model.apply(move)
            message = tr("Good — keep going.")
            model.interactive = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if let reply { model.apply(reply) }
                model.interactive = true
            }
        }
    }
}

// MARK: - Puzzle Rush

struct RushView: View {
    enum Phase { case ready, running, over }

    @EnvironmentObject var progress: ProgressStore
    @AppStorage("rushBest") private var best = 0
    @StateObject private var model = BoardModel()
    @State private var phase: Phase = .ready
    @State private var order: [Puzzle] = []
    @State private var index = 0
    @State private var session = PuzzleSession(PuzzleBank.all[0])
    @State private var score = 0
    @State private var strikes = 0
    @State private var timeLeft = 180
    @State private var flash: String?
    @State private var newRecord = false
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    Label(timeString, systemImage: "timer").font(.title3.monospacedDigit().bold())
                        .foregroundColor(timeLeft <= 15 && phase == .running ? .red : .primary)
                    Spacer()
                    Text(trf("Score: %d", score)).font(.title3.bold())
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: i < strikes ? "xmark.circle.fill" : "circle").foregroundColor(i < strikes ? .red : .secondary)
                        }
                    }
                }
                if phase != .ready { Text(currentGoal).font(.subheadline.bold()) }
                BoardView(model: model, flipped: currentSide == .black, highlights: [], arrows: [])
                    .opacity(phase == .over ? 0.45 : 1)
                    .overlay { if let f = flash { Text(f).font(.system(size: 54)).transition(.scale) } }
                if phase == .ready {
                    VStack(spacing: 8) {
                        Text(tr("3-minute sprint: solve as many as you can. 3 mistakes and it's over.")).multilineTextAlignment(.center)
                        Button(tr("Start")) { start() }.buttonStyle(.borderedProminent).controlSize(.large)
                    }
                } else if phase == .over {
                    VStack(spacing: 8) {
                        Text(timeLeft <= 0 ? tr("Time's up!") : tr("Game over")).font(.title2.bold())
                        Text(trf("Score: %d", score)).font(.title3)
                        if newRecord { Label(tr("New record!"), systemImage: "trophy.fill").foregroundColor(.orange) }
                        else { Text(trf("Best: %d", best)).foregroundStyle(.secondary) }
                        Button(tr("Play again")) { start() }.buttonStyle(.borderedProminent)
                    }
                }
            }.padding()
        }
        .navigationTitle(tr("Puzzle Rush")).inlineTitle()
        .onAppear { model.reset(fen: Position.startFEN, interactive: false) }
        .onReceive(ticker) { _ in tick() }
    }

    private var timeString: String { String(format: "%d:%02d", max(timeLeft, 0) / 60, max(timeLeft, 0) % 60) }
    private var current: Puzzle? { order.indices.contains(index) ? order[index] : nil }
    private var currentSide: Side { current?.side ?? .white }
    private var currentGoal: String { current?.goal ?? "" }

    private func start() {
        order = PuzzleBank.all.shuffled()
        index = 0; score = 0; strikes = 0; timeLeft = 180; newRecord = false; flash = nil
        phase = .running
        loadCurrent()
    }

    private func loadCurrent() {
        guard let p = current else { return }
        session = PuzzleSession(p)
        model.reset(fen: p.fen, interactive: true, userSide: p.side)
        model.onUserMove = { move in attempt(move) }
    }

    private func nextPuzzle() {
        index += 1
        if index >= order.count { order.shuffle(); index = 0 }
        loadCurrent()
    }

    private func tick() {
        guard phase == .running else { return }
        timeLeft -= 1
        if timeLeft <= 0 { finish() }
    }

    private func finish() {
        phase = .over
        model.interactive = false
        if score > best { best = score; newRecord = true }
        Haptics.success()
    }

    private func show(_ symbol: String) {
        flash = symbol
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { flash = nil }
    }

    private func attempt(_ move: Move) {
        guard phase == .running else { return }
        let before = model.position
        switch session.attempt(move, from: before) {
        case .wrong:
            strikes += 1
            model.interactive = false
            show("✗"); Haptics.error()
            if strikes >= 3 { finish(); return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { if phase == .running { nextPuzzle() } }
        case .solved:
            model.apply(move)
            score += 1
            model.interactive = false
            show("✓"); Haptics.success()
            if let p = current { progress.solvePuzzle(p.id) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { if phase == .running { nextPuzzle() } }
        case .continues(let reply):
            model.apply(move)
            model.interactive = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                guard phase == .running else { return }
                if let reply { model.apply(reply) }
                model.interactive = true
            }
        }
    }
}
