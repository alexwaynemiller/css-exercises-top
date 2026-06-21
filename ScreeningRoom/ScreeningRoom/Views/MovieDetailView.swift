import SwiftUI
import SwiftData

struct MovieDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allShelfMovies: [ShelfMovie]

    let movie: TMDBMovie
    @State private var selectedStatus: ShelfStatus = .wantToWatch
    @State private var showingRemoveAlert = false

    private var shelfEntry: ShelfMovie? {
        allShelfMovies.first { $0.tmdbID == movie.id }
    }

    private var isOnShelf: Bool { shelfEntry != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        heroSection
                        detailSection
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(Theme.amber)
                }
            }
            .onAppear {
                if let entry = shelfEntry {
                    selectedStatus = entry.status
                }
            }
            .alert("Remove from Shelf?", isPresented: $showingRemoveAlert) {
                Button("Remove", role: .destructive) { removeFromShelf() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("\"\(movie.title)\" will be removed from your shelf.")
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack(alignment: .bottom) {
            // Blurred backdrop
            PosterView(url: movie.posterURL(size: .large))
                .frame(height: 340)
                .blur(radius: 20)
                .scaleEffect(1.1)
                .clipped()

            // Dark gradient overlay
            LinearGradient(
                colors: [.clear, Theme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 340)

            // Poster + metadata
            HStack(alignment: .bottom, spacing: 16) {
                PosterView(url: movie.posterURL(size: .medium))
                    .frame(width: 110, height: 165)
                    .shadow(color: .black.opacity(0.6), radius: 12, y: 6)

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
                    if movie.voteAverage > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(Theme.amber)
                                .font(.system(size: 11))
                            Text(String(format: "%.1f", movie.voteAverage))
                                .font(.screeningCaption)
                                .foregroundColor(Theme.amber)
                        }
                    }
                }
                .padding(.bottom, 8)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Detail

    private var detailSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Status picker
            VStack(alignment: .leading, spacing: 10) {
                Text("Status")
                    .font(.screeningCaption)
                    .foregroundColor(Theme.textSecondary)
                    .textCase(.uppercase)
                    .tracking(1)
                StatusPicker(selection: $selectedStatus)
            }

            // Overview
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

            // Action buttons
            VStack(spacing: 12) {
                Button(action: isOnShelf ? updateShelf : addToShelf) {
                    HStack {
                        Image(systemName: isOnShelf ? "arrow.triangle.2.circlepath" : "plus")
                        Text(isOnShelf ? "Update Status" : "Add to Shelf")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.amber)
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                if isOnShelf {
                    Button { showingRemoveAlert = true } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Remove from Shelf")
                                .fontWeight(.medium)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Theme.surfaceElevated)
                        .foregroundColor(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
        .padding(20)
    }

    // MARK: - Actions

    private func addToShelf() {
        let entry = movie.toShelfMovie(status: selectedStatus)
        context.insert(entry)
        syncWidget()
        dismiss()
    }

    private func updateShelf() {
        shelfEntry?.status = selectedStatus
        syncWidget()
        dismiss()
    }

    private func removeFromShelf() {
        if let entry = shelfEntry {
            context.delete(entry)
            syncWidget()
        }
        dismiss()
    }

    private func syncWidget() {
        let all = (try? context.fetch(FetchDescriptor<ShelfMovie>())) ?? []
        SharedDataService.shared.sync(movies: all)
    }
}
