//
//  MelodyNote.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

import MusicTheory

nonisolated enum MelodyNoteType: Int, Codable {
    case normal
    case silence
    case newLine
}

nonisolated struct MelodyNote: Equatable {
    let type: MelodyNoteType
    let note: HarmonicaNote
    let value: NoteValue

    init(
        type: MelodyNoteType = .normal,
        note: HarmonicaNote,
        value: NoteValue = NoteValue(type: .quarter)
    ) {
        self.type = type
        self.note = note
        self.value = value
    }
}

// MARK: - Presets
nonisolated extension MelodyNote {
    // Immutable after init; MusicTheory types are not Sendable
    nonisolated(unsafe) static let silence = MelodyNote(
        type: .silence,
        note: .default,
        value: NoteValue(type: .quarter)
    )

    nonisolated(unsafe) static let newLine = MelodyNote(
        type: .newLine,
        note: .default,
        value: NoteValue(type: .quarter)
    )

    var isServiceNote: Bool {
        type == .silence || type == .newLine
    }
}
