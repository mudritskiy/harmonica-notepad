//
//  FakePlayerService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

@testable import HarmonicaNotepad
import MusicTheory

final class FakePlayerService: PlayerService {
    let playerEvents = EventEmitter<PlayerEvent>()
    var isPlayingMelody = false {
        didSet { _isPlayingMelodyContinuation?.yield(isPlayingMelody) }
    }

    var isPlayingMelodyStream: AsyncStream<Bool> {
        AsyncStream { continuation in
            _isPlayingMelodyContinuation = continuation
        }
    }

    private(set) var playedNotes: [MelodyNote] = []
    private(set) var playedMelodies: [[MelodyNote]] = []
    private(set) var stopCallCount = 0
    private var _isPlayingMelodyContinuation: AsyncStream<Bool>.Continuation?

    func playNote(_ note: MelodyNote, with tempo: Tempo) async {
        playedNotes.append(note)
    }

    func playMelody(_ notes: [MelodyNote], with tempo: Tempo) {
        playedMelodies.append(notes)
        isPlayingMelody = true
    }

    func stopPlayingMelody() {
        stopCallCount += 1
        isPlayingMelody = false
    }
}
