import SwiftUI

struct PosterView: View {
    let url: URL?
    var cornerRadius: CGFloat = 8
    var showPlaceholder: Bool = true

    var body: some View {
        GeometryReader { geo in
            Group {
                if let url {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure:
                            posterPlaceholder
                        case .empty:
                            posterSkeleton
                        @unknown default:
                            posterSkeleton
                        }
                    }
                } else {
                    posterPlaceholder
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    private var posterPlaceholder: some View {
        ZStack {
            Theme.surface
            VStack(spacing: 6) {
                Image(systemName: "film")
                    .font(.system(size: 24))
                    .foregroundColor(Theme.textSecondary)
                Text("No Poster")
                    .font(.screeningCaption)
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }

    private var posterSkeleton: some View {
        Theme.surfaceElevated
            .overlay(
                LinearGradient(
                    colors: [.clear, Color.white.opacity(0.05), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false), value: UUID())
            )
    }
}
