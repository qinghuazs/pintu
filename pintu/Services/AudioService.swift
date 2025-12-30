import AVFoundation
import UIKit

/// Service for playing game audio
class AudioService {

    static let shared = AudioService()

    private var soundPlayers: [String: AVAudioPlayer] = [:]
    private var isSoundEnabled: Bool {
        UserDefaults.standard.bool(forKey: "soundEnabled")
    }

    private init() {
        setupAudioSession()
        preloadSounds()
    }

    // MARK: - Setup

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }

    private func preloadSounds() {
        let soundNames = ["snap", "pickup", "drop", "complete", "hint"]

        for name in soundNames {
            if let url = Bundle.main.url(forResource: name, withExtension: "wav") {
                do {
                    let player = try AVAudioPlayer(contentsOf: url)
                    player.prepareToPlay()
                    soundPlayers[name] = player
                } catch {
                    print("Failed to load sound \(name): \(error)")
                }
            }
        }
    }

    // MARK: - Playback

    /// Play a sound effect by name
    func playSound(_ name: String) {
        guard isSoundEnabled else { return }

        if let player = soundPlayers[name] {
            player.currentTime = 0
            player.play()
        }
    }

    /// Play snap sound when piece locks into place
    func playSnapSound() {
        playSound("snap")
    }

    /// Play pickup sound when piece is grabbed
    func playPickupSound() {
        playSound("pickup")
    }

    /// Play drop sound when piece is released
    func playDropSound() {
        playSound("drop")
    }

    /// Play completion celebration sound
    func playCompleteSound() {
        playSound("complete")
    }

    /// Play hint sound
    func playHintSound() {
        playSound("hint")
    }

    // MARK: - Haptics

    /// Trigger haptic feedback
    func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        guard UserDefaults.standard.bool(forKey: "hapticEnabled") else { return }

        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Trigger success haptic
    func triggerSuccessHaptic() {
        guard UserDefaults.standard.bool(forKey: "hapticEnabled") else { return }

        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
}
