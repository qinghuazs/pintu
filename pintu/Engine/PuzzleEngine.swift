import UIKit

/// Result of puzzle generation
struct PuzzleGenerationResult {
    let pieces: [PuzzlePieceData]
    let actualImageSize: CGSize  // 实际处理后的图片尺寸
    let pieceSize: CGSize        // 单个拼图块的原始尺寸（不含 padding）
}

/// Main puzzle engine coordinating piece generation and game logic
class PuzzleEngine {

    private let cutter = PuzzleCutter()

    /// Generate all puzzle pieces from an image
    /// - Parameters:
    ///   - image: Source image
    ///   - difficulty: Game difficulty
    ///   - puzzleFrame: Frame where puzzle will be displayed
    /// - Returns: PuzzleGenerationResult containing pieces and size info
    func generatePuzzle(
        from image: UIImage,
        difficulty: Difficulty,
        puzzleFrame: CGRect
    ) -> PuzzleGenerationResult {
        // 使用 aspect-fill 确保图片完全覆盖 puzzleFrame
        let preparedImage = cutter.prepareImageAspectFill(image, forSize: puzzleFrame.size)

        // Cut into pieces
        let pieces = cutter.cutImage(preparedImage, difficulty: difficulty)

        let gridSize = difficulty.gridSize
        let pieceSize = CGSize(
            width: preparedImage.size.width / CGFloat(gridSize),
            height: preparedImage.size.height / CGFloat(gridSize)
        )

        return PuzzleGenerationResult(
            pieces: pieces,
            actualImageSize: preparedImage.size,
            pieceSize: pieceSize
        )
    }

    /// Calculate the correct position for a piece in the puzzle area
    func correctPosition(
        for piece: PuzzlePieceData,
        puzzleOrigin: CGPoint,
        pieceSize: CGSize
    ) -> CGPoint {
        let x = puzzleOrigin.x + CGFloat(piece.col) * pieceSize.width + pieceSize.width / 2
        let y = puzzleOrigin.y + CGFloat(piece.row) * pieceSize.height + pieceSize.height / 2
        return CGPoint(x: x, y: y)
    }

    /// Generate random scattered positions for pieces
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
    func isPuzzleComplete(_ pieces: [PuzzlePiece]) -> Bool {
        return pieces.allSatisfy { $0.isPlaced }
    }

    /// Get hint: find the next piece that should be placed
    func getNextHintPiece(from pieces: [PuzzlePiece], prioritizeCorners: Bool = true) -> Int? {
        let unplacedPieces = pieces.filter { !$0.isPlaced }

        guard !unplacedPieces.isEmpty else { return nil }

        if prioritizeCorners {
            if let corner = unplacedPieces.first(where: { isCornerPiece($0) }) {
                return corner.id
            }
            if let edge = unplacedPieces.first(where: { isEdgePiece($0) }) {
                return edge.id
            }
        }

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
