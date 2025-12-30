import SpriteKit
import UIKit

/// SpriteKit node representing a single puzzle piece
class PuzzlePieceNode: SKSpriteNode {

    // MARK: - Properties

    let pieceId: Int
    let row: Int
    let col: Int
    let edges: PieceEdges
    let correctPosition: CGPoint

    var isPlaced: Bool = false {
        didSet {
            // Visual feedback when placed
            if isPlaced {
                alpha = 1.0
                // Remove shadow when placed
                shadowNode?.removeFromParent()
                shadowNode = nil
            }
        }
    }

    private var shadowNode: SKSpriteNode?

    // MARK: - Initialization

    init(pieceData: PuzzlePieceData, correctPosition: CGPoint, displaySize: CGSize) {
        self.pieceId = pieceData.id
        self.row = pieceData.row
        self.col = pieceData.col
        self.edges = pieceData.edges
        self.correctPosition = correctPosition

        // Create texture from piece image
        let texture = SKTexture(image: pieceData.image)

        // 根据实际的 extendedSize / originalSize 比例计算显示尺寸
        let scaleX = pieceData.extendedSize.width / pieceData.originalSize.width
        let scaleY = pieceData.extendedSize.height / pieceData.originalSize.height

        let extendedDisplaySize = CGSize(
            width: displaySize.width * scaleX,
            height: displaySize.height * scaleY
        )

        super.init(texture: texture, color: .clear, size: extendedDisplaySize)

        setupShadow()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupShadow() {
        // Create shadow effect
        guard let texture = self.texture else { return }

        shadowNode = SKSpriteNode(texture: texture, size: self.size)
        shadowNode?.color = .black
        shadowNode?.colorBlendFactor = 1.0
        shadowNode?.alpha = 0.3
        shadowNode?.position = CGPoint(x: 4, y: -4)
        shadowNode?.zPosition = -1

        if let shadow = shadowNode {
            addChild(shadow)
        }
    }

    // MARK: - Interaction

    override func contains(_ p: CGPoint) -> Bool {
        // Convert point to local coordinates
        let localPoint = CGPoint(
            x: p.x - position.x + size.width / 2,
            y: p.y - position.y + size.height / 2
        )

        // Check if within bounds
        let bounds = CGRect(origin: .zero, size: size)
        guard bounds.contains(localPoint) else { return false }

        // For more accurate hit testing, could check pixel alpha
        // For now, use simple bounds check
        return true
    }

    // MARK: - Animation Helpers

    func animatePickup() {
        let scaleUp = SKAction.scale(to: 1.1, duration: 0.1)
        let liftShadow = SKAction.run { [weak self] in
            self?.shadowNode?.position = CGPoint(x: 8, y: -8)
            self?.shadowNode?.alpha = 0.4
        }
        run(SKAction.group([scaleUp, liftShadow]))
    }

    func animateDrop() {
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        let dropShadow = SKAction.run { [weak self] in
            self?.shadowNode?.position = CGPoint(x: 4, y: -4)
            self?.shadowNode?.alpha = 0.3
        }
        run(SKAction.group([scaleDown, dropShadow]))
    }

    func animateSnap(to position: CGPoint, completion: (() -> Void)? = nil) {
        let moveAction = SKAction.move(to: position, duration: 0.15)
        moveAction.timingMode = .easeOut

        let scaleAction = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.07)
        ])

        let group = SKAction.group([moveAction, scaleAction])

        run(group) {
            completion?()
        }
    }

    func highlightAsHint() {
        let pulseAction = SKAction.sequence([
            SKAction.colorize(with: .yellow, colorBlendFactor: 0.3, duration: 0.3),
            SKAction.colorize(withColorBlendFactor: 0, duration: 0.3)
        ])
        run(SKAction.repeat(pulseAction, count: 3))
    }
}
