//
//  PlayerService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.05.2025.
//

import MusicTheory

protocol PlayerService: AnyObject {
    var playerEvents: EventEmitter<PlayerEvent> { get }
    var isPlayingMelody: Bool { get }
    var isPlayingMelodyStream: AsyncStream<Bool> { get }
    func playNote(_ note: MelodyNote, with tempo: Tempo) async
    func playMelody(_ notes: [MelodyNote], with tempo: Tempo)
    func stopPlayingMelody()
}
