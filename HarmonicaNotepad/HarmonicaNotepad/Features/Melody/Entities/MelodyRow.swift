//
//  MelodyRow.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct MelodyRow: Equatable {
    struct Item: Equatable {
        let note: MelodyNote
        let indexInMelody: Int
    }

    let items: [Item]
}
