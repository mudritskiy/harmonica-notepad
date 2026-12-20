@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("Tab text parsing")
struct TabTextParsingTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("plain holes parse as natural blow and draw notes")
    func plainHoles() throws {
        let notes = _parse("4 -4 5")
        let expectedNotes = try [
            _melodyNote(4, .blow, .natural),
            _melodyNote(4, .draw, .natural),
            _melodyNote(5, .blow, .natural)
        ]

        #expect(notes == expectedNotes)
    }

    @Test("apostrophes after a draw hole give bend levels one to three")
    func drawBends() throws {
        let bendLevel1 = try _melodyNote(3, .draw, .bend(.level1))
        let bendLevel2 = try _melodyNote(3, .draw, .bend(.level2))
        let bendLevel3 = try _melodyNote(3, .draw, .bend(.level3))

        #expect(_parse("-3'") == [bendLevel1])
        #expect(_parse("-3''") == [bendLevel2])
        #expect(_parse("-3'''") == [bendLevel3])
    }

    @Test("four apostrophes behave like three")
    func fourApostrophes() {
        #expect(_parse("-3''''") == _parse("-3'''"))
    }

    @Test("degree sign and star both mean overblow on blow and overdraw on draw")
    func overblowAndOverdraw() throws {
        let overblow = try _melodyNote(6, .blow, .overblow)
        let overdraw = try _melodyNote(7, .draw, .overdraw)

        #expect(_parse("6°") == [overblow])
        #expect(_parse("6*") == [overblow])
        #expect(_parse("-7°") == [overdraw])
    }

    @Test("a bend missing from the layout is dropped and its neighbours are kept")
    func unavailableBendDropped() throws {
        let neighbours = try [
            _melodyNote(4, .blow, .natural),
            _melodyNote(6, .blow, .natural)
        ]

        #expect(_parse("4 5' 6") == neighbours)
    }

    @Test("an overblow missing from the layout is dropped and its neighbours are kept")
    func unavailableOverblowDropped() throws {
        let neighbours = try [
            _melodyNote(4, .blow, .natural),
            _melodyNote(6, .blow, .natural)
        ]

        #expect(_parse("4 2° 6") == neighbours)
    }

    @Test("characters that are not tab symbols are ignored")
    func nonTabCharactersIgnored() {
        #expect(_parse("4a, -4b!") == _parse("4 -4"))
    }

    @Test("blank lines collapse into one line break between notes")
    func lineBreaksCollapse() throws {
        let notes = _parse("4\n\n\n-4")
        let blowNote = try _melodyNote(4, .blow, .natural)
        let drawNote = try _melodyNote(4, .draw, .natural)

        #expect(notes.map(\.type) == [.normal, .newLine, .normal])
        #expect(notes[0] == blowNote)
        #expect(notes[2] == drawNote)
    }

    @Test("leading and trailing blank lines are dropped")
    func edgeLinesDropped() {
        let notes = _parse("\n\n4\n-4\n\n")

        #expect(notes.map(\.type) == [.normal, .newLine, .normal])
    }

    @Test("text without notes gives an empty melody")
    func noNotes() {
        #expect(_parse("").isEmpty)
        #expect(_parse("abc").isEmpty)
        #expect(_parse("\n\n").isEmpty)
    }

    @Test("10 is hole ten for blow, draw and bends")
    func holeTen() throws {
        let expectedNotes = try [
            _melodyNote(10, .blow, .natural),
            _melodyNote(10, .draw, .natural),
            _melodyNote(10, .blow, .bend(.level1))
        ]

        #expect(_parse("10 -10 10'") == expectedNotes)
    }

    @Test("digits written together are separate holes, except 10")
    func joinedDigits() throws {
        let expectedNotes = try [
            _melodyNote(4, .blow, .natural),
            _melodyNote(5, .blow, .natural),
            _melodyNote(10, .blow, .natural),
            _melodyNote(1, .blow, .natural)
        ]

        #expect(_parse("45 101") == expectedNotes)
    }

    // MARK: - Private
    private func _parse(_ text: String) -> [MelodyNote] {
        MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).parseNotes(from: text, baseNotes: _cNotes)
    }

    private func _melodyNote(
        _ hole: Int,
        _ direction: BreathDirection,
        _ technique: NoteTechnique
    ) throws -> MelodyNote {
        let position = HarmonicaNotePosition(hole: hole, direction: direction, technique: technique)
        let note = try #require(_cNotes.first { $0.position == position })
        return MelodyNote(note: note)
    }
}
