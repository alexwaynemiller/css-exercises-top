import UIKit
import SwiftUI

// Renders the user's shelf as a UIImage suitable for sharing to social media.
// Images are loaded synchronously via URLSession; call off the main thread if
// the shelf is large.
enum ShelfImageRenderer {

    static func render(movies: [ShelfMovie], style: RenderStyle = .grid) -> UIImage? {
        guard !movies.isEmpty else { return nil }
        switch style {
        case .grid: return renderGrid(movies: movies)
        case .strip: return renderStrip(movies: movies)
        }
    }

    enum RenderStyle { case grid, strip }

    // MARK: - Grid (Instagram-style square)

    private static func renderGrid(movies: [ShelfMovie]) -> UIImage? {
        let canvasSize = CGSize(width: 1080, height: 1080)
        let padding: CGFloat = 24
        let headerHeight: CGFloat = 80
        let footerHeight: CGFloat = 48
        let columns = 3
        let spacing: CGFloat = 12

        let usableWidth = canvasSize.width - padding * 2 - spacing * CGFloat(columns - 1)
        let cellWidth = usableWidth / CGFloat(columns)
        let cellHeight = cellWidth / Theme.posterAspect

        let displayMovies = Array(movies.prefix(9))
        let rows = Int(ceil(Double(displayMovies.count) / Double(columns)))
        let gridHeight = CGFloat(rows) * cellHeight + CGFloat(rows - 1) * spacing

        let totalHeight = min(
            headerHeight + gridHeight + footerHeight + padding * 2,
            CGFloat(rows) <= 3 ? canvasSize.height : canvasSize.height
        )
        let size = CGSize(width: canvasSize.width, height: totalHeight)

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cgCtx = ctx.cgContext

            // Background
            UIColor(Theme.background).setFill()
            cgCtx.fill(CGRect(origin: .zero, size: size))

            // Header
            drawHeader(in: cgCtx, bounds: CGRect(x: padding, y: padding, width: size.width - padding * 2, height: headerHeight))

            // Posters
            for (index, movie) in displayMovies.enumerated() {
                let col = index % columns
                let row = index / columns
                let x = padding + CGFloat(col) * (cellWidth + spacing)
                let y = padding + headerHeight + CGFloat(row) * (cellHeight + spacing)
                let rect = CGRect(x: x, y: y, width: cellWidth, height: cellHeight)
                drawPoster(movie: movie, in: cgCtx, rect: rect, cornerRadius: 8)
            }

            // Footer
            let footerY = size.height - footerHeight - padding / 2
            drawFooter(in: cgCtx, bounds: CGRect(x: padding, y: footerY, width: size.width - padding * 2, height: footerHeight))
        }
    }

    // MARK: - Strip (stories-style tall image)

    private static func renderStrip(movies: [ShelfMovie]) -> UIImage? {
        let canvasSize = CGSize(width: 1080, height: 1920)
        let padding: CGFloat = 40
        let headerHeight: CGFloat = 100
        let footerHeight: CGFloat = 60
        let columns = 2
        let spacing: CGFloat = 16

        let usableWidth = canvasSize.width - padding * 2 - spacing * CGFloat(columns - 1)
        let cellWidth = usableWidth / CGFloat(columns)
        let cellHeight = cellWidth / Theme.posterAspect

        let displayMovies = Array(movies.prefix(6))
        let rows = Int(ceil(Double(displayMovies.count) / Double(columns)))
        _ = CGFloat(rows) * cellHeight + CGFloat(rows - 1) * spacing

        let renderer = UIGraphicsImageRenderer(size: canvasSize)
        return renderer.image { ctx in
            let cgCtx = ctx.cgContext

            UIColor(Theme.background).setFill()
            cgCtx.fill(CGRect(origin: .zero, size: canvasSize))

            drawHeader(in: cgCtx, bounds: CGRect(x: padding, y: padding, width: canvasSize.width - padding * 2, height: headerHeight))

            for (index, movie) in displayMovies.enumerated() {
                let col = index % columns
                let row = index / columns
                let x = padding + CGFloat(col) * (cellWidth + spacing)
                let y = padding + headerHeight + 24 + CGFloat(row) * (cellHeight + spacing)
                let rect = CGRect(x: x, y: y, width: cellWidth, height: cellHeight)
                drawPoster(movie: movie, in: cgCtx, rect: rect, cornerRadius: 12)
            }

            let footerY = canvasSize.height - footerHeight - padding
            drawFooter(in: cgCtx, bounds: CGRect(x: padding, y: footerY, width: canvasSize.width - padding * 2, height: footerHeight))
        }
    }

    // MARK: - Drawing helpers

    private static func drawHeader(in ctx: CGContext, bounds: CGRect) {
        // Amber accent line
        ctx.saveGState()
        UIColor(Theme.amber).setFill()
        ctx.fill(CGRect(x: bounds.minX, y: bounds.minY + bounds.height - 2, width: 40, height: 2))
        ctx.restoreGState()

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 36, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        let title = NSAttributedString(string: "Screening Room", attributes: titleAttrs)
        title.draw(at: CGPoint(x: bounds.minX, y: bounds.minY + 8))

        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .regular),
            .foregroundColor: UIColor(white: 0.6, alpha: 1)
        ]
        let sub = NSAttributedString(string: "My Movie Shelf", attributes: subAttrs)
        sub.draw(at: CGPoint(x: bounds.minX, y: bounds.minY + 52))
    }

    private static func drawFooter(in ctx: CGContext, bounds: CGRect) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20, weight: .medium),
            .foregroundColor: UIColor(white: 0.4, alpha: 1)
        ]
        let text = NSAttributedString(string: "screeningroom.app", attributes: attrs)
        text.draw(at: CGPoint(x: bounds.minX, y: bounds.midY - 12))
    }

    private static func drawPoster(movie: ShelfMovie, in ctx: CGContext, rect: CGRect, cornerRadius: CGFloat) {
        ctx.saveGState()
        let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
        path.addClip()

        // Attempt synchronous poster fetch (best-effort)
        if let url = movie.posterURL(size: .medium),
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            image.draw(in: rect)
        } else {
            // Fallback: dark placeholder with title initials
            UIColor(Theme.surface).setFill()
            ctx.fill(rect)

            let initial = String(movie.title.prefix(1).uppercased())
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: rect.width * 0.3, weight: .bold),
                .foregroundColor: UIColor(Theme.amber)
            ]
            let str = NSAttributedString(string: initial, attributes: attrs)
            let strSize = str.size()
            str.draw(at: CGPoint(
                x: rect.midX - strSize.width / 2,
                y: rect.midY - strSize.height / 2
            ))
        }

        // Status badge overlay
        let badgeRect = CGRect(x: rect.minX + 6, y: rect.maxY - 28, width: rect.width - 12, height: 22)
        drawStatusBadge(status: movie.status, in: ctx, rect: badgeRect)

        ctx.restoreGState()
    }

    private static func drawStatusBadge(status: ShelfStatus, in ctx: CGContext, rect: CGRect) {
        ctx.saveGState()
        UIColor.black.withAlphaComponent(0.55).setFill()
        let bg = UIBezierPath(roundedRect: rect, cornerRadius: 4)
        bg.fill()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: UIColor(status.color)
        ]
        let text = NSAttributedString(string: status.rawValue, attributes: attrs)
        text.draw(at: CGPoint(x: rect.minX + 4, y: rect.minY + 4))
        ctx.restoreGState()
    }
}
