import Foundation
import Combine

/// Manages game state including timer and hints
class GameStateManager: ObservableObject {

    // MARK: - Published Properties

    @Published var elapsedTime: TimeInterval = 0
    @Published var hintsUsed: Int = 0
    @Published var isPaused: Bool = false

    // MARK: - Private Properties

    private var timer: Timer?
    private var startTime: Date?
    private var pausedTime: TimeInterval = 0

    // MARK: - Timer Control

    func startTimer() {
        guard timer == nil else { return }

        startTime = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateElapsedTime()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func pauseTimer() {
        guard !isPaused else { return }
        isPaused = true
        pausedTime = elapsedTime
        stopTimer()
    }

    func resumeTimer() {
        guard isPaused else { return }
        isPaused = false
        startTime = Date().addingTimeInterval(-pausedTime)
        startTimer()
    }

    func reset() {
        stopTimer()
        elapsedTime = 0
        hintsUsed = 0
        isPaused = false
        pausedTime = 0
        startTime = nil
    }

    // MARK: - Hints

    func useHint() {
        hintsUsed += 1
    }

    // MARK: - Private Methods

    private func updateElapsedTime() {
        guard let start = startTime else { return }
        elapsedTime = Date().timeIntervalSince(start)
    }

    // MARK: - Save/Load State

    func saveState() -> GameStateData {
        return GameStateData(
            elapsedTime: elapsedTime,
            hintsUsed: hintsUsed
        )
    }

    func loadState(_ data: GameStateData) {
        elapsedTime = data.elapsedTime
        hintsUsed = data.hintsUsed
        pausedTime = data.elapsedTime
    }
}

/// Serializable game state data
struct GameStateData: Codable {
    let elapsedTime: TimeInterval
    let hintsUsed: Int
}
