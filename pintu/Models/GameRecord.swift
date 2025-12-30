import Foundation
import SwiftData

/// Game completion record for leaderboard
@Model
final class GameRecord {
    var id: UUID
    var imageIdentifier: String
    var difficulty: String
    var completionTime: TimeInterval
    var completedAt: Date
    var hintsUsed: Int

    init(
        imageIdentifier: String,
        difficulty: Difficulty,
        completionTime: TimeInterval,
        hintsUsed: Int = 0
    ) {
        self.id = UUID()
        self.imageIdentifier = imageIdentifier
        self.difficulty = difficulty.rawValue
        self.completionTime = completionTime
        self.completedAt = Date()
        self.hintsUsed = hintsUsed
    }

    /// Get difficulty enum from stored string
    var difficultyLevel: Difficulty {
        return Difficulty(rawValue: difficulty) ?? .medium
    }

    /// Formatted completion time
    var formattedTime: String {
        let minutes = Int(completionTime) / 60
        let seconds = Int(completionTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

/// Game save state for resuming
@Model
final class GameSave {
    var id: UUID
    var imageIdentifier: String
    var difficulty: String
    var elapsedTime: TimeInterval
    var piecePositions: Data
    var savedAt: Date

    init(
        imageIdentifier: String,
        difficulty: Difficulty,
        elapsedTime: TimeInterval,
        piecePositions: Data
    ) {
        self.id = UUID()
        self.imageIdentifier = imageIdentifier
        self.difficulty = difficulty.rawValue
        self.elapsedTime = elapsedTime
        self.piecePositions = piecePositions
        self.savedAt = Date()
    }

    var difficultyLevel: Difficulty {
        return Difficulty(rawValue: difficulty) ?? .medium
    }
}
