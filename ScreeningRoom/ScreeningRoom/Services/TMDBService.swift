import Foundation

@MainActor
final class TMDBService: ObservableObject {
    @Published var searchResults: [TMDBMovie] = []
    @Published var isSearching = false
    @Published var errorMessage: String?

    private var searchTask: Task<Void, Never>?

    func search(query: String) {
        searchTask?.cancel()
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            isSearching = false
            return
        }
        searchTask = Task {
            isSearching = true
            errorMessage = nil
            do {
                let results = try await fetchMovies(query: query)
                guard !Task.isCancelled else { return }
                searchResults = results
            } catch is CancellationError {
                // Silently ignore cancellation
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = "Search failed. Check your API key or connection."
            }
            isSearching = false
        }
    }

    func clearSearch() {
        searchTask?.cancel()
        searchResults = []
        isSearching = false
        errorMessage = nil
    }

    private func fetchMovies(query: String) async throws -> [TMDBMovie] {
        var components = URLComponents(string: "\(Config.tmdbBaseURL)/search/movie")!
        components.queryItems = [
            URLQueryItem(name: "api_key", value: Config.tmdbAPIKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "1")
        ]
        guard let url = components.url else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(TMDBSearchResponse.self, from: data)
        return decoded.results
    }
}
