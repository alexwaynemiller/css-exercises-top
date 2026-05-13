import WidgetKit
import Foundation

// WidgetKit provider — reads shelf data from the shared App Group.
struct ShelfWidgetProvider: TimelineProvider {

    func placeholder(in context: Context) -> ShelfWidgetEntry {
        ShelfWidgetEntry(date: .now, items: [], filter: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (ShelfWidgetEntry) -> Void) {
        let items = SharedDataService.shared.load()
        completion(ShelfWidgetEntry(date: .now, items: items, filter: nil))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ShelfWidgetEntry>) -> Void) {
        let items = SharedDataService.shared.load()
        let entry = ShelfWidgetEntry(date: .now, items: items, filter: nil)
        // Refresh once an hour; the app also calls reloadAllTimelines on every shelf mutation.
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}
