import SwiftUI

enum ShelfStatus: String, Codable, CaseIterable, Identifiable {
    case watched = "Watched"
    case watching = "Watching"
    case wantToWatch = "Want to Watch"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .watched: return "checkmark.circle.fill"
        case .watching: return "play.circle.fill"
        case .wantToWatch: return "bookmark.fill"
        }
    }

    var color: Color {
        switch self {
        case .watched: return .green
        case .watching: return Theme.amber
        case .wantToWatch: return .blue
        }
    }
}
