import SwiftUI
import SpriteKit

/// Container view that hosts the SpriteKit game scene
struct GameContainerView: View {
    let config: GameConfig
    @Binding var navigationPath: NavigationPath
    @StateObject private var gameState = GameStateManager()
    @State private var showPauseMenu = false
    @State private var showHintOverlay = false
    @State private var showCompletionView = false
    @State private var gameScene: GameScene?
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Top bar
                    GameTopBar(
                        elapsedTime: gameState.elapsedTime,
                        onPause: { showPauseMenu = true },
                        onHint: { showHintOverlay = true }
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                    // Game scene
                    SpriteView(scene: getOrCreateGameScene(size: CGSize(
                        width: geometry.size.width,
                        height: geometry.size.height - 80
                    )))
                    .ignoresSafeArea(edges: .bottom)
                }

                // Pause menu overlay
                if showPauseMenu {
                    PauseMenuOverlay(
                        onResume: { showPauseMenu = false },
                        onRestart: { restartGame() },
                        onQuit: { navigationPath = NavigationPath() }
                    )
                }

                // Hint overlay (show original image)
                if showHintOverlay {
                    HintOverlay(
                        puzzleImage: config.image,
                        onDismiss: { showHintOverlay = false }
                    )
                }

                // Completion view
                if showCompletionView {
                    CompletionOverlay(
                        time: gameState.elapsedTime,
                        difficulty: config.difficulty,
                        onPlayAgain: { restartGame() },
                        onHome: { navigationPath = NavigationPath() }
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            gameState.startTimer()
        }
        .onDisappear {
            gameState.stopTimer()
        }
    }

    private func getOrCreateGameScene(size: CGSize) -> GameScene {
        if let existingScene = gameScene {
            return existingScene
        }

        let scene = GameScene(size: size)
        scene.scaleMode = .resizeFill
        scene.gameConfig = config
        scene.onPuzzleCompleted = {
            gameState.stopTimer()
            saveGameRecord()
            showCompletionView = true
        }

        // Save reference for later use
        DispatchQueue.main.async {
            self.gameScene = scene
        }

        return scene
    }

    private func restartGame() {
        showPauseMenu = false
        showCompletionView = false
        gameState.reset()
        gameState.startTimer()

        // Reset puzzle pieces to scattered positions
        gameScene?.resetPuzzle()
    }

    private func saveGameRecord() {
        let record = GameRecord(
            imageIdentifier: config.image.displayName,
            difficulty: config.difficulty,
            completionTime: gameState.elapsedTime,
            hintsUsed: gameState.hintsUsed
        )
        modelContext.insert(record)
    }
}

/// Top bar with timer, pause and hint buttons
struct GameTopBar: View {
    let elapsedTime: TimeInterval
    let onPause: () -> Void
    let onHint: () -> Void

    var body: some View {
        HStack {
            // Timer
            HStack(spacing: 8) {
                Image(systemName: "clock")
                Text(formatTime(elapsedTime))
                    .monospacedDigit()
            }
            .font(.title2.weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color(hex: "0f3460"))
            .cornerRadius(10)

            Spacer()

            // Hint button
            Button(action: onHint) {
                Image(systemName: "lightbulb.fill")
                    .font(.title2)
                    .foregroundColor(.yellow)
                    .padding(12)
                    .background(Color(hex: "0f3460"))
                    .cornerRadius(10)
            }

            // Pause button
            Button(action: onPause) {
                Image(systemName: "pause.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color(hex: "0f3460"))
                    .cornerRadius(10)
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

/// Pause menu overlay
struct PauseMenuOverlay: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onQuit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("游戏暂停")
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(.white)

                VStack(spacing: 16) {
                    PauseButton(title: "继续游戏", icon: "play.fill", color: Color(hex: "e94560"), action: onResume)
                    PauseButton(title: "重新开始", icon: "arrow.counterclockwise", color: Color(hex: "0f3460"), action: onRestart)
                    PauseButton(title: "返回主页", icon: "house.fill", color: Color(hex: "533483"), action: onQuit)
                }
            }
            .padding(40)
            .background(Color(hex: "16213e"))
            .cornerRadius(20)
        }
    }
}

struct PauseButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.title3.weight(.semibold))
            .foregroundColor(.white)
            .frame(width: 200)
            .padding(.vertical, 14)
            .background(color)
            .cornerRadius(10)
        }
    }
}

/// Hint overlay showing original image
struct HintOverlay: View {
    let puzzleImage: PuzzleImage
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 20) {
                Text("原图提示")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)

                // Display image based on type
                Group {
                    switch puzzleImage {
                    case .builtin(let name):
                        Image(name)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .userSaved(let id):
                        if let uiImage = ImageService.shared.loadUserImage(id: id) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else {
                            Text("图片加载失败")
                                .foregroundColor(.white.opacity(0.5))
                        }
                    case .custom(let data):
                        if let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else {
                            Text("图片加载失败")
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .frame(maxWidth: 500, maxHeight: 400)
                .cornerRadius(12)

                Text("点击任意位置关闭")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }
}

/// Completion overlay
struct CompletionOverlay: View {
    let time: TimeInterval
    let difficulty: Difficulty
    let onPlayAgain: () -> Void
    let onHome: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 30) {
                // Trophy icon
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.yellow)

                Text("恭喜完成!")
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(.white)

                // Stats
                VStack(spacing: 12) {
                    StatRow(label: "用时", value: formatTime(time))
                    StatRow(label: "难度", value: difficulty.displayName)
                }
                .padding()
                .background(Color(hex: "0f3460"))
                .cornerRadius(12)

                // Buttons
                HStack(spacing: 20) {
                    Button(action: onPlayAgain) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("再玩一次")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color(hex: "e94560"))
                        .cornerRadius(10)
                    }

                    Button(action: onHome) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("返回主页")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color(hex: "533483"))
                        .cornerRadius(10)
                    }
                }
            }
            .padding(40)
            .background(Color(hex: "16213e"))
            .cornerRadius(20)
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(width: 150)
    }
}

#Preview {
    GameContainerView(
        config: GameConfig(image: .builtin(name: "test"), difficulty: .medium),
        navigationPath: .constant(NavigationPath())
    )
}
