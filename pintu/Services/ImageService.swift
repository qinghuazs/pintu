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


    // MARK: - User Saved Images
    
    /// Directory for storing user saved images
    private var userImagesDirectory: URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let userImagesDir = documentsDirectory.appendingPathComponent("UserImages", isDirectory: true)
        
        // Create directory if it doesn't exist
        if !FileManager.default.fileExists(atPath: userImagesDir.path) {
            try? FileManager.default.createDirectory(at: userImagesDir, withIntermediateDirectories: true)
        }
        
        return userImagesDir
    }
    
    /// Get all user saved image IDs
    func getUserSavedImageIds() -> [String] {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: userImagesDirectory.path) else {
            return []
        }
        
        return files
            .filter { $0.hasSuffix(".jpg") || $0.hasSuffix(".png") }
            .map { String($0.dropLast(4)) } // Remove extension
            .sorted { $0 > $1 } // Sort by newest first (UUID contains timestamp)
    }
    
    /// Save image from photo library to user images
    func saveUserImage(_ data: Data) -> String? {
        let imageId = UUID().uuidString
        let fileURL = userImagesDirectory.appendingPathComponent("\(imageId).jpg")
        
        // Compress and save as JPEG
        guard let image = UIImage(data: data),
              let jpegData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        do {
            try jpegData.write(to: fileURL)
            return imageId
        } catch {
            print("Error saving user image: \(error)")
            return nil
        }
    }
    
    /// Load user saved image by ID
    func loadUserImage(id: String) -> UIImage? {
        // Check cache first
        let cacheKey = "user_\(id)"
        if let cached = imageCache.object(forKey: cacheKey as NSString) {
            return cached
        }
        
        // Try loading with different extensions
        for ext in ["jpg", "png"] {
            let fileURL = userImagesDirectory.appendingPathComponent("\(id).\(ext)")
            if let data = try? Data(contentsOf: fileURL),
               let image = UIImage(data: data) {
                // Cache and return
                imageCache.setObject(image, forKey: cacheKey as NSString)
                return image
            }
        }
        
        return nil
    }
    
    /// Delete user saved image by ID
    func deleteUserImage(id: String) -> Bool {
        // Remove from cache
        let cacheKey = "user_\(id)"
        imageCache.removeObject(forKey: cacheKey as NSString)
        
        // Try deleting with different extensions
        for ext in ["jpg", "png"] {
            let fileURL = userImagesDirectory.appendingPathComponent("\(id).\(ext)")
            if FileManager.default.fileExists(atPath: fileURL.path) {
                do {
                    try FileManager.default.removeItem(at: fileURL)
                    return true
                } catch {
                    print("Error deleting user image: \(error)")
                    return false
                }
            }
        }
        
        return false
    }
}
