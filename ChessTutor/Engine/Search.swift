import Foundation

/// A small alpha-beta engine: material + positional terms, capture quiescence.
enum Engine {
    static let mateScore = 30_000

    // MARK: Evaluation (from the side to move's point of view)

    static func evaluate(_ p: Position) -> Int {
        var score = 0
        var nonPawn = 0
        var bishops = [0, 0]
        for sq in 0..<64 {
            if let pc = p.board[sq], pc.kind != .pawn && pc.kind != .king { nonPawn += pc.kind.value }
        }
        let endgame = nonPawn < 2600
        for sq in 0..<64 {
            guard let pc = p.board[sq] else { continue }
            let f = sq % 8
            let r = pc.side == .white ? sq / 8 : 7 - sq / 8   // rank from own side
            let centre = 3.5 - max(abs(Double(f) - 3.5), abs(Double(sq / 8) - 3.5)) // 0...3
            var v = pc.kind == .king ? 0 : pc.kind.value
            switch pc.kind {
            case .pawn:
                v += r * 6
                if f == 3 || f == 4 { v += r >= 3 ? 14 : 6 }
                if r == 6 { v += 30 }
            case .knight: v += Int(centre * 9) - (r == 0 ? 12 : 0)
            case .bishop:
                v += Int(centre * 5) - (r == 0 ? 8 : 0)
                bishops[pc.side.rawValue] += 1
            case .rook: if r == 6 { v += 20 }
            case .queen: v += Int(centre * 2)
            case .king:
                if endgame { v += Int(centre * 10) }
                else if r == 0 && (f <= 2 || f >= 6) { v += 25 }
                else if r > 0 { v -= 15 * r }
            }
            score += pc.side == p.turn ? v : -v
        }
        if bishops[p.turn.rawValue] >= 2 { score += 30 }
        if bishops[p.turn.opposite.rawValue] >= 2 { score -= 30 }
        return score
    }

    // MARK: Search

    private static func orderKey(_ p: Position, _ m: Move) -> Int {
        var k = 0
        if let victim = p.board[m.to] { k += victim.kind.value * 10 - (p.board[m.from]?.kind.value ?? 0) / 10 }
        else if p.isCapture(m) { k += 900 }
        if let promo = m.promotion { k += promo.value }
        return k
    }

    private static func sorted(_ p: Position, _ kids: [(move: Move, position: Position)]) -> [(move: Move, position: Position)] {
        kids.map { ($0, orderKey(p, $0.move)) }.sorted { $0.1 > $1.1 }.map { $0.0 }
    }

    private static func negamax(_ p: Position, depth: Int, alpha: Int, beta: Int, ply: Int) -> Int {
        if p.halfmove >= 100 || p.isInsufficientMaterial { return 0 }
        if depth == 0 { return quiesce(p, alpha: alpha, beta: beta, qd: 0) }
        let kids = sorted(p, p.legalChildren())
        if kids.isEmpty { return p.inCheck ? -mateScore + ply : 0 }
        var alpha = alpha
        for kid in kids {
            let s = -negamax(kid.position, depth: depth - 1, alpha: -beta, beta: -alpha, ply: ply + 1)
            if s >= beta { return beta }
            if s > alpha { alpha = s }
        }
        return alpha
    }

    private static func quiesce(_ p: Position, alpha: Int, beta: Int, qd: Int) -> Int {
        let stand = evaluate(p)
        if qd >= 4 || stand >= beta { return stand >= beta ? beta : stand }
        var alpha = max(alpha, stand)
        let caps = sorted(p, p.legalChildren().filter { p.isCapture($0.move) || $0.move.promotion != nil })
        for kid in caps {
            let s = -quiesce(kid.position, alpha: -beta, beta: -alpha, qd: qd + 1)
            if s >= beta { return beta }
            if s > alpha { alpha = s }
        }
        return alpha
    }

    /// Score of every legal move (centipawns, from the mover's point of view).
    static func rootScores(_ p: Position, depth: Int) -> [(move: Move, score: Int)] {
        sorted(p, p.legalChildren()).map { kid in
            let s: Int
            if kid.position.legalChildren().isEmpty { s = kid.position.inCheck ? mateScore : 0 }
            else { s = -negamax(kid.position, depth: max(depth - 1, 0), alpha: -mateScore - 1, beta: mateScore + 1, ply: 1) }
            return (kid.move, s)
        }
    }

    static func bestMove(_ p: Position, depth: Int) -> Move? {
        rootScores(p, depth: depth).max { $0.score < $1.score }?.move
    }

    // MARK: Difficulty levels for the Play tab

    enum Level: String, CaseIterable, Identifiable {
        case beginner = "Beginner", club = "Club player", strong = "Strong"
        var id: String { rawValue }
        var title: String { tr(rawValue) }
        var depth: Int { switch self { case .beginner: return 2; case .club: return 2; case .strong: return 3 } }
        var noise: Int { switch self { case .beginner: return 160; case .club: return 35; case .strong: return 0 } }
        var blurb: String {
            switch self {
            case .beginner: return tr("Makes frequent mistakes. Great for practising your opening.")
            case .club: return tr("Plays solid chess but misses deeper tactics.")
            case .strong: return tr("Sees tactics three plies deep. Be careful!")
            }
        }
    }

    static func choose(_ p: Position, level: Level) -> Move? {
        let scored = rootScores(p, depth: level.depth)
        guard !scored.isEmpty else { return nil }
        if level.noise == 0 { return scored.max { $0.score < $1.score }?.move }
        return scored.max { a, b in
            a.score + Int.random(in: -level.noise...level.noise) < b.score + Int.random(in: -level.noise...level.noise)
        }?.move
    }

    // MARK: Forced mate search (used by mate puzzles)

    static func canMate(_ p: Position, in n: Int) -> Bool {
        for kid in p.legalChildren() {
            let replies = kid.position.legalChildren()
            if replies.isEmpty { if kid.position.inCheck { return true }; continue }
            if n > 1 && replies.allSatisfy({ canMate($0.position, in: n - 1) }) { return true }
        }
        return false
    }

    /// Moves after which `p`'s side to move has a forced mate in `n` (counting this move).
    static func matingMoves(_ p: Position, in n: Int) -> [Move] {
        p.legalChildren().filter { kid in
            let replies = kid.position.legalChildren()
            if replies.isEmpty { return kid.position.inCheck }
            return n > 1 && replies.allSatisfy { canMate($0.position, in: n - 1) }
        }.map { $0.move }
    }
}
