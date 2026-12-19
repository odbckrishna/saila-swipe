import AVFoundation
import SwiftUI

/// Plays a soft, looping background track while swiping.
/// Uses the `.ambient` audio category, so it stays quiet when the iPhone's
/// silent switch is on and mixes politely with other audio.
///
/// Add your own royalty-free track to the app as `calm.mp3`.
@MainActor
final class MusicPlayer: ObservableObject {
    @Published private(set) var isPlaying = false
    private var player: AVAudioPlayer?

    func setPlaying(_ on: Bool) {
        on ? play() : stop()
    }

    private func play() {
        if player == nil {
            guard let url = Bundle.main.url(forResource: "calm", withExtension: "mp3") else { return }
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try? AVAudioSession.sharedInstance().setActive(true)
            player = try? AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.volume = 0
        }
        player?.play()
        player?.setVolume(0.35, fadeDuration: 1.5)
        isPlaying = true
    }

    private func stop() {
        player?.setVolume(0, fadeDuration: 0.8)
        isPlaying = false
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard let self, !self.isPlaying else { return }
            self.player?.pause()
        }
    }
}
