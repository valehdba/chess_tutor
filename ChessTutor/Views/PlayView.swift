import SwiftUI

struct PlayView: View {
    @State private var started = false
    @State private var side: Side = .white
    @State private var level: Engine.Level = .beginner

    var body: some View {
        NavigationStack {
            if started {
                GameView(userSide: side, level: level, onExit: { started = false })
            } else {
                Form {
                    Section("You play") {
                        Picker("Colour", selection: $side) {
                            Text("White").tag(Side.white); Text("Black").tag(Side.black)
                        }.pickerStyle(.segmented)
                    }
                    Section("Opponent") {
                        Picker("Level", selection: $level) {
                            ForEach(Engine.Level.allCases) { Text($0.rawValue).tag($0) }
                        }.pickerStyle(.segmented)
                        Text(level.blurb).font(.footnote).foregroundStyle(.secondary)
                    }
                    Section {
                        Label("A coach comments on every move you make: opening principles, tactics, and mistakes.", systemImage: "graduationcap")
                            .font(.footnote)
                        Button("Start game") { started = true }.buttonStyle(.borderedProminent)
                    }
                }
                .navigationTitle("Play & Learn")
            }
        }
    }
}

struct GameView: View {
    let userSide: Side
    let level: Engine.Level
    let onExit: () -> Void

    @StateObject private var model = BoardModel()
    @State private var history: [(Position, Move)] = []
    @State private var coaching: Coaching?
    @State private var thinking = false
    @State private var result: String?
    @State private var sans: [String] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack {
                    Text(statusText).font(.subheadline.bold())
                    if thinking { ProgressView().scaleEffect(0.8) }
                    Spacer()
                    Button("Quit", role: .destructive) { onExit() }
                }
                BoardView(model: model, flipped: userSide == .black, highlights: [], arrows: [])
                coachCard
                HStack {
                    Button { hint() } label: { Label("Hint", systemImage: "lightbulb") }
                    Button { undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
                        .disabled(history.count < 1 || thinking)
                }.buttonStyle(.bordered)
                if !sans.isEmpty {
                    Text(movesText).font(.caption.monospaced()).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }.padding()
        }
        .navigationTitle("vs \(level.rawValue)").inlineTitle()
        .onAppear { start() }
    }

    private var statusText: String {
        if let r = result { return r }
        return model.position.turn == userSide ? "Your move" + (model.position.inCheck ? " — check!" : "") : "Opponent is thinking…"
    }

    private var movesText: String {
        var out = ""
        for (i, s) in sans.enumerated() { out += (i % 2 == 0 ? "\(i / 2 + 1). " : "") + s + " " }
        return out
    }

    private var coachCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Coach", systemImage: "graduationcap.fill").font(.caption.bold()).foregroundStyle(.secondary)
            if let c = coaching {
                Text(c.headline).font(.headline).foregroundColor(color(c.grade))
                Text(c.detail).font(.callout)
            } else {
                Text("Make a move. Remember: control the centre, develop your knights and bishops, castle early.").font(.callout)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func color(_ g: Coaching.Grade) -> Color {
        switch g { case .brilliant: return .green; case .good: return .teal; case .inaccuracy: return .yellow; case .mistake: return .orange; case .blunder: return .red }
    }

    private func start() {
        history = []; sans = []; coaching = nil; result = nil
        model.reset(fen: Position.startFEN, interactive: true, userSide: userSide)
        model.onUserMove = { move in userMoved(move) }
        if userSide == .black { engineMove() }
    }

    private func userMoved(_ move: Move) {
        guard result == nil, !thinking else { return }
        let before = model.position
        sans.append(before.san(move))
        history.append((before, move))
        model.apply(move)
        if checkEnd() { coaching = Coach.review(before: before, move: move); return }
        thinking = true
        Task {
            let review = await Task.detached(priority: .userInitiated) { Coach.review(before: before, move: move) }.value
            coaching = review
            if review.grade.isBad { Haptics.error() }
            thinking = false
            engineMove()
        }
    }

    private func engineMove() {
        guard result == nil else { return }
        let pos = model.position
        let lvl = level
        thinking = true
        Task {
            let move = await Task.detached(priority: .userInitiated) { Engine.choose(pos, level: lvl) }.value
            try? await Task.sleep(nanoseconds: 300_000_000)
            thinking = false
            guard let move, model.position == pos else { return }
            sans.append(pos.san(move))
            history.append((pos, move))
            model.apply(move)
            _ = checkEnd()
        }
    }

    @discardableResult
    private func checkEnd() -> Bool {
        let p = model.position
        if p.isCheckmate {
            result = p.turn == userSide ? "Checkmate — you lost" : "Checkmate — you won! 🎉"
        } else if p.isStalemate { result = "Draw by stalemate"
        } else if p.isInsufficientMaterial { result = "Draw — insufficient material"
        } else if p.halfmove >= 100 { result = "Draw — 50-move rule" }
        if result != nil { model.interactive = false }
        return result != nil
    }

    private func hint() {
        guard result == nil, model.position.turn == userSide, !thinking else { return }
        let pos = model.position
        Task {
            let m = await Task.detached { Engine.bestMove(pos, depth: 3) }.value
            if model.position == pos { model.hintMove = m }
        }
    }

    private func undo() {
        guard !thinking else { return }
        // Roll back to the user's previous turn.
        while let last = history.popLast() {
            sans.removeLast()
            model.reset(fen: last.0.fen, interactive: true, userSide: userSide)
            if last.0.turn == userSide { break }
        }
        result = nil; coaching = nil
        model.onUserMove = { move in userMoved(move) }
    }
}
