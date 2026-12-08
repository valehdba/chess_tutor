import Foundation

// Additional lessons: a Basics course plus extra lessons appended to the existing courses.
extension CourseLibrary {

    // MARK: Basics

    static let basics = Course(
        id: "basics", title: "Chess Basics", blurb: "How the pieces move, special rules, check and checkmate.",
        icon: "graduationcap.fill", colorName: "teal",
        lessons: [
            Lesson(id: "b-pieces", title: "How the pieces move", subtitle: "Try every piece", steps: [
                LessonStep("Rook", "The rook moves any number of squares in a straight line: forwards, backwards or sideways. Move it to the top of the board.",
                           fen: "4k3/8/8/8/8/8/8/R3K3 w - - 0 1", highlights: ["a8"],
                           task: LessonTask(["a1a8"], hint: "Tap the rook on a1, then tap a8.", success: "Rooks love open files and ranks.")),
                LessonStep("Bishop", "The bishop moves diagonally any number of squares, so it always stays on one colour. Move it to h6.",
                           fen: "4k3/8/8/8/8/8/8/2B1K3 w - - 0 1", highlights: ["h6"],
                           task: LessonTask(["c1h6"], hint: "Follow the diagonal from c1 up to h6.", success: "Bishops are strongest on long, open diagonals.")),
                LessonStep("Knight", "The knight jumps in an L-shape (two squares one way, one square sideways) and can leap over other pieces. Move it to c3.",
                           fen: "4k3/8/8/8/8/8/8/1N2K3 w - - 0 1", highlights: ["c3", "a3", "d2"],
                           task: LessonTask(["b1c3", "b1a3", "b1d2"], hint: "From b1 the knight can reach a3, c3 or d2.", success: "Knights are best near the centre.")),
                LessonStep("Queen", "The queen combines the rook and the bishop: any distance in any straight or diagonal line. Move her to h5.",
                           fen: "4k3/8/8/8/8/8/8/3QK3 w - - 0 1", highlights: ["h5"],
                           task: LessonTask(["d1h5"], hint: "Go diagonally from d1 to h5.", success: "The most powerful piece — but don't bring her out too early!")),
                LessonStep("King", "The king moves one square in any direction. He can never move into check. Move him one square.",
                           fen: "4k3/8/8/8/8/8/8/4K3 w - - 0 1",
                           task: LessonTask(["e1d1", "e1f1", "e1d2", "e1e2", "e1f2"], hint: "Any adjacent square is fine.", success: "Your king is the piece you must protect at all costs.")),
                LessonStep("Pawn", "Pawns move forward one square, or two squares from their starting rank, and capture diagonally. Push this pawn.",
                           fen: "4k3/8/8/8/8/8/4P3/4K3 w - - 0 1", highlights: ["e3", "e4"],
                           task: LessonTask(["e2e4", "e2e3"], hint: "One or two squares straight ahead.", success: "Pawns are the soul of chess — they can't move backwards."))
            ]),
            Lesson(id: "b-special", title: "Special moves", subtitle: "Castling, en passant, promotion", steps: [
                LessonStep("Castling", "Once per game, move the king two squares towards a rook and the rook jumps over to the other side. Not allowed if either piece has moved, if you're in check, or if the king crosses an attacked square. Castle now.",
                           fen: FENx.italian, highlights: ["g1", "f1"],
                           task: LessonTask(["e1g1"], hint: "Move the king from e1 to g1.", success: "Castled kingside — safe king, active rook.")),
                LessonStep("En passant", "If an enemy pawn moves two squares and lands next to your pawn, you may capture it *as if it had moved only one square* — but only on the very next move. Black just played ...d5. Capture en passant!",
                           fen: "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1", highlights: ["d6"],
                           task: LessonTask(["e5d6"], hint: "Capture diagonally onto d6.", success: "Exactly. The d5 pawn disappears even though you landed on d6.")),
                LessonStep("Promotion", "A pawn that reaches the last rank must become a queen, rook, bishop or knight — almost always a queen. Promote it!",
                           fen: "8/4P1k1/8/8/8/8/8/4K3 w - - 0 1", highlights: ["e8"],
                           task: LessonTask(["e7e8q", "e7e8r", "e7e8b", "e7e8n"], hint: "Move the pawn to e8 and choose a piece.", success: "A new queen! This is why every pawn matters."))
            ]),
            Lesson(id: "b-mate", title: "Check, mate and stalemate", subtitle: "How a game ends", steps: [
                LessonStep("Check and checkmate", "When the king is attacked it is in check, and you must respond by moving the king, blocking, or capturing the attacker. If there is no legal way out it's checkmate and the game is over. If the side to move is NOT in check but has no legal move, it's stalemate — a draw. Here Black is stalemated: no check, no moves.",
                           fen: "7k/5Q2/6K1/8/8/8/8/8 b - - 0 1", highlights: ["g8", "g7", "h7"]),
                LessonStep("Fool's mate", "The fastest checkmate possible. White has weakened the king with f3 and g4. You are Black — deliver mate!",
                           fen: "rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq - 0 2",
                           task: LessonTask(["d8h4"], hint: "The queen can travel diagonally from d8 to h4.", success: "Qh4#! Moral: don't open the diagonal to your king with early pawn moves."), flip: true)
            ]),
            Lesson(id: "b-notation", title: "Reading chess notation", subtitle: "Nf3, exd5, O-O, #", steps: [
                LessonStep("Squares and pieces",
                           "Files are a–h (left to right), ranks are 1–8 (bottom to top from White's side). A move is the piece letter (K king, Q queen, R rook, B bishop, N knight; pawns have no letter) plus the destination: Nf3 means the knight goes to f3. 'x' means a capture (exd5: the e-pawn captures on d5), '+' means check, '#' checkmate, O-O is kingside castling and O-O-O queenside, and =Q means promotion.",
                           highlights: ["f3"], arrows: ["g1f3"]),
                LessonStep("Piece values",
                           "Pawn = 1, knight = 3, bishop = 3, rook = 5, queen = 9. The king has no value because losing it ends the game. Use these numbers before every capture or trade: give up less than you take.")
            ])
        ])

    // MARK: Extra lessons appended to existing courses

    static let extra: [String: [Lesson]] = [
        "opening": [
            Lesson(id: "op-black", title: "7. Playing as Black", subtitle: "Answer 1.e4 and 1.d4", steps: [
                LessonStep("Reply to 1.e4",
                           "As Black, fight for the centre immediately. Good replies to 1.e4 are 1...e5 (classical), 1...c5 (Sicilian), 1...e6 (French) and 1...c6 (Caro-Kann). Pick one!",
                           fen: "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1",
                           task: LessonTask(["e7e5", "c7c5", "e7e6", "c7c6"], hint: "Push a pawn two squares in the centre or on the c-file.",
                                            success: "Solid. All of these are respected replies."), flip: true),
                LessonStep("Reply to 1.d4",
                           "Against 1.d4, reply 1...d5 to claim the centre, or 1...Nf6 to control e4 and keep options open.",
                           fen: "rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1",
                           task: LessonTask(["d7d5", "g8f6"], hint: "Mirror the pawn with ...d5, or develop the knight to f6.",
                                            success: "Good. You are fighting for the centre from move one."), flip: true)
            ]),
            Lesson(id: "op-traps", title: "8. Spot the trap (Legal's mate)", subtitle: "Winning a game in 7 moves", steps: [
                LessonStep("The setup",
                           "Legal's trap works against players who pin your knight with ...Bg4 and then grab your queen. White has played 1.e4 e5 2.Nf3 d6 3.Bc4 Bg4 4.Nc3 g6. The queen looks attackable... but White has a surprise.",
                           fen: "rn1qkbnr/ppp2p1p/3p2p1/4p3/2B1P1b1/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 0 5", highlights: ["e5", "d1"]),
                LessonStep("5.Nxe5!",
                           "Sacrifice the queen! Take the pawn with the pinned knight. If Black grabs the queen with ...Bxd1, a beautiful mate follows.",
                           fen: "rn1qkbnr/ppp2p1p/3p2p1/4p3/2B1P1b1/2N2N2/PPPP1PPP/R1BQK2R w KQkq - 0 5",
                           task: LessonTask(["f3e5"], hint: "The f3 knight captures on e5.", success: "Nxe5! Now if ...Bxd1 comes, the Bishop on c4 strikes.")),
                LessonStep("6.Bxf7+",
                           "Black took the queen. The bishop now checks the king.",
                           fen: "rn1qkbnr/ppp2p1p/3p2p1/4N3/2B1P3/2N5/PPPP1PPP/R1BbK2R w KQkq - 0 6",
                           task: LessonTask(["c4f7"], hint: "Capture the f7 pawn with the bishop.", success: "Bxf7+ Ke7 — and now the last move…")),
                LessonStep("7.Nd5#",
                           "The black king on e7 is boxed in by its own pieces. A quiet knight move finishes it.",
                           fen: "rn1q1bnr/ppp1kB1p/3p2p1/4N3/4P3/2N5/PPPP1PPP/R1BbK2R w KQ - 1 7",
                           task: LessonTask(["c3d5"], hint: "The knight on c3 jumps to d5.", success: "Nd5#! Legal's mate. Lesson: never grab the queen without checking what it allows."))
            ])
        ],
        "tactics": [
            Lesson(id: "t-deflect", title: "Deflection & removing the defender", subtitle: "Make the guard leave", steps: [
                LessonStep("Who is guarding?",
                           "Black's only defender of the back rank is the rook on e8. If you can force it to leave or capture it, mate follows. Offer the queen!",
                           fen: "4r1k1/5ppp/8/8/3Q4/8/5PPP/3R2K1 w - - 0 1", highlights: ["e8", "d8"],
                           task: LessonTask(["d4d8"], hint: "Check on d8 — the rook must capture it.", success: "Qd8+! Black has to take: ...Rxd8.")),
                LessonStep("Finish it",
                           "The rook has left the 8th rank defence and is now on d8, but your rook can take it with mate.",
                           fen: "3r2k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 2", highlights: ["d8"],
                           task: LessonTask(["d1d8"], hint: "Rook takes on d8.", success: "Rxd8#! A deflection sacrifice."))
            ]),
            Lesson(id: "t-double", title: "Double check", subtitle: "Two checks at once", steps: [
                LessonStep("The most forcing move",
                           "A double check is a discovered check where the moved piece also gives check. Only the king can move, so blocking or capturing is impossible. Here the king has no squares: finish it with the knight.",
                           fen: "3qkb2/3p1p2/8/8/4N3/8/PPP2PPP/4R1K1 w - - 0 1", highlights: ["e1", "e8"],
                           task: LessonTask(["e4d6", "e4f6"], hint: "Move the knight so it checks e8 and uncovers the rook on e1.", success: "Nd6# (or Nf6#): double check and mate."))
            ]),
            Lesson(id: "t-promo", title: "Promotion tactics", subtitle: "Queen with check", steps: [
                LessonStep("Pawn on the seventh",
                           "A pawn one step from queening is a huge threat. Sometimes promoting also gives checkmate. The black king is stuck behind its pawns — promote with check!",
                           fen: "6k1/4Pppp/8/8/8/8/5PPP/6K1 w - - 0 1", highlights: ["e8"],
                           task: LessonTask(["e7e8q", "e7e8r"], hint: "Push the pawn to e8 and pick a queen or rook.", success: "e8=Q#! Always check whether a pawn can promote with tempo."))
            ])
        ],
        "mates": [
            Lesson(id: "m-arabian", title: "Arabian mate", subtitle: "Rook + knight in the corner", steps: [
                LessonStep("Knight protects the rook",
                           "In the corner a rook next to the king is protected by a knight. The knight on f6 covers g8 and h7, so Rh7 mates.",
                           fen: "7k/pp2R3/5N2/8/8/8/PP6/K7 w - - 0 1", highlights: ["h7", "g8", "g7"],
                           task: LessonTask(["e7h7"], hint: "Slide the rook along the 7th rank to h7.", success: "Rh7#! The knight protects the rook and takes away g8."))
            ]),
            Lesson(id: "m-kiss", title: "The queen kiss", subtitle: "Queen next to the king, protected", steps: [
                LessonStep("A protected queen",
                           "A queen next to the enemy king is checkmate if another piece protects her. The bishop on d4 aims at g7. Land the queen there.",
                           fen: "5rk1/pp6/7Q/8/3B4/8/PP6/K7 w - - 0 1", highlights: ["g7"], arrows: ["d4g7"],
                           task: LessonTask(["h6g7"], hint: "The queen steps diagonally to g7.", success: "Qg7#! The king can't take a protected queen."))
            ])
        ],
        "endgames": [
            Lesson(id: "e-kq", title: "King and queen vs king", subtitle: "Box the king in", steps: [
                LessonStep("The knight's-move rule",
                           "Place the queen a knight's move away from the enemy king: she takes away squares without giving stalemate. Then bring your own king closer and repeat. Here the black king is on e5. Find a queen move a knight's jump away.",
                           fen: "8/8/8/4k3/8/8/2Q5/K7 w - - 0 1", highlights: ["d3", "g6", "f3"],
                           task: LessonTask(["c2d3", "c2g6"], hint: "Qd3 or Qg6 are both a knight's move from e5.", success: "Perfect: the king is restricted. Now walk your king over."))
            ]),
            Lesson(id: "e-stale", title: "Avoid stalemate!", subtitle: "Winning, not drawing", steps: [
                LessonStep("Leave the king a move",
                           "When you are far ahead, the most common mistake is stalemating the opponent. Before you move, check: does the enemy king have a legal move or is it in check? Here 1.Qf7?? would be stalemate. Find the move that is mate instead.",
                           fen: "7k/8/4Q1K1/8/8/8/8/8 w - - 0 1", highlights: ["e8"],
                           task: LessonTask(["e6e8"], hint: "Give check along the 8th rank.", success: "Qe8#! Your king covers g7 and h7."))
            ])
        ],
        "strategy": [
            Lesson(id: "s-outpost", title: "Outposts", subtitle: "Strong squares for knights", steps: [
                LessonStep("The perfect square",
                           "An outpost is a square in the enemy half that no enemy pawn can attack and that your own pawn supports. A knight on an outpost is often stronger than a rook. The knight on e5 is supported by d4, and Black has no f- or d-pawns to attack it.",
                           fen: "r4rk1/pp4pp/8/3pN3/3P4/8/PP3PPP/R4RK1 w - - 0 1", highlights: ["e5"], arrows: ["e5g6"])
            ]),
            Lesson(id: "s-attack", title: "Attacking the king", subtitle: "When and how to attack", steps: [
                LessonStep("Attack with pieces, not just a queen",
                           "Launch an attack only when your pieces are developed and the enemy king is exposed. Bring more attackers than there are defenders, open lines near the king (with pawn breaks or sacrifices), and keep your own king safe. If an attack is not working, switch to a positional plan rather than throwing more pieces in.",
                           fen: FENx.middlegame)
            ]),
            Lesson(id: "s-review", title: "Learn from every game", subtitle: "The fastest way to improve", steps: [
                LessonStep("Post-game review",
                           "After each game, replay it and find the one or two moves where the evaluation turned. Ask: what did I miss — a check, a capture, a threat? Add the pattern to your list: back-rank, forks, hanging pieces. Then play puzzles of that theme. Improvement comes from fixing recurring mistakes, not from memorising more openings.")
            ])
        ]
    ]
}

private enum FENx {
    static let italian = "r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4"
    static let middlegame = "r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2PP1N2/PP3PPP/RNBQ1RK1 w - - 0 7"
}
