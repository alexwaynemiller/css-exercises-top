import Foundation

struct TMDBSearchResponse: Codable {
    let results: [TMDBMovie]
    let totalResults: Int
    let totalPages: Int

    enum CodingKeys: String, CodingKey {
        case results
        case totalResults = "total_results"
        case totalPages = "total_pages"
    }
}

struct TMDBMovie: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let posterPath: String?
    let overview: String
    let releaseDate: String?
    let voteAverage: Double

    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
    }

    var year: String {
        guard let date = releaseDate, date.count >= 4 else { return "" }
        return String(date.prefix(4))
    }

    func posterURL(size: PosterSize = .medium) -> URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "\(Config.tmdbImageBaseURL)/\(size.rawValue)\(path)")
    }

    func toShelfMovie(status: ShelfStatus) -> ShelfMovie {
        ShelfMovie(
            tmdbID: id,
            title: title,
            posterPath: posterPath,
            overview: overview,
            releaseDate: releaseDate,
            voteAverage: voteAverage,
            status: status
        )
    }
}
