import SwiftUI
import BackgammonEngine

@MainActor
@Observable
final class GameViewModel {

    // MARK: - Visible state

    var state: GameState = GameState()
    var selectedSource: Int? = nil        // point index (0-23), 24 for bar, or -1 for bear-off
    var highlightedSources: Set<Int> = []
    var highlightedDestinations: Set<Int> = []
    var statusMessage: String = "Your turn — tap Roll"
    var isAIThinking: Bool = false
    var gameOver: Bool = false
    var lastAIMoves: [CheckerMove] = []

    var bearOffHighlighted: Bool {
        highlightedDestinations.contains(CheckerMove.bearOffIndex)
    }

    // MARK: - Private

    private var network: NeuralNetwork = NeuralNetwork()
    private var partialState: GameState

    // MARK: - Init

    init() {
        partialState = GameState()
        tryLoadBundledModel()
    }

    // MARK: - Model loading

    func loadModel(from url: URL) {
        guard let data = try? Data(contentsOf: url),
              let m = try? JSONDecoder().decode(ModelData.self, from: data) else {
            statusMessage = "Model load failed — using untrained network"
            return
        }
        network = NeuralNetwork(w1: m.w1, b1: m.b1, w2: m.w2, b2: m.b2)
        statusMessage = "Model loaded. Your turn — tap Roll"
    }

    private func tryLoadBundledModel() {
        guard let url = Bundle.main.url(forResource: "backgammon", withExtension: "json") else { return }
        loadModel(from: url)
    }

    // MARK: - Human turn: roll

    func humanRoll() {
        guard state.currentPlayer == .white, state.remainingDice.isEmpty, !gameOver else { return }
        let dice = GameEngine.roll()
        state = GameEngine.applyRoll(dice, to: state)
        partialState = state
        updateHighlightedSources()
        statusMessage = "Rolled \(diceString). Choose a checker."
    }

    // MARK: - Human turn: tap a point or bar

    func tap(pointIndex: Int) {
        guard state.currentPlayer == .white,
              !partialState.remainingDice.isEmpty,
              !gameOver else { return }

        if let source = selectedSource {
            attemptMove(from: source, to: pointIndex)
        } else {
            attemptSelect(source: pointIndex)
        }
    }

    func tapBar() { tap(pointIndex: CheckerMove.barIndex) }

    func tapBearOff() { tap(pointIndex: CheckerMove.bearOffIndex) }

    // MARK: - AI turn

    func aiPlay() async {
        guard state.currentPlayer == .black, !gameOver else { return }
        isAIThinking = true
        statusMessage = "AI is thinking…"
        try? await Task.sleep(nanoseconds: 400_000_000)

        let dice = GameEngine.roll()
        state = GameEngine.applyRoll(dice, to: state)
        statusMessage = "AI rolled \(diceString)."
        try? await Task.sleep(nanoseconds: 600_000_000)

        let move = AIPlayer.bestMove(for: state, network: network)
        lastAIMoves = move.checkerMoves
        state = GameEngine.applyUnchecked(move, to: state)

        isAIThinking = false
        checkGameOver()

        if !gameOver {
            state = GameState(
                points: state.points,
                whiteBar: state.whiteBar, blackBar: state.blackBar,
                whiteBorneOff: state.whiteBorneOff, blackBorneOff: state.blackBorneOff,
                currentPlayer: .white, remainingDice: []
            )
            statusMessage = "Your turn — tap Roll"
        }
    }

    // MARK: - Private helpers

    private func attemptSelect(source: Int) {
        guard highlightedSources.contains(source) else { return }
        selectedSource = source
        highlightedDestinations = destinations(from: source, state: partialState)
        statusMessage = "Tap a destination."
    }

    private func attemptMove(from source: Int, to destination: Int) {
        guard highlightedDestinations.contains(destination) else {
            selectedSource = nil
            highlightedDestinations = []
            updateHighlightedSources()
            statusMessage = "Choose a checker."
            return
        }

        let legalMoves = MoveGenerator.legalMoves(for: partialState)
        guard let match = legalMoves.first(where: {
            $0.checkerMoves.first?.from == source &&
            $0.checkerMoves.first?.to == destination
        }) else { return }

        let cm = match.checkerMoves[0]
        var next = partialState
        GameEngine.applyCheckerMove(cm, player: .white, to: &next)

        if let idx = next.remainingDice.firstIndex(of: cm.die) {
            next.remainingDice.remove(at: idx)
        }
        partialState = next
        selectedSource = nil
        highlightedDestinations = []

        if partialState.remainingDice.isEmpty || MoveGenerator.legalMoves(for: partialState).allSatisfy({ $0.isEmpty }) {
            state = GameState(
                points: partialState.points,
                whiteBar: partialState.whiteBar, blackBar: partialState.blackBar,
                whiteBorneOff: partialState.whiteBorneOff, blackBorneOff: partialState.blackBorneOff,
                currentPlayer: .black, remainingDice: []
            )
            checkGameOver()
            if !gameOver { Task { await aiPlay() } }
        } else {
            state = partialState
            updateHighlightedSources()
            statusMessage = "Dice left: \(partialState.remainingDice). Choose a checker."
        }
    }

    private func updateHighlightedSources() {
        let moves = MoveGenerator.legalMoves(for: partialState)
        highlightedSources = Set(moves.compactMap { $0.checkerMoves.first?.from })
    }

    private func destinations(from source: Int, state: GameState) -> Set<Int> {
        let moves = MoveGenerator.legalMoves(for: state)
        return Set(moves.compactMap { move -> Int? in
            guard let first = move.checkerMoves.first, first.from == source else { return nil }
            return first.to  // includes bearOffIndex (-1)
        })
    }

    private func checkGameOver() {
        if let winner = state.winner {
            gameOver = true
            statusMessage = winner == .white ? "You win! 🎉" : "AI wins."
        }
    }

    private var diceString: String {
        state.remainingDice.map(String.init).joined(separator: "-")
    }
}

private struct ModelData: Codable {
    let w1, b1, w2, b2: [Double]
}
