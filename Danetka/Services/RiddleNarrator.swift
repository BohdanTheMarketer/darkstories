import AVFoundation
import Foundation
import Observation

/// Uses the system’s highest-quality **premium / enhanced** English (or current locale) voice.
/// On-device only—no external “AI voice” API keys. Users can download more voices in Settings → Accessibility → Spoken Content.
@MainActor
@Observable
final class RiddleNarrator: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private(set) var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speakRiddle(title: String, body: String) {
        stop()
        let cleaned = "\(title). \(body)"
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let utterance = AVSpeechUtterance(string: cleaned)
        utterance.voice = Self.bestVoice()
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        utterance.preUtteranceDelay = 0.12
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in isSpeaking = false }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in isSpeaking = false }
    }

    private static func bestVoice() -> AVSpeechSynthesisVoice? {
        let langCode = Locale.current.language.languageCode?.identifier ?? "en"
        let fullId = Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let candidates = voices.filter { voice in
            voice.language == fullId
                || voice.language.hasPrefix(langCode + "-")
                || voice.language == langCode
        }
        let pool = candidates.isEmpty ? voices.filter { $0.language.hasPrefix("en") } : candidates
        guard !pool.isEmpty else {
            return AVSpeechSynthesisVoice(language: "en-US")
        }
        if #available(iOS 17.0, *) {
            return pool.max(by: { $0.quality.rawValue < $1.quality.rawValue }) ?? pool.first
        }
        return pool.first
    }
}
