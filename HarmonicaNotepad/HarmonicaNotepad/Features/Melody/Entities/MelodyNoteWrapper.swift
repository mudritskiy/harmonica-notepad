//
//  MelodyNoteWrapper.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.10.2025.
//

import MusicTheory

nonisolated struct MelodyNoteWrapper: Codable {
    var type: MelodyNoteType
    let position: HarmonicaNotePosition
    let value: NoteValueWrapper

    func value(from notes: [HarmonicaNote]) -> MelodyNote? {
        switch type {
            case .normal:
                guard let note = notes.first(where: { $0.position == position }) else { return nil }

                return MelodyNote(
                    type: type,
                    note: note,
                    value: value.value
                )
            case .silence:
                return .silence
            case .newLine:
                return .newLine
        }
    }
}

nonisolated extension MelodyNoteWrapper {
    init(_ value: MelodyNote) {
        self.init(
            type: value.type,
            position: value.note.position,
            value: NoteValueWrapper(value.value)
        )
    }
}

nonisolated extension [MelodyNoteWrapper] {
    func values(for key: Key) -> [MelodyNote] {
        let layout = HarmonicaLayout(key: key)
        let layoutNotes = layout.notes
        let notes = compactMap { $0.value(from: layoutNotes) }
        return notes
    }
}
