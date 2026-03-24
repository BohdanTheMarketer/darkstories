import SwiftUI

struct PuzzleCardView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let title: String
    let category: PuzzleCategory
    let bodyText: String
    var showTitle: Bool = true

    private var inset: CGFloat {
        AppLayout.cardPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showTitle {
                HStack(alignment: .center, spacing: 8) {
                    Image(systemName: category.symbolName)
                        .foregroundStyle(Color.red)
                        .imageScale(.medium)
                    Text(category.rawValue.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.red.opacity(0.9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Spacer(minLength: 0)
                }
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(4)
                    .minimumScaleFactor(0.9)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(bodyText)
                .font(.body)
                .foregroundStyle(Color.white.opacity(0.92))
                .multilineTextAlignment(.leading)
                .lineSpacing(5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .padding(inset)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

#Preview {
    PuzzleCardView(
        title: "Sample",
        category: .classic,
        bodyText: "A man lives on the 10th floor…"
    )
    .padding()
    .background(Color.black)
}
