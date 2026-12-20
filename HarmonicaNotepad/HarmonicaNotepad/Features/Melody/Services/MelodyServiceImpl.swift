//
//  MelodyServiceImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct MelodyServiceImpl: MelodyService {
    // MARK: - Dependencies
    private let _melodyNotesParser: MelodyNotesParser

    // MARK: - Init
    init(melodyNotesParser: MelodyNotesParser) {
        _melodyNotesParser = melodyNotesParser
    }

    func breakInRows(notes: [MelodyNote]) -> [MelodyRow] {
        var result: [MelodyRow] = []
        var currentRow: [MelodyRow.Item] = []

        for (index, note) in notes.enumerated() {
            if note.type == .newLine {
                result.append(MelodyRow(items: currentRow))
                currentRow.removeAll()
                continue
            }

            currentRow.append(
                MelodyRow.Item(
                    note: note,
                    indexInMelody: index
                )
            )
        }

        if !currentRow.isEmpty {
            result.append(MelodyRow(items: currentRow))
        }

        return result
    }

    func parseNotes(from text: String, baseNotes: [HarmonicaNote]) -> [MelodyNote] {
        _melodyNotesParser.parseNotes(from: text, baseNotes: baseNotes)
    }
}
