import SwiftUI
import WidgetKit

// MARK: - Shared poster cell for widget use

struct WidgetPosterCell: View {
    let item: SharedShelfItem

    var posterURL: URL? {
        guard let path = item.posterPath else { return nil }
        return URL(string: "\(Config.tmdbImageBaseURL)/w154\(path)")
    }

    var body: some View {
        AsyncImage(url: posterURL) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            default:
                ZStack {
                    Color(red: 0.14, green: 0.14, blue: 0.14)
                    Image(systemName: "film")
                        .foregroundColor(Color(red: 0.96, green: 0.65, blue: 0.14).opacity(0.5))
                }
            }
        }
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

// MARK: - Medium Widget (4 posters + title)

struct MediumWidgetView: View {
    let entry: ShelfWidgetEntry

    private var displayItems: [SharedShelfItem] {
        Array(entry.items.prefix(4))
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left: label column
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: "film.stack.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.96, green: 0.65, blue: 0.14))
                Spacer()
                Text("Screening\nRoom")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    .lineLimit(2)
                Spacer()
                Text("\(entry.items.count) films")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(white: 0.5))
            }
            .padding(14)
            .frame(maxHeight: .infinity)
            .background(Color(red: 0.05, green: 0.05, blue: 0.05))

            // Right: poster grid (2x2)
            if displayItems.isEmpty {
                emptyState
            } else {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)],
                    spacing: 6
                ) {
                    ForEach(paddedItems(to: 4), id: \.tmdbID) { item in
                        WidgetPosterCell(item: item)
                            .aspectRatio(2/3, contentMode: .fit)
                    }
                }
                .padding(10)
                .background(Color(red: 0.08, green: 0.08, blue: 0.08))
            }
        }
        .background(Color(red: 0.05, green: 0.05, blue: 0.05))
        .widgetURL(URL(string: "screeningroom://shelf"))
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "plus.circle")
                .font(.system(size: 24))
                .foregroundColor(Color(white: 0.3))
            Text("Add movies to\nyour shelf")
                .font(.system(size: 11))
                .foregroundColor(Color(white: 0.4))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.08, green: 0.08, blue: 0.08))
    }

    private func paddedItems(to count: Int) -> [SharedShelfItem] {
        var items = displayItems
        // Fill empty slots with placeholder-able fakes using a stable negative ID
        while items.count < count {
            items.append(SharedShelfItem(tmdbID: -(items.count), title: "", posterPath: nil, statusRaw: ""))
        }
        return items
    }
}

// MARK: - Large Widget (3×3 grid)

struct LargeWidgetView: View {
    let entry: ShelfWidgetEntry

    private var displayItems: [SharedShelfItem] {
        Array(entry.items.prefix(9))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "film.stack.fill")
                    .foregroundColor(Color(red: 0.96, green: 0.65, blue: 0.14))
                Text("Screening Room")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                Spacer()
                Text("\(entry.items.count) films")
                    .font(.system(size: 11))
                    .foregroundColor(Color(white: 0.5))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(red: 0.05, green: 0.05, blue: 0.05))

            // 3×3 poster grid
            if displayItems.isEmpty {
                emptyState
            } else {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                    spacing: 8
                ) {
                    ForEach(paddedItems(to: 9), id: \.tmdbID) { item in
                        WidgetPosterCell(item: item)
                            .aspectRatio(2/3, contentMode: .fit)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(red: 0.07, green: 0.07, blue: 0.07))
        .widgetURL(URL(string: "screeningroom://shelf"))
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "popcorn")
                .font(.system(size: 36))
                .foregroundColor(Color(white: 0.3))
            Text("Your shelf is empty.\nSearch for movies in\nScreening Room.")
                .font(.system(size: 12))
                .foregroundColor(Color(white: 0.4))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func paddedItems(to count: Int) -> [SharedShelfItem] {
        var items = displayItems
        while items.count < count {
            items.append(SharedShelfItem(tmdbID: -(items.count), title: "", posterPath: nil, statusRaw: ""))
        }
        return items
    }
}

// MARK: - Root widget view dispatching on family

struct ScreeningRoomWidgetEntryView: View {
    let entry: ShelfWidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}
