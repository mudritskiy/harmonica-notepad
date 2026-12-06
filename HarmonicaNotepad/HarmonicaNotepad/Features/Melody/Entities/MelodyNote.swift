//
//  MelodyNote.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

@preconcurrency import MusicTheory

nonisolated struct MelodyNote: Equatable {
    // MARK: - Properties
    let type: MelodyNoteType
    let note: HarmonicaNote
    let value: NoteValue

    var isServiceNote: Bool { type == .silence || type == .newLine }

    // MARK: - Init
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
    static let silence = MelodyNote(
        type: .silence,
        note: .default,
        value: NoteValue(type: .quarter)
    )

    static let newLine = MelodyNote(
        type: .newLine,
        note: .default,
        value: NoteValue(type: .quarter)
    )
}
