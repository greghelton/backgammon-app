import SwiftUI
import BackgammonEngine

/// Landscape backgammon board — White on bottom, Black on top.
///
/// Top    (left→right): 13 14 15 16 17 18 | BAR | 19 20 21 22 23 24
/// Bottom (left→right): 12 11 10  9  8  7 | BAR |  6  5  4  3  2  1
/// Right edge: bear-off zone (White tappable when valid)
struct BoardView: View {
    @Bindable var vm: GameViewModel

    private let topLeft:    [Int] = [12, 13, 14, 15, 16, 17]
    private let topRight:   [Int] = [18, 19, 20, 21, 22, 23]
    private let botLeft:    [Int] = [11, 10,  9,  8,  7,  6]
    private let botRight:   [Int] = [ 5,  4,  3,  2,  1,  0]

    var body: some View {
        GeometryReader { geo in
            let bearOffW    = geo.size.width * 0.08
            let boardW      = geo.size.width - bearOffW
            let pointW      = (boardW - barWidth) / 12
            let pointH      = (geo.size.height - midStripH) / 2
            let checkerSize = min(pointW * 0.82, pointH / 5.5)

            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.13, green: 0.50, blue: 0.13))

                HStack(spacing: 0) {
                    // ── Main board ───────────────────────────────────
                    VStack(spacing: 0) {
                        // Top half
                        HStack(spacing: 0) {
                            pointRow(indices: topLeft,  isTop: true,
                                     w: pointW, h: pointH, cs: checkerSize)
                            barView(isTop: true, h: pointH, cs: checkerSize)
                            pointRow(indices: topRight, isTop: true,
                                     w: pointW, h: pointH, cs: checkerSize)
                        }
                        .frame(height: pointH)

                        // Mid strip (dice)
                        diceStrip()
                            .frame(height: midStripH)
                            .background(Color.black.opacity(0.25))

                        // Bottom half
                        HStack(spacing: 0) {
                            pointRow(indices: botLeft,  isTop: false,
                                     w: pointW, h: pointH, cs: checkerSize)
                            barView(isTop: false, h: pointH, cs: checkerSize)
                            pointRow(indices: botRight, isTop: false,
                                     w: pointW, h: pointH, cs: checkerSize)
                        }
                        .frame(height: pointH)
                    }
                    .frame(width: boardW)

                    // ── Bear-off zone (right edge) ───────────────────
                    bearOffColumn(width: bearOffW)
                }
            }
        }
    }

    // MARK: - Sub-views

    private func pointRow(indices: [Int], isTop: Bool,
                          w: CGFloat, h: CGFloat, cs: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(indices, id: \.self) { idx in
                PointView(
                    pointIndex: idx,
                    state: vm.state,
                    isTop: isTop,
                    isHighlightedSource: vm.highlightedSources.contains(idx),
                    isHighlightedDest:   vm.highlightedDestinations.contains(idx),
                    isSelected:          vm.selectedSource == idx,
                    checkerSize: cs
                ) { vm.tap(pointIndex: idx) }
                .frame(width: w, height: h)
            }
        }
    }

    private func barView(isTop: Bool, h: CGFloat, cs: CGFloat) -> some View {
        let count = isTop ? vm.state.blackBar : vm.state.whiteBar
        let owner: CheckerOwner = isTop ? .black : .white
        let highlighted = !isTop && vm.highlightedSources.contains(CheckerMove.barIndex)

        return ZStack {
            Rectangle().fill(Color.brown.opacity(0.5))
            if highlighted { Color.yellow.opacity(0.4) }
            VStack(spacing: 2) {
                if count > 0 {
                    ForEach(0..<min(count, 4), id: \.self) { _ in
                        CheckerView(player: owner, size: cs * 0.85)
                    }
                    if count > 4 {
                        Text("+\(count-4)").font(.caption2).foregroundColor(.white)
                    }
                }
            }
        }
        .frame(width: barWidth, height: h)
        .contentShape(Rectangle())
        .onTapGesture { if !isTop { vm.tapBar() } }
    }

    private func diceStrip() -> some View {
        HStack(spacing: 8) {
            ForEach(Array(vm.state.remainingDice.enumerated()), id: \.offset) { _, die in
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(vm.state.currentPlayer == .white ? Color.white : Color.black)
                        .frame(width: 28, height: 28)
                    Text("\(die)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(vm.state.currentPlayer == .white ? .black : .white)
                }
            }
        }
    }

    private func bearOffColumn(width: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Black bear-off (top half)
            ZStack {
                Color.black.opacity(0.45)
                VStack(spacing: 3) {
                    Text("AI").font(.caption2).bold().foregroundColor(.white)
                    Text("\(vm.state.blackBorneOff)").font(.caption).bold().foregroundColor(.white)
                    pipColumn(count: vm.state.blackBorneOff, color: .black)
                }
                .padding(4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider().background(Color.white)

            // White bear-off (bottom half — tappable)
            ZStack {
                vm.bearOffHighlighted
                    ? Color.green.opacity(0.55)
                    : Color.white.opacity(0.2)
                VStack(spacing: 3) {
                    if vm.bearOffHighlighted {
                        Text("TAP").font(.system(size: 8, weight: .heavy)).foregroundColor(.white)
                        Text("OFF").font(.system(size: 8, weight: .heavy)).foregroundColor(.white)
                    } else {
                        Text("You").font(.caption2).bold().foregroundColor(.white)
                        Text("\(vm.state.whiteBorneOff)").font(.caption).bold().foregroundColor(.white)
                    }
                    pipColumn(count: vm.state.whiteBorneOff, color: .white)
                }
                .padding(4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { vm.tapBearOff() }
        }
        .frame(width: width)
    }

    private func pipColumn(count: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            ForEach(0..<15, id: \.self) { i in
                Circle()
                    .fill(i < count ? color : Color.gray.opacity(0.3))
                    .frame(width: 5, height: 5)
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 0.5))
            }
        }
    }

    // MARK: - Constants
    private let barWidth:  CGFloat = 30
    private let midStripH: CGFloat = 36
}
