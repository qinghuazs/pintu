import SwiftUI

/// Main content view with navigation
struct ContentView: View {
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            HomeView(navigationPath: $navigationPath)
                .navigationDestination(for: AppDestination.self) { destination in
                    switch destination {
                    case .imageSelection:
                        ImagePickerView(navigationPath: $navigationPath)
                    case .game(let config):
                        GameContainerView(config: config, navigationPath: $navigationPath)
                    case .leaderboard:
                        LeaderboardView()
                    case .settings:
                        SettingsView()
                    }
                }
        }
        .preferredColorScheme(.dark)
    }
}

/// Navigation destinations
enum AppDestination: Hashable {
    case imageSelection
    case game(GameConfig)
    case leaderboard
    case settings
}

/// Game configuration passed to game view
struct GameConfig: Hashable {
    let image: PuzzleImage
    let difficulty: Difficulty
}

#Preview {
    ContentView()
}
