import SwiftUI

private extension Difficulty {
    var onboardingStripe: Color {
        switch self {
        case .easy: return Color.green
        case .medium: return Color.yellow
        case .hard: return Color.red
        }
    }
}

/// English tutorial (voiced for screens 1–4) plus a short quiz.
struct OnboardingQuizView: View {
    var onComplete: () -> Void

    @StateObject private var narration = OnboardingNarrationPlayer()
    @State private var step = 0
    @State private var quizWrongNotice: String?

    private let tutorialCount = 4
    private let quizItems: [QuizItem] = [
        QuizItem(
            question: "Who should know the full solution while everyone else is guessing?",
            options: [
                "Only the host",
                "Everyone from the start",
                "Whoever speaks first",
            ],
            correctIndex: 0
        ),
        QuizItem(
            question: "How may the host answer players’ questions?",
            options: [
                "Yes, No, or “It doesn’t matter” (irrelevant)",
                "With long explanations",
                "Only yes or no—no third option",
            ],
            correctIndex: 0
        ),
        QuizItem(
            question: "Where can you show only Easy, Medium, or Hard puzzles?",
            options: [
                "In a category’s puzzle list — open the filter menu (top right)",
                "Only on the home categories screen",
                "In the iOS Settings app",
            ],
            correctIndex: 0
        ),
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Group {
                if step < tutorialCount {
                    tutorialPage(index: step)
                } else if step < tutorialCount + quizItems.count {
                    quizPage(index: step - tutorialCount)
                } else {
                    completionPage
                }
            }
            .animation(.easeInOut(duration: 0.25), value: step)
        }
        .task(id: step) {
            if step < tutorialCount {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                narration.playTutorialScreen(zeroBasedIndex: step)
            } else {
                narration.stop()
            }
        }
        .onDisappear {
            narration.stop()
        }
    }

    private func tutorialPage(index: Int) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            VStack(spacing: 20) {
                Text("How to play (\(index + 1)/\(tutorialCount))")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.75))

                tutorialHero(for: index)

                ScrollView {
                    Text(tutorialBody(for: index))
                        .font(.body)
                        .foregroundStyle(Color.white.opacity(0.92))
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 28)
                        .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                .frame(maxHeight: 260)
            }

            Spacer(minLength: 0)

            tutorialBottomBar(index: index)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
        }
    }

    @ViewBuilder
    private func tutorialHero(for index: Int) -> some View {
        switch index {
        case 0:
            Image(systemName: "person.3.sequence.fill")
                .font(.system(size: 72, weight: .light))
                .foregroundStyle(Color.white)
                .accessibilityHidden(true)
        case 1:
            ZStack {
                Image(systemName: "bubble.left.fill")
                    .font(.system(size: 56, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .offset(x: 18, y: 8)
                Image(systemName: "bubble.right.fill")
                    .font(.system(size: 68, weight: .regular))
                    .foregroundStyle(Color.white)
                    .offset(x: -8, y: -6)
            }
            .frame(height: 88)
            .accessibilityHidden(true)
        case 2:
            Image(systemName: "magnifyingglass")
                .font(.system(size: 72, weight: .light))
                .foregroundStyle(Color.white)
                .accessibilityHidden(true)
        default:
            difficultyLegend
        }
    }

    private var difficultyLegend: some View {
        VStack(spacing: 18) {
            Image(systemName: "puzzlepiece.extension.fill")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(Color.white)
            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { level in
                    VStack(spacing: 8) {
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                                .frame(width: 56, height: 56)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5)
                                )
                            Rectangle()
                                .fill(level.onboardingStripe)
                                .frame(width: 22, height: 22)
                                .rotationEffect(.degrees(-12))
                                .offset(x: 2, y: 2)
                        }
                        Text(level.rawValue)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.9))
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Difficulty legend: Easy, Medium, Hard")
    }

    private func tutorialBody(for index: Int) -> String {
        switch index {
        case 0:
            return "Dark Stories is meant to be played in a group. One player is the host: they choose a story and read the setup aloud."
        case 1:
            return "The host reads the solution quietly—players must not hear it. Everyone else asks questions to solve the mystery. The host answers only with “Yes”, “No”, or “It doesn’t matter” when a detail is irrelevant."
        case 2:
            return "The answer in the app is the one that counts. If something is still unclear, go with the host’s reading of the story. If you hit a dead end, the host may give hints when they want to."
        default:
            return "Each puzzle is tagged Easy, Medium, or Hard next to its title in the category list. Open the filter menu at the top right to show a single difficulty."
        }
    }

    private func tutorialBottomBar(index: Int) -> some View {
        HStack {
            Button {
                Haptics.lightImpact()
                quizWrongNotice = nil
                step = max(0, step - 1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(index == 0 ? 0.2 : 0.9))
                    .frame(width: 44, height: 44)
            }
            .disabled(index == 0)
            .accessibilityLabel("Previous")

            Spacer()

            Button {
                Haptics.lightImpact()
                quizWrongNotice = nil
                step += 1
            } label: {
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Next")
        }
    }

    private func quizPage(index: Int) -> some View {
        let item = quizItems[index]
        return VStack(spacing: 0) {
            Spacer(minLength: 0)

            VStack(spacing: 18) {
                Text("Quick check (\(index + 1)/\(quizItems.count))")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.75))
                    .frame(maxWidth: .infinity)

                Text(item.question)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)

                if let quizWrongNotice {
                    Text(quizWrongNotice)
                        .font(.subheadline)
                        .foregroundStyle(Color.orange.opacity(0.95))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 24)
                }

                VStack(spacing: 12) {
                    ForEach(Array(item.options.enumerated()), id: \.offset) { offset, title in
                        Button {
                            selectQuizAnswer(questionIndex: index, optionIndex: offset, correct: item.correctIndex)
                        } label: {
                            Text(title)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.95))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .padding(.horizontal, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.08))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5)
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
            }

            Spacer(minLength: 0)

            HStack {
                Button {
                    Haptics.lightImpact()
                    quizWrongNotice = nil
                    step = tutorialCount - 1
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Back to tutorial")

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func selectQuizAnswer(questionIndex: Int, optionIndex: Int, correct: Int) {
        if optionIndex == correct {
            quizWrongNotice = nil
            Haptics.success()
            step += 1
        } else {
            Haptics.error()
            quizWrongNotice = "Not quite — try another answer."
        }
    }

    private var completionPage: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.red.opacity(0.95))
                Text("You’re set")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.white)
                Text("Pick a category and a story. The host controls spoilers with reveal buttons and optional read-aloud.")
                    .font(.body)
                    .foregroundStyle(Color.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer(minLength: 0)

            Button {
                Haptics.lightImpact()
                onComplete()
            } label: {
                Text("Begin")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
    }

    private struct QuizItem {
        let question: String
        let options: [String]
        let correctIndex: Int
    }
}

#Preview {
    OnboardingQuizView(onComplete: {})
}
