import Foundation

struct LessonTask {
    let accepted: [String]   // UCI moves that complete the task
    let hint: String
    let success: String
    static let defaultWrong = "Not quite — look at the hint and try again."
    var wrong: String = LessonTask.defaultWrong

    init(_ accepted: [String], hint: String, success: String, wrong: String? = nil) {
        self.accepted = accepted
        self.hint = hint
        self.success = success
        if let wrong { self.wrong = wrong }
    }
}

struct LessonStep: Identifiable {
    let id = UUID()
    let title: String
    let text: String
    let fen: String
    let highlights: [String]   // square names, e.g. "e4"
    let arrows: [String]       // "e2e4" style
    let task: LessonTask?
    let flip: Bool             // show the board from Black's side

    init(_ title: String, _ text: String, fen: String = Position.startFEN,
         highlights: [String] = [], arrows: [String] = [], task: LessonTask? = nil, flip: Bool = false) {
        self.title = title; self.text = text; self.fen = fen
        self.highlights = highlights; self.arrows = arrows; self.task = task; self.flip = flip
    }
}

struct Lesson: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let steps: [LessonStep]
}

struct Course: Identifiable {
    let id: String
    let title: String
    let blurb: String
    let icon: String        // SF Symbol
    let colorName: String   // resolved in the UI layer
    let lessons: [Lesson]
}

// Positions reused across lessons
private enum FEN {
    static let afterE4E5 = "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"
    static let afterNf3Nc6 = "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3"
    static let afterBc5 = "r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4"
    static let scholar = "r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4"
    static let middlegame = "r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2PP1N2/PP3PPP/RNBQ1RK1 w - - 0 7"
}

enum CourseLibrary {
    /// Courses in the current app language.
    static var all: [Course] { Lang.current == .az ? azerbaijani : english }

    static let azerbaijani: [Course] = english.map(Localizer.course)

    static let english: [Course] = ([basics, openingPrinciples, tactics, mates, endgames, strategy]).map { c in
        Course(id: c.id, title: c.title, blurb: c.blurb, icon: c.icon, colorName: c.colorName,
               lessons: c.lessons + (extra[c.id] ?? []))
    }

    // MARK: 1. Opening principles

    static let openingPrinciples = Course(
        id: "opening", title: "Opening Principles", blurb: "How to start every game correctly — the 6 rules that matter.",
        icon: "flag.checkered", colorName: "green",
        lessons: [
            Lesson(id: "op-centre", title: "1. Fight for the centre", subtitle: "d4, e4, d5, e5", steps: [
                LessonStep("The centre is power",
                           "The four central squares (d4, e4, d5, e5) are the most important on the board. A piece in the centre attacks up to 8 squares in the middle of the board; the same piece on the edge attacks only a few. Pawns there also take space away from your opponent.",
                           highlights: ["d4", "e4", "d5", "e5"]),
                LessonStep("Your turn: claim the centre",
                           "Play a central pawn two squares forward. 1.e4 and 1.d4 are the two most popular first moves in chess.",
                           task: LessonTask(["e2e4", "d2d4"], hint: "Tap the pawn in front of your king (e2) or queen (d2), then tap the square two ahead.",
                                            success: "Great start! That pawn opens lines for your queen and a bishop and fights for the centre."),
                           ),
                LessonStep("Why it works",
                           "After 1.e4 e5 both sides own a central pawn. Now your pieces have room to come out: the bishop f1 and queen d1 have open diagonals, and the knights can jump to f3/c3.",
                           fen: FEN.afterE4E5, highlights: ["e4", "e5"], arrows: ["f1c4", "d1h5"])
            ]),
            Lesson(id: "op-develop", title: "2. Develop knights, then bishops", subtitle: "Bring every piece into play", steps: [
                LessonStep("Pieces belong in the game",
                           "A piece on its starting square does nothing. Develop (move out) your knights and bishops early — knights first, because it's usually clear where they belong (f3/c3). Try to move each piece only once in the opening.",
                           fen: FEN.afterE4E5, highlights: ["b1", "g1", "c1", "f1"]),
                LessonStep("Develop with a threat",
                           "Develop a knight so that it also attacks something. Black's e5 pawn is currently undefended!",
                           fen: FEN.afterE4E5,
                           task: LessonTask(["g1f3", "b1c3"], hint: "Nf3 (g1 → f3) attacks the e5 pawn.",
                                            success: "Nf3! It develops a piece, controls the centre and attacks e5 — three jobs in one move.")),
                LessonStep("Now the bishop",
                           "Black defended with ...Nc6. Develop your bishop to a square where it eyes the opponent's position. Bishops love long diagonals.",
                           fen: FEN.afterNf3Nc6, arrows: ["f1c4"],
                           task: LessonTask(["f1c4", "f1b5"], hint: "Bc4 (Italian Game) or Bb5 (Ruy Lopez) are the classics.",
                                            success: "Excellent. Both squares aim at Black's king side/knight. Next up: castling!"))
            ]),
            Lesson(id: "op-castle", title: "3. Castle early", subtitle: "Safe king, active rook", steps: [
                LessonStep("Why castle?",
                           "Castling does two things in one move: it tucks your king behind pawns and brings a rook towards the centre. Rule of thumb: castle within the first 10 moves. You can't castle if you've moved your king or that rook, if you're in check, or if the king passes through an attacked square.",
                           fen: FEN.afterBc5, highlights: ["e1", "g1", "h1", "f1"]),
                LessonStep("Your turn: castle kingside",
                           "The squares between king and rook are empty. Move your king two squares towards the rook.",
                           fen: FEN.afterBc5, arrows: ["e1g1"],
                           task: LessonTask(["e1g1"], hint: "Tap the king on e1 and then tap g1.",
                                            success: "Castled! King safe, rook on f1 ready for action."))
            ]),
            Lesson(id: "op-queen", title: "4. Don't bring the queen out early", subtitle: "Learn to punish it", steps: [
                LessonStep("The early queen",
                           "The queen is your most valuable attacker, so enemy knights and bishops will chase her with tempo (gaining free development). White just played 2.Qh5, threatening ...  Qxe5+ and eyeing f7. Don't panic — develop with tempo!",
                           fen: "rnbqkbnr/pppp1ppp/8/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 2",
                           highlights: ["h5", "e5", "f7"], flip: true),
                LessonStep("Your turn as Black",
                           "Defend e5 *and* develop a piece. Which knight move does both?",
                           fen: "rnbqkbnr/pppp1ppp/8/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 2",
                           task: LessonTask(["b8c6", "g7g6", "d8e7"], hint: "Nc6 defends the e5 pawn and develops a piece.",
                                            success: "Right! You defended and developed. Now White's queen has to run, and every tempo you gain adds up.",
                                            wrong: "That doesn't solve the problem of the attacked e5 pawn. Try Nc6."),
                           flip: true)
            ]),
            Lesson(id: "op-twice", title: "5. Don't waste time", subtitle: "Tempo and pawn moves", steps: [
                LessonStep("Every move counts",
                           "In the opening, each move should develop a piece, fight for the centre, or prepare to castle. Avoid: moving the same piece twice, moving edge pawns (a/h), grabbing 'free' pawns with the queen, and making lots of pawn moves with no purpose.",
                           fen: FEN.afterNf3Nc6),
                LessonStep("Tempo = time",
                           "A 'tempo' is one move of time. If you spend three moves on a pointless idea, your opponent develops three pieces and attacks you before you're ready. Developing with a threat (like Nf3 hitting e5) *gains* a tempo because your opponent must respond.",
                           fen: FEN.afterNf3Nc6, arrows: ["f3e5"])
            ]),
            Lesson(id: "op-checklist", title: "6. The opening checklist", subtitle: "Use it every game", steps: [
                LessonStep("Memorise these six",
                           "1) Control the centre with pawns. 2) Develop knights, then bishops. 3) Castle early. 4) Don't move the queen out early. 5) Don't move the same piece twice. 6) Connect your rooks (all minor pieces + queen off the back rank).",
                           fen: FEN.afterBc5),
                LessonStep("Before every move, ask…",
                           "'What does my opponent threaten?' then 'What does this move do for my position?' If the answer to the second question is 'nothing', look for a better move.")
            ])
        ])

    // MARK: 2. Tactics

    static let tactics = Course(
        id: "tactics", title: "Tactics", blurb: "Forks, pins, skewers and discoveries — the tricks that win material.",
        icon: "bolt.fill", colorName: "orange",
        lessons: [
            Lesson(id: "t-fork", title: "The fork", subtitle: "Attack two things at once", steps: [
                LessonStep("What is a fork?",
                           "A fork is one piece attacking two (or more) enemy pieces at the same time. Your opponent can only save one. Knights are the champions of forks because their L-shaped jump can't be blocked and they attack in an unusual pattern.",
                           fen: "6k1/pp3ppp/2q5/3N4/8/8/PPP2PPP/6K1 w - - 0 1",
                           highlights: ["g8", "c6"], arrows: ["d5e7"]),
                LessonStep("Find the fork",
                           "Which knight move attacks both the king and the queen?",
                           fen: "6k1/pp3ppp/2q5/3N4/8/8/PPP2PPP/6K1 w - - 0 1",
                           task: LessonTask(["d5e7"], hint: "Check the king from e7 — then look at the queen on c6.",
                                            success: "Ne7+! The king has to move and the queen falls. That's a royal fork.")),
                LessonStep("Fork checklist",
                           "Before each move ask: 'Can one of my pieces attack two targets?' Look especially for knight jumps to squares next to the enemy king, pawn pushes that hit two pieces, and queen forks of a king and an undefended piece.")
            ]),
            Lesson(id: "t-pin", title: "The pin", subtitle: "Freeze a piece in place", steps: [
                LessonStep("Relative pins",
                           "A pin is an attack on a piece that cannot (or should not) move because a more valuable piece is behind it. If the piece behind is the king, it is an *absolute* pin: the pinned piece can't legally move. If it's the queen or another piece, it's a *relative* pin.",
                           fen: "rnbqkb1r/ppp2ppp/4pn2/3p4/2PP4/2N5/PP2PPPP/R1BQKBNR w KQkq - 2 4",
                           highlights: ["f6", "d8"], arrows: ["c1g5"]),
                LessonStep("Pin the knight",
                           "Place your bishop so that Black's f6 knight is pinned to the queen.",
                           fen: "rnbqkb1r/ppp2ppp/4pn2/3p4/2PP4/2N5/PP2PPPP/R1BQKBNR w KQkq - 2 4",
                           task: LessonTask(["c1g5"], hint: "The bishop on c1 can go to g5 along the diagonal.",
                                            success: "Bg5! The knight on f6 is pinned to the queen — if it moves, you take the queen.")),
                LessonStep("Absolute pin",
                           "Now an absolute pin. Pin the c6 knight to the king.",
                           fen: FEN.afterNf3Nc6,
                           task: LessonTask(["f1b5"], hint: "The bishop goes to b5, in line with the c6 knight and the e8 king.",
                                            success: "Bb5 — the Ruy Lopez! The knight is frozen because moving it would expose the king to check."))
            ]),
            Lesson(id: "t-skewer", title: "The skewer", subtitle: "A pin in reverse", steps: [
                LessonStep("Skewer",
                           "A skewer attacks a valuable piece that must move, exposing a less valuable (or equally valuable) piece behind it. Rooks, bishops and queens do the skewering because they move along lines.",
                           fen: "8/5k1q/8/8/8/8/1PP2PPP/R5K1 w - - 0 1", highlights: ["f7", "h7"], arrows: ["a1a7"]),
                LessonStep("Skewer the king and queen",
                           "Give a check that forces the king to move, then capture the queen.",
                           fen: "8/5k1q/8/8/8/8/1PP2PPP/R5K1 w - - 0 1",
                           task: LessonTask(["a1a7"], hint: "Ra7+ attacks the king along the 7th rank — the queen stands behind it.",
                                            success: "Ra7+! After the king moves, Rxh7 wins the queen."))
            ]),
            Lesson(id: "t-discovered", title: "Discovered attacks", subtitle: "Move one piece, reveal another", steps: [
                LessonStep("Two threats at once",
                           "A discovered attack happens when you move a piece and uncover an attack from a piece *behind* it. The moved piece can make its own threat, so your opponent faces two problems at once. A discovered check is especially powerful: the king must respond, so your moving piece is free to do damage.",
                           fen: "3qk3/pp3ppp/8/4N3/8/8/PPP2PPP/4R1K1 w - - 0 1", highlights: ["e1", "e5", "e8", "d8"]),
                LessonStep("Find the discovery",
                           "Move the knight so that it gives discovered check from the rook *and* attacks the queen.",
                           fen: "3qk3/pp3ppp/8/4N3/8/8/PPP2PPP/4R1K1 w - - 0 1",
                           task: LessonTask(["e5c6"], hint: "From c6 the knight attacks d8 — and the e-file opens for the rook.",
                                            success: "Nc6+! Check from the rook, attack on the queen. Black can't deal with both."))
            ]),
            Lesson(id: "t-hanging", title: "Blunder check", subtitle: "Stop giving away pieces", steps: [
                LessonStep("The #1 reason games are lost",
                           "Most games below master level are decided by a simple piece left hanging. Before *every* move, run this check: 1) What does my move leave undefended? 2) What does my opponent's last move threaten? 3) Can they capture something of mine for free?",
                           fen: FEN.middlegame),
                LessonStep("Checks, Captures, Threats",
                           "When you look for a move, scan in this order: all Checks, all Captures, all Threats — for you and for your opponent. This tiny habit finds almost every tactic and prevents most blunders.",
                           fen: FEN.middlegame)
            ])
        ])

    // MARK: 3. Checkmate patterns

    static let mates = Course(
        id: "mates", title: "Checkmate Patterns", blurb: "Finish the game: the mates you need to know.",
        icon: "crown.fill", colorName: "purple",
        lessons: [
            Lesson(id: "m-back", title: "Back-rank mate", subtitle: "The most common mate", steps: [
                LessonStep("The trapped king",
                           "When the king stays on the back rank behind its own pawns, a rook or queen check along that rank can be checkmate. You are Black. Deliver the blow!",
                           fen: "3r2k1/5ppp/8/8/8/8/5PPP/6K1 b - - 0 1", highlights: ["g1", "f2", "g2", "h2"],
                           task: LessonTask(["d8d1"], hint: "Slide the rook down the open d-file to d1.",
                                            success: "Rd1#! White's own pawns block the king. Remember to give your king luft (h3 or g3) in your games."),
                           flip: true)
            ]),
            Lesson(id: "m-scholar", title: "Scholar's mate", subtitle: "Spot it, stop it", steps: [
                LessonStep("The famous trap",
                           "The queen and bishop team up against f7 — the weakest square in Black's camp because only the king defends it. Finish it!",
                           fen: FEN.scholar, highlights: ["f7"], arrows: ["c4f7", "h5f7"],
                           task: LessonTask(["h5f7"], hint: "Take on f7 with the queen — the bishop protects her.",
                                            success: "Qxf7#! As Black, avoid this by developing ...Nc6 and ...g6 (or ...Nf6 only when f7 is covered)."))
            ]),
            Lesson(id: "m-ladder", title: "The ladder (two rooks)", subtitle: "Cut off ranks one by one", steps: [
                LessonStep("Cut the king off",
                           "Two rooks can mate a bare king by taking turns: one rook cuts off a rank, then the other checks on the next rank. Start by putting a rook on the 7th rank.",
                           fen: "7k/8/8/8/8/8/1R6/R5K1 w - - 0 1", arrows: ["a1a7"],
                           task: LessonTask(["a1a7", "b2b7"], hint: "Ra7 cuts off the 7th rank. The king is stuck on the 8th.",
                                            success: "Now the king can only shuffle along the 8th rank.")),
                LessonStep("Deliver mate",
                           "The black king stepped to g8. Your other rook now checks on the 8th rank — the 7th rank is already cut off.",
                           fen: "6k1/R7/8/8/8/8/1R6/6K1 w - - 0 1",
                           task: LessonTask(["b2b8"], hint: "Rb8 gives check along the 8th rank.",
                                            success: "Rb8#! Two rooks lift the king off the board like climbing a ladder."))
            ]),
            Lesson(id: "m-queen", title: "King + queen mate", subtitle: "Teamwork", steps: [
                LessonStep("Use your king",
                           "A queen alone can't mate; she needs help from the king. Here the king already covers a7, b7 and b8. Finish with a check the king can't escape.",
                           fen: "k7/8/1K6/8/8/8/8/7Q w - - 0 1", highlights: ["a7", "b7", "b8"],
                           task: LessonTask(["h1h8"], hint: "Check along the 8th rank from h8.",
                                            success: "Qh8#. Always bring your king closer when you have extra material: it's a fighting piece in the endgame."))
            ]),
            Lesson(id: "m-smothered", title: "Smothered mate", subtitle: "A knight vs. a trapped king", steps: [
                LessonStep("Boxed in by friends",
                           "When the king's own pieces surround it, a knight check can be mate — because knights can't be blocked and jump over everything.",
                           fen: "6rk/6pp/8/4N3/8/8/8/6K1 w - - 0 1", highlights: ["g8", "g7", "h7"],
                           task: LessonTask(["e5f7"], hint: "A knight on f7 attacks h8.",
                                            success: "Nf7#. The king can't move: g8, g7 and h7 are all occupied by its own men."))
            ])
        ])

    // MARK: 4. Endgames

    static let endgames = Course(
        id: "endgames", title: "Endgames", blurb: "Convert won positions and save drawn ones.",
        icon: "crown", colorName: "blue",
        lessons: [
            Lesson(id: "e-king", title: "Activate your king", subtitle: "The king becomes a fighter", steps: [
                LessonStep("The king steps up",
                           "In the opening and middlegame your king hides. When queens come off and few pieces remain, checkmate threats vanish and the king becomes a strong piece: bring it to the centre and towards the pawns.",
                           fen: "8/5pk1/6p1/8/8/5K2/6PP/8 w - - 0 1", highlights: ["e4", "d4", "e5"])
            ]),
            Lesson(id: "e-kp", title: "King & pawn: key squares", subtitle: "Win with the king in front", steps: [
                LessonStep("King in front of the pawn",
                           "In a king and pawn ending, the side whose king is in front of the pawn (on the 6th rank or higher) wins. White's king is already on e6, two squares from the pawn's path. Step up with the king, not the pawn.",
                           fen: "4k3/8/4K3/4P3/8/8/8/8 w - - 0 1", highlights: ["d7", "e7", "f7"],
                           task: LessonTask(["e6d6", "e6f6"], hint: "Move the king sideways to d6 or f6 and keep the opposition.",
                                            success: "Right! Gain ground with the king; the pawn then walks home. Pushing e6 too early only leads to a draw by stalemate tricks.",
                                            wrong: "Hold on — pawn moves can spoil the win. Walk the king around the pawn instead.")),
                LessonStep("Opposition",
                           "Kings can never stand next to each other. When kings face each other with one square in between, the player who is *not* to move has the 'opposition' and can force the other king back. It's the key to nearly all pawn endings.",
                           fen: "4k3/8/4K3/4P3/8/8/8/8 w - - 0 1", arrows: ["e6d6"])
            ]),
            Lesson(id: "e-square", title: "The rule of the square", subtitle: "Can the king catch the pawn?", steps: [
                LessonStep("Draw the square",
                           "Count the moves the pawn needs to promote, and draw a square from the pawn to the queening rank. If the defending king can step into the square (or is already in it with the move), it catches the pawn. Here Black is to move, and the king on d6 is inside the square a5–a8–d8–d5.",
                           fen: "8/8/3k4/P7/8/8/8/K7 b - - 0 1", highlights: ["a5", "a8", "d8", "d5"],
                           task: LessonTask(["d6c7", "d6c6", "d6c5"], hint: "Walk the king towards the a-file.",
                                            success: "The king is in time — the pawn will be caught.", wrong: "Too slow. Step the king towards the pawn.", ),
                           flip: true)
            ]),
            Lesson(id: "e-rook", title: "Rook endings", subtitle: "Rooks belong behind passed pawns", steps: [
                LessonStep("Active rooks win",
                           "The golden rules: put your rook *behind* a passed pawn (yours or your opponent's), keep it active (don't passively defend), and cut off the enemy king along a file or rank. 'All rook endgames are drawn' is a myth — activity decides.",
                           fen: "6k1/8/8/8/P7/8/8/R3K3 w - - 0 1", highlights: ["a1", "a4"], arrows: ["a1a4"]),
                LessonStep("Two key positions",
                           "Learn the Lucena (a winning bridge-building technique with the rook on the 4th rank) and the Philidor (a drawing defence with the rook on the 3rd rank). If you're better, aim to get a Lucena. If you're worse, aim for a Philidor.")
            ])
        ])

    // MARK: 5. Strategy

    static let strategy = Course(
        id: "strategy", title: "How to Win", blurb: "Plans, pawn structure and a thinking process for every move.",
        icon: "brain.head.profile", colorName: "red",
        lessons: [
            Lesson(id: "s-think", title: "A thinking process", subtitle: "What to do on every move", steps: [
                LessonStep("The routine",
                           "1) Look at your opponent's last move: what does it attack or threaten? 2) Scan your Checks, Captures and Threats. 3) Pick 2–3 candidate moves. 4) For each, ask 'what can my opponent do in reply?'. 5) Blunder-check, then play. This takes 30 seconds and wins more games than any opening.",
                           fen: FEN.middlegame),
                LessonStep("The one that matters",
                           "Always finish with a safety check: is the piece I'm moving still protected? Does my move leave something else unprotected? Does my king still have a safe shelter?")
            ]),
            Lesson(id: "s-material", title: "Material & trades", subtitle: "Pawn = 1, minor = 3, rook = 5, queen = 9", steps: [
                LessonStep("Count before you trade",
                           "Pawn 1, knight 3, bishop 3, rook 5, queen 9. When *ahead* in material, trade pieces (not pawns): simplification makes your advantage count. When *behind*, avoid trades and keep tension and complications. Two minor pieces are usually better than a rook plus a pawn.",
                           fen: FEN.middlegame)
            ]),
            Lesson(id: "s-pawns", title: "Pawn structure", subtitle: "The skeleton of a position", steps: [
                LessonStep("Good and bad pawns",
                           "Pawns can't move backwards, so every pawn move is permanent. Watch for: doubled pawns (two on a file), isolated pawns (no friendly pawn on adjacent files — a weakness), and passed pawns (no enemy pawn can stop them — a strength). White's d5 pawn here is passed: 'passed pawns must be pushed', but support them with pieces.",
                           fen: "6k1/5pp1/8/3P4/8/8/6PP/6K1 w - - 0 1", highlights: ["d5", "d6", "d7", "d8"])
            ]),
            Lesson(id: "s-files", title: "Active pieces & open files", subtitle: "Rooks love open lines", steps: [
                LessonStep("Take the open file",
                           "A file with no pawns is open. Rooks belong on open files, and doubled rooks on an open file can invade the 7th rank. After developing, put your rooks on the files that matter and your minor pieces on diagonals with no pawn in the way.",
                           fen: "r4rk1/ppp2ppp/8/8/8/8/PPP2PPP/R2R2K1 w - - 0 1",
                           highlights: ["d1", "d2", "d3", "d4", "d5", "d6", "d7", "d8"], arrows: ["d1d8"])
            ]),
            Lesson(id: "s-king", title: "King safety", subtitle: "Attack theirs, protect yours", steps: [
                LessonStep("Keep your shelter intact",
                           "After castling, think twice before moving the pawns in front of your king (f, g, h). Every pawn move there creates holes the enemy can use. Attack when your opponent's king is exposed and your pieces are developed — and avoid attacking early with only your queen.",
                           fen: FEN.middlegame, highlights: ["g1", "f2", "g2", "h2"])
            ]),
            Lesson(id: "s-plan", title: "From advantage to victory", subtitle: "A simple plan to win", steps: [
                LessonStep("Win in four steps",
                           "1) Get a small advantage (extra pawn, better structure, safer king, more active pieces). 2) Keep it: don't take risks. 3) Trade pieces to reduce counterplay. 4) Convert in the endgame with a passed pawn and an active king. After every game, replay it and find the 1–2 moves where the game turned: that's where you improve fastest.")
            ])
        ])
}
