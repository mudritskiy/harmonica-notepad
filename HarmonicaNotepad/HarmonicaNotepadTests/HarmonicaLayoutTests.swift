import Testing
import MusicTheory
@testable import HarmonicaNotepad

@Suite("Harmonica layout")
struct HarmonicaLayoutTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("C harp has the well-known pitches")
    func cHarpPitches() {
        #expect(_midi(1, .blow, .natural) == 60) // C4
        #expect(_midi(4, .blow, .natural) == 72) // C5
        #expect(_midi(4, .draw, .natural) == 74) // D5
        #expect(_midi(3, .draw, .bend(.level2)) == 69) // A4
    }

    @Test("C harp covers all ten holes")
    func tenHoles() {
        #expect(Set(_cNotes.map(\.hole)) == Set(1...10))
    }

    @Test("every key keeps the C positions and shifts each pitch by the key offset")
    func transposition() {
        let keys: [(key: Key, semitones: Int)] = [
            (Key(type: .d), 2),
            (Key(type: .g), 7),
            (Key(type: .a), 9),
            (Key(type: .f, accidental: .sharp), 6),
            (Key(type: .g, accidental: .flat), 6),
            (Key(type: .b, accidental: .flat), 10)
        ]

        for (key, semitones) in keys {
            let notes = HarmonicaLayout(key: key).notes

            #expect(notes.map(\.position) == _cNotes.map(\.position), "positions differ in \(key)")
            #expect(
                notes.map { Int($0.midiNote) } == _cNotes.map { Int($0.midiNote) + semitones },
                "pitches differ in \(key)"
            )
        }
    }

    // MARK: - Private
    private func _midi(_ hole: Int, _ direction: BreathDirection, _ technique: NoteTechnique) -> Int? {
        let position = HarmonicaNotePosition(hole: hole, direction: direction, technique: technique)
        return _cNotes.first { $0.position == position }.map { Int($0.midiNote) }
    }
}
