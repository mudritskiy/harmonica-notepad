@testable import HarmonicaNotepad
import MusicTheory
import Testing

@Suite("Tab text parsing")
struct TabTextParsingTests {
    private let _cNotes = HarmonicaLayout(key: Key(type: .c)).notes

    @Test("plain holes parse as natural blow and draw notes")
    func plainHoles() {
        let notes = _parse("4 -4 5")

        #expect(notes == [
            _melodyNote(4, .blow, .natural),
            _melodyNote(4, .draw, .natural),
            _melodyNote(5, .blow, .natural)
        ])
    }

    @Test("apostrophes after a draw hole give bend levels one to three")
    func drawBends() {
        #expect(_parse("-3'") == [_melodyNote(3, .draw, .bend(.level1))])
        #expect(_parse("-3''") == [_melodyNote(3, .draw, .bend(.level2))])
        #expect(_parse("-3'''") == [_melodyNote(3, .draw, .bend(.level3))])
    }

    @Test("four apostrophes behave like three")
    func fourApostrophes() {
        #expect(_parse("-3''''") == _parse("-3'''"))
    }

    @Test("degree sign and star both mean overblow on blow and overdraw on draw")
    func overblowAndOverdraw() {
        #expect(_parse("6°") == [_melodyNote(6, .blow, .overblow)])
        #expect(_parse("6*") == [_melodyNote(6, .blow, .overblow)])
        #expect(_parse("-7°") == [_melodyNote(7, .draw, .overdraw)])
    }

    @Test("a bend missing from the layout is dropped and its neighbours are kept")
    func unavailableBendDropped() {
        #expect(_parse("4 5' 6") == [
            _melodyNote(4, .blow, .natural),
            _melodyNote(6, .blow, .natural)
        ])
    }

    @Test("characters that are not tab symbols are ignored")
    func nonTabCharactersIgnored() {
        #expect(_parse("4a, -4b!") == _parse("4 -4"))
    }

    @Test("blank lines collapse into one line break between notes")
    func lineBreaksCollapse() {
        let notes = _parse("4\n\n\n-4")

        #expect(notes.map(\.type) == [.normal, .newLine, .normal])
        #expect(notes[0] == _melodyNote(4, .blow, .natural))
        #expect(notes[2] == _melodyNote(4, .draw, .natural))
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

    // MARK: - Private
    private func _parse(_ text: String) -> [MelodyNote] {
        MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()).parseNotes(from: text, baseNotes: _cNotes)
    }

    private func _melodyNote(_ hole: Int, _ direction: BreathDirection, _ technique: NoteTechnique) -> MelodyNote {
        let position = HarmonicaNotePosition(hole: hole, direction: direction, technique: technique)
        let note = _cNotes.first { $0.position == position }
        return MelodyNote(note: note!)
    }
}
