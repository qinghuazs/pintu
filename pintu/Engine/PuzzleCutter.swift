import UIKit

/// Cuts an image into puzzle pieces with jigsaw edges
class PuzzleCutter {

    private let edgeGenerator = EdgePathGenerator()

    /// Cut an image into puzzle pieces
    /// - Parameters:
    ///   - image: Source image to cut
    ///   - difficulty: Difficulty level determining grid size
    /// - Returns: Array of puzzle piece data with images and metadata
    func cutImage(_ image: UIImage, difficulty: Difficulty) -> [PuzzlePieceData] {
        let gridSize = difficulty.gridSize
        let edges = edgeGenerator.generateGridEdges(rows: gridSize, cols: gridSize)

        // Calculate piece dimensions
        let imageSize = image.size
        let pieceWidth = imageSize.width / CGFloat(gridSize)
        let pieceHeight = imageSize.height / CGFloat(gridSize)

        // Padding for tabs extending beyond piece bounds
        let padding = max(pieceWidth, pieceHeight) * 0.25

        var pieces = [PuzzlePieceData]()
        var pieceId = 0

        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let pieceEdges = edges[row][col]

                // Source rect in the original image (without padding)
                let sourceRect = CGRect(
                    x: CGFloat(col) * pieceWidth,
                    y: CGFloat(row) * pieceHeight,
                    width: pieceWidth,
                    height: pieceHeight
                )

                // Extended rect to include tab areas
                let extendedRect = CGRect(
                    x: sourceRect.minX - padding,
                    y: sourceRect.minY - padding,
                    width: sourceRect.width + padding * 2,
                    height: sourceRect.height + padding * 2
                )

                // Path rect within the extended image
                let pathRect = CGRect(
                    x: padding,
                    y: padding,
                    width: pieceWidth,
                    height: pieceHeight
                )

                // Generate piece path
                let piecePath = edgeGenerator.generatePiecePath(rect: pathRect, edges: pieceEdges)

                // Cut the piece image
                if let pieceImage = cutPieceImage(from: image, extendedRect: extendedRect, path: piecePath) {
                    let piece = PuzzlePieceData(
                        id: pieceId,
                        row: row,
                        col: col,
                        edges: pieceEdges,
                        image: pieceImage,
                        originalSize: CGSize(width: pieceWidth, height: pieceHeight),
                        extendedSize: extendedRect.size
                    )
                    pieces.append(piece)
                }

                pieceId += 1
            }
        }

        return pieces
    }

    /// Cut a single piece from the source image
    private func cutPieceImage(from source: UIImage, extendedRect: CGRect, path: UIBezierPath) -> UIImage? {
        let scale = source.scale
        let scaledRect = CGRect(
            x: extendedRect.origin.x * scale,
            y: extendedRect.origin.y * scale,
            width: extendedRect.width * scale,
            height: extendedRect.height * scale
        )

        // Crop the extended area from source
        guard let cgImage = source.cgImage,
              let croppedCGImage = cgImage.cropping(to: scaledRect) else {
            return nil
        }

        let croppedImage = UIImage(cgImage: croppedCGImage, scale: scale, orientation: source.imageOrientation)

        // Apply mask
        let renderer = UIGraphicsImageRenderer(size: extendedRect.size)
        let maskedImage = renderer.image { context in
            let ctx = context.cgContext

            // Clip to path
            path.addClip()

            // Draw the cropped image
            croppedImage.draw(in: CGRect(origin: .zero, size: extendedRect.size))
        }

        return maskedImage
    }

    /// Prepare image for puzzle using aspect-fill (covers entire target area)
    func prepareImageAspectFill(_ image: UIImage, forSize targetSize: CGSize) -> UIImage {
        // Fix orientation
        let fixedImage = fixImageOrientation(image)

        // 直接使用目标尺寸，确保图片完全覆盖拼图区域
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            // 计算 aspect-fill 的绘制区域
            let imageAspect = fixedImage.size.width / fixedImage.size.height
            let targetAspect = targetSize.width / targetSize.height

            var drawRect: CGRect
            if imageAspect > targetAspect {
                // 图片更宽，裁剪左右
                let height = targetSize.height
                let width = height * imageAspect
                let x = (targetSize.width - width) / 2
                drawRect = CGRect(x: x, y: 0, width: width, height: height)
            } else {
                // 图片更高，裁剪上下
                let width = targetSize.width
                let height = width / imageAspect
                let y = (targetSize.height - height) / 2
                drawRect = CGRect(x: 0, y: y, width: width, height: height)
            }

            fixedImage.draw(in: drawRect)
        }
    }

    /// Prepare image for puzzle (resize if needed, ensure proper orientation)
    func prepareImage(_ image: UIImage, forSize targetSize: CGSize) -> UIImage {
        // Fix orientation
        let fixedImage = fixImageOrientation(image)

        // Calculate aspect-fit size
        let aspectRatio = fixedImage.size.width / fixedImage.size.height
        var newSize = targetSize

        if aspectRatio > targetSize.width / targetSize.height {
            newSize.height = targetSize.width / aspectRatio
        } else {
            newSize.width = targetSize.height * aspectRatio
        }

        // Resize
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            fixedImage.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func fixImageOrientation(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }

        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { _ in
            image.draw(at: .zero)
        }
    }
}

/// Data for a single puzzle piece
struct PuzzlePieceData {
    let id: Int
    let row: Int
    let col: Int
    let edges: PieceEdges
    let image: UIImage
    let originalSize: CGSize
    let extendedSize: CGSize
}
