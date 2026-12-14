import AVFoundation
import Foundation

/// Plays bundled MP3 tracks sequentially in a loop at a low level. Controllable from Profile settings.
@Observable
@MainActor
final class BackgroundMusicService: NSObject, AVAudioPlayerDelegate {
    private(set) var isEnabled: Bool
    private(set) var volume: Float

    private var player: AVAudioPlayer?
    private var trackURLs: [URL] = []
    private var trackIndex = 0

    /// New key so every player, old installs included, starts with music off. It can be turned on in Profile.
    private let enabledKey = "danetka.bgMusic.enabled.v2"
    private let volumeKey = "danetka.bgMusic.volume"

    /// Max effective gain (keeps playback subtle).
    private let maxPlaybackGain: Float = 0.28

    override init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: enabledKey) != nil {
            isEnabled = defaults.bool(forKey: enabledKey)
        } else {
            isEnabled = false
        }
        let stored = defaults.object(forKey: volumeKey) as? Float ?? 0.45
        volume = min(1, max(0, stored))

        super.init()
        loadTrackURLs()
        configureSession()
        if isEnabled {
            startPlaylist()
        }
    }

    func setEnabled(_ enabled: Bool) {
        guard enabled != isEnabled else { return }
        isEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: enabledKey)
        if enabled {
            startPlaylist()
        } else {
            stopPlayback()
        }
    }

    func setVolume(_ value: Float) {
        let v = min(1, max(0, value))
        volume = v
        UserDefaults.standard.set(v, forKey: volumeKey)
        applyVolumeToPlayer()
    }

    private func loadTrackURLs() {
        let resourceNames = [
            "bg01_land_of_books",
            "bg02_businessstar",
            "bg03_secret_enfoui",
            "bg04_supergood_mission",
            "bg05_pianocafe_love",
        ]
        trackURLs = resourceNames.compactMap { name in
            Bundle.main.url(forResource: name, withExtension: "mp3")
        }
    }

    private func configureSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("[BackgroundMusicService] session error: \(error)")
        }
    }

    private func startPlaylist() {
        stopPlayback()
        guard !trackURLs.isEmpty else {
            print("[BackgroundMusicService] No MP3 resources in bundle.")
            return
        }
        trackIndex = 0
        playCurrentTrack()
    }

    private func playCurrentTrack() {
        guard isEnabled, trackIndex < trackURLs.count else { return }
        configureSession()
        let url = trackURLs[trackIndex]
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.numberOfLoops = 0
            p.prepareToPlay()
            applyVolumeToPlayer(player: p)
            p.play()
            player = p
        } catch {
            print("[BackgroundMusicService] play error: \(error)")
            trackIndex += 1
            if trackIndex >= trackURLs.count { trackIndex = 0 }
            playCurrentTrack()
        }
    }

    private func stopPlayback() {
        player?.stop()
        player = nil
    }

    private func advanceOrLoop() {
        trackIndex += 1
        if trackIndex >= trackURLs.count {
            trackIndex = 0
        }
        playCurrentTrack()
    }

    private func applyVolumeToPlayer(player overridePlayer: AVAudioPlayer? = nil) {
        let p = overridePlayer ?? player
        let effective = maxPlaybackGain * volume
        p?.volume = effective
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.advanceOrLoop()
        }
    }
}
