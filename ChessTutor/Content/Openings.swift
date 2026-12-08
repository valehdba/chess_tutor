import Foundation

struct OpeningMove {
    let uci: String
    let note: String
}

struct Opening: Identifiable {
    let id: String
    let name: String
    let side: Side            // the side the learner plays
    let level: String
    let summary: String
    let ideas: [String]
    let moves: [OpeningMove]
}

private func m(_ uci: String, _ note: String) -> OpeningMove { OpeningMove(uci: uci, note: note) }

enum OpeningBook {
    static var all: [Opening] { Lang.current == .az ? azerbaijani : english }
    static let azerbaijani: [Opening] = english.map(Localizer.opening)

    static let english: [Opening] = [
        Opening(
            id: "italian", name: "Italian Game", side: .white, level: "Beginner",
            summary: "The classic. Aim your bishop at Black's weakest point (f7), build a strong centre, castle and play.",
            ideas: ["Control the centre with e4 and later d3/d4", "Develop knight and bishop quickly", "Castle kingside by move 6"],
            moves: [
                m("e2e4", "Claim the centre and open lines for the queen and bishop."),
                m("e7e5", "Black does the same. Both sides fight for d4/e5/d5/e4."),
                m("g1f3", "Develop with a threat: the knight attacks the e5 pawn."),
                m("b8c6", "Black defends e5 and develops a piece."),
                m("f1c4", "The Italian bishop eyes f7, Black's most sensitive square."),
                m("f8c5", "Black mirrors you. This is the Giuoco Piano ('quiet game')."),
                m("c2c3", "Prepare d4 to build a big pawn centre and give the bishop a retreat on c2."),
                m("g8f6", "Black develops and attacks e4."),
                m("d2d3", "A calm, solid reply. e4 is protected and your bishop c1 is free."),
                m("d7d6", "Black supports the centre and frees the c8 bishop."),
                m("e1g1", "Castle! King safe, rook on f1 ready. Next: Nbd2, Re1, Bb3."),
                m("e8g8", "Black castles too. A balanced position where understanding beats memorisation.")
            ]),
        Opening(
            id: "ruy", name: "Ruy Lopez", side: .white, level: "Intermediate",
            summary: "The 'Spanish'. White pressures the knight that defends e5 and builds long-term advantages.",
            ideas: ["Bb5 puts pressure on the e5 defender", "Keep the bishop with Ba4–b3", "Build with c3 and d4"],
            moves: [
                m("e2e4", "Centre first."),
                m("e7e5", "Symmetrical."),
                m("g1f3", "Attack e5 and develop."),
                m("b8c6", "Defends e5."),
                m("f1b5", "Pins nothing yet, but pressures the c6 knight, which defends e5."),
                m("a7a6", "Black asks the bishop what it wants to do."),
                m("b5a4", "Keep the bishop. If ...b5, it retreats to b3 and stays on the a2–g8 diagonal."),
                m("g8f6", "Black counterattacks e4."),
                m("e1g1", "Castle. If ...Nxe4, Re1 wins time and you regain the pawn."),
                m("f8e7", "Solid development."),
                m("f1e1", "Defend e4 with the rook, freeing the bishop and knight."),
                m("b7b5", "Black kicks the bishop."),
                m("a4b3", "The bishop stays on the strong diagonal aimed at f7."),
                m("d7d6", "Black supports e5."),
                m("c2c3", "Prepare d4. This is the main line of the Closed Ruy Lopez."),
                m("e8g8", "Both sides are fully developed. Plan: d4, Nbd2–f1–g3.")
            ]),
        Opening(
            id: "qg", name: "Queen's Gambit", side: .white, level: "Beginner",
            summary: "White offers a wing pawn to take control of the centre. If Black takes, you get a pawn-centre and open lines.",
            ideas: ["c4 fights for d5", "Develop Nc3, Bg5, Nf3", "Do not rush to recapture on c4"],
            moves: [
                m("d2d4", "A solid centre pawn protected by the queen."),
                m("d7d5", "Black takes the same square."),
                m("c2c4", "The Queen's Gambit: attack d5 with a flank pawn."),
                m("e7e6", "The Queen's Gambit Declined: Black holds d5 and stays solid."),
                m("b1c3", "Add more pressure on d5 and develop."),
                m("g8f6", "Black develops and also defends d5."),
                m("c1g5", "Pin the f6 knight against the queen so d5 loses a defender."),
                m("f8e7", "Black unpins and prepares to castle."),
                m("e2e3", "Solidify the centre and open the f1 bishop."),
                m("e8g8", "Black castles."),
                m("g1f3", "Develop the last knight. You are ready to castle too.")
            ]),
        Opening(
            id: "london", name: "London System", side: .white, level: "Beginner",
            summary: "A low-theory system: the same setup works against almost anything. Perfect for learning plans.",
            ideas: ["Bishop to f4 *before* playing e3", "Pawns on d4, e3, c3; knights on f3, d2", "Castle and play for e4"],
            moves: [
                m("d2d4", "Take space in the centre."),
                m("d7d5", "Black mirrors."),
                m("c1f4", "The London bishop — developed outside the pawn chain before e3 locks it in."),
                m("g8f6", "Black develops."),
                m("e2e3", "Now the bishop is safe and the f1 bishop is free."),
                m("e7e6", "Solid."),
                m("g1f3", "Develop the knight and control e5."),
                m("f8d6", "Black challenges your light-squared bishop."),
                m("f4g3", "Keep the bishop. If ...Bxg3, hxg3 opens the h-file for your rook."),
                m("e8g8", "Black castles."),
                m("f1d3", "Complete development. Next: Nbd2, c3, O-O and e4.")
            ]),
        Opening(
            id: "sicilian", name: "Sicilian Defence", side: .black, level: "Intermediate",
            summary: "Black's most ambitious reply to 1.e4: fight for d4 with a wing pawn and aim for an unbalanced game.",
            ideas: ["...c5 trades a wing pawn for White's centre pawn", "Develop quickly and watch the open d-file", "Counterplay on the queenside"],
            moves: [
                m("e2e4", "White opens with the king's pawn."),
                m("c7c5", "The Sicilian: control d4 without copying White."),
                m("g1f3", "White develops and prepares d4."),
                m("d7d6", "Open the c8 bishop and prepare ...Nf6 safely."),
                m("d2d4", "White opens the centre. This is the main idea of the Open Sicilian."),
                m("c5d4", "Trade your c-pawn for White's d-pawn — an asymmetrical structure."),
                m("f3d4", "White recaptures with the knight."),
                m("g8f6", "Attack e4 and develop."),
                m("b1c3", "Defend e4."),
                m("a7a6", "The Najdorf: stop Nb5/Bb5, prepare ...e5 or ...b5. A favourite of champions.")
            ]),
        Opening(
            id: "french", name: "French Defence", side: .black, level: "Beginner",
            summary: "Solid and strategic. Black builds a pawn chain and later strikes at the centre with ...c5.",
            ideas: ["...e6 and ...d5 give a rock-solid centre", "Hit the base of White's chain with ...c5", "Mind the 'bad' bishop on c8"],
            moves: [
                m("e2e4", "White opens with the king's pawn."),
                m("e7e6", "Prepare ...d5. The pawn on e6 is a bit passive but very solid."),
                m("d2d4", "White builds the classic centre."),
                m("d7d5", "Challenge the e4 pawn immediately."),
                m("b1c3", "Defend e4 with a piece."),
                m("g8f6", "Attack e4 again."),
                m("c1g5", "Pin the knight to the queen and pressure d5."),
                m("f8e7", "Break the pin and prepare to castle."),
                m("e4e5", "White gains space and attacks the f6 knight."),
                m("f6d7", "Retreat. Next target: ...c5 and ...Nc6 to attack d4.")
            ]),
        Opening(
            id: "caro", name: "Caro-Kann Defence", side: .black, level: "Beginner",
            summary: "Very sound: Black prepares ...d5 with ...c6 and keeps the light-squared bishop active.",
            ideas: ["...c6 supports ...d5", "Develop the bishop to f5/g6 *before* ...e6", "Simple plans, few traps"],
            moves: [
                m("e2e4", "White opens with the king's pawn."),
                m("c7c6", "Prepare ...d5 with the support of the c6 pawn."),
                m("d2d4", "White takes the centre."),
                m("d7d5", "Hit e4."),
                m("b1c3", "Defend the pawn."),
                m("d5e4", "Exchange to relieve the tension."),
                m("c3e4", "White recaptures."),
                m("c8f5", "The key point of the Caro-Kann: develop the bad bishop *outside* the pawn chain."),
                m("e4g3", "The knight attacks the bishop."),
                m("f5g6", "Keep the bishop. Black has a very solid position and a healthy pawn structure.")
            ]),
        Opening(
            id: "scholar", name: "Defending Scholar's Mate", side: .black, level: "Beginner",
            summary: "A quick queen-and-bishop attack on f7. Learn to defend it and punish White's early queen.",
            ideas: ["Defend f7 and develop with tempo", "Early queen adventures lose time", "Never panic: attackers run out of pieces"],
            moves: [
                m("e2e4", "A normal start."),
                m("e7e5", "Equal centre."),
                m("d1h5", "The queen comes out early, attacking e5 and eyeing f7."),
                m("b8c6", "Defend e5 and develop a piece. Good principle: develop with tempo."),
                m("f1c4", "Now Qxf7# is threatened!"),
                m("g7g6", "Attack the queen *and* block the diagonal. Better than ...Nf6?? which allows Qxf7#."),
                m("h5f3", "The queen retreats and still eyes f7."),
                m("g8f6", "Develop with tempo and cover everything. Black is already better: White has lost time.")
            ])
    ]
}
