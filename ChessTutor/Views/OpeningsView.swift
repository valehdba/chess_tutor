import SwiftUI

struct OpeningsView: View {
    @EnvironmentObject var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(["White", "Black"], id: \.self) { title in
                    Section(tr("Playing \(title)")) {
                        ForEach(OpeningBook.all.filter { $0.side.name == title }) { o in
                            NavigationLink(value: o.id) {
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(o.name).font(.headline)
                                        if progress.isOpeningDone(o.id) { Image(systemName: "checkmark.seal.fill").foregroundColor(.green) }
                                        Spacer()
                                        Text(tr(o.level)).font(.caption).padding(.horizontal, 8).padding(.vertical, 2)
                                            .background(.quaternary, in: Capsule())
                                    }
                                    Text(o.summary).font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(tr("Openings"))
            .navigationDestination(for: String.self) { id in
                if let o = OpeningBook.all.first(where: { $0.id == id }) { OpeningDetailView(opening: o) }
            }
        }
    }
}

struct OpeningDetailView: View {
    let opening: Opening
    @EnvironmentObject var progress: ProgressStore
    @StateObject private var model = BoardModel()
    @State private var ply = 0                 // number of moves played on the board
    @State private var practice = false
    @State private var message = ""
    @State private var good = true

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Picker(tr("Mode"), selection: $practice) {
                    Text(tr("Watch")).tag(false); Text(tr("Practice")).tag(true)
                }.pickerStyle(.segmented)
                BoardView(model: model, flipped: opening.side == .black, highlights: [], arrows: [])
                VStack(alignment: .leading, spacing: 8) {
                    Text(currentTitle).font(.headline)
                    Text(message).foregroundColor(good ? .primary : .red)
                    if ply == 0 && !practice {
                        ForEach(opening.ideas, id: \.self) { Label($0, systemImage: "lightbulb") .font(.callout) }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                HStack {
                    Button { go(to: ply - 1) } label: { Image(systemName: "chevron.left") }.disabled(ply == 0)
                    Spacer()
                    Button(tr("Restart")) { go(to: 0) }
                    Spacer()
                    if practice {
                        Button(tr("Show move")) { showBookMove() }.disabled(ply >= opening.moves.count)
                    } else {
                        Button { go(to: ply + 1) } label: { Image(systemName: "chevron.right") }.disabled(ply >= opening.moves.count)
                    }
                }.buttonStyle(.bordered)
            }.padding()
        }
        .navigationTitle(opening.name).inlineTitle()
        .onAppear { go(to: 0) }
        .onChange(of: practice) { go(to: 0) }
    }

    private var currentTitle: String {
        if ply == 0 { return practice ? tr("Play the \(opening.side.name) moves") : tr("Starting position") }
        let pos = position(after: ply - 1)
        return "\(ply % 2 == 1 ? "\((ply + 1) / 2)." : "\(ply / 2)…") \(pos.san(pos.legalMove(uci: opening.moves[ply - 1].uci)!))"
    }

    private func position(after n: Int) -> Position {
        var p = Position()
        for i in 0..<n { if let m = p.legalMove(uci: opening.moves[i].uci) { p = p.making(m) } }
        return p
    }

    private func go(to target: Int) {
        let t = max(0, min(target, opening.moves.count))
        model.reset(fen: position(after: t).fen, interactive: practice && t < opening.moves.count, userSide: opening.side)
        if t > 0, let m = position(after: t - 1).legalMove(uci: opening.moves[t - 1].uci) { model.lastMove = m }
        ply = t; good = true
        message = t == 0 ? (practice ? trf("You are %@.", opening.side.title) + " " + (opening.side == .white ? tr("Make the first move.") : tr("White will start; reply with the book move.")) : opening.summary)
                          : opening.moves[t - 1].note
        model.onUserMove = { move in userMoved(move) }
        if practice { autoReplyIfNeeded() }
    }

    private func isUsersTurn(_ p: Int) -> Bool { (p % 2 == 0) == (opening.side == .white) }

    private func autoReplyIfNeeded() {
        guard practice, ply < opening.moves.count, !isUsersTurn(ply) else { finishIfDone(); return }
        let next = ply
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            guard practice, ply == next else { return }
            go(to: next + 1)
        }
    }

    private func finishIfDone() {
        if practice && ply >= opening.moves.count {
            message = tr("Line complete!") + " " + (opening.moves.last?.note ?? "")
            progress.completeOpening(opening.id); Haptics.success()
        }
    }

    private func userMoved(_ move: Move) {
        guard ply < opening.moves.count else { return }
        let book = opening.moves[ply]
        if move.uci == book.uci {
            go(to: ply + 1)
        } else {
            let pos = model.position
            let bookSAN = pos.legalMove(uci: book.uci).map { pos.san($0) } ?? book.uci
            good = false; Haptics.error()
            message = trf("Not the book move here. The main line is %@: %@", bookSAN, book.note)
        }
    }

    private func showBookMove() {
        guard ply < opening.moves.count, let m = model.position.legalMove(uci: opening.moves[ply].uci) else { return }
        model.hintMove = m
    }
}
