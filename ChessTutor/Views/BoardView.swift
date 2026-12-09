import SwiftUI

struct BoardView: View {
    @ObservedObject var model: BoardModel
    var flipped = false
    var highlights: [Int] = []
    var arrows: [(Int, Int)] = []

    @AppStorage("boardTheme") private var themeRaw = 0
    private var light: Color { (BoardTheme(rawValue: themeRaw) ?? .classic).light }
    private var dark: Color { (BoardTheme(rawValue: themeRaw) ?? .classic).dark }

    var body: some View {
        // A clear square fixes the layout height to the width (a bare GeometryReader
        // inside a ScrollView can end up shorter than wide and clip the board).
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay { boardBody }
            .confirmationDialog(tr("Promote to"), isPresented: Binding(
                get: { model.pendingPromotion != nil },
                set: { if !$0 { model.pendingPromotion = nil } })) {
                ForEach([Kind.queen, .rook, .bishop, .knight], id: \.self) { k in
                    Button(k.localName.capitalized) { model.choosePromotion(k) }
                }
            }
    }

    private var boardBody: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let cell = size / 8
            ZStack(alignment: .topLeading) {
                ForEach(0..<64, id: \.self) { sq in
                    squareView(sq, cell: cell)
                        .frame(width: cell, height: cell)
                        .offset(origin(sq, cell))
                        .onTapGesture { model.tap(sq); Haptics.tap() }
                }
                ForEach(0..<64, id: \.self) { sq in
                    if let piece = model.position.board[sq] {
                        PieceView(piece: piece, size: cell)
                            .frame(width: cell, height: cell)
                            .offset(origin(sq, cell))
                            .allowsHitTesting(false)
                    }
                }
                ForEach(Array(allArrows.enumerated()), id: \.offset) { _, a in
                    ArrowShape(from: center(a.0, cell), to: center(a.1, cell), width: cell * 0.16)
                        .fill(a.2.opacity(0.75))
                        .allowsHitTesting(false)
                }
            }
            .frame(width: size, height: size, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .shadow(radius: 4, y: 2)
        }
    }

    private var allArrows: [(Int, Int, Color)] {
        var out = arrows.map { ($0.0, $0.1, Color.orange) }
        if let h = model.hintMove { out.append((h.from, h.to, .green)) }
        return out
    }

    private func origin(_ sq: Int, _ cell: CGFloat) -> CGSize {
        let f = sq % 8, r = sq / 8
        let col = flipped ? 7 - f : f
        let row = flipped ? r : 7 - r
        return CGSize(width: CGFloat(col) * cell, height: CGFloat(row) * cell)
    }

    private func center(_ sq: Int, _ cell: CGFloat) -> CGPoint {
        let o = origin(sq, cell)
        return CGPoint(x: o.width + cell / 2, y: o.height + cell / 2)
    }

    @ViewBuilder
    private func squareView(_ sq: Int, cell: CGFloat) -> some View {
        let f = sq % 8, r = sq / 8
        let isLight = (f + r) % 2 == 1
        let colIsLeft = flipped ? f == 7 : f == 0
        let rowIsBottom = flipped ? r == 7 : r == 0
        ZStack {
            Rectangle().fill(isLight ? light : dark)
            if highlights.contains(sq) { Rectangle().fill(Color.yellow.opacity(0.45)) }
            if let lm = model.lastMove, lm.from == sq || lm.to == sq { Rectangle().fill(Color.yellow.opacity(0.35)) }
            if model.selected == sq { Rectangle().fill(Color.green.opacity(0.5)) }
            if let target = model.targets.first(where: { $0.to == sq }) {
                if model.position.isCapture(target) {
                    Circle().stroke(Color.green.opacity(0.7), lineWidth: cell * 0.09).padding(cell * 0.06)
                } else {
                    Circle().fill(Color.green.opacity(0.55)).frame(width: cell * 0.3, height: cell * 0.3)
                }
            }
            if colIsLeft {
                Text(String(r + 1)).font(.system(size: cell * 0.2, weight: .bold))
                    .foregroundColor(isLight ? dark : light)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).padding(2)
            }
            if rowIsBottom {
                Text(Square.files[f]).font(.system(size: cell * 0.2, weight: .bold))
                    .foregroundColor(isLight ? dark : light)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing).padding(2)
            }
        }
        .contentShape(Rectangle())
    }
}

struct PieceView: View {
    let piece: Piece
    let size: CGFloat

    var glyph: String {
        // Filled glyphs for both colours; U+FE0E forces text (not emoji) presentation.
        ["♟", "♞", "♝", "♜", "♛", "♚"][piece.kind.rawValue] + "\u{FE0E}"
    }

    var body: some View {
        let white = piece.side == .white
        Text(glyph)
            .font(.system(size: size * 0.82))
            .foregroundColor(white ? .white : Color(red: 0.08, green: 0.08, blue: 0.1))
            .shadow(color: white ? .black : .clear, radius: 0.6)
            .shadow(color: white ? .black : .clear, radius: 0.6)
            .shadow(color: white ? .black : .clear, radius: 0.6)
            .minimumScaleFactor(0.5)
    }
}

struct ArrowShape: Shape {
    let from: CGPoint
    let to: CGPoint
    let width: CGFloat

    func path(in rect: CGRect) -> Path {
        let dx = to.x - from.x, dy = to.y - from.y
        let len = max(hypot(dx, dy), 1)
        let ux = dx / len, uy = dy / len
        let head = width * 2.4
        let start = CGPoint(x: from.x + ux * width * 1.2, y: from.y + uy * width * 1.2)
        let neck = CGPoint(x: to.x - ux * head, y: to.y - uy * head)
        let px = -uy, py = ux
        var p = Path()
        p.move(to: CGPoint(x: start.x + px * width / 2, y: start.y + py * width / 2))
        p.addLine(to: CGPoint(x: neck.x + px * width / 2, y: neck.y + py * width / 2))
        p.addLine(to: CGPoint(x: neck.x + px * width * 1.2, y: neck.y + py * width * 1.2))
        p.addLine(to: to)
        p.addLine(to: CGPoint(x: neck.x - px * width * 1.2, y: neck.y - py * width * 1.2))
        p.addLine(to: CGPoint(x: neck.x - px * width / 2, y: neck.y - py * width / 2))
        p.addLine(to: CGPoint(x: start.x - px * width / 2, y: start.y - py * width / 2))
        p.closeSubpath()
        return p
    }
}

extension BoardView {
    /// Convenience for views that pass square names and "e2e4" arrows.
    init(model: BoardModel, flipped: Bool = false, highlightNames: [String], arrowNames: [String]) {
        self.init(model: model, flipped: flipped,
                  highlights: highlightNames.compactMap(Square.index),
                  arrows: arrowNames.compactMap { a in
                      guard a.count >= 4, let f = Square.index(String(a.prefix(2))), let t = Square.index(String(a.dropFirst(2).prefix(2))) else { return nil }
                      return (f, t)
                  })
    }
}

enum BoardTheme: Int, CaseIterable, Identifiable {
    case classic, green, blue
    var id: Int { rawValue }
    var title: String { tr(["Classic", "Green", "Blue"][rawValue]) }
    var light: Color {
        switch self {
        case .classic: return Color(red: 0.94, green: 0.85, blue: 0.71)
        case .green: return Color(red: 0.93, green: 0.93, blue: 0.82)
        case .blue: return Color(red: 0.87, green: 0.89, blue: 0.91)
        }
    }
    var dark: Color {
        switch self {
        case .classic: return Color(red: 0.71, green: 0.53, blue: 0.39)
        case .green: return Color(red: 0.46, green: 0.59, blue: 0.34)
        case .blue: return Color(red: 0.55, green: 0.64, blue: 0.73)
        }
    }
}
