import SwiftUI

struct CheckerView: View {
    let player: CheckerOwner
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(player == .white ? Color.white : Color.black)
            .overlay(Circle().stroke(player == .white ? Color.gray : Color.white, lineWidth: 1.5))
            .frame(width: size, height: size)
            .shadow(radius: 1)
    }
}

enum CheckerOwner {
    case white, black
}
