import Foundation
import UIKit

/// Edge type for puzzle piece edges
enum EdgeType: Int, Codable {
    case flat = 0      // Flat edge (border pieces)
    case convex = 1    // Outward bump (tab)
    case concave = -1  // Inward notch (blank)

    /// Get the opposite edge type
    var opposite: EdgeType {
        switch self {
        case .flat: return .flat
        case .convex: return .concave
        case .concave: return .convex
        }
    }
}

/// Represents the four edges of a puzzle piece
struct PieceEdges: Codable, Hashable {
    let top: EdgeType
    let right: EdgeType
    let bottom: EdgeType
    let left: EdgeType
}

/// Represents a single puzzle piece
struct PuzzlePiece: Identifiable, Hashable {
    let id: Int
    let row: Int
    let col: Int
    let edges: PieceEdges
    let correctPosition: CGPoint
    var currentPosition: CGPoint
    var isPlaced: Bool

    /// Check if the piece is at its correct position within threshold
    func isAtCorrectPosition(threshold: CGFloat) -> Bool {
        let distance = hypot(currentPosition.x - correctPosition.x,
                           currentPosition.y - correctPosition.y)
        return distance <= threshold
    }

    static func == (lhs: PuzzlePiece, rhs: PuzzlePiece) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Image source for puzzle
enum PuzzleImage: Hashable {
    case builtin(name: String)
    case custom(data: Data)
    case userSaved(id: String)

    var displayName: String {
        switch self {
        case .builtin(let name):
            return name
        case .custom:
            return "自定义图片"
        case .userSaved(let id):
            return "我的图片_\(id.prefix(8))"
        }
    }
}
