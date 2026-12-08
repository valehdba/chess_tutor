import Foundation

/// Explains *why* a move was good or bad, in plain language.
struct Coaching: Equatable {
    enum Grade: String {
        case brilliant = "Excellent", good = "Good", inaccuracy = "Inaccuracy", mistake = "Mistake", blunder = "Blunder"
        var isBad: Bool { self == .inaccuracy || self == .mistake || self == .blunder }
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
        let mover = before.board[move.from]
        let betterSAN = best.map { before.san($0.move) }

        if after.isCheckmate {
            return Coaching(grade: .brilliant, headline: "Checkmate!", detail: "You delivered mate with \(before.san(move)). Well played.", betterMove: nil)
        }

        if loss >= 90, let reply = Engine.bestMove(after, depth: 2) {
            let replyPos = after.making(reply)
            let grade: Coaching.Grade = loss >= 300 ? .blunder : (loss >= 160 ? .mistake : .inaccuracy)
            var why: String
            if replyPos.isCheckmate {
                why = "It allows \(after.san(reply)) — checkmate."
            } else if let victim = after.board[reply.to], after.isCapture(reply), victim.kind.value >= 300 || loss >= 160 {
                let victimName = victim.kind.name
                let attacker = after.board[reply.from]?.kind.name ?? "piece"
                why = "Your \(victimName) can be taken by the opponent's \(attacker) (\(after.san(reply))), and you don't get enough in return."
            } else if mover?.kind == .king || before.inCheck == false && after.board[move.to].map({ _ in false }) ?? false {
                why = "It weakens your position — \(after.san(reply)) is a strong reply."
            } else {
                why = "The reply \(after.san(reply)) gives your opponent a clear advantage."
            }
            if let b = betterSAN { why += " \(b) was stronger." }
            return Coaching(grade: grade, headline: grade.rawValue, detail: why, betterMove: best?.move)
        }

        // The move is fine tactically — comment on opening principles.
        var detail = loss <= 20 ? "Solid. This is one of the best moves in the position." : "A reasonable move."
        var headline = loss <= 20 ? Coaching.Grade.brilliant : .good
        if let note = principleNote(before: before, move: move) {
            detail = note.text
            if note.warning { headline = .good; detail += " (Not a blunder, but keep it in mind.)" }
        } else if after.inCheck {
            detail = "Check! Always ask whether a forcing move leads somewhere before you play it."
        } else if before.isCapture(move), loss <= 20 {
            detail = "Good capture. You won material safely."
        }
        if loss > 40, let b = betterSAN, loss < 90 { detail += " The engine slightly prefers \(b)." }
        return Coaching(grade: headline, headline: headline.rawValue, detail: detail, betterMove: loss > 40 ? best?.move : nil)
    }

    private static func principleNote(before: Position, move: Move) -> (text: String, warning: Bool)? {
        guard before.fullmove <= 12, let piece = before.board[move.from] else { return nil }
        let side = before.turn
        let developed = undevelopedMinors(before, side: side)
        let file = move.to % 8
        let capture = before.isCapture(move)

        if piece.kind == .king, abs(move.to - move.from) == 2 {
            return ("Castling: your king is safer and your rook joins the game. Textbook.", false)
        }
        if piece.kind == .queen && developed >= 2 && !capture {
            return ("Bringing the queen out early lets your opponent attack it with tempo. Develop knights and bishops first.", true)
        }
        if piece.kind == .pawn && (move.from % 8 == 0 || move.from % 8 == 7) && before.fullmove <= 8 && !capture {
            return ("Edge-pawn moves rarely help in the opening. Fight for the centre and develop pieces instead.", true)
        }
        if (piece.kind == .knight || piece.kind == .bishop) && homeSquares.contains(move.from) {
            return ("Developing a minor piece — exactly what the opening is for. Next: control the centre and castle.", false)
        }
        if (piece.kind == .knight || piece.kind == .bishop) && !homeSquares.contains(move.from) && developed >= 1 && !capture {
            return ("You are moving a piece for the second time while other pieces are still at home. Develop everything first.", true)
        }
        if piece.kind == .pawn && (file == 3 || file == 4) && (move.to / 8 == 3 || move.to / 8 == 4) {
            return ("A central pawn. Controlling d4/e4/d5/e5 gives your pieces space and open lines.", false)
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
