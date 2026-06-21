import SwiftUI
import SwiftData

struct ShelfView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ShelfMovie.addedAt, order: .reverse) private var allMovies: [ShelfMovie]
    @State private var selectedFilter: ShelfStatus? = nil
    @State private var selectedMovie: ShelfMovie?
    @State private var shareImage: UIImage?
    @State private var showingShareSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var filteredMovies: [ShelfMovie] {
        guard let filter = selectedFilter else { return allMovies }
        return allMovies.filter { $0.status == filter }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    filterBar
                    if filteredMovies.isEmpty {
                        emptyState
                    } else {
                        shelfGrid
                    }
                }
            }
            .navigationTitle("Screening Room")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    shareButton
                }
            }
            .sheet(item: $selectedMovie) { movie in
                ShelfMovieDetailView(movie: movie)
            }
            .sheet(isPresented: $showingShareSheet) {
                if let img = shareImage {
                    ShareSheet(items: [img])
                }
            }
        }
    }

    // MARK: - Filter bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "All", filter: nil)
                ForEach(ShelfStatus.allCases) { status in
                    filterChip(label: status.rawValue, filter: status)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private func filterChip(label: String, filter: ShelfStatus?) -> some View {
        let active = selectedFilter == filter
        return Button {
            selectedFilter = filter
        } label: {
            Text(label)
                .font(.screeningCaption)
                .fontWeight(.semibold)
                .foregroundColor(active ? .black : Theme.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(active ? Theme.amber : Theme.surface)
                .clipShape(Capsule())
        }
        .animation(.easeInOut(duration: 0.15), value: selectedFilter)
    }

    // MARK: - Grid

    private var shelfGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(filteredMovies) { movie in
                    ShelfPosterCell(movie: movie)
                        .onTapGesture { selectedMovie = movie }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Share button

    private var shareButton: some View {
        Button {
            generateAndShare()
        } label: {
            Image(systemName: "square.and.arrow.up")
                .foregroundColor(Theme.amber)
        }
    }

    private func generateAndShare() {
        shareImage = ShelfImageRenderer.render(movies: filteredMovies)
        showingShareSheet = shareImage != nil
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "popcorn")
                .font(.system(size: 56))
                .foregroundColor(Theme.amberDim)
            Text("Your shelf is empty")
                .font(.screeningTitle)
                .foregroundColor(Theme.textPrimary)
            Text("Search for movies and add them to your shelf.")
                .font(.screeningBody)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
}

// MARK: - Shelf Poster Cell

struct ShelfPosterCell: View {
    let movie: ShelfMovie

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .bottomLeading) {
                PosterView(url: movie.posterURL())
                    .aspectRatio(Theme.posterAspect, contentMode: .fit)

                // Gradient + badge
                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                StatusBadge(status: movie.status, compact: true)
                    .padding(6)
            }

            Text(movie.title)
                .font(.screeningCaption)
                .foregroundColor(Theme.textPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Shelf Movie Detail (edit existing entry)

struct ShelfMovieDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let movie: ShelfMovie

    @State private var selectedStatus: ShelfStatus

    init(movie: ShelfMovie) {
        self.movie = movie
        _selectedStatus = State(initialValue: movie.status)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    heroSection
                    actionSection
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }.foregroundColor(Theme.amber)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Save") { save() }
                        .foregroundColor(Theme.amber)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            PosterView(url: movie.posterURL(size: .large))
                .frame(height: 280)
                .blur(radius: 18)
                .scaleEffect(1.1)
                .clipped()

            LinearGradient(colors: [.clear, Theme.background], startPoint: .top, endPoint: .bottom)
                .frame(height: 280)

            HStack(alignment: .bottom, spacing: 16) {
                PosterView(url: movie.posterURL())
                    .frame(width: 100, height: 150)
                    .shadow(color: .black.opacity(0.6), radius: 10, y: 5)

                VStack(alignment: .leading, spacing: 6) {
                    Text(movie.title)
                        .font(.screeningHeadline)
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(3)
                    if !movie.year.isEmpty {
                        Text(movie.year)
                            .font(.screeningCaption)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .padding(.bottom, 8)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Status")
                    .font(.screeningCaption)
                    .foregroundColor(Theme.textSecondary)
                    .textCase(.uppercase)
                    .tracking(1)
                StatusPicker(selection: $selectedStatus)
            }

            if !movie.overview.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Overview")
                        .font(.screeningCaption)
                        .foregroundColor(Theme.textSecondary)
                        .textCase(.uppercase)
                        .tracking(1)
                    Text(movie.overview)
                        .font(.screeningBody)
                        .foregroundColor(Theme.textPrimary)
                        .lineSpacing(4)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func save() {
        movie.status = selectedStatus
        let all = (try? context.fetch(FetchDescriptor<ShelfMovie>())) ?? []
        SharedDataService.shared.sync(movies: all)
        dismiss()
    }
}

// MARK: - UIActivityViewController wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
