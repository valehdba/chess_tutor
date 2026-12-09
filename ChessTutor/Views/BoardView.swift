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

/// Vector Staunton-style chess pieces, drawn in a 100x100 design grid.
struct PieceArt {
    var parts: [Path] = []          // filled + outlined shapes, back to front
    var lines: [Path] = []          // inner detail strokes
    var dots: [(CGPoint, CGFloat)] = []   // small detail circles (eyes, nostrils)

    private static func rr(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r)
    }
    private static func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
    }
    private static func poly(_ pts: [(CGFloat, CGFloat)]) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
        for q in pts.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
        p.closeSubpath()
        return p
    }
    private static func base() -> [Path] { [rr(24, 84, 52, 9, 3.5), rr(29, 77, 42, 8, 3.5)] }

    static func make(_ kind: Kind) -> PieceArt {
        var a = PieceArt()
        func taper(_ top: CGFloat, _ w: CGFloat) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: 50 - w / 2, y: top))
            p.addCurve(to: CGPoint(x: 31, y: 79), control1: CGPoint(x: 50 - w / 2, y: top + 14), control2: CGPoint(x: 35, y: 70))
            p.addLine(to: CGPoint(x: 69, y: 79))
            p.addCurve(to: CGPoint(x: 50 + w / 2, y: top), control1: CGPoint(x: 65, y: 70), control2: CGPoint(x: 50 + w / 2, y: top + 14))
            p.closeSubpath()
            return p
        }
        switch kind {
        case .pawn:
            a.parts = base() + [taper(50, 20), rr(33, 45, 34, 7, 3.5), circle(50, 33, 11.5)]
        case .rook:
            a.parts = base() + [poly([(37, 38), (33, 79), (67, 79), (63, 38)]),
                poly([(30, 17), (38, 17), (38, 24), (44, 24), (44, 17), (56, 17), (56, 24), (62, 24), (62, 17), (70, 17), (70, 37), (30, 37)]),
                rr(30, 35, 40, 6, 2.5)]
            var l = Path(); l.move(to: CGPoint(x: 31, y: 24)); l.addLine(to: CGPoint(x: 69, y: 24)); a.lines = [l]
        case .bishop:
            var m = Path()
            m.move(to: CGPoint(x: 50, y: 18))
            m.addCurve(to: CGPoint(x: 60, y: 52), control1: CGPoint(x: 66, y: 26), control2: CGPoint(x: 68, y: 42))
            m.addLine(to: CGPoint(x: 40, y: 52))
            m.addCurve(to: CGPoint(x: 50, y: 18), control1: CGPoint(x: 32, y: 42), control2: CGPoint(x: 34, y: 26))
            m.closeSubpath()
            a.parts = base() + [taper(54, 17), rr(33, 50, 34, 7, 3.5), m, circle(50, 15, 4.8)]
            var c = Path()
            c.move(to: CGPoint(x: 50, y: 27)); c.addLine(to: CGPoint(x: 50, y: 41))
            c.move(to: CGPoint(x: 43.5, y: 34)); c.addLine(to: CGPoint(x: 56.5, y: 34))
            a.lines = [c]
        case .queen:
            let tips: [(CGFloat, CGFloat)] = [(27, 22), (38, 15), (50, 12), (62, 15), (73, 22)]
            let valleys: [(CGFloat, CGFloat)] = [(33, 34), (44, 31), (56, 31), (67, 34)]
            var pts: [(CGFloat, CGFloat)] = [(34, 43)]
            for k in 0..<5 { pts.append(tips[k]); if k < 4 { pts.append(valleys[k]) } }
            pts.append((66, 43))
            a.parts = base() + [taper(46, 20), rr(32, 41, 36, 7, 3.5), poly(pts)] + tips.map { circle($0.0, $0.1 - 2.5, 3.6) }
            var l = Path(); l.move(to: CGPoint(x: 36, y: 42)); l.addLine(to: CGPoint(x: 64, y: 42)); a.lines = [l]
        case .king:
            var d = Path()
            d.move(to: CGPoint(x: 33, y: 43))
            d.addCurve(to: CGPoint(x: 50, y: 22), control1: CGPoint(x: 26, y: 30), control2: CGPoint(x: 36, y: 22))
            d.addCurve(to: CGPoint(x: 67, y: 43), control1: CGPoint(x: 64, y: 22), control2: CGPoint(x: 74, y: 30))
            d.closeSubpath()
            a.parts = base() + [taper(46, 20), rr(32, 41, 36, 7, 3.5), d, rr(46.5, 5, 7, 24, 2), rr(40, 11, 20, 7, 2)]
            var l = Path(); l.move(to: CGPoint(x: 50, y: 29)); l.addLine(to: CGPoint(x: 50, y: 41)); a.lines = [l]
        case .knight:
            var k = Path()
            k.move(to: CGPoint(x: 30, y: 79))
            k.addCurve(to: CGPoint(x: 42, y: 56), control1: CGPoint(x: 30, y: 68), control2: CGPoint(x: 36, y: 62))
            k.addCurve(to: CGPoint(x: 25, y: 60), control1: CGPoint(x: 36, y: 56), control2: CGPoint(x: 30, y: 59))
            k.addCurve(to: CGPoint(x: 21, y: 50), control1: CGPoint(x: 19, y: 61), control2: CGPoint(x: 17, y: 54))
            k.addCurve(to: CGPoint(x: 36, y: 28), control1: CGPoint(x: 24, y: 44), control2: CGPoint(x: 30, y: 36))
            k.addLine(to: CGPoint(x: 38, y: 14))
            k.addLine(to: CGPoint(x: 46, y: 22))
            k.addCurve(to: CGPoint(x: 72, y: 62), control1: CGPoint(x: 66, y: 24), control2: CGPoint(x: 78, y: 44))
            k.addCurve(to: CGPoint(x: 70, y: 79), control1: CGPoint(x: 71, y: 68), control2: CGPoint(x: 70, y: 74))
            k.closeSubpath()
            a.parts = base() + [k]
            var m = Path(); m.move(to: CGPoint(x: 48, y: 28)); m.addCurve(to: CGPoint(x: 56, y: 68), control1: CGPoint(x: 64, y: 36), control2: CGPoint(x: 66, y: 54))
            a.lines = [m]
            a.dots = [(CGPoint(x: 37, y: 36), 2.4), (CGPoint(x: 22.5, y: 52), 1.5)]
        }
        return a
    }
}

struct PieceView: View {
    let piece: Piece
    let size: CGFloat

    private static let cache: [PieceArt] = [Kind.pawn, .knight, .bishop, .rook, .queen, .king].map { PieceArt.make($0) }

    var body: some View {
        let white = piece.side == .white
        let art = PieceView.cache[piece.kind.rawValue]
        Canvas { ctx, sz in
            let s = min(sz.width, sz.height) * 1.05 / 100
            let ox = (sz.width - 100 * s) / 2, oy = (sz.height - 100 * s) / 2 + sz.height * 0.01
            let t = CGAffineTransform(translationX: ox, y: oy).scaledBy(x: s, y: s)
            let top = white ? Color(red: 1, green: 1, blue: 1) : Color(red: 0.42, green: 0.42, blue: 0.47)
            let bottom = white ? Color(red: 0.74, green: 0.75, blue: 0.80) : Color(red: 0.07, green: 0.07, blue: 0.09)
            let ink = white ? Color(red: 0.10, green: 0.10, blue: 0.13) : Color.black
            let detail = white ? Color(red: 0.25, green: 0.25, blue: 0.3) : Color(red: 0.78, green: 0.78, blue: 0.84)
            let shading = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [top, bottom]),
                startPoint: CGPoint(x: ox + 20 * s, y: oy + 10 * s), endPoint: CGPoint(x: ox + 80 * s, y: oy + 95 * s))
            ctx.drawLayer { layer in
                layer.addFilter(.shadow(color: .black.opacity(0.35), radius: s * 2.2, x: 0, y: s * 1.6))
                for part in art.parts {
                    let p = part.applying(t)
                    layer.fill(p, with: shading)
                    layer.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: 1.7 * s, lineJoin: .round))
                }
            }
            for line in art.lines {
                ctx.stroke(line.applying(t), with: .color(detail), style: StrokeStyle(lineWidth: 1.5 * s, lineCap: .round, lineJoin: .round))
            }
            for (pt, r) in art.dots {
                let c = pt.applying(t)
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - r * s, y: c.y - r * s, width: 2 * r * s, height: 2 * r * s)),
                         with: .color(white ? ink : detail))
            }
        }
        .frame(width: size, height: size)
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
