import Foundation

struct Puzzle: Identifiable {
    let id: String
    let title: String
    let theme: String
    let fen: String
    /// If set, any move sequence that forces mate in this many moves is accepted.
    let mateIn: Int?
    /// Otherwise: alternating user move / opponent reply, in UCI. Starts with the user's move.
    let solution: [String]
    let hint: String
    let explanation: String

    var side: Side { Position(fen: fen).turn }
    var goal: String {
        let who = side.title
        if let n = mateIn { return trf("%@ to play — checkmate in %d", who, n) }
        return trf("%@ to play — win material", who)
    }
}

enum PuzzleBank {
    static var all: [Puzzle] { Lang.current == .az ? azerbaijani : english }
    static let azerbaijani: [Puzzle] = english.map(Localizer.puzzle)

    static let english: [Puzzle] = [
        Puzzle(id: "p1", title: "Back-rank mate", theme: "Checkmate",
               fen: "6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", mateIn: 1, solution: [],
               hint: "The black king is trapped behind its own pawns. Which rook move gives check along the 8th rank?",
               explanation: "Ra8# — the pawns on f7, g7 and h7 take away the king's escape squares. Always give your king 'luft' (a pawn move like h3) so this never happens to you."),
        Puzzle(id: "p2", title: "Scholar's mate", theme: "Checkmate",
               fen: "r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4", mateIn: 1, solution: [],
               hint: "Queen and bishop both aim at the same weak pawn next to the king.",
               explanation: "Qxf7# — the f7 pawn is defended only by the king, and the bishop on c4 protects the queen. Beginners fall for this; now you can punish it (and avoid it)."),
        Puzzle(id: "p3", title: "Smothered mate", theme: "Checkmate",
               fen: "6rk/6pp/8/4N3/8/8/8/6K1 w - - 0 1", mateIn: 1, solution: [],
               hint: "The king is surrounded by its own pieces. Only a knight can jump in with check.",
               explanation: "Nf7# — the king is smothered by its own rook and pawns, and knights cannot be blocked."),
        Puzzle(id: "p4", title: "Queen and king", theme: "Checkmate",
               fen: "k7/8/1K6/8/8/8/8/7Q w - - 0 1", mateIn: 1, solution: [],
               hint: "Your king already covers a7, b7 and b8. Give check along the 8th rank.",
               explanation: "Qh8# — the king guards the escape squares, the queen gives check from a distance. King + queen mates work by combining both pieces."),
        Puzzle(id: "p5", title: "Capture with mate", theme: "Checkmate",
               fen: "3r2k1/5ppp/8/8/8/8/5PPP/3Q2K1 w - - 0 1", mateIn: 1, solution: [],
               hint: "The rook is the only thing guarding the back rank. What if you take it with check?",
               explanation: "Qxd8# — capturing the defender gives check, and the king has no flight squares. Always look at captures that come with check."),
        Puzzle(id: "p6", title: "The ladder", theme: "Checkmate",
               fen: "7k/8/8/8/8/8/1R6/R5K1 w - - 0 1", mateIn: 2, solution: [],
               hint: "Use one rook to cut off the 7th rank, then the other delivers mate on the 8th.",
               explanation: "1.Ra7 Kg8 2.Rb8#. Two rooks 'climb the ladder': one cuts off a rank, the other checks. Same idea works with queen + rook."),
        Puzzle(id: "p7", title: "Royal fork", theme: "Fork",
               fen: "r3k3/pp3ppp/8/3N4/8/8/PPP2PPP/4K3 w - - 0 1", mateIn: nil, solution: ["d5c7", "e8d8", "c7a8"],
               hint: "Which square lets your knight attack the king and the rook at once?",
               explanation: "Nc7+ forks the king and the a8 rook. The king must move, and you capture the rook with Nxa8. Knights fork because they attack in an L-shape that most pieces ignore."),
        Puzzle(id: "p8", title: "Pawn fork", theme: "Fork",
               fen: "4k3/pp3ppp/2n1n3/8/3P4/8/PP3PPP/4K3 w - - 0 1", mateIn: nil, solution: ["d4d5"],
               hint: "A pawn can attack two pieces at once — push it to where it hits both knights.",
               explanation: "d5! attacks both knights on c6 and e6. Neither can capture the pawn, so you win a piece. Pawn forks are easy to miss because the pawn is the 'smallest' piece."),
        Puzzle(id: "p9", title: "Bishop skewer", theme: "Skewer",
               fen: "2q5/pp4pp/4k3/8/8/8/PPP2P1P/4KB2 w - - 0 1", mateIn: nil, solution: ["f1h3", "e6e7", "h3c8"],
               hint: "Check the king along a diagonal — the queen is hiding behind it.",
               explanation: "Bh3+ attacks the king; when it steps aside, Bxc8 wins the queen. A skewer is a pin in reverse: the more valuable piece is in front."),
        Puzzle(id: "p10", title: "Discovered check", theme: "Discovered attack",
               fen: "4k3/pp1q1ppp/8/4N3/8/8/PPP2PPP/4R1K1 w - - 0 1", mateIn: nil, solution: ["e5d7"],
               hint: "Your rook on e1 is stuck behind your own knight. If the knight moves with a capture, the rook gives check.",
               explanation: "Nxd7+ captures the queen and uncovers check from the rook at the same time. Black has to deal with the check, so you win the queen for a knight."),
        Puzzle(id: "p11", title: "Arabian mate", theme: "Checkmate",
               fen: "7k/pp1R4/5N2/8/8/8/PP6/K7 w - - 0 1", mateIn: 1, solution: [],
               hint: "The knight on f6 already guards g8 and h7. Which square next to the king can the rook reach?",
               explanation: "Rh7#: the rook is protected by the knight, and the king has no squares left. This corner pattern is called the Arabian mate."),
        Puzzle(id: "p12", title: "The queen kiss", theme: "Checkmate",
               fen: "5rk1/pp6/5Q2/8/3B4/8/PP6/K7 w - - 0 1", mateIn: 1, solution: [],
               hint: "Put the queen right next to the king on a square your bishop protects.",
               explanation: "Qg7# — the queen is protected by the bishop on d4, so the king cannot capture her, and every flight square is covered."),
        Puzzle(id: "p13", title: "Promote with mate", theme: "Checkmate",
               fen: "6k1/3P1ppp/8/8/8/8/5PPP/6K1 w - - 0 1", mateIn: 1, solution: [],
               hint: "Your pawn is one step from the last rank. What does a new queen on d8 do to the back rank?",
               explanation: "d8=Q# (or d8=R#). The black king is boxed in by its own pawns, so the new piece gives checkmate. Promotion can be a tactic, not just a way to get a queen."),
        Puzzle(id: "p14", title: "Deflect the defender", theme: "Deflection",
               fen: "3r2k1/5ppp/8/8/8/4Q3/5PPP/4R1K1 w - - 0 1", mateIn: 2, solution: [],
               hint: "Only the rook on d8 guards the back rank. What if you force it to capture something on e8?",
               explanation: "1.Qe8+ Rxe8 2.Rxe8#. The queen sacrifice deflects the only defender and your rook finishes the job."),
        Puzzle(id: "p15", title: "Queen sacrifice, smothered mate", theme: "Checkmate",
               fen: "5r1k/pp4pp/8/3QN3/2B5/8/PP3PPP/6K1 w - - 0 1", mateIn: 2, solution: [],
               hint: "Sacrifice the queen on g8 — the bishop protects her — so the rook must capture and block its own king.",
               explanation: "1.Qg8+ Rxg8 2.Nf7#. A classic smothered mate: after the rook takes, the king is surrounded by its own pieces and the knight delivers mate."),
        Puzzle(id: "p16", title: "Queen fork", theme: "Fork",
               fen: "4k3/pp4pp/8/2b5/8/8/PPP2PPP/3QK3 w - - 0 1", mateIn: nil, solution: ["d1h5", "g7g6", "h5c5"],
               hint: "Check the king along the diagonal — and look at what else the queen sees along the 5th rank.",
               explanation: "Qh5+ forks the king and the undefended bishop on c5. Black must answer the check, then you take the bishop. Queen forks win loose pieces — check that your queen is safe first."),
        Puzzle(id: "p17", title: "Rook skewer", theme: "Skewer",
               fen: "3r4/8/8/3k4/8/8/8/R3K3 w - - 0 1", mateIn: nil, solution: ["a1d1", "d5c6", "d1d8"],
               hint: "Check the king along the d-file; the rook is hiding behind it.",
               explanation: "Rd1+ attacks the king and, when it steps away, Rxd8 wins the rook. The king (the more valuable piece) is in front, so it must move first."),
        Puzzle(id: "p18", title: "Pawn attacks the pinned knight", theme: "Pin",
               fen: "4k3/pp3ppp/2n5/1B6/3P4/8/PP3PPP/4K3 w - - 0 1", mateIn: nil, solution: ["d4d5"],
               hint: "The knight on c6 cannot move because of the pin. Attack it with something small.",
               explanation: "d5! The pinned knight can't escape the pawn: moving it would expose the king. You win a piece for a pawn. Attack pinned pieces with pawns.")
    ]
}
