import SwiftUI

/// First step: encourage the user to enable sound before voiced tutorial screens.
struct OnboardingSoundPromptView: View {
    var onContinue: () -> Void

    @State private var pulse = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.04, blue: 0.12),
                    Color.black,
                    Color(red: 0.04, green: 0.06, blue: 0.1),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color.red.opacity(0.14),
                    Color.clear,
                ],
                center: .center,
                startRadius: 20,
                endRadius: 280
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                VStack(spacing: 28) {
                    ZStack {
                        ForEach(0..<3, id: \.self) { i in
                            Circle()
                                .stroke(Color.white.opacity(0.08 - Double(i) * 0.02), lineWidth: 1)
                                .frame(width: CGFloat(100 + i * 36), height: CGFloat(100 + i * 36))
                                .scaleEffect(pulse ? 1.04 : 1.0)
                        }
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 52, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.white.opacity(0.75),
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .symbolRenderingMode(.hierarchical)
                    }
                    .padding(.bottom, 8)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                            pulse = true
                        }
                    }

                    VStack(spacing: 12) {
                        Text("Turn on sound")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.white)
                            .multilineTextAlignment(.center)

                        Text("The next steps include short voice guides for how to play. Use your device volume or unmute so you can hear them clearly.")
                            .font(.body)
                            .foregroundStyle(Color.white.opacity(0.62))
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .padding(.horizontal, 32)
                            .frame(maxWidth: 420)
                    }
                }

                Spacer(minLength: 0)

                Button {
                    Haptics.lightImpact()
                    onContinue()
                } label: {
                    Text("Continue")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.red)
                        )
                        .shadow(color: Color.red.opacity(0.35), radius: 18, y: 8)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 36)
            }
        }
    }
}

#Preview {
    OnboardingSoundPromptView(onContinue: {})
}
