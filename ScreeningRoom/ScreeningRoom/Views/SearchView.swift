import SwiftUI
import SwiftData

struct SearchView: View {
    @StateObject private var service = TMDBService()
    @State private var query = ""
    @State private var selectedMovie: TMDBMovie?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    searchBar
                    content
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selectedMovie) { movie in
                MovieDetailView(movie: movie)
            }
        }
    }

    // MARK: - Search bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Theme.textSecondary)
            TextField("", text: $query, prompt: Text("Search movies…").foregroundColor(Theme.textSecondary))
                .foregroundColor(Theme.textPrimary)
                .autocorrectionDisabled()
                .onSubmit { service.search(query: query) }
                .onChange(of: query) { _, newValue in
                    if newValue.isEmpty { service.clearSearch() }
                }
                .submitLabel(.search)
            if !query.isEmpty {
                Button {
                    query = ""
                    service.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .padding(12)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Content states

    @ViewBuilder
    private var content: some View {
        if service.isSearching {
            Spacer()
            ProgressView()
                .tint(Theme.amber)
            Spacer()
        } else if let error = service.errorMessage {
            errorView(message: error)
        } else if service.searchResults.isEmpty && !query.isEmpty {
            emptyResultsView
        } else if service.searchResults.isEmpty {
            promptView
        } else {
            resultsList
        }
    }

    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(service.searchResults) { movie in
                    SearchResultRow(movie: movie)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedMovie = movie }
                    Divider().background(Theme.surfaceElevated)
                }
            }
            .padding(.bottom, 20)
        }
    }

    private var promptView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "film.stack")
                .font(.system(size: 48))
                .foregroundColor(Theme.amberDim)
            Text("Search for any movie")
                .font(.screeningHeadline)
                .foregroundColor(Theme.textSecondary)
            Spacer()
        }
    }

    private var emptyResultsView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "questionmark.circle")
                .font(.system(size: 48))
                .foregroundColor(Theme.textSecondary)
            Text("No results for "\(query)"")
                .font(.screeningHeadline)
                .foregroundColor(Theme.textSecondary)
            Spacer()
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red.opacity(0.7))
            Text(message)
                .font(.screeningBody)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Retry") { service.search(query: query) }
                .foregroundColor(Theme.amber)
            Spacer()
        }
    }
}

// MARK: - Search Result Row

struct SearchResultRow: View {
    let movie: TMDBMovie
    @Query private var shelf: [ShelfMovie]

    private var shelfEntry: ShelfMovie? {
        shelf.first { $0.tmdbID == movie.id }
    }

    var body: some View {
        HStack(spacing: 14) {
            PosterView(url: movie.posterURL(size: .small))
                .frame(width: 52, height: 78)

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.screeningHeadline)
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(2)
                if !movie.year.isEmpty {
                    Text(movie.year)
                        .font(.screeningCaption)
                        .foregroundColor(Theme.textSecondary)
                }
                if let entry = shelfEntry {
                    StatusBadge(status: entry.status, compact: true)
                        .padding(.top, 2)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
