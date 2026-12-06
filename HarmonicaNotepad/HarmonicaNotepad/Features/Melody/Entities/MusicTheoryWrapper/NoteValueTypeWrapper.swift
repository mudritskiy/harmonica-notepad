//
//  NoteValueTypeWrapper.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.10.2025.
//

import MusicTheory

nonisolated struct NoteValueTypeWrapper: Codable, Hashable {
    // MARK: - Properties
    var rate: Double

    var value: NoteValueType { NoteValueType(rate: rate, description: .empty) }

    // MARK: - Init
    init(_ value: NoteValueType) {
        rate = value.rate
    }
}
