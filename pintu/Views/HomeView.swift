import SwiftUI
import SwiftData

/// Home screen with main menu
struct HomeView: View {
    @Binding var navigationPath: NavigationPath
    @Query(sort: \GameSave.savedAt, order: .reverse) private var gameSaves: [GameSave]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 40) {
                    Spacer()

                    // Title
                    VStack(spacing: 12) {
                        Text("拼图")
                            .font(.system(size: 72, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, Color(hex: "e94560")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("经典拼图游戏")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    // Menu buttons
                    VStack(spacing: 20) {
                        // New Game
                        MenuButton(
                            title: "开始游戏",
                            icon: "play.fill",
                            color: Color(hex: "e94560")
                        ) {
                            navigationPath.append(AppDestination.imageSelection)
                        }

                        // Continue Game (if save exists)
                        if let latestSave = gameSaves.first {
                            MenuButton(
                                title: "继续游戏",
                                icon: "arrow.counterclockwise",
                                color: Color(hex: "0f3460")
                            ) {
                                // TODO: Load saved game
                                let config = GameConfig(
                                    image: .builtin(name: latestSave.imageIdentifier),
                                    difficulty: latestSave.difficultyLevel
                                )
                                navigationPath.append(AppDestination.game(config))
                            }
                        }

                        // Leaderboard
                        MenuButton(
                            title: "排行榜",
                            icon: "trophy.fill",
                            color: Color(hex: "533483")
                        ) {
                            navigationPath.append(AppDestination.leaderboard)
                        }

                        // Settings
                        MenuButton(
                            title: "设置",
                            icon: "gearshape.fill",
                            color: Color(hex: "1a1a2e")
                        ) {
                            navigationPath.append(AppDestination.settings)
                        }
                    }
                    .padding(.horizontal, 60)

                    Spacer()
                    Spacer()
                }
            }
        }
        .navigationBarHidden(true)
    }
}

/// Styled menu button
struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 30)

                Text(title)
                    .font(.title2.weight(.semibold))

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color)
                    .shadow(color: color.opacity(0.4), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    NavigationStack {
        HomeView(navigationPath: .constant(NavigationPath()))
    }
}
