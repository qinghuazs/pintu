import UIKit
import SwiftUI
import PhotosUI

/// Service for loading and caching images
class ImageService {

    static let shared = ImageService()

    private let imageCache = NSCache<NSString, UIImage>()

    private init() {
        imageCache.countLimit = 20
    }

    // MARK: - Built-in Images

    /// List of built-in puzzle images
    static let builtinImageNames: [String] = [
        "puzzle_nature_1",
        "puzzle_nature_2",
        "puzzle_animal_1",
        "puzzle_animal_2",
        "puzzle_city_1",
        "puzzle_art_1"
    ]

    /// Load a built-in image by name
    func loadBuiltinImage(named name: String) -> UIImage? {
        // Check cache first
        if let cached = imageCache.object(forKey: name as NSString) {
            return cached
        }

        // Load from bundle
        guard let image = UIImage(named: name) else {
            return nil
        }

        // Cache and return
        imageCache.setObject(image, forKey: name as NSString)
        return image
    }

    // MARK: - Custom Images

    /// Load image from data
    func loadImage(from data: Data) -> UIImage? {
        return UIImage(data: data)
    }

    /// Load image from PhotosPickerItem
    @MainActor
    func loadImage(from item: PhotosPickerItem) async -> UIImage? {
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                return nil
            }
            return UIImage(data: data)
        } catch {
            print("Error loading image: \(error)")
            return nil
        }
    }

    // MARK: - Image Processing

    /// Resize image to fit within max dimensions while maintaining aspect ratio
    func resizeImage(_ image: UIImage, maxSize: CGSize) -> UIImage {
        let aspectRatio = image.size.width / image.size.height
        var newSize = maxSize

        if aspectRatio > maxSize.width / maxSize.height {
            newSize.height = maxSize.width / aspectRatio
        } else {
            newSize.width = maxSize.height * aspectRatio
        }

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    /// Create a square thumbnail
    func createThumbnail(_ image: UIImage, size: CGFloat) -> UIImage {
        let targetSize = CGSize(width: size, height: size)
        let aspectRatio = image.size.width / image.size.height

        var drawRect: CGRect
        if aspectRatio > 1 {
            // Wider than tall
            let width = size * aspectRatio
            drawRect = CGRect(x: -(width - size) / 2, y: 0, width: width, height: size)
        } else {
            // Taller than wide
            let height = size / aspectRatio
            drawRect = CGRect(x: 0, y: -(height - size) / 2, width: size, height: height)
        }

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: drawRect)
        }
    }

    // MARK: - Cache Management

    func clearCache() {
        imageCache.removeAllObjects()
    }

    func cacheImage(_ image: UIImage, forKey key: String) {
        imageCache.setObject(image, forKey: key as NSString)
    }

    func cachedImage(forKey key: String) -> UIImage? {
        return imageCache.object(forKey: key as NSString)
    }
}
