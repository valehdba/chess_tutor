import SwiftUI

struct TimeControl: Identifiable, Hashable {
    let seconds: Int      // 0 = unlimited
    let increment: Int
    var id: String { "\(seconds)+\(increment)" }
    var label: String { seconds == 0 ? tr("Unlimited") : "\(seconds / 60) + \(increment)" }

    static let all: [TimeControl] = [
        TimeControl(seconds: 0, increment: 0), TimeControl(seconds: 180, increment: 0),
        TimeControl(seconds: 300, increment: 0), TimeControl(seconds: 600, increment: 0),
        TimeControl(seconds: 300, increment: 3)
    ]
}

struct PlayView: View {
    @State private var started = false
    @State private var side: Side = .white
    @State private var level: Engine.Level = .beginner
    @State private var control = TimeControl.all[0]
    @State private var gameID = UUID()

    var body: some View {
        NavigationStack {
            if started {
                GameView(userSide: side, level: level, control: control, onExit: { started = false })
                    .id(gameID)
            } else {
                Form {
                    Section(tr("You play")) {
                        Picker(tr("Colour"), selection: $side) {
                            Text(tr("White")).tag(Side.white); Text(tr("Black")).tag(Side.black)
                        }.pickerStyle(.segmented)
                    }
                    Section(tr("Opponent")) {
                        Picker(tr("Level"), selection: $level) {
                            ForEach(Engine.Level.allCases) { Text($0.title).tag($0) }
                        }.pickerStyle(.segmented)
                        Text(level.blurb).font(.footnote).foregroundStyle(.secondary)
                    }
                    Section(tr("Time control")) {
                        Picker(tr("Time control"), selection: $control) {
                            ForEach(TimeControl.all) { Text($0.label).tag($0) }
                        }.pickerStyle(.segmented)
                        Text(tr("Minutes + increment per move (seconds)")).font(.footnote).foregroundStyle(.secondary)
                    }
                    Section {
                        Label(tr("A coach comments on every move you make: opening principles, tactics, and mistakes."), systemImage: "graduationcap")
                            .font(.footnote)
                        Button(tr("Start game")) { gameID = UUID(); started = true }.buttonStyle(.borderedProminent)
                    }
                }
                .navigationTitle(tr("Play & Learn"))
            }
        }
    }
}

struct GameView: View {
    let userSide: Side
    let level: Engine.Level
    let control: TimeControl
    let onExit: () -> Void

    @AppStorage("coachOn") private var coachOn = true
    @StateObject private var model = BoardModel()
    @State private var history: [(Position, Move)] = []
    @State private var coaching: Coaching?
    @State private var thinking = false
    @State private var result: String?
    @State private var sans: [String] = []
    @State private var clocks: [Double] = [0, 0]
    @State private var confirmResign = false
    private let ticker = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                playerBar(side: userSide.opposite, name: tr("Engine") + " · " + level.title)
                BoardView(model: model, flipped: userSide == .black, highlights: [], arrows: [])
                playerBar(side: userSide, name: tr("You"))
                Text(statusText).font(.subheadline.bold()).frame(maxWidth: .infinity, alignment: .leading)
                if coachOn { coachCard }
                if let r = result { resultCard(r) }
                HStack {
                    Button { hint() } label: { Label(tr("Hint"), systemImage: "lightbulb") }
                    Button { undo() } label: { Label(tr("Undo"), systemImage: "arrow.uturn.backward") }
                        .disabled(history.isEmpty || thinking || control.seconds > 0 || result != nil)
                    Button(role: .destructive) { confirmResign = true } label: { Label(tr("Resign"), systemImage: "flag.fill") }
                        .disabled(result != nil)
                }.buttonStyle(.bordered)
                if !sans.isEmpty {
                    Text(movesText).font(.caption.monospaced()).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }.padding()
        }
        .navigationTitle(level.title).inlineTitle()
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(tr("Quit")) { onExit() } } }
        .confirmationDialog(tr("Resign this game?"), isPresented: $confirmResign, titleVisibility: .visible) {
            Button(tr("Resign"), role: .destructive) { finish(tr("You resigned")) }
        }
        .onAppear { start() }
        .onReceive(ticker) { _ in tick() }
    }

    // MARK: Subviews

    private func playerBar(side: Side, name: String) -> some View {
        HStack {
            Circle().fill(side == .white ? Color.white : Color.black).overlay(Circle().stroke(.secondary)).frame(width: 14, height: 14)
            Text(name).font(.subheadline.bold())
            capturedRow(by: side)
            let diff = materialDiff(for: side)
            if diff > 0 { Text("+\(diff)").font(.caption.bold()).foregroundStyle(.secondary) }
            Spacer()
            if control.seconds > 0 {
                Text(clockText(clocks[side.rawValue])).font(.title3.monospacedDigit().bold())
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(model.position.turn == side && result == nil ? Color.accentColor.opacity(0.25) : Color.gray.opacity(0.15),
                                in: RoundedRectangle(cornerRadius: 8))
                    .foregroundColor(clocks[side.rawValue] < 20 ? .red : .primary)
            }
        }
    }

    private var coachCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(tr("Coach"), systemImage: "graduationcap.fill").font(.caption.bold()).foregroundStyle(.secondary)
            if let c = coaching {
                Text(c.headline).font(.headline).foregroundColor(color(c.grade))
                Text(c.detail).font(.callout)
            } else {
                Text(tr("Make a move. Remember: control the centre, develop your knights and bishops, castle early.")).font(.callout)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func resultCard(_ r: String) -> some View {
        VStack(spacing: 8) {
            Text(r).font(.title3.bold()).multilineTextAlignment(.center)
            HStack {
                Button(tr("Rematch")) { start() }.buttonStyle(.borderedProminent)
                Button(tr("Quit")) { onExit() }.buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity).padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: Text helpers

    private var statusText: String {
        if result != nil { return "" }
        if thinking && model.position.turn != userSide { return tr("Opponent is thinking…") }
        return model.position.turn == userSide ? tr("Your move") + (model.position.inCheck ? " — " + tr("check!") : "") : tr("Opponent is thinking…")
    }

    private var movesText: String {
        var out = ""
        for (i, s) in sans.enumerated() { out += (i % 2 == 0 ? "\(i / 2 + 1). " : "") + s + " " }
        return out
    }

    private func clockText(_ t: Double) -> String {
        let s = max(Int(t.rounded(.up)), 0)
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private func color(_ g: Coaching.Grade) -> Color {
        switch g { case .brilliant: return .green; case .good: return .teal; case .inaccuracy: return .yellow; case .mistake: return .orange; case .blunder: return .red }
    }

    // MARK: Captured pieces

    private static let full: [Kind: Int] = [.pawn: 8, .knight: 2, .bishop: 2, .rook: 2, .queen: 1]

    /// Pieces of the opponent that `side` has captured, most valuable first.
    private func capturedKinds(by side: Side) -> [Kind] {
        var out: [Kind] = []
        for k in [Kind.queen, .rook, .bishop, .knight, .pawn] {
            let present = model.position.board.compactMap { $0 }.filter { $0.side == side.opposite && $0.kind == k }.count
            out += Array(repeating: k, count: max((Self.full[k] ?? 0) - present, 0))
        }
        return out
    }

    private func capturedRow(by side: Side) -> some View {
        HStack(spacing: -9) {
            ForEach(Array(capturedKinds(by: side).enumerated()), id: \.offset) { _, k in
                PieceView(piece: Piece(kind: k, side: side.opposite), size: 26)
            }
        }
        .frame(height: 26)
    }

    private func materialDiff(for side: Side) -> Int {
        func total(_ s: Side) -> Int { model.position.board.compactMap { $0 }.filter { $0.side == s && $0.kind != .king }.reduce(0) { $0 + $1.kind.value } }
        return (total(side) - total(side.opposite)) / 100
    }

    // MARK: Game flow

    private func start() {
        history = []; sans = []; coaching = nil; result = nil; thinking = false
        clocks = [Double(control.seconds), Double(control.seconds)]
        model.reset(fen: Position.startFEN, interactive: true, userSide: userSide)
        model.onUserMove = { move in userMoved(move) }
        if userSide == .black { engineMove() }
    }

    private func tick() {
        guard result == nil, control.seconds > 0, history.count >= 2 else { return }
        let side = model.position.turn
        clocks[side.rawValue] -= 0.1
        if clocks[side.rawValue] <= 0 {
            clocks[side.rawValue] = 0
            finish(side == userSide ? tr("You ran out of time") : tr("Opponent ran out of time"))
        }
    }

    private func finish(_ text: String) {
        result = text
        model.interactive = false
        thinking = false
        Haptics.success()
    }

    private func addIncrement(_ side: Side) {
        if control.seconds > 0 { clocks[side.rawValue] += Double(control.increment) }
    }

    private func userMoved(_ move: Move) {
        guard result == nil, !thinking else { return }
        let before = model.position
        sans.append(before.san(move))
        history.append((before, move))
        model.apply(move)
        addIncrement(userSide)
        if checkEnd() {
            if coachOn { coaching = Coach.review(before: before, move: move) }
            return
        }
        thinking = true
        let wantReview = coachOn
        Task {
            if wantReview {
                let review = await Task.detached(priority: .userInitiated) { Coach.review(before: before, move: move) }.value
                coaching = review
                if review.grade.isBad { Haptics.error() }
            }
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
            guard result == nil, let move, model.position == pos else { return }
            sans.append(pos.san(move))
            history.append((pos, move))
            model.apply(move)
            addIncrement(userSide.opposite)
            _ = checkEnd()
        }
    }

    @discardableResult
    private func checkEnd() -> Bool {
        let p = model.position
        if p.isCheckmate {
            finish(p.turn == userSide ? tr("Checkmate — you lost") : tr("Checkmate — you won! 🎉"))
        } else if p.isStalemate { finish(tr("Draw by stalemate"))
        } else if p.isInsufficientMaterial { finish(tr("Draw — insufficient material"))
        } else if p.halfmove >= 100 { finish(tr("Draw — 50-move rule")) }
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
        while let last = history.popLast() {
            sans.removeLast()
            model.reset(fen: last.0.fen, interactive: true, userSide: userSide)
            if last.0.turn == userSide { break }
        }
        result = nil; coaching = nil
        model.onUserMove = { move in userMoved(move) }
    }
}
