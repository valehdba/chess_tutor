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

// ---- Content validation (both languages) ----
func fail(_ m: String) { print("FAIL", m); bad = true }

for lang in AppLang.allCases {
Lang.current = lang
print("-- content check:", lang.rawValue)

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

// Solve every puzzle through PuzzleSession, as the UI does.
for pz in PuzzleBank.all {
    var session = PuzzleSession(pz)
    var pos = Position(fen: pz.fen)
    var solved = false
    for _ in 0..<8 {
        let move: Move?
        if let n = pz.mateIn { move = Engine.matingMoves(pos, in: n - session.step).first }
        else { move = pos.legalMove(uci: pz.solution[session.step]) }
        guard let m = move else { fail("puzzle \(pz.id) [\(lang.rawValue)]: no move to try"); break }
        let before = pos
        switch session.attempt(m, from: before) {
        case .wrong: fail("puzzle \(pz.id): session rejected a correct move \(m.uci)")
        case .solved: solved = true
        case .continues(let reply):
            pos = before.making(m)
            if let r = reply { pos = pos.making(r) }
        }
        if solved || bad { break }
    }
    if !solved { fail("puzzle \(pz.id): session never reported solved") }
    // a clearly wrong move must be rejected
    var s2 = PuzzleSession(pz)
    let p0 = Position(fen: pz.fen)
    let wrongMoves = p0.legalMoves().filter { m in
        if let n = pz.mateIn { return !Engine.matingMoves(p0, in: n).contains(m) }
        return m.uci != pz.solution[0]
    }
    if let w = wrongMoves.first, s2.attempt(w, from: p0) != .wrong { fail("puzzle \(pz.id): wrong move \(w.uci) accepted") }
}
}

// ---- Translation structure (Azerbaijani must mirror English) ----
func nonEmpty(_ t: String, _ what: String) { if t.trimmingCharacters(in: .whitespaces).isEmpty { fail("empty translation: \(what)") } }
for c in CourseLibrary.english {
    if AZContent.courses[c.id] == nil { fail("missing az course \(c.id)") }
    for l in c.lessons {
        guard let az = AZContent.lessons[l.id] else { fail("missing az lesson \(l.id)"); continue }
        nonEmpty(az.title, l.id); nonEmpty(az.subtitle, l.id)
        if az.steps.count != l.steps.count { fail("az lesson \(l.id): \(az.steps.count) steps, English has \(l.steps.count)"); continue }
        for (e, a) in zip(l.steps, az.steps) {
            nonEmpty(a.title, l.id); nonEmpty(a.text, l.id)
            if let t = e.task {
                if a.hint == nil || a.ok == nil { fail("az lesson \(l.id) '\(e.title)': task needs hint and ok") }
                if t.wrong != LessonTask.defaultWrong && a.wrong == nil { fail("az lesson \(l.id) '\(e.title)': custom wrong text missing") }
            } else if a.hint != nil || a.ok != nil { fail("az lesson \(l.id) '\(e.title)': has task text but English step has none") }
        }
    }
}
let enIDs = Set(CourseLibrary.english.flatMap { $0.lessons.map { $0.id } })
for id in AZContent.lessons.keys where !enIDs.contains(id) { fail("az lesson \(id) has no English lesson") }
for o in OpeningBook.english {
    guard let az = AZContent.openings[o.id] else { fail("missing az opening \(o.id)"); continue }
    if az.notes.count != o.moves.count { fail("az opening \(o.id): \(az.notes.count) notes for \(o.moves.count) moves") }
    if az.ideas.count != o.ideas.count { fail("az opening \(o.id): idea count") }
}
for p in PuzzleBank.english where AZContent.puzzles[p.id] == nil { fail("missing az puzzle \(p.id)") }
for (k, v) in UIStrings.az { nonEmpty(v, "UI \(k)"); if k.contains("%") && v.filter({ $0 == "%" }).count != k.filter({ $0 == "%" }).count { fail("format mismatch: \(k)") } }
Lang.current = .az

let t0 = Date()
_ = Engine.choose(Position(fen: FENBench.mid), level: .strong)
print("strong move took", String(format: "%.2fs", Date().timeIntervalSince(t0)))
print(bad ? "SELFTEST FAILED" : "SELFTEST PASSED")
exit(bad ? 1 : 0)
enum FENBench { static let mid = "r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2PP1N2/PP3PPP/RNBQ1RK1 w - - 0 7" }
