import SwiftUI
import SwiftData

/// Pintu - iPad Puzzle Game
/// Main application entry point
@main
struct PintuApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            GameRecord.self,
            GameSave.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
