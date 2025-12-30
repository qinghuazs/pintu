import UIKit
import SwiftUI

// MARK: - CGPoint Extensions

extension CGPoint {
    /// Calculate distance to another point
    func distance(to point: CGPoint) -> CGFloat {
        return hypot(x - point.x, y - point.y)
    }

    /// Add two points
    static func + (lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    /// Subtract two points
    static func - (lhs: CGPoint, rhs: CGPoint) -> CGPoint {
        return CGPoint(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    /// Multiply point by scalar
    static func * (point: CGPoint, scalar: CGFloat) -> CGPoint {
        return CGPoint(x: point.x * scalar, y: point.y * scalar)
    }
}

// MARK: - CGSize Extensions

extension CGSize {
    /// Calculate aspect ratio
    var aspectRatio: CGFloat {
        guard height > 0 else { return 0 }
        return width / height
    }

    /// Scale size by factor
    func scaled(by factor: CGFloat) -> CGSize {
        return CGSize(width: width * factor, height: height * factor)
    }
}

// MARK: - CGRect Extensions

extension CGRect {
    /// Center point of the rect
    var center: CGPoint {
        return CGPoint(x: midX, y: midY)
    }

    /// Create rect from center and size
    init(center: CGPoint, size: CGSize) {
        self.init(
            x: center.x - size.width / 2,
            y: center.y - size.height / 2,
            width: size.width,
            height: size.height
        )
    }
}

// MARK: - Array Extensions

extension Array {
    /// Safely access element at index
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }

    /// Shuffle and return new array
    func shuffled() -> [Element] {
        var result = self
        result.shuffle()
        return result
    }
}

// MARK: - TimeInterval Extensions

extension TimeInterval {
    /// Format as MM:SS string
    var formattedTime: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Format as MM:SS.ms string
    var formattedTimeWithMilliseconds: String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        let milliseconds = Int((self.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
}

// MARK: - UIImage Extensions

extension UIImage {
    /// Create a solid color image
    static func solidColor(_ color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// Resize image to fit within size
    func resized(to targetSize: CGSize) -> UIImage {
        let aspectRatio = size.width / size.height
        var newSize = targetSize

        if aspectRatio > targetSize.width / targetSize.height {
            newSize.height = targetSize.width / aspectRatio
        } else {
            newSize.width = targetSize.height * aspectRatio
        }

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

// MARK: - View Extensions

extension View {
    /// Apply corner radius to specific corners
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

/// Custom shape for specific corner rounding
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Data Extensions

extension Data {
    /// Encode Codable object to Data
    static func encode<T: Encodable>(_ value: T) -> Data? {
        return try? JSONEncoder().encode(value)
    }

    /// Decode Data to Codable object
    func decode<T: Decodable>(_ type: T.Type) -> T? {
        return try? JSONDecoder().decode(type, from: self)
    }
}
