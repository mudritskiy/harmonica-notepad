//
//  EntitiesDefaults.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.05.2025.
//

import MusicTheory

nonisolated extension Key {
    static var `default`: Key { Key(type: .c) }
}

nonisolated extension Pitch {
    static var `default`: Pitch { Pitch(key: Key(type: .c), octave: 4) }
}

nonisolated extension Tempo {
    static var `default`: Tempo { Tempo(bpm: Double(TempoStyle.andante.rawValue)) }
}
