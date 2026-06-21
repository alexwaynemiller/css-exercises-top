import SwiftUI

struct StatusBadge: View {
    let status: ShelfStatus
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.system(size: compact ? 10 : 11, weight: .bold))
            if !compact {
                Text(status.rawValue)
                    .font(.screeningCaption)
                    .fontWeight(.semibold)
            }
        }
        .foregroundColor(status.color)
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 3 : 4)
        .background(status.color.opacity(0.18))
        .clipShape(Capsule())
    }
}

struct StatusPicker: View {
    @Binding var selection: ShelfStatus

    var body: some View {
        HStack(spacing: 8) {
            ForEach(ShelfStatus.allCases) { status in
                Button {
                    selection = status
                } label: {
                    StatusBadge(status: status)
                        .overlay(
                            Capsule()
                                .stroke(selection == status ? status.color : .clear, lineWidth: 1.5)
                        )
                        .opacity(selection == status ? 1 : 0.5)
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: selection)
            }
        }
    }
}
