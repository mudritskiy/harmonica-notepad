import Foundation
@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("Melody storage")
struct MelodyStorageTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("encoding to JSON and back keeps notes, line breaks and silences in order")
    func jsonRoundTrip() throws {
        let melody = try _makeMelody()

        let data = try JSONEncoder().encode(MelodyWrapper(melody))
        let decoded = try JSONDecoder().decode(MelodyWrapper.self, from: data)

        #expect(decoded.key == melody.key)
        #expect(decoded.bpm == melody.tempo.bpm)
        #expect(decoded.notes.map(\.type) == melody.notes.map(\.type))
        #expect(decoded.notes.map(\.note.position) == melody.notes.map(\.note.position))
        #expect(decoded.notes.map(\.value.rate) == melody.notes.map(\.value.rate))
    }

    @Test("reading a stored melody for another key keeps positions and moves pitches to that key")
    func readingInAnotherKey() throws {
        let melody = try _makeMelody()
        var wrapper = MelodyWrapper(melody)
        wrapper.key = Key(type: .g)

        let notes = wrapper.notes

        #expect(notes.map(\.type) == melody.notes.map(\.type))
        #expect(notes.map(\.note.position) == melody.notes.map(\.note.position))
        let normalPairs = zip(notes, melody.notes).filter { $0.1.type == .normal }
        for (shifted, original) in normalPairs {
            #expect(Int(shifted.note.midiNote) == Int(original.note.midiNote) + 7)
        }
    }

    // MARK: - Private
    private func _makeMelody() throws -> Melody {
        let first = try #require(_cNotes.first { $0.hole == 4 && $0.direction == .blow && $0.technique == .natural })
        let second = try #require(
            _cNotes.first { $0.hole == 3 && $0.direction == .draw && $0.technique == .bend(.level2) }
        )
        let notes = [
            MelodyNote(note: first, value: NoteValue(type: .half)),
            MelodyNote(note: second, value: NoteValue(type: .eighth)),
            .newLine,
            .silence,
            MelodyNote(note: first)
        ]
        return Melody(key: Key(type: .c), tempo: Tempo(bpm: 96), notes: notes)
    }
}
