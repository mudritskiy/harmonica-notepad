@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("Note presentation")
struct NotePresentationTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("notes show as they are written in tabs")
    func tabNotation() {
        #expect(_presentation(4, .blow, .natural) == "4")
        #expect(_presentation(4, .draw, .natural) == "-4")
        #expect(_presentation(3, .draw, .bend(.level2)) == "-3''")
        #expect(_presentation(6, .blow, .overblow) == "6°")
        #expect(_presentation(7, .draw, .overdraw) == "-7°")
    }

    @Test("parsing a note's presentation gives the same note back")
    func roundTrip() {
        let singleDigitNotes = _cNotes.filter { $0.hole < 10 }

        for note in singleDigitNotes {
            let parsed = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl())
                .parseNotes(from: note.presentation, baseNotes: _cNotes)

            #expect(parsed == [MelodyNote(note: note)], "\(note.presentation) did not round-trip")
        }
    }

    // MARK: - Private
    private func _presentation(_ hole: Int, _ direction: BreathDirection, _ technique: NoteTechnique) -> String? {
        let position = HarmonicaNotePosition(hole: hole, direction: direction, technique: technique)
        return _cNotes.first { $0.position == position }?.presentation
    }
}
