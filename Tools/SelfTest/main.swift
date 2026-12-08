import Foundation
let tests: [(String, Int, Int)] = [
  (Position.startFEN, 4, 197281),
  ("r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1", 3, 97862),
  ("8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1", 4, 43238),
  ("r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1", 3, 9467),
]
var bad = false
for (fen, d, want) in tests {
  let got = Position(fen: fen).perft(d)
  print(got == want ? "OK  " : "FAIL", "perft(\(d)) \(got) expected \(want)")
  if got != want { bad = true }
}

// ---- Content validation ----
func fail(_ m: String) { print("FAIL", m); bad = true }

for pz in PuzzleBank.all {
    let pos = Position(fen: pz.fen)
    if let n = pz.mateIn {
        if Engine.matingMoves(pos, in: n).isEmpty { fail("puzzle \(pz.id): no mate in \(n)") }
    } else {
        var cur = pos
        for (i, u) in pz.solution.enumerated() {
            guard let mv = cur.legalMove(uci: u) else { fail("puzzle \(pz.id): illegal \(u)"); break }
            if i == 0 {
                let scores = Engine.rootScores(cur, depth: 3)
                let best = scores.max { $0.score < $1.score }!
                let mine = scores.first { $0.move == mv }!.score
                if best.score - mine > 30 { fail("puzzle \(pz.id): \(u) not best (\(mine) vs \(best.score) \(best.move.uci))") }
            }
            cur = cur.making(mv)
        }
    }
}
for c in CourseLibrary.all { for l in c.lessons { for st in l.steps {
    let pos = Position(fen: st.fen)
    if pos.kingSquare(.white) == nil || pos.kingSquare(.black) == nil { fail("lesson \(l.id): missing king") }
    for h in st.highlights where Square.index(h) == nil { fail("lesson \(l.id): bad square \(h)") }
    for a in st.arrows where Square.index(String(a.prefix(2))) == nil || Square.index(String(a.suffix(2))) == nil { fail("lesson \(l.id): bad arrow \(a)") }
    if let t = st.task { for u in t.accepted {
        guard let mv = pos.legalMove(uci: u) else { fail("lesson \(l.id) '\(st.title)': illegal task move \(u)"); continue }
        if t.success.contains("#") && !pos.making(mv).isCheckmate { fail("lesson \(l.id) '\(st.title)': \(u) is not mate") }
    } }
}}}
for o in OpeningBook.all {
    var cur = Position()
    for (i, mv) in o.moves.enumerated() {
        guard let m = cur.legalMove(uci: mv.uci) else { fail("opening \(o.id): illegal ply \(i + 1) \(mv.uci)"); break }
        cur = cur.making(m)
    }
}
let t0 = Date()
_ = Engine.choose(Position(fen: FENBench.mid), level: .strong)
print("strong move took", String(format: "%.2fs", Date().timeIntervalSince(t0)))
print(bad ? "SELFTEST FAILED" : "SELFTEST PASSED")
exit(bad ? 1 : 0)
enum FENBench { static let mid = "r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2PP1N2/PP3PPP/RNBQ1RK1 w - - 0 7" }
