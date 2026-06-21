import SwiftUI
import SwiftData

@main
struct ScreeningRoomApp: App {

    let container: ModelContainer = {
        let schema = Schema([ShelfMovie.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .onOpenURL { url in
                    // Handle deep links from widget taps (e.g. screeningroom://shelf)
                    _ = url
                }
        }
    }
}
