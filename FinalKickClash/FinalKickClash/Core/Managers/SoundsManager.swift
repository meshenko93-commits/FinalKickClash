
//SoundsManager.swift

import Foundation
import SpriteKit
import AVFoundation
import SwiftUI
import Combine

enum SoundName: String, CaseIterable {
    case click
    case hooray
    case win
    case lose
    case move
    case start

    var file: String {
        self.rawValue
    }
}

final class SoundsManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = SoundsManager()

    @Published private(set) var isSoundEnabled: Bool = true

    private let storage = StorageService.shared

    private var playersPool: [SoundName: [AVAudioPlayer]] = [:]
    private let poolSize = 4

    private let audioQueue = DispatchQueue(label: "sounds.manager.queue", qos: .userInitiated)

    private override init() {
        super.init()
        isSoundEnabled = storage.soundsEnable
    }

    func preloadAllSounds(_ all: [SoundName]) {
        audioQueue.async { [weak self] in
            guard let self else { return }
            for sound in all {
                self.playersPool[sound] = (0..<self.poolSize).compactMap { _ in
                    self.makePlayer(for: sound)
                }
            }
        }
    }

    func playSound(_ sound: SoundName) {
        guard storage.soundsEnable else { return }

        audioQueue.async { [weak self] in
            guard let self else { return }

            if self.playersPool[sound] == nil {
                self.playersPool[sound] = (0..<self.poolSize).compactMap { _ in
                    self.makePlayer(for: sound)
                }
            }
            guard let pool = self.playersPool[sound], !pool.isEmpty else { return }

            if let idx = pool.firstIndex(where: { !$0.isPlaying }) {
                let player = pool[idx]
                player.currentTime = 0
                player.play()
                self.playersPool[sound] = pool
            } else {
                let player = pool[0]
                player.stop()
                player.currentTime = 0
                player.play()
                self.playersPool[sound] = pool
            }
        }
    }

    func toggle() {
        storage.soundsEnable.toggle()
        DispatchQueue.main.async {
            self.isSoundEnabled = self.storage.soundsEnable
        }
    }

    private func makePlayer(for sound: SoundName) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: sound.file, withExtension: "wav") else { return nil }
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.volume = 0.9
            p.delegate = self
            p.prepareToPlay()
            return p
        } catch {
            print("Sound error:", error)
            return nil
        }
    }
}
