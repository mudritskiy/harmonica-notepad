//
//  MelodyEditScreenViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

@testable import HarmonicaNotepad
import MusicTheory
import Testing
import UIKit

@Suite("MelodyEditScreenViewModel")
struct MelodyEditScreenViewModelTests {
    @Test("init puts the cursor on the last note and builds one row")
    func initState() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel

        #expect(viewModel.cursorIndex == 2)
        #expect(viewModel.melodyRows.count == 1)
    }

    @Test("add space inserts a silence after the cursor and moves the cursor")
    func addSpace() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel

        viewModel.onServiceKeyTap(.addSpace)

        #expect(viewModel.notes.count == 4)
        #expect(viewModel.notes[3].type == .silence)
        #expect(viewModel.cursorIndex == 3)
    }

    @Test("add new line in the middle inserts it after the cursor and splits the rows")
    func addNewLineInMiddle() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel
        viewModel.cursorIndex = 0

        viewModel.onServiceKeyTap(.addNewLine)

        #expect(viewModel.notes[1].type == .newLine)
        #expect(viewModel.notes.count == 4)
        #expect(viewModel.cursorIndex == 1)
        #expect(viewModel.melodyRows.count == 2)
    }

    @Test("remove last removes the note under the cursor")
    func removeAtCursor() {
        let notes = _notes(3)
        let viewModel = _makeViewModel(notes: notes).viewModel
        viewModel.cursorIndex = 1

        viewModel.onServiceKeyTap(.removeLast)

        #expect(viewModel.notes == [notes[0], notes[2]])
        #expect(viewModel.cursorIndex == 0)
    }

    @Test("remove last on empty notes does nothing")
    func removeOnEmpty() {
        let viewModel = _makeViewModel(notes: []).viewModel

        viewModel.onServiceKeyTap(.removeLast)

        #expect(viewModel.notes.isEmpty)
    }

    @Test("clear stops playback and empties notes and rows")
    func clear() {
        let (viewModel, player, _) = _makeViewModel(notes: _notes(3))

        viewModel.onClearTap()

        #expect(viewModel.notes.isEmpty)
        #expect(viewModel.melodyRows.isEmpty)
        #expect(player.stopCallCount == 1)
    }

    @Test("play starts the melody, a second tap stops it")
    func playThenStop() {
        let (viewModel, player, _) = _makeViewModel(notes: _notes(3))

        viewModel.onPlayTap()
        #expect(player.playedMelodies.count == 1)

        viewModel.onPlayTap()
        #expect(player.stopCallCount == 1)
        #expect(player.playedMelodies.count == 1)
    }

    @Test("play with no notes does nothing")
    func playEmpty() {
        let (viewModel, player, _) = _makeViewModel(notes: [])

        viewModel.onPlayTap()

        #expect(player.playedMelodies.isEmpty)
        #expect(player.stopCallCount == 0)
    }

    @Test("paste with an empty pasteboard alerts that there is nothing to paste")
    func pasteEmpty() {
        let (viewModel, _, _) = _makeViewModel(notes: _notes(3))

        viewModel.onPasteTap()

        #expect(viewModel.alertInfo.title == "Nothing to paste")
        #expect(viewModel.showAlert)
    }

    @Test("paste with unparsable text alerts invalid text")
    func pasteInvalid() {
        let (viewModel, _, _) = _makeViewModel(notes: _notes(3), pasteboardText: "abc")

        viewModel.onPasteTap()

        #expect(viewModel.alertInfo.title == "Invalid text")
        #expect(viewModel.showAlert)
    }

    @Test("paste with a valid melody asks for confirmation and Apply replaces the notes")
    func pasteValid() throws {
        let (viewModel, _, _) = _makeViewModel(notes: _notes(1), pasteboardText: "4 -4 5")

        viewModel.onPasteTap()
        #expect(viewModel.alertInfo.title == "Paste melody?")

        let apply = try #require(viewModel.alertInfo.buttons.first { $0.title == "Apply" })
        apply.action()

        #expect(viewModel.notes.count == 3)
        #expect(viewModel.melodyRows.count == 1)
    }

    @Test("cancel without edits dismisses without asking")
    func cancelWithoutEdits() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel
        var dismissCount = 0
        viewModel.dismiss = { dismissCount += 1 }

        viewModel.onCancelTap()

        #expect(dismissCount == 1)
        #expect(!viewModel.showAlert)
    }

    @Test("cancel after an edit asks to discard changes")
    func cancelAfterEdit() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel
        var dismissCount = 0
        viewModel.dismiss = { dismissCount += 1 }
        viewModel.onServiceKeyTap(.addSpace)

        viewModel.onCancelTap()

        #expect(dismissCount == 0)
        #expect(viewModel.alertInfo.title == "Discard changes?")
        #expect(viewModel.showAlert)
    }

    @Test("cancel after a tempo change asks to discard changes")
    func cancelAfterTempoChange() {
        let viewModel = _makeViewModel(notes: _notes(3)).viewModel

        viewModel.onTempoChange(to: Tempo(bpm: 90))
        viewModel.onCancelTap()

        #expect(viewModel.showAlert)
    }

    @Test("discard while playing stops playback once the editor is released")
    func discardWhilePlayingStopsPlayback() async throws {
        let player = FakePlayerService()
        var viewModel: MelodyEditScreenViewModel? = _makeViewModel(notes: _notes(3), player: player).viewModel
        var dismissCount = 0
        viewModel?.dismiss = { dismissCount += 1 }
        viewModel?.onPlayTap()
        viewModel?.onServiceKeyTap(.addSpace)

        viewModel?.onCancelTap()
        let discard = try #require(viewModel?.alertInfo.buttons.first { $0.title == "Discard" })
        discard.action()
        viewModel = nil

        try await TestWaiting.until { player.stopCallCount == 1 }
        #expect(dismissCount == 1)
        #expect(player.stopCallCount == 1)
    }

    @Test("apply passes the current melody to onApply and dismisses")
    func apply() throws {
        let notes = _notes(3)
        var appliedMelodies: [Melody] = []
        let viewModel = _makeViewModel(notes: notes, onApply: { appliedMelodies.append($0) }).viewModel
        var dismissCount = 0
        viewModel.dismiss = { dismissCount += 1 }

        viewModel.onServiceKeyTap(.addSpace)
        viewModel.onApplyTap()
        #expect(viewModel.alertInfo.title == "Apply changes?")
        let apply = try #require(viewModel.alertInfo.buttons.first { $0.title == "Apply" })
        apply.action()

        #expect(appliedMelodies.count == 1)
        #expect(appliedMelodies.first?.notes.count == notes.count + 1)
        #expect(dismissCount == 1)
    }

    @Test("apply without edits dismisses without asking or applying")
    func applyWithoutEdits() {
        var appliedCount = 0
        let viewModel = _makeViewModel(notes: _notes(3), onApply: { _ in appliedCount += 1 }).viewModel
        var dismissCount = 0
        viewModel.dismiss = { dismissCount += 1 }

        viewModel.onApplyTap()

        #expect(dismissCount == 1)
        #expect(appliedCount == 0)
        #expect(!viewModel.showAlert)
    }

    @Test("tempo change updates the tempo and closes the sheet, key tap opens the key sheet and stops playback")
    func tempoAndKey() {
        let (viewModel, player, _) = _makeViewModel(notes: _notes(3))

        viewModel.onTempoChange(to: Tempo(bpm: 90))
        #expect(viewModel.tempo.bpm == 90)
        #expect(viewModel.activeSheet == nil)
        #expect(player.stopCallCount == 0)

        viewModel.onKeyTap()
        #expect(viewModel.activeSheet == .key)
        #expect(player.stopCallCount == 1)
    }

    // MARK: - Private
    private func _notes(_ count: Int) -> [MelodyNote] {
        HarmonicaLayout(key: .default).notes.prefix(count).map { MelodyNote(note: $0) }
    }

    private func _makeViewModel(
        notes: [MelodyNote],
        pasteboardText: String? = nil,
        player: FakePlayerService = FakePlayerService(),
        onApply: @escaping (Melody) -> Void = { _ in }
    ) -> (viewModel: MelodyEditScreenViewModel, player: FakePlayerService, pasteboard: UIPasteboard) {
        let pasteboard = UIPasteboard.withUniqueName()
        pasteboard.string = pasteboardText
        let viewModel = MelodyEditScreenViewModel(
            melody: Melody(key: .default, tempo: .default, notes: notes),
            onApply: onApply,
            playerService: player,
            melodyService: MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl()),
            pasteboard: pasteboard,
            configuration: HarmonicaLayoutConfiguration()
        )
        return (viewModel, player, pasteboard)
    }
}
