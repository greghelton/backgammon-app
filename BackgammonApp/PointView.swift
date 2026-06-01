import SwiftUI
import BackgammonEngine

/// A single triangular point with stacked checkers.
/// `isTop` true  → checkers hang downward from the top edge
/// `isTop` false → checkers rise upward from the bottom edge
struct PointView: View {
    let pointIndex: Int
    let state: GameState
    let isTop: Bool
    let isHighlightedSource: Bool
    let isHighlightedDest: Bool
    let isSelected: Bool
    let checkerSize: CGFloat
    let onTap: () -> Void

    private var raw: Int   { state.points[pointIndex] }
    private var count: Int { abs(raw) }
    private var owner: CheckerOwner? {
        if raw > 0 { return .white }
        if raw < 0 { return .black }
        return nil
    }
    private var pointNumber: Int { pointIndex + 1 }

    var body: some View {
        ZStack(alignment: isTop ? .top : .bottom) {
            TriangleShape(direction: isTop ? .down : .up)
                .fill(pointNumber % 2 == 0 ? Color.brown : Color(red: 0.7, green: 0.1, blue: 0.1))
                .opacity(0.75)

            if isHighlightedSource || isSelected {
                TriangleShape(direction: isTop ? .down : .up)
                    .fill(Color.yellow.opacity(isSelected ? 0.6 : 0.35))
            }
            if isHighlightedDest {
                TriangleShape(direction: isTop ? .down : .up)
                    .fill(Color.green.opacity(0.45))
            }

            if let owner {
                VStack(spacing: 1) {
                    let shown = min(count, 5)
                    ForEach(0..<shown, id: \.self) { _ in
                        CheckerView(player: owner, size: checkerSize)
                    }
                    if count > 5 {
                        Text("\(count)")
                            .font(.system(size: checkerSize * 0.45, weight: .bold))
                            .foregroundColor(owner == .white ? .black : .white)
                    }
                }
                .padding(isTop ? .top : .bottom, 2)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

// MARK: - Triangle shape

struct TriangleShape: Shape {
    enum Direction { case up, down, left, right }
    let direction: Direction

    func path(in rect: CGRect) -> Path {
        var p = Path()
        switch direction {
        case .down:
            p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        case .up:
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        case .right:
            p.move(to: CGPoint(x: rect.maxX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        case .left:
            p.move(to: CGPoint(x: rect.minX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        }
        p.closeSubpath()
        return p
    }
}
