import UIKit

/// Main puzzle engine coordinating piece generation and game logic
class PuzzleEngine {

    private let cutter = PuzzleCutter()

    /// Generate all puzzle pieces from an image
    /// - Parameters:
    ///   - image: Source image
    ///   - difficulty: Game difficulty
    ///   - puzzleFrame: Frame where puzzle will be displayed
    /// - Returns: Array of piece data ready for rendering
    func generatePuzzle(
        from image: UIImage,
        difficulty: Difficulty,
        puzzleFrame: CGRect
    ) -> [PuzzlePieceData] {
        // Prepare image to fit puzzle area
        let preparedImage = cutter.prepareImage(image, forSize: puzzleFrame.size)

        // Cut into pieces
        let pieces = cutter.cutImage(preparedImage, difficulty: difficulty)

        return pieces
    }

    /// Calculate the correct position for a piece in the puzzle area
    /// - Parameters:
    ///   - piece: Puzzle piece data
    ///   - difficulty: Game difficulty
    ///   - puzzleOrigin: Origin point of puzzle area
    ///   - pieceSize: Display size of each piece
    /// - Returns: Correct position for the piece center
    func correctPosition(
        for piece: PuzzlePieceData,
        difficulty: Difficulty,
        puzzleOrigin: CGPoint,
        pieceSize: CGSize
    ) -> CGPoint {
        let x = puzzleOrigin.x + CGFloat(piece.col) * pieceSize.width + pieceSize.width / 2
        let y = puzzleOrigin.y + CGFloat(piece.row) * pieceSize.height + pieceSize.height / 2
        return CGPoint(x: x, y: y)
    }

    /// Generate random scattered positions for pieces
    /// - Parameters:
    ///   - count: Number of pieces
    ///   - scatterArea: Area where pieces can be scattered
    ///   - pieceSize: Size of each piece (for boundary checking)
    /// - Returns: Array of random positions
    func generateScatteredPositions(
        count: Int,
        scatterArea: CGRect,
        pieceSize: CGSize
    ) -> [CGPoint] {
        var positions = [CGPoint]()

        let margin = max(pieceSize.width, pieceSize.height) / 2
        let safeArea = scatterArea.insetBy(dx: margin, dy: margin)

        for _ in 0..<count {
            let x = CGFloat.random(in: safeArea.minX...safeArea.maxX)
            let y = CGFloat.random(in: safeArea.minY...safeArea.maxY)
            positions.append(CGPoint(x: x, y: y))
        }

        return positions
    }

    /// Check if a piece is at its correct position
    /// - Parameters:
    ///   - currentPosition: Current piece position
    ///   - correctPosition: Target correct position
    ///   - threshold: Distance threshold for snapping
    /// - Returns: True if piece should snap to correct position
    func shouldSnap(
        currentPosition: CGPoint,
        correctPosition: CGPoint,
        threshold: CGFloat
    ) -> Bool {
        let distance = hypot(
            currentPosition.x - correctPosition.x,
            currentPosition.y - correctPosition.y
        )
        return distance <= threshold
    }

    /// Check if all pieces are correctly placed
    /// - Parameter pieces: Array of puzzle pieces
    /// - Returns: True if puzzle is complete
    func isPuzzleComplete(_ pieces: [PuzzlePiece]) -> Bool {
        return pieces.allSatisfy { $0.isPlaced }
    }

    /// Get hint: find the next piece that should be placed
    /// - Parameters:
    ///   - pieces: Current puzzle pieces
    ///   - prioritizeCorners: Whether to prioritize corner/edge pieces
    /// - Returns: ID of the piece to highlight, nil if all placed
    func getNextHintPiece(from pieces: [PuzzlePiece], prioritizeCorners: Bool = true) -> Int? {
        let unplacedPieces = pieces.filter { !$0.isPlaced }

        guard !unplacedPieces.isEmpty else { return nil }

        if prioritizeCorners {
            // First try corners
            if let corner = unplacedPieces.first(where: { isCornerPiece($0) }) {
                return corner.id
            }

            // Then edges
            if let edge = unplacedPieces.first(where: { isEdgePiece($0) }) {
                return edge.id
            }
        }

        // Return first unplaced piece
        return unplacedPieces.first?.id
    }

    private func isCornerPiece(_ piece: PuzzlePiece) -> Bool {
        let flatCount = [piece.edges.top, piece.edges.right, piece.edges.bottom, piece.edges.left]
            .filter { $0 == .flat }.count
        return flatCount >= 2
    }

    private func isEdgePiece(_ piece: PuzzlePiece) -> Bool {
        let flatCount = [piece.edges.top, piece.edges.right, piece.edges.bottom, piece.edges.left]
            .filter { $0 == .flat }.count
        return flatCount == 1
    }
}
