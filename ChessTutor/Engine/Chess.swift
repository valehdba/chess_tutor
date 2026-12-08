import Foundation

// MARK: - Basic types

enum Side: Int {
    case white = 0, black = 1
    var opposite: Side { self == .white ? .black : .white }
    var name: String { self == .white ? "White" : "Black" }
    var title: String { tr(name) }
}

enum Kind: Int, CaseIterable {
    case pawn, knight, bishop, rook, queen, king

    var value: Int { [100, 320, 330, 500, 900, 20000][rawValue] }
    var letter: String { ["", "N", "B", "R", "Q", "K"][rawValue] }
    var name: String { ["pawn", "knight", "bishop", "rook", "queen", "king"][rawValue] }
    var localName: String { tr(name) }
}

struct Piece: Equatable, Hashable {
    var kind: Kind
    var side: Side

    init(kind: Kind, side: Side) {
        self.kind = kind
        self.side = side
    }

    init?(fen ch: Character) {
        let map: [Character: Kind] = ["p": .pawn, "n": .knight, "b": .bishop, "r": .rook, "q": .queen, "k": .king]
        guard let k = map[Character(ch.lowercased())] else { return nil }
        self.init(kind: k, side: ch.isUppercase ? .white : .black)
    }

    var fenChar: Character {
        let c = ["p", "n", "b", "r", "q", "k"][kind.rawValue]
        return Character(side == .white ? c.uppercased() : c)
    }
}

enum Square {
    static let files = Array("abcdefgh").map(String.init)

    static func file(_ i: Int) -> Int { i % 8 }
    static func rank(_ i: Int) -> Int { i / 8 }
    static func name(_ i: Int) -> String { files[i % 8] + String(i / 8 + 1) }

    static func index(_ name: String) -> Int? {
        let chars = Array(name)
        guard chars.count == 2,
              let f = "abcdefgh".firstIndex(of: chars[0]),
              let r = chars[1].wholeNumberValue, (1...8).contains(r) else { return nil }
        return (r - 1) * 8 + "abcdefgh".distance(from: "abcdefgh".startIndex, to: f)
    }
}

struct Move: Equatable, Hashable {
    var from: Int
    var to: Int
    var promotion: Kind? = nil

    var uci: String {
        var s = Square.name(from) + Square.name(to)
        if let p = promotion { s += ["", "n", "b", "r", "q", ""][p.rawValue] }
        return s
    }
}

struct Castling: OptionSet {
    let rawValue: Int
    static let whiteKing = Castling(rawValue: 1)
    static let whiteQueen = Castling(rawValue: 2)
    static let blackKing = Castling(rawValue: 4)
    static let blackQueen = Castling(rawValue: 8)
}

// MARK: - Position

struct Position: Equatable {
    static let startFEN = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"

    var board: [Piece?] = Array(repeating: nil, count: 64)
    var turn: Side = .white
    var castling: Castling = []
    var enPassant: Int? = nil
    var halfmove = 0
    var fullmove = 1

    init(fen: String = Position.startFEN) {
        let parts = fen.split(separator: " ").map(String.init)
        var rank = 7, file = 0
        for ch in parts[0] {
            if ch == "/" { rank -= 1; file = 0 }
            else if let n = ch.wholeNumberValue { file += n }
            else if let p = Piece(fen: ch), rank >= 0, file < 8 { board[rank * 8 + file] = p; file += 1 }
        }
        if parts.count > 1 { turn = parts[1] == "b" ? .black : .white }
        if parts.count > 2 {
            for ch in parts[2] {
                switch ch {
                case "K": castling.insert(.whiteKing)
                case "Q": castling.insert(.whiteQueen)
                case "k": castling.insert(.blackKing)
                case "q": castling.insert(.blackQueen)
                default: break
                }
            }
        }
        if parts.count > 3, parts[3] != "-" { enPassant = Square.index(parts[3]) }
        if parts.count > 4 { halfmove = Int(parts[4]) ?? 0 }
        if parts.count > 5 { fullmove = Int(parts[5]) ?? 1 }
    }

    var fen: String {
        var out = ""
        for rank in stride(from: 7, through: 0, by: -1) {
            var empty = 0
            for file in 0..<8 {
                if let p = board[rank * 8 + file] {
                    if empty > 0 { out += String(empty); empty = 0 }
                    out.append(p.fenChar)
                } else { empty += 1 }
            }
            if empty > 0 { out += String(empty) }
            if rank > 0 { out += "/" }
        }
        var c = ""
        if castling.contains(.whiteKing) { c += "K" }
        if castling.contains(.whiteQueen) { c += "Q" }
        if castling.contains(.blackKing) { c += "k" }
        if castling.contains(.blackQueen) { c += "q" }
        let ep = enPassant.map(Square.name) ?? "-"
        return "\(out) \(turn == .white ? "w" : "b") \(c.isEmpty ? "-" : c) \(ep) \(halfmove) \(fullmove)"
    }

    func kingSquare(_ side: Side) -> Int? {
        board.firstIndex { $0 == Piece(kind: .king, side: side) }
    }

    // MARK: Attacks

    private static let knightD: [(Int, Int)] = [(1, 2), (2, 1), (2, -1), (1, -2), (-1, -2), (-2, -1), (-2, 1), (-1, 2)]
    private static let kingD: [(Int, Int)] = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]
    private static let rookD: [(Int, Int)] = [(1, 0), (-1, 0), (0, 1), (0, -1)]
    private static let bishopD: [(Int, Int)] = [(1, 1), (1, -1), (-1, 1), (-1, -1)]

    func isAttacked(_ sq: Int, by s: Side) -> Bool {
        let f = sq % 8, r = sq / 8
        let dir = s == .white ? 1 : -1
        let pr = r - dir
        if pr >= 0 && pr < 8 {
            for df in [-1, 1] {
                let ff = f + df
                if ff >= 0 && ff < 8, let p = board[pr * 8 + ff], p.side == s, p.kind == .pawn { return true }
            }
        }
        for (df, dr) in Position.knightD {
            let ff = f + df, rr = r + dr
            if ff >= 0 && ff < 8 && rr >= 0 && rr < 8, let p = board[rr * 8 + ff], p.side == s, p.kind == .knight { return true }
        }
        for (df, dr) in Position.kingD {
            let ff = f + df, rr = r + dr
            if ff >= 0 && ff < 8 && rr >= 0 && rr < 8, let p = board[rr * 8 + ff], p.side == s, p.kind == .king { return true }
        }
        for (dirs, diag) in [(Position.rookD, false), (Position.bishopD, true)] {
            for (df, dr) in dirs {
                var ff = f + df, rr = r + dr
                while ff >= 0 && ff < 8 && rr >= 0 && rr < 8 {
                    if let p = board[rr * 8 + ff] {
                        if p.side == s && (p.kind == .queen || p.kind == (diag ? .bishop : .rook)) { return true }
                        break
                    }
                    ff += df; rr += dr
                }
            }
        }
        return false
    }

    var inCheck: Bool {
        guard let k = kingSquare(turn) else { return false }
        return isAttacked(k, by: turn.opposite)
    }

    // MARK: Move generation

    func pseudoLegalMoves() -> [Move] {
        var moves: [Move] = []
        moves.reserveCapacity(48)
        for from in 0..<64 {
            guard let piece = board[from], piece.side == turn else { continue }
            let f = from % 8, r = from / 8
            switch piece.kind {
            case .pawn:
                let dir = turn == .white ? 1 : -1
                let startRank = turn == .white ? 1 : 6
                let promoRank = turn == .white ? 7 : 0
                let r1 = r + dir
                guard r1 >= 0 && r1 < 8 else { break }
                func add(_ to: Int) {
                    if r1 == promoRank {
                        for k in [Kind.queen, .rook, .bishop, .knight] { moves.append(Move(from: from, to: to, promotion: k)) }
                    } else {
                        moves.append(Move(from: from, to: to))
                    }
                }
                let one = r1 * 8 + f
                if board[one] == nil {
                    add(one)
                    let two = (r + 2 * dir) * 8 + f
                    if r == startRank, board[two] == nil { moves.append(Move(from: from, to: two)) }
                }
                for df in [-1, 1] {
                    let ff = f + df
                    guard ff >= 0 && ff < 8 else { continue }
                    let to = r1 * 8 + ff
                    if let t = board[to] { if t.side != turn { add(to) } }
                    else if to == enPassant { moves.append(Move(from: from, to: to)) }
                }
            case .knight, .king:
                let deltas = piece.kind == .knight ? Position.knightD : Position.kingD
                for (df, dr) in deltas {
                    let ff = f + df, rr = r + dr
                    guard ff >= 0 && ff < 8 && rr >= 0 && rr < 8 else { continue }
                    let to = rr * 8 + ff
                    if let t = board[to], t.side == turn { continue }
                    moves.append(Move(from: from, to: to))
                }
            case .bishop, .rook, .queen:
                var dirs: [(Int, Int)] = []
                if piece.kind != .bishop { dirs += Position.rookD }
                if piece.kind != .rook { dirs += Position.bishopD }
                for (df, dr) in dirs {
                    var ff = f + df, rr = r + dr
                    while ff >= 0 && ff < 8 && rr >= 0 && rr < 8 {
                        let to = rr * 8 + ff
                        if let t = board[to] {
                            if t.side != turn { moves.append(Move(from: from, to: to)) }
                            break
                        }
                        moves.append(Move(from: from, to: to))
                        ff += df; rr += dr
                    }
                }
            }
        }
        addCastling(&moves)
        return moves
    }

    private func addCastling(_ moves: inout [Move]) {
        let base = turn == .white ? 0 : 56
        guard board[base + 4] == Piece(kind: .king, side: turn), !inCheck else { return }
        let rook = Piece(kind: .rook, side: turn)
        let them = turn.opposite
        let kingRight: Castling = turn == .white ? .whiteKing : .blackKing
        let queenRight: Castling = turn == .white ? .whiteQueen : .blackQueen
        if castling.contains(kingRight), board[base + 7] == rook,
           board[base + 5] == nil, board[base + 6] == nil,
           !isAttacked(base + 5, by: them), !isAttacked(base + 6, by: them) {
            moves.append(Move(from: base + 4, to: base + 6))
        }
        if castling.contains(queenRight), board[base] == rook,
           board[base + 1] == nil, board[base + 2] == nil, board[base + 3] == nil,
           !isAttacked(base + 3, by: them), !isAttacked(base + 2, by: them) {
            moves.append(Move(from: base + 4, to: base + 2))
        }
    }

    /// Every legal move together with the position it leads to.
    func legalChildren() -> [(move: Move, position: Position)] {
        var out: [(Move, Position)] = []
        out.reserveCapacity(40)
        for m in pseudoLegalMoves() {
            let next = making(m)
            if let k = next.kingSquare(turn), !next.isAttacked(k, by: turn.opposite) { out.append((m, next)) }
        }
        return out
    }

    func legalMoves() -> [Move] { legalChildren().map { $0.move } }

    func isCapture(_ m: Move) -> Bool {
        if board[m.to] != nil { return true }
        return board[m.from]?.kind == .pawn && m.from % 8 != m.to % 8
    }

    func making(_ m: Move) -> Position {
        var p = self
        guard let piece = board[m.from] else { return p }
        let captured = board[m.to]
        p.board[m.to] = piece
        p.board[m.from] = nil
        if piece.kind == .pawn, captured == nil, m.from % 8 != m.to % 8 {
            p.board[(m.from / 8) * 8 + m.to % 8] = nil // en passant capture
        }
        if let promo = m.promotion { p.board[m.to] = Piece(kind: promo, side: piece.side) }
        if piece.kind == .king, abs(m.to - m.from) == 2 {
            if m.to > m.from { p.board[m.from + 1] = p.board[m.from + 3]; p.board[m.from + 3] = nil }
            else { p.board[m.from - 1] = p.board[m.from - 4]; p.board[m.from - 4] = nil }
        }
        if piece.kind == .king {
            p.castling.subtract(piece.side == .white ? [.whiteKing, .whiteQueen] : [.blackKing, .blackQueen])
        }
        for sq in [m.from, m.to] {
            switch sq {
            case 0: p.castling.remove(.whiteQueen)
            case 7: p.castling.remove(.whiteKing)
            case 56: p.castling.remove(.blackQueen)
            case 63: p.castling.remove(.blackKing)
            default: break
            }
        }
        p.enPassant = (piece.kind == .pawn && abs(m.to - m.from) == 16) ? (m.from + m.to) / 2 : nil
        p.halfmove = (piece.kind == .pawn || captured != nil) ? 0 : halfmove + 1
        if turn == .black { p.fullmove += 1 }
        p.turn = turn.opposite
        return p
    }

    // MARK: Game state

    var isCheckmate: Bool { inCheck && legalChildren().isEmpty }
    var isStalemate: Bool { !inCheck && legalChildren().isEmpty }

    var isInsufficientMaterial: Bool {
        var minors = 0
        for case let p? in board {
            switch p.kind {
            case .pawn, .rook, .queen: return false
            case .knight, .bishop: minors += 1
            case .king: break
            }
        }
        return minors <= 1
    }

    /// Finds the legal move for a UCI string such as "e2e4" or "e7e8q" (promotion defaults to queen).
    func legalMove(uci: String) -> Move? {
        let all = legalMoves()
        if let m = all.first(where: { $0.uci == uci }) { return m }
        if uci.count == 4 { return all.first { $0.promotion == .queen && String($0.uci.prefix(4)) == uci } }
        return nil
    }

    // MARK: Notation

    func san(_ m: Move) -> String {
        guard let piece = board[m.from] else { return m.uci }
        var s: String
        if piece.kind == .king, abs(m.to - m.from) == 2 {
            s = m.to > m.from ? "O-O" : "O-O-O"
        } else {
            let capture = isCapture(m)
            if piece.kind == .pawn {
                s = capture ? Square.files[m.from % 8] + "x" : ""
                s += Square.name(m.to)
                if let p = m.promotion { s += "=" + p.letter }
            } else {
                s = piece.kind.letter
                let others = legalMoves().filter { $0.to == m.to && $0.from != m.from && board[$0.from]?.kind == piece.kind }
                if !others.isEmpty {
                    if others.allSatisfy({ $0.from % 8 != m.from % 8 }) { s += Square.files[m.from % 8] }
                    else if others.allSatisfy({ $0.from / 8 != m.from / 8 }) { s += String(m.from / 8 + 1) }
                    else { s += Square.name(m.from) }
                }
                if capture { s += "x" }
                s += Square.name(m.to)
            }
        }
        let next = making(m)
        if next.isCheckmate { s += "#" } else if next.inCheck { s += "+" }
        return s
    }

    /// Counts leaf nodes; used by the self-test to validate move generation.
    func perft(_ depth: Int) -> Int {
        if depth == 0 { return 1 }
        let kids = legalChildren()
        if depth == 1 { return kids.count }
        return kids.reduce(0) { $0 + $1.position.perft(depth - 1) }
    }
}
