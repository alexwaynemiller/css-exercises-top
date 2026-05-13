import WidgetKit
import SwiftUI

@main
struct ScreeningRoomWidget: Widget {
    let kind = "ScreeningRoomWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ShelfWidgetProvider()) { entry in
            ScreeningRoomWidgetEntryView(entry: entry)
                .containerBackground(Color(red: 0.05, green: 0.05, blue: 0.05), for: .widget)
        }
        .configurationDisplayName("Screening Room")
        .description("Your movie shelf at a glance.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
