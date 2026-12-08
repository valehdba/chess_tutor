import Foundation

/// Explains *why* a move was good or bad, in plain language.
struct Coaching: Equatable {
    enum Grade: String {
        case brilliant = "Excellent", good = "Good", inaccuracy = "Inaccuracy", mistake = "Mistake", blunder = "Blunder"
        var isBad: Bool { self == .inaccuracy || self == .mistake || self == .blunder }
        var title: String { tr(rawValue) }
    }
    var grade: Grade
    var headline: String
    var detail: String
    var betterMove: Move?
}

enum Coach {
    private static let homeSquares: Set<Int> = [1, 2, 5, 6, 57, 58, 61, 62] // b1 c1 f1 g1 b8 c8 f8 g8

    private static func pieceName(_ p: Position, _ sq: Int) -> String {
        guard let pc = p.board[sq] else { return "piece" }
        return pc.kind.name
    }

    static func review(before: Position, move: Move) -> Coaching {
        let scores = Engine.rootScores(before, depth: 2)
        let best = scores.max { $0.score < $1.score }
        let mine = scores.first { $0.move == move }?.score ?? 0
        let loss = (best?.score ?? mine) - mine
        let after = before.making(move)
        let betterSAN = best.map { before.san($0.move) }

        if after.isCheckmate {
            return Coaching(grade: .brilliant, headline: tr("Checkmate!"), detail: trf("You delivered mate with %@. Well played.", before.san(move)), betterMove: nil)
        }

        if loss >= 90, let reply = Engine.bestMove(after, depth: 2) {
            let replyPos = after.making(reply)
            let grade: Coaching.Grade = loss >= 300 ? .blunder : (loss >= 160 ? .mistake : .inaccuracy)
            var why: String
            if replyPos.isCheckmate {
                why = trf("It allows %@ — checkmate.", after.san(reply))
            } else if let victim = after.board[reply.to], after.isCapture(reply), victim.kind.value >= 300 || loss >= 160 {
                let attacker = after.board[reply.from]?.kind.localName ?? tr("piece")
                why = trf("Your %1$@ can be taken by the opponent's %2$@ (%3$@), and you don't get enough in return.",
                          victim.kind.localName, attacker, after.san(reply))
            } else {
                why = trf("The reply %@ gives your opponent a clear advantage.", after.san(reply))
            }
            if let b = betterSAN { why += " " + trf("%@ was stronger.", b) }
            return Coaching(grade: grade, headline: grade.title, detail: why, betterMove: best?.move)
        }

        // The move is fine tactically — comment on opening principles.
        var detail = loss <= 20 ? tr("Solid. This is one of the best moves in the position.") : tr("A reasonable move.")
        var headline = loss <= 20 ? Coaching.Grade.brilliant : .good
        if let note = principleNote(before: before, move: move) {
            detail = note.text
            if note.warning { headline = .good; detail += " " + tr("(Not a blunder, but keep it in mind.)") }
        } else if after.inCheck {
            detail = tr("Check! Always ask whether a forcing move leads somewhere before you play it.")
        } else if before.isCapture(move), loss <= 20 {
            detail = tr("Good capture. You won material safely.")
        }
        if loss > 40, let b = betterSAN, loss < 90 { detail += " " + trf("The engine slightly prefers %@.", b) }
        return Coaching(grade: headline, headline: headline.title, detail: detail, betterMove: loss > 40 ? best?.move : nil)
    }

    private static func principleNote(before: Position, move: Move) -> (text: String, warning: Bool)? {
        guard before.fullmove <= 12, let piece = before.board[move.from] else { return nil }
        let side = before.turn
        let developed = undevelopedMinors(before, side: side)
        let file = move.to % 8
        let capture = before.isCapture(move)

        if piece.kind == .king, abs(move.to - move.from) == 2 {
            return (tr("Castling: your king is safer and your rook joins the game. Textbook."), false)
        }
        if piece.kind == .queen && developed >= 2 && !capture {
            return (tr("Bringing the queen out early lets your opponent attack it with tempo. Develop knights and bishops first."), true)
        }
        if piece.kind == .pawn && (move.from % 8 == 0 || move.from % 8 == 7) && before.fullmove <= 8 && !capture {
            return (tr("Edge-pawn moves rarely help in the opening. Fight for the centre and develop pieces instead."), true)
        }
        if (piece.kind == .knight || piece.kind == .bishop) && homeSquares.contains(move.from) {
            return (tr("Developing a minor piece — exactly what the opening is for. Next: control the centre and castle."), false)
        }
        if (piece.kind == .knight || piece.kind == .bishop) && !homeSquares.contains(move.from) && developed >= 1 && !capture {
            return (tr("You are moving a piece for the second time while other pieces are still at home. Develop everything first."), true)
        }
        if piece.kind == .pawn && (file == 3 || file == 4) && (move.to / 8 == 3 || move.to / 8 == 4) {
            return (tr("A central pawn. Controlling d4/e4/d5/e5 gives your pieces space and open lines."), false)
        }
        return nil
    }

    private static func undevelopedMinors(_ p: Position, side: Side) -> Int {
        let homes: [Int] = side == .white ? [1, 2, 5, 6] : [57, 58, 61, 62]
        return homes.filter { sq in
            guard let pc = p.board[sq] else { return false }
            return pc.side == side && (pc.kind == .knight || pc.kind == .bishop)
        }.count
    }
}
