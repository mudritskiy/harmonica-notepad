//
//  Melody.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

import Foundation
import MusicTheory

nonisolated struct Melody {
    // MARK: - Properties
    var key: Key
    var notes: [MelodyNote]
    var tempo: Tempo

    var count: Int { notes.filter { !$0.isServiceNote }.count }

    // MARK: - Init
    init(
        key: Key = .default,
        tempo: Tempo = Tempo(bpm: Double(TempoStyle.andante.rawValue)),
        notes: [MelodyNote] = []
    ) {
        self.key = key
        self.tempo = tempo
        self.notes = notes
    }

    func duration() -> TimeInterval {
        notes.reduce(0) { $0 + tempo.duration(of: $1.value) }
    }
}
