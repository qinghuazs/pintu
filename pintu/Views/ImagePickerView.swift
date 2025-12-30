import SwiftUI
import PhotosUI

/// Image selection view with built-in gallery and photo picker
struct ImagePickerView: View {
    @Binding var navigationPath: NavigationPath
    @State private var selectedDifficulty: Difficulty = .medium
    @State private var selectedImage: PuzzleImage?
    @State private var showPhotoPicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var userSavedImageIds: [String] = []
    @State private var showDeleteConfirmation = false
    @State private var imageToDelete: String?

    // Built-in images (placeholder names - add actual images to Assets)
    private let builtinImages = [
        "puzzle_nature_1",
        "puzzle_nature_2",
        "puzzle_animal_1",
        "puzzle_animal_2",
        "puzzle_city_1",
        "puzzle_art_1"
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                HStack(spacing: 0) {
                    // Left: Image Gallery
                    VStack(alignment: .leading, spacing: 20) {
                        Text("选择图片")
                            .font(.title.weight(.bold))
                            .foregroundColor(.white)

                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                // Photo library button
                                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(hex: "0f3460"))
                                            .aspectRatio(1, contentMode: .fit)

                                        VStack(spacing: 8) {
                                            Image(systemName: "photo.on.rectangle.angled")
                                                .font(.largeTitle)
                                            Text("从相册选择")
                                                .font(.caption)
                                        }
                                        .foregroundColor(.white)
                                    }
                                }

                                // User saved images (with delete support)
                                ForEach(userSavedImageIds, id: \.self) { imageId in
                                    UserImageThumbnail(
                                        imageId: imageId,
                                        isSelected: selectedImage == .userSaved(id: imageId),
                                        onSelect: {
                                            selectedImage = .userSaved(id: imageId)
                                        },
                                        onDelete: {
                                            imageToDelete = imageId
                                            showDeleteConfirmation = true
                                        }
                                    )
                                }

                                // Built-in images
                                ForEach(builtinImages, id: \.self) { imageName in
                                    ImageThumbnail(
                                        imageName: imageName,
                                        isSelected: selectedImage == .builtin(name: imageName)
                                    ) {
                                        selectedImage = .builtin(name: imageName)
                                    }
                                }
                            }
                        }
                    }
                    .padding(30)
                    .frame(width: geometry.size.width * 0.65)

                    // Right: Settings Panel
                    VStack(spacing: 30) {
                        // Difficulty Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("难度选择")
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)

                            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                DifficultyButton(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty
                                ) {
                                    selectedDifficulty = difficulty
                                }
                            }
                        }

                        Spacer()

                        // Preview & Start
                        if let image = selectedImage {
                            VStack(spacing: 16) {
                                // Image preview
                                Color(hex: "16213e")
                                    .frame(height: 150)
                                    .overlay(
                                        Group {
                                            switch image {
                                            case .builtin(let name):
                                                Image(name)
                                                    .resizable()
                                                    .scaledToFill()
                                            case .userSaved(let id):
                                                if let uiImage = ImageService.shared.loadUserImage(id: id) {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .scaledToFill()
                                                }
                                            case .custom:
                                                EmptyView()
                                            }
                                        }
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))

                                // Start button
                                Button {
                                    let config = GameConfig(image: image, difficulty: selectedDifficulty)
                                    navigationPath.append(AppDestination.game(config))
                                } label: {
                                    HStack {
                                        Image(systemName: "play.fill")
                                        Text("开始拼图")
                                    }
                                    .font(.title3.weight(.semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color(hex: "e94560"))
                                    .cornerRadius(12)
                                }
                            }
                        } else {
                            Text("请选择一张图片")
                                .foregroundColor(.white.opacity(0.5))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                        }
                    }
                    .padding(30)
                    .frame(width: geometry.size.width * 0.35)
                    .background(Color(hex: "16213e"))
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    navigationPath.removeLast()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("返回")
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            loadUserImages()
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    // Save image to user library
                    if let imageId = ImageService.shared.saveUserImage(data) {
                        // Refresh the list and select the new image
                        loadUserImages()
                        selectedImage = .userSaved(id: imageId)
                    }
                }
            }
        }
        .alert("确认删除", isPresented: $showDeleteConfirmation) {
            Button("取消", role: .cancel) {
                imageToDelete = nil
            }
            Button("删除", role: .destructive) {
                if let id = imageToDelete {
                    deleteImage(id: id)
                }
            }
        } message: {
            Text("确定要删除这张图片吗？此操作不可撤销。")
        }
    }

    private func loadUserImages() {
        userSavedImageIds = ImageService.shared.getUserSavedImageIds()
    }

    private func deleteImage(id: String) {
        // Clear selection if deleting the selected image
        if selectedImage == .userSaved(id: id) {
            selectedImage = nil
        }

        // Delete the image
        _ = ImageService.shared.deleteUserImage(id: id)

        // Refresh the list
        loadUserImages()
        imageToDelete = nil
    }
}

/// User saved image thumbnail with delete support
struct UserImageThumbnail: View {
    let imageId: String
    let isSelected: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void

    @State private var uiImage: UIImage?

    var body: some View {
        Button(action: onSelect) {
            Color(hex: "16213e")
                .aspectRatio(1, contentMode: .fit)
                .overlay(
                    Group {
                        if let image = uiImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ProgressView()
                                .tint(.white)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    Group {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "e94560"), lineWidth: 4)
                        }
                    }
                )
                .overlay(alignment: .topTrailing) {
                    HStack(spacing: 4) {
                        // Delete button
                        Button(action: onDelete) {
                            Image(systemName: "trash.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Circle().fill(Color.red.opacity(0.9)))
                        }
                        .buttonStyle(.plain)

                        // Selection indicator
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundColor(Color(hex: "e94560"))
                                .background(Circle().fill(.white))
                        }
                    }
                    .padding(8)
                }
                .overlay(alignment: .bottomLeading) {
                    // "My Image" badge
                    Text("我的图片")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color(hex: "0f3460").opacity(0.9)))
                        .padding(8)
                }
        }
        .buttonStyle(.plain)
        .onAppear {
            loadImage()
        }
    }

    private func loadImage() {
        uiImage = ImageService.shared.loadUserImage(id: imageId)
    }
}

/// Image thumbnail in gallery
struct ImageThumbnail: View {
    let imageName: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Color(hex: "16213e")
                .aspectRatio(1, contentMode: .fit)
                .overlay(
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    Group {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: "e94560"), lineWidth: 4)
                        }
                    }
                )
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title)
                            .foregroundColor(Color(hex: "e94560"))
                            .background(Circle().fill(.white))
                            .padding(8)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

/// Difficulty selection button
struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.displayName)
                        .font(.headline)
                    Text(difficulty.pieceDescription)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color(hex: "e94560"))
                }
            }
            .foregroundColor(.white)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color(hex: "e94560").opacity(0.3) : Color(hex: "0f3460"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color(hex: "e94560") : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        ImagePickerView(navigationPath: .constant(NavigationPath()))
    }
}
