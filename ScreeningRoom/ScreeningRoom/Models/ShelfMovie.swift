import Foundation
import SwiftData

@Model
final class ShelfMovie {
    @Attribute(.unique) var tmdbID: Int
    var title: String
    var posterPath: String?
    var overview: String
    var releaseDate: String?
    var voteAverage: Double
    var statusRaw: String
    var addedAt: Date

    init(
        tmdbID: Int,
        title: String,
        posterPath: String?,
        overview: String,
        releaseDate: String?,
        voteAverage: Double,
        status: ShelfStatus
    ) {
        self.tmdbID = tmdbID
        self.title = title
        self.posterPath = posterPath
        self.overview = overview
        self.releaseDate = releaseDate
        self.voteAverage = voteAverage
        self.statusRaw = status.rawValue
        self.addedAt = Date()
    }

    var status: ShelfStatus {
        get { ShelfStatus(rawValue: statusRaw) ?? .wantToWatch }
        set { statusRaw = newValue.rawValue }
    }

    var year: String {
        guard let date = releaseDate, date.count >= 4 else { return "" }
        return String(date.prefix(4))
    }

    func posterURL(size: PosterSize = .medium) -> URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Config.tmdbImageBaseURL)/\(size.rawValue)\(path)")
    }
}

enum PosterSize: String {
    case small = "w154"
    case medium = "w342"
    case large = "w500"
    case original = "original"
}
