//
//  PlayerServiceImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import MusicTheory

final class PlayerServiceImpl: PlayerService {
    // MARK: - Dependencies
    private let _player: MidiNotePlayer

    // MARK: - Properties
    let playerEvents: EventEmitter<PlayerEvent>

    private(set) var isPlayingMelody = false {
        didSet {
            _isPlayingMelodyEmitter.send(isPlayingMelody)
        }
    }

    var isPlayingMelodyStream: AsyncStream<Bool> { _isPlayingMelodyEmitter.stream() }

    private let _isPlayingMelodyEmitter = EventEmitter<Bool>()
    private var _playbackTask: Task<Void, Never>?
    private var _currentlyPlayingNote: MelodyNote?

    // MARK: - Init
    init() {
        playerEvents = EventEmitter<PlayerEvent>()
        _player = MidiNotePlayer()
    }

    isolated deinit {
        playerEvents.finish()
        _isPlayingMelodyEmitter.finish()
    }

    func playNote(_ note: MelodyNote, with tempo: Tempo) async {
        if let current = _currentlyPlayingNote {
            _player.stop(note: current.note)
        }

        _currentlyPlayingNote = note
        _player.play(note: note.note)

        let duration = tempo.duration(of: note.value)

        do {
            try await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        } catch {
            _player.stop(note: note.note)
            return
        }

        _player.stop(note: note.note)
        _currentlyPlayingNote = nil
    }

    func stopPlayingMelody() {
        _playbackTask?.cancel()
        _playbackTask = nil
        _didFinishPlayMelody()
    }

    func playMelody(_ notes: [MelodyNote], with tempo: Tempo) {
        guard _playbackTask == nil else {
            stopPlayingMelody()
            return
        }

        isPlayingMelody = true

        _playbackTask = Task {
            for (index, note) in notes.enumerated() {
                guard !Task.isCancelled else { return }

                playerEvents.send(PlayerEvent.play(index))

                switch note.type {
                    case .normal:
                        await playNote(note, with: tempo)

                    case .silence,
                         .newLine:
                        let duration = tempo.duration(of: note.value)
                        try? await Task.sleep(for: .seconds(duration))
                }
            }

            guard !Task.isCancelled else { return }

            _didFinishPlayMelody()
        }
    }

    // MARK: - Private
    private func _didFinishPlayMelody() {
        _playbackTask = nil
        playerEvents.send(PlayerEvent.stop)
        isPlayingMelody = false
    }
}
