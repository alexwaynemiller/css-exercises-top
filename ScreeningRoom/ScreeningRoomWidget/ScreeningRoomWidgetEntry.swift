import WidgetKit
import Foundation

struct ShelfWidgetEntry: TimelineEntry {
    let date: Date
    let items: [SharedShelfItem]
    let filter: ShelfStatus?
}
