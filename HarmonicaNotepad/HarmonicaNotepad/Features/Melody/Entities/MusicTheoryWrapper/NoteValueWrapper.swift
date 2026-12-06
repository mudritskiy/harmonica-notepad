//
//  NoteValueWrapper.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 03.07.2025.
//

import MusicTheory

nonisolated struct NoteValueWrapper: Codable {
    // MARK: - Properties
    let type: NoteValueTypeWrapper
    let modifier: NoteModifier.RawValue

    var value: NoteValue {
        NoteValue(
            type: type.value,
            modifier: NoteModifier(rawValue: modifier) ?? .default
        )
    }

    // MARK: - Init
    init(_ value: NoteValue) {
        type = NoteValueTypeWrapper(value.type)
        modifier = value.modifier.rawValue
    }
}
