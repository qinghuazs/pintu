import SwiftUI
import PhotosUI

/// Image selection view with built-in gallery and photo picker
struct ImagePickerView: View {
    @Binding var navigationPath: NavigationPath
    @State private var selectedDifficulty: Difficulty = .medium
    @State private var selectedImage: PuzzleImage?
    @State private var showPhotoPicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?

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
                                            if case .builtin(let name) = image {
                                                Image(name)
                                                    .resizable()
                                                    .scaledToFill()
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
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    selectedImage = .custom(data: data)
                }
            }
        }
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
