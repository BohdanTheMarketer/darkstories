import SwiftUI

struct FactTrackerView: View {
    @Environment(GameManager.self) private var gameManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let puzzle: Puzzle

    private var inset: CGFloat {
        AppLayout.cardPadding(sizeClass: horizontalSizeClass)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "checklist")
                    .foregroundStyle(Color.red)
                Text("Key facts")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.red.opacity(0.9))
                Spacer(minLength: 0)
                Text("\(discovered) of \(puzzle.keyFacts.count) found")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .contentTransition(.numericText())
            }

            ProgressView(value: Double(discovered), total: Double(max(puzzle.keyFacts.count, 1)))
                .tint(discovered == puzzle.keyFacts.count ? Color.green : Color.red)
                .animation(AppMotion.spring, value: discovered)
                .accessibilityHidden(true)

            Text("Tick a fact when the players guess it.")
                .font(.footnote)
                .foregroundStyle(Color.white.opacity(0.45))

            VStack(alignment: .leading, spacing: 0) {
                ForEach(puzzle.keyFacts) { fact in
                    Toggle(isOn: binding(for: fact.id)) {
                        Text(fact.text)
                            .font(.body)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .toggleStyle(.checkbox)
                    .padding(.vertical, 10)
                    if fact.id != puzzle.keyFacts.last?.id {
                        Divider().background(Color.white.opacity(0.12))
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private var discovered: Int {
        gameManager.discoveredFactCount(for: puzzle)
    }

    private func binding(for factId: UUID) -> Binding<Bool> {
        Binding(
            get: { gameManager.isFactDiscovered(puzzleId: puzzle.id, factId: factId) },
            set: { _ in gameManager.toggleFactDiscovered(puzzleId: puzzle.id, factId: factId) }
        )
    }
}

private struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .font(.title3)
                .foregroundStyle(configuration.isOn ? Color.red : Color.white.opacity(0.35))
                .accessibilityHidden(true)
                .frame(width: 26, alignment: .center)
            configuration.label
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            configuration.isOn.toggle()
        }
    }
}

extension ToggleStyle where Self == CheckboxToggleStyle {
    static var checkbox: CheckboxToggleStyle { CheckboxToggleStyle() }
}

#Preview {
    FactTrackerView(puzzle: MockData.puzzles[0])
        .environment(GameManager())
        .padding()
        .background(Color.black)
}
