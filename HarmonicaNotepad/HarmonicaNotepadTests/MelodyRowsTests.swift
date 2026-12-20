@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("Melody rows")
struct MelodyRowsTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("rows split at line breaks and every item points back to its note in the melody")
    func rowsSplitAtLineBreaks() {
        let notes = _makeNotes([.normal, .silence, .newLine, .normal, .newLine, .normal])

        let rows: [MelodyRow] = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).breakInRows(notes: notes)

        #expect(rows.map { $0.items.map(\.indexInMelody) } == [[0, 1], [3], [5]])
        for item in rows.flatMap(\.items) {
            #expect(item.note == notes[item.indexInMelody])
        }
    }

    @Test("a trailing line break adds no empty row")
    func trailingLineBreak() {
        let notes = _makeNotes([.normal, .newLine, .normal, .newLine])

        let rows: [MelodyRow] = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).breakInRows(notes: notes)

        #expect(rows.map { $0.items.map(\.indexInMelody) } == [[0], [2]])
    }

    @Test("two line breaks in a row leave an empty row between the notes")
    func doubleLineBreak() {
        let notes = _makeNotes([.normal, .newLine, .newLine, .normal])

        let rows: [MelodyRow] = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).breakInRows(notes: notes)

        #expect(rows.map { $0.items.map(\.indexInMelody) } == [[0], [], [3]])
    }

    @Test("a melody without notes has no rows")
    func emptyMelody() {
        let rows: [MelodyRow] = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).breakInRows(notes: [])

        #expect(rows.isEmpty)
    }

    // MARK: - Private
    private func _makeNotes(_ types: [MelodyNoteType]) -> [MelodyNote] {
        types.enumerated().map { offset, type in
            switch type {
                case .normal: MelodyNote(note: _cNotes[offset])
                case .silence: .silence
                case .newLine: .newLine
            }
        }
    }
}
