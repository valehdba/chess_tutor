import SwiftUI

/// Drives tap-to-move interaction on a board. The owner decides whether a move is accepted.
@MainActor
final class BoardModel: ObservableObject {
    @Published var position: Position
    @Published var selected: Int?
    @Published var targets: [Move] = []
    @Published var lastMove: Move?
    @Published var pendingPromotion: [Move]?
    @Published var hintMove: Move?
    @Published var interactive = true

    /// Which side the user may move (nil = whoever is on turn).
    var userSide: Side?
    var onUserMove: ((Move) -> Void)?

    init(fen: String = Position.startFEN) { position = Position(fen: fen) }

    func reset(fen: String, interactive: Bool = true, userSide: Side? = nil) {
        position = Position(fen: fen)
        selected = nil; targets = []; lastMove = nil; pendingPromotion = nil; hintMove = nil
        self.interactive = interactive
        self.userSide = userSide
    }

    func apply(_ move: Move) {
        position = position.making(move)
        lastMove = move
        selected = nil; targets = []; hintMove = nil
    }

    func clearSelection() { selected = nil; targets = [] }

    func tap(_ sq: Int) {
        guard interactive else { return }
        if selected != nil {
            let matches = targets.filter { $0.to == sq }
            if matches.count > 1 { pendingPromotion = matches; return }
            if let m = matches.first { clearSelection(); onUserMove?(m); return }
        }
        if let p = position.board[sq], p.side == position.turn, userSide == nil || userSide == p.side {
            selected = sq
            targets = position.legalMoves().filter { $0.from == sq }
        } else {
            clearSelection()
        }
    }

    func choosePromotion(_ kind: Kind) {
        guard let m = pendingPromotion?.first(where: { $0.promotion == kind }) else { return }
        pendingPromotion = nil
        clearSelection()
        onUserMove?(m)
    }
}

enum Haptics {
    static func tap() {
        #if canImport(UIKit) && !os(macOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
    static func success() {
        #if canImport(UIKit) && !os(macOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
    static func error() {
        #if canImport(UIKit) && !os(macOS)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
    }
}
