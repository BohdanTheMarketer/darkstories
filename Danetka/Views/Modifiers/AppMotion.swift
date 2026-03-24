import SwiftUI

enum AppMotion {
    static let spring = Animation.spring(response: 0.45, dampingFraction: 0.82)
    static let softSpring = Animation.spring(response: 0.52, dampingFraction: 0.88)
    static let cardAppear = Animation.spring(response: 0.5, dampingFraction: 0.85)
}

extension View {
    /// Staggered list / grid item entrance.
    func danetkaAppear(index: Int, baseDelay: Double = 0.04) -> some View {
        modifier(DanetkaAppearModifier(index: index, baseDelay: baseDelay))
    }

    func danetkaPressScale() -> some View {
        buttonStyle(DanetkaScaleButtonStyle())
    }
}

private struct DanetkaAppearModifier: ViewModifier {
    let index: Int
    let baseDelay: Double
    @State private var on = false

    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 14)
            .onAppear {
                let d = baseDelay * Double(min(index, 12))
                withAnimation(AppMotion.cardAppear.delay(d)) {
                    on = true
                }
            }
    }
}

private struct DanetkaScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(AppMotion.softSpring, value: configuration.isPressed)
    }
}
