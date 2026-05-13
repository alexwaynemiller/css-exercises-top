import Foundation
import WidgetKit

// Lightweight model stored in App Group UserDefaults for the widget.
struct SharedShelfItem: Codable {
    let tmdbID: Int
    let title: String
    let posterPath: String?
    let statusRaw: String
}

final class SharedDataService {
    static let shared = SharedDataService()

    private let defaults: UserDefaults?
    private let key = "sharedShelf"

    private init() {
        defaults = UserDefaults(suiteName: Config.appGroupIdentifier)
    }

    func sync(movies: [ShelfMovie]) {
        let items = movies.map {
            SharedShelfItem(tmdbID: $0.tmdbID, title: $0.title, posterPath: $0.posterPath, statusRaw: $0.statusRaw)
        }
        if let data = try? JSONEncoder().encode(items) {
            defaults?.set(data, forKey: key)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    func load() -> [SharedShelfItem] {
        guard
            let data = defaults?.data(forKey: key),
            let items = try? JSONDecoder().decode([SharedShelfItem].self, from: data)
        else { return [] }
        return items
    }
}
