import SwiftUI

enum Theme {
    static let amber = Color(red: 0.96, green: 0.65, blue: 0.14)
    static let amberDim = Color(red: 0.96, green: 0.65, blue: 0.14).opacity(0.2)
    static let background = Color(red: 0.05, green: 0.05, blue: 0.05)
    static let surface = Color(red: 0.10, green: 0.10, blue: 0.10)
    static let surfaceElevated = Color(red: 0.14, green: 0.14, blue: 0.14)
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.6)

    static let posterAspect: CGFloat = 2 / 3  // width:height ratio
}

extension Font {
    static let screeningTitle = Font.system(size: 28, weight: .bold, design: .serif)
    static let screeningHeadline = Font.system(size: 17, weight: .semibold)
    static let screeningBody = Font.system(size: 14, weight: .regular)
    static let screeningCaption = Font.system(size: 12, weight: .medium)
}
