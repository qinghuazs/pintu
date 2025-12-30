import Foundation

/// Puzzle difficulty levels
enum Difficulty: String, CaseIterable, Codable, Hashable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    case expert = "expert"

    /// Grid size (rows x columns)
    var gridSize: Int {
        switch self {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        case .expert: return 6
        }
    }

    /// Total number of puzzle pieces
    var pieceCount: Int {
        return gridSize * gridSize
    }

    /// Display name
    var displayName: String {
        switch self {
        case .easy: return "简单"
        case .medium: return "中等"
        case .hard: return "困难"
        case .expert: return "专家"
        }
    }

    /// Piece count description
    var pieceDescription: String {
        return "\(pieceCount) 块"
    }

    /// Snap threshold in points (easier = larger threshold)
    var snapThreshold: CGFloat {
        switch self {
        case .easy: return 40
        case .medium: return 35
        case .hard: return 30
        case .expert: return 25
        }
    }
}
