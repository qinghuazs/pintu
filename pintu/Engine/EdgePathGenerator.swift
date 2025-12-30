import UIKit

/// Generates bezier paths for jigsaw puzzle edges
class EdgePathGenerator {

    /// Tab size as percentage of edge length
    private let tabSizeRatio: CGFloat = 0.20

    /// Tab neck width ratio
    private let neckWidthRatio: CGFloat = 0.10

    /// Generate a complete puzzle piece path
    /// - Parameters:
    ///   - rect: The bounding rect for the piece
    ///   - edges: Edge types for all four sides
    /// - Returns: UIBezierPath for the puzzle piece shape
    func generatePiecePath(rect: CGRect, edges: PieceEdges) -> UIBezierPath {
        let path = UIBezierPath()

        let topLeft = CGPoint(x: rect.minX, y: rect.minY)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)

        // Start from top-left
        path.move(to: topLeft)

        // Top edge (left to right)
        addEdge(to: path, from: topLeft, to: topRight, type: edges.top, direction: .horizontal)

        // Right edge (top to bottom)
        addEdge(to: path, from: topRight, to: bottomRight, type: edges.right, direction: .vertical)

        // Bottom edge (right to left)
        addEdge(to: path, from: bottomRight, to: bottomLeft, type: edges.bottom.opposite, direction: .horizontal)

        // Left edge (bottom to top)
        addEdge(to: path, from: bottomLeft, to: topLeft, type: edges.left.opposite, direction: .vertical)

        path.close()
        return path
    }

    private enum Direction {
        case horizontal
        case vertical
    }

    /// Add an edge with optional tab/blank to the path
    private func addEdge(to path: UIBezierPath, from start: CGPoint, to end: CGPoint, type: EdgeType, direction: Direction) {
        guard type != .flat else {
            path.addLine(to: end)
            return
        }

        let length = direction == .horizontal ?
            abs(end.x - start.x) : abs(end.y - start.y)

        let tabSize = length * tabSizeRatio
        let neckWidth = length * neckWidthRatio

        // Direction multiplier
        let sign: CGFloat = type == .convex ? 1.0 : -1.0

        // Calculate points along the edge
        switch direction {
        case .horizontal:
            let isLeftToRight = end.x > start.x
            let dirMult: CGFloat = isLeftToRight ? 1.0 : -1.0

            // First segment (flat)
            let p1 = CGPoint(x: start.x + dirMult * length * 0.35, y: start.y)
            path.addLine(to: p1)

            // Tab neck start
            let neckStart = CGPoint(x: p1.x + dirMult * neckWidth/2, y: start.y)

            // Tab curve points
            let tabTop = CGPoint(x: start.x + dirMult * length * 0.5, y: start.y - sign * tabSize)

            // Control points for smooth curve
            let cp1 = CGPoint(x: p1.x, y: start.y - sign * tabSize * 0.3)
            let cp2 = CGPoint(x: tabTop.x - dirMult * tabSize * 0.5, y: tabTop.y)
            let cp3 = CGPoint(x: tabTop.x + dirMult * tabSize * 0.5, y: tabTop.y)

            let p2 = CGPoint(x: start.x + dirMult * length * 0.65, y: start.y)
            let cp4 = CGPoint(x: p2.x, y: start.y - sign * tabSize * 0.3)

            // Draw the tab using cubic bezier curves
            path.addCurve(to: tabTop, controlPoint1: cp1, controlPoint2: cp2)
            path.addCurve(to: p2, controlPoint1: cp3, controlPoint2: cp4)

            // Final segment
            path.addLine(to: end)

        case .vertical:
            let isTopToBottom = end.y > start.y
            let dirMult: CGFloat = isTopToBottom ? 1.0 : -1.0

            // First segment
            let p1 = CGPoint(x: start.x, y: start.y + dirMult * length * 0.35)
            path.addLine(to: p1)

            // Tab curve points
            let tabSide = CGPoint(x: start.x + sign * tabSize, y: start.y + dirMult * length * 0.5)

            // Control points
            let cp1 = CGPoint(x: start.x + sign * tabSize * 0.3, y: p1.y)
            let cp2 = CGPoint(x: tabSide.x, y: tabSide.y - dirMult * tabSize * 0.5)
            let cp3 = CGPoint(x: tabSide.x, y: tabSide.y + dirMult * tabSize * 0.5)

            let p2 = CGPoint(x: start.x, y: start.y + dirMult * length * 0.65)
            let cp4 = CGPoint(x: start.x + sign * tabSize * 0.3, y: p2.y)

            // Draw curves
            path.addCurve(to: tabSide, controlPoint1: cp1, controlPoint2: cp2)
            path.addCurve(to: p2, controlPoint1: cp3, controlPoint2: cp4)

            // Final segment
            path.addLine(to: end)
        }
    }

    /// Generate edges for an entire puzzle grid
    /// - Parameters:
    ///   - rows: Number of rows
    ///   - cols: Number of columns
    /// - Returns: 2D array of PieceEdges
    func generateGridEdges(rows: Int, cols: Int) -> [[PieceEdges]] {
        var grid = [[PieceEdges]]()

        // Pre-generate horizontal edges (between rows)
        var horizontalEdges = [[EdgeType]]()
        for row in 0...rows {
            var rowEdges = [EdgeType]()
            for col in 0..<cols {
                if row == 0 || row == rows {
                    rowEdges.append(.flat)
                } else {
                    rowEdges.append(Bool.random() ? .convex : .concave)
                }
            }
            horizontalEdges.append(rowEdges)
        }

        // Pre-generate vertical edges (between columns)
        var verticalEdges = [[EdgeType]]()
        for row in 0..<rows {
            var rowEdges = [EdgeType]()
            for col in 0...cols {
                if col == 0 || col == cols {
                    rowEdges.append(.flat)
                } else {
                    rowEdges.append(Bool.random() ? .convex : .concave)
                }
            }
            verticalEdges.append(rowEdges)
        }

        // Build edges for each piece
        for row in 0..<rows {
            var rowPieces = [PieceEdges]()
            for col in 0..<cols {
                let edges = PieceEdges(
                    top: horizontalEdges[row][col],
                    right: verticalEdges[row][col + 1],
                    bottom: horizontalEdges[row + 1][col].opposite,
                    left: verticalEdges[row][col].opposite
                )
                rowPieces.append(edges)
            }
            grid.append(rowPieces)
        }

        return grid
    }
}
