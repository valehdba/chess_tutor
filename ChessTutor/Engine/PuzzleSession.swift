import Foundation

/// Rules for solving a puzzle move by move; shared by the puzzle screen and Puzzle Rush.
struct PuzzleSession {
    let puzzle: Puzzle
    private(set) var step = 0

    enum Outcome: Equatable {
        case wrong
        case solved
        case continues(reply: Move?)
    }

    init(_ puzzle: Puzzle) { self.puzzle = puzzle }

    /// `before` is the position before the user's move.
    mutating func attempt(_ move: Move, from before: Position) -> Outcome {
        let after = before.making(move)
        if let n = puzzle.mateIn {
            if after.isCheckmate { return .solved }
            let remaining = n - step
            let kids = after.legalChildren()
            guard remaining > 1, !kids.isEmpty,
                  kids.allSatisfy({ Engine.canMate($0.position, in: remaining - 1) }) else { return .wrong }
            step += 1
            return .continues(reply: kids.first?.move)
        }
        guard step < puzzle.solution.count, move.uci == puzzle.solution[step] else { return .wrong }
        step += 1
        if step >= puzzle.solution.count { return .solved }
        let reply = after.legalMove(uci: puzzle.solution[step])
        step += 1
        return .continues(reply: reply)
    }
}
