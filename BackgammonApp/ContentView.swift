import SwiftUI
import UniformTypeIdentifiers
import BackgammonEngine

struct ContentView: View {
    @State private var vm = GameViewModel()
    @State private var showingFilePicker = false

    var body: some View {
        ZStack {
            // Board fills the entire screen
            BoardView(vm: vm)
                .ignoresSafeArea()
                .disabled(vm.isAIThinking || vm.state.currentPlayer == .black)

            // Controls overlaid at the bottom
            VStack {
                Spacer()
                HStack(spacing: 16) {
                    Text(vm.statusMessage)
                        .font(.caption).bold()
                        .foregroundColor(statusColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(6)

                    if vm.state.currentPlayer == .white && vm.state.remainingDice.isEmpty && !vm.gameOver {
                        Button("Roll") { vm.humanRoll() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                    }

                    if vm.gameOver {
                        Button("New Game") { vm = GameViewModel() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                    }

                    Button("Load Model") { showingFilePicker = true }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(vm.isAIThinking)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.json]
        ) { result in
            if case .success(let url) = result {
                _ = url.startAccessingSecurityScopedResource()
                vm.loadModel(from: url)
                url.stopAccessingSecurityScopedResource()
            }
        }
        .task {
            if vm.state.currentPlayer == .black { await vm.aiPlay() }
        }
    }

    private var statusColor: Color {
        if vm.gameOver { return vm.statusMessage.contains("You win") ? .green : .red }
        if vm.isAIThinking { return .orange }
        return .white
    }
}
