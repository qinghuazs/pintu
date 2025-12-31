import SpriteKit
import UIKit

/// Main SpriteKit game scene for puzzle gameplay
class GameScene: SKScene {

    // MARK: - Properties

    var gameConfig: GameConfig?
    var onPuzzleCompleted: (() -> Void)?

    private let engine = PuzzleEngine()
    private var puzzlePieces: [PuzzlePieceNode] = []
    private var selectedPiece: PuzzlePieceNode?
    private var touchOffset: CGPoint = .zero

    // Layout
    private var puzzleArea: CGRect = .zero
    private var scatterArea: CGRect = .zero
    private var pieceDisplaySize: CGSize = .zero

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)

        backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.18, alpha: 1.0)

        setupLayout()
        setupPuzzle()
    }

    // MARK: - Setup

    private func setupLayout() {
        let margin: CGFloat = 40
        let puzzleAreaWidth = size.width * 0.55
        let puzzleAreaHeight = size.height - margin * 2

        // Puzzle target area (left side)
        puzzleArea = CGRect(
            x: margin,
            y: margin,
            width: puzzleAreaWidth,
            height: puzzleAreaHeight
        )

        // Scatter area for unplaced pieces (right side)
        scatterArea = CGRect(
            x: puzzleAreaWidth + margin * 2,
            y: margin,
            width: size.width - puzzleAreaWidth - margin * 3,
            height: puzzleAreaHeight
        )

        // Draw puzzle area border
        let border = SKShapeNode(rect: puzzleArea, cornerRadius: 12)
        border.strokeColor = UIColor(white: 1, alpha: 0.2)
        border.lineWidth = 2
        border.fillColor = UIColor(white: 1, alpha: 0.05)
        addChild(border)
    }


    /// Draw grid lines to show puzzle piece positions
    private func drawGridLines(gridSize: Int) {
        let cellWidth = puzzleArea.width / CGFloat(gridSize)
        let cellHeight = puzzleArea.height / CGFloat(gridSize)

        // Grid line style
        let lineColor = UIColor(white: 1, alpha: 0.3)
        let lineWidth: CGFloat = 1.0

        // Draw vertical lines
        for i in 1..<gridSize {
            let x = puzzleArea.minX + cellWidth * CGFloat(i)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: puzzleArea.minY))
            path.addLine(to: CGPoint(x: x, y: puzzleArea.maxY))

            let line = SKShapeNode(path: path)
            line.strokeColor = lineColor
            line.lineWidth = lineWidth
            line.zPosition = -1 // Behind puzzle pieces
            addChild(line)
        }

        // Draw horizontal lines
        for i in 1..<gridSize {
            let y = puzzleArea.minY + cellHeight * CGFloat(i)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: puzzleArea.minX, y: y))
            path.addLine(to: CGPoint(x: puzzleArea.maxX, y: y))

            let line = SKShapeNode(path: path)
            line.strokeColor = lineColor
            line.lineWidth = lineWidth
            line.zPosition = -1 // Behind puzzle pieces
            addChild(line)
        }
    }

    private func setupPuzzle() {
        guard let config = gameConfig else { return }

        // Draw grid lines for reference
        drawGridLines(gridSize: config.difficulty.gridSize)

        // Load image
        let image: UIImage
        switch config.image {
        case .builtin(let name):
            image = UIImage(named: name) ?? createPlaceholderImage()
        case .custom(let data):
            image = UIImage(data: data) ?? createPlaceholderImage()
        case .userSaved(let id):
            image = ImageService.shared.loadUserImage(id: id) ?? createPlaceholderImage()
        }

        // Generate puzzle pieces (image will be processed to fit puzzleArea)
        let result = engine.generatePuzzle(
            from: image,
            difficulty: config.difficulty,
            puzzleFrame: puzzleArea
        )

        // 使用实际处理后的尺寸计算每块拼图的显示尺寸
        let gridSize = config.difficulty.gridSize
        pieceDisplaySize = CGSize(
            width: puzzleArea.width / CGFloat(gridSize),
            height: puzzleArea.height / CGFloat(gridSize)
        )

        // Generate scattered positions
        let scatteredPositions = engine.generateScatteredPositions(
            count: result.pieces.count,
            scatterArea: scatterArea,
            pieceSize: pieceDisplaySize
        )

        // Create piece nodes
        for (index, pieceData) in result.pieces.enumerated() {
            let correctPos = engine.correctPosition(
                for: pieceData,
                puzzleOrigin: CGPoint(x: puzzleArea.minX, y: puzzleArea.minY),
                pieceSize: pieceDisplaySize
            )

            // Convert to SpriteKit coordinates (flip Y)
            let skCorrectPos = CGPoint(x: correctPos.x, y: size.height - correctPos.y)
            let skScatteredPos = CGPoint(
                x: scatteredPositions[index].x,
                y: size.height - scatteredPositions[index].y
            )

            let pieceNode = PuzzlePieceNode(
                pieceData: pieceData,
                correctPosition: skCorrectPos,
                displaySize: pieceDisplaySize
            )
            pieceNode.position = skScatteredPos
            pieceNode.zPosition = CGFloat(index)

            puzzlePieces.append(pieceNode)
            addChild(pieceNode)
        }
    }

    private func createPlaceholderImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 400))
        return renderer.image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(origin: .zero, size: CGSize(width: 400, height: 400)))
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Find topmost piece at touch location
        let touchedPieces = puzzlePieces.filter { $0.contains(location) && !$0.isPlaced }
        selectedPiece = touchedPieces.max(by: { $0.zPosition < $1.zPosition })

        if let piece = selectedPiece {
            // Bring to front
            piece.zPosition = 1000

            // Calculate touch offset
            touchOffset = CGPoint(
                x: piece.position.x - location.x,
                y: piece.position.y - location.y
            )

            // Scale up feedback
            piece.run(SKAction.scale(to: 1.1, duration: 0.1))
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let piece = selectedPiece else { return }
        let location = touch.location(in: self)

        piece.position = CGPoint(
            x: location.x + touchOffset.x,
            y: location.y + touchOffset.y
        )
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let piece = selectedPiece, let config = gameConfig else {
            selectedPiece = nil
            return
        }

        // Reset scale
        piece.run(SKAction.scale(to: 1.0, duration: 0.1))

        // Check if should snap
        let threshold = config.difficulty.snapThreshold
        if engine.shouldSnap(
            currentPosition: piece.position,
            correctPosition: piece.correctPosition,
            threshold: threshold
        ) {
            // Snap to correct position
            piece.run(SKAction.move(to: piece.correctPosition, duration: 0.15))
            piece.isPlaced = true
            piece.zPosition = 0

            // Play snap sound
            run(SKAction.playSoundFileNamed("snap.wav", waitForCompletion: false))

            // Check completion
            checkCompletion()
        } else {
            // Return to normal z-order
            piece.zPosition = CGFloat(piece.pieceId)
        }

        selectedPiece = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let piece = selectedPiece {
            piece.run(SKAction.scale(to: 1.0, duration: 0.1))
            piece.zPosition = CGFloat(piece.pieceId)
        }
        selectedPiece = nil
    }

    // MARK: - Game Logic

    private func checkCompletion() {
        let allPlaced = puzzlePieces.allSatisfy { $0.isPlaced }

        if allPlaced {
            // Celebration animation
            runCompletionAnimation()

            // Notify completion
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.onPuzzleCompleted?()
            }
        }
    }

    private func runCompletionAnimation() {
        // Flash all pieces
        for piece in puzzlePieces {
            let flash = SKAction.sequence([
                SKAction.colorize(with: .white, colorBlendFactor: 0.5, duration: 0.2),
                SKAction.colorize(withColorBlendFactor: 0, duration: 0.2)
            ])
            piece.run(flash)
        }

        // Play completion sound
        run(SKAction.playSoundFileNamed("complete.wav", waitForCompletion: false))
    }

    // MARK: - Public Methods

    /// Reset all pieces to scattered positions
    func resetPuzzle() {
        let scatteredPositions = engine.generateScatteredPositions(
            count: puzzlePieces.count,
            scatterArea: scatterArea,
            pieceSize: pieceDisplaySize
        )

        for (index, piece) in puzzlePieces.enumerated() {
            let skPos = CGPoint(
                x: scatteredPositions[index].x,
                y: size.height - scatteredPositions[index].y
            )
            piece.run(SKAction.move(to: skPos, duration: 0.3))
            piece.isPlaced = false
            piece.zPosition = CGFloat(index)
        }
    }

    /// Highlight hint piece
    func showHint() -> Int? {
        // Convert to PuzzlePiece for engine
        let pieces = puzzlePieces.map { node in
            PuzzlePiece(
                id: node.pieceId,
                row: node.row,
                col: node.col,
                edges: node.edges,
                correctPosition: node.correctPosition,
                currentPosition: node.position,
                isPlaced: node.isPlaced
            )
        }

        guard let hintId = engine.getNextHintPiece(from: pieces) else { return nil }

        // Highlight the piece
        if let hintPiece = puzzlePieces.first(where: { $0.pieceId == hintId }) {
            let highlight = SKAction.sequence([
                SKAction.scale(to: 1.2, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2),
                SKAction.scale(to: 1.2, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])
            hintPiece.run(highlight)

            // Also show where it should go
            let targetIndicator = SKShapeNode(circleOfRadius: 20)
            targetIndicator.position = hintPiece.correctPosition
            targetIndicator.fillColor = UIColor.yellow.withAlphaComponent(0.5)
            targetIndicator.strokeColor = .yellow
            targetIndicator.zPosition = 500
            addChild(targetIndicator)

            let fadeOut = SKAction.sequence([
                SKAction.wait(forDuration: 2),
                SKAction.fadeOut(withDuration: 0.5),
                SKAction.removeFromParent()
            ])
            targetIndicator.run(fadeOut)
        }

        return hintId
    }
}
