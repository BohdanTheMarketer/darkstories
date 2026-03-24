import AVFoundation
import Foundation

/// Plays bundled onboarding narration for tutorial screens 1–4.
@MainActor
final class OnboardingNarrationPlayer: ObservableObject {
    private var player: AVAudioPlayer?

    func stop() {
        player?.stop()
        player = nil
    }

    /// `zeroBasedIndex` 0...3 maps to `onboarding_screen_1.mp3` ... `_4.mp3`.
    func playTutorialScreen(zeroBasedIndex: Int) {
        stop()
        guard (0..<4).contains(zeroBasedIndex) else { return }
        let name = "onboarding_screen_\(zeroBasedIndex + 1)"
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else {
            print("[OnboardingNarration] Missing bundle audio: \(name).mp3")
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
            try session.setActive(true)
            let p = try AVAudioPlayer(contentsOf: url)
            p.prepareToPlay()
            p.play()
            player = p
        } catch {
            print("[OnboardingNarration] \(error)")
        }
    }
}
