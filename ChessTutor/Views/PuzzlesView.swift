import SwiftUI

struct PuzzlesView: View {
    @EnvironmentObject var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List(PuzzleBank.all) { pz in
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
            .navigationTitle("Puzzles")
            .navigationDestination(for: String.self) { id in
                if let idx = PuzzleBank.all.firstIndex(where: { $0.id == id }) { PuzzleView(index: idx) }
            }
        }
    }
}

struct PuzzleView: View {
    @State var index: Int
    @EnvironmentObject var progress: ProgressStore
    @StateObject private var model = BoardModel()
    @State private var step = 0           // index into puzzle.solution (or mate move counter)
    @State private var message = ""
    @State private var state: State_ = .playing
    @State private var showHint = false

    enum State_ { case playing, solved }

    private var puzzle: Puzzle { PuzzleBank.all[index] }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(puzzle.goal).font(.headline)
                BoardView(model: model, flipped: puzzle.side == .black, highlights: [], arrows: [])
                VStack(alignment: .leading, spacing: 8) {
                    if showHint && state == .playing { Label(puzzle.hint, systemImage: "lightbulb.fill").foregroundColor(.orange) }
                    if !message.isEmpty {
                        Text(message).font(.body.bold()).foregroundColor(state == .solved ? .green : .primary)
                    }
                    if state == .solved { Text(puzzle.explanation) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                HStack {
                    Button("Hint") { showHint = true }.disabled(state == .solved)
                    Button("Restart") { load() }
                    Spacer()
                    if index + 1 < PuzzleBank.all.count {
                        Button("Next puzzle") { index += 1; load() }.buttonStyle(.borderedProminent).disabled(state != .solved)
                    }
                }.buttonStyle(.bordered)
            }.padding()
        }
        .navigationTitle(puzzle.title).inlineTitle()
        .onAppear { load() }
    }

    private func load() {
        step = 0; message = ""; state = .playing; showHint = false
        model.reset(fen: puzzle.fen, interactive: true, userSide: puzzle.side)
        model.onUserMove = { move in attempt(move) }
    }

    private func attempt(_ move: Move) {
        let before = model.position
        let after = before.making(move)
        if let n = puzzle.mateIn {
            let remaining = n - step
            let ok = after.isCheckmate || (remaining > 1 && after.legalChildren().allSatisfy { Engine.canMate($0.position, in: remaining - 1) } && !after.legalChildren().isEmpty)
            guard ok else { return wrong() }
            model.apply(move)
            if after.isCheckmate { return solved() }
            step += 1
            message = "Good — keep going."
            replyThen(after) { }
        } else {
            guard step < puzzle.solution.count, move.uci == puzzle.solution[step] else { return wrong() }
            model.apply(move)
            step += 1
            if step >= puzzle.solution.count { return solved() }
            message = "Correct — keep going."
            if let reply = model.position.legalMove(uci: puzzle.solution[step]) {
                step += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    model.apply(reply)
                    if step >= puzzle.solution.count { solved() }
                }
            }
        }
    }

    /// For mate puzzles: the opponent answers with the move that delays mate the longest.
    private func replyThen(_ pos: Position, _ done: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if let reply = pos.legalMoves().first { model.apply(reply) }
            done()
        }
    }

    private func wrong() {
        message = "That's not it. Take another look — or use the hint."
        Haptics.error()
    }

    private func solved() {
        state = .solved; message = "Solved!"
        model.interactive = false
        progress.solvePuzzle(puzzle.id); Haptics.success()
    }
}
