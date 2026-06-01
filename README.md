# BackgammonApp

A backgammon game with a trained AI opponent, built with SwiftUI for iPhone.

## Projects

| Project | Description |
|---|---|
| **BackgammonEngine** | Complete Swift game engine with legal move generation, all backgammon rules, and a TD(λ) neural network |
| **BackgammonTrainer** | Self-play training harness — runs 500,000 episodes in under 50 minutes on an M4 MacBook Pro |
| **BackgammonApp** | SwiftUI iPhone game where you play against the trained AI |

## Setup

Set the default developer toolchain:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```

## Training the AI Model

```bash
cd /Users/gregh/dev/src/xcode/Backgammon
swift run -c release BackgammonTrainer ~/downloads/models/backgammon_v2.json
```

## Running the Game in the iPhone Simulator

1. Select an iPhone simulator from the Xcode toolbar
2. Press **Cmd+R** to build and run

## Loading the Trained Model

The game prompts you to load the trained model so the AI plays well:

1. After the app launches in the simulator, tap **Load Model**
2. Navigate to `~/downloads/models/backgammon_v1.json`
3. Tap **Roll Dice** to start your first game
