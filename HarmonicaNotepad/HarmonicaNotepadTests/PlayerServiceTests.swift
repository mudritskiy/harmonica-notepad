//
//  PlayerServiceTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 20.12.2026.
//

@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("PlayerService")
struct PlayerServiceTests {
    @Test("play right after stop stays playing")
    func playRightAfterStop() async throws {
        let player = PlayerServiceImpl()
        let silences = Array(repeating: MelodyNote.silence, count: 5)
        let tempo = Tempo(bpm: 60)
        player.playMelody(silences, with: tempo)

        player.stopPlayingMelody()
        player.playMelody(silences, with: tempo)
        try await Task.sleep(for: .milliseconds(100))

        #expect(player.isPlayingMelody)
        player.stopPlayingMelody()
    }

    @Test("every playing-state listener gets updates")
    func everyListenerGetsUpdates() async throws {
        let player = PlayerServiceImpl()
        var firstValues: [Bool] = []
        var secondValues: [Bool] = []
        let firstTask = Task {
            for await value in player.isPlayingMelodyStream {
                firstValues.append(value)
            }
        }
        let secondTask = Task {
            for await value in player.isPlayingMelodyStream {
                secondValues.append(value)
            }
        }
        try await Task.sleep(for: .milliseconds(50))

        player.playMelody([MelodyNote.silence], with: Tempo(bpm: 60))
        player.stopPlayingMelody()
        try await TestWaiting.until { firstValues.count == 2 && secondValues.count == 2 }

        #expect(firstValues == [true, false])
        #expect(secondValues == [true, false])
        firstTask.cancel()
        secondTask.cancel()
    }

    @Test("play after a melody ends by itself starts playing again")
    func playAfterNaturalEnd() async throws {
        let player = PlayerServiceImpl()
        let tempo = Tempo(bpm: 600)
        player.playMelody([MelodyNote.silence], with: tempo)
        try await TestWaiting.until { !player.isPlayingMelody }
        try #require(!player.isPlayingMelody)

        player.playMelody([MelodyNote.silence], with: tempo)

        #expect(player.isPlayingMelody)
        player.stopPlayingMelody()
    }
}
