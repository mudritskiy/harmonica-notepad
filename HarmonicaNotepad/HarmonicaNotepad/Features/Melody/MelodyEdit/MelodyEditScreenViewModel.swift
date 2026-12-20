//
//  MelodyEditScreenViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.05.2025.
//

import MusicTheory
import SwiftUI

@Observable
final class MelodyEditScreenViewModel {
    // MARK: - Dependencies
    private let _playerService: PlayerService
    private let _melodyService: MelodyService
    private let _pasteboard: UIPasteboard
    private let _onApply: (Melody) -> Void

    // MARK: - Properties
    let configuration: HarmonicaLayoutConfiguration
    var showAlert = false
    var activeSheet: ActiveSheet? {
        didSet {
            guard activeSheet != nil else { return }

            _playerService.stopPlayingMelody()
        }
    }

    var cursorIndex: Int?

    @ObservationIgnored var key: Key = .default
    @ObservationIgnored var notes: [MelodyNote] = []
    @ObservationIgnored var tempo: Tempo
    @ObservationIgnored var dismiss: Action?
    @ObservationIgnored let serviceKeyboardEvents = EventStream<ServiceKeyboardEvent>()
    @ObservationIgnored var layoutViewProps: HarmonicaLayoutViewProps?

    private(set) var alertInfo: AlertInfo = .empty
    private(set) var melodyRows: [MelodyRow] = []

    private var _layout: HarmonicaLayout
    private var _notesGrid: HarmonicaLayoutNotesGrid
    private var _playbackTask: Task<Void, Never>?
    private let _initialMelody: Melody

    // MARK: - Init
    init(
        melody: Melody,
        onApply: @escaping (Melody) -> Void,
        playerService: PlayerService,
        melodyService: MelodyService,
        pasteboard: UIPasteboard,
        configuration: HarmonicaLayoutConfiguration
    ) {
        _playerService = playerService
        _melodyService = melodyService
        _pasteboard = pasteboard
        _onApply = onApply

        _initialMelody = melody
        let layout = HarmonicaLayout(key: melody.key)
        self.configuration = configuration
        _layout = layout
        _notesGrid = layout.layoutGrid(with: configuration)
        key = melody.key
        notes = melody.notes
        tempo = melody.tempo
        cursorIndex = melody.notes.count - 1

        _updateLayoutViewProps()
        _updateMelodyRows()
    }

    isolated deinit {
        _playbackTask?.cancel()
        _playbackTask = nil
        _playerService.stopPlayingMelody()
    }

    func playerEventStream() -> AsyncStream<PlayerEvent> {
        _playerService.playerEvents.stream()
    }

    func melodyToolbarViewProps() -> MelodyToolbarViewProps {
        MelodyToolbarViewProps(
            playerEventStream: _playerService.playerEvents.stream(),
            tempoTitle: "\(Int(tempo.bpm))",
            keyTitle: key.description,
            onPlayTap: onPlayTap,
            onClearTap: onClearTap,
            onTempoTap: onTempoTap,
            onKeyTap: onKeyTap
        )
    }

    func onTempoTap() {
        activeSheet = .tempo
    }

    func onTempoChange(to tempo: Tempo) {
        self.tempo = tempo
        activeSheet = nil
    }

    func onKeyTap() {
        activeSheet = .key
    }

    func onKeyChange(to key: Key) {
        self.key = key
        _layout = HarmonicaLayout(key: key)
        _updateNotesGrid()
        activeSheet = nil
    }

    func onPlayTap() {
        guard !notes.isEmpty else { return }

        if _playerService.isPlayingMelody {
            _playerService.stopPlayingMelody()
        } else {
            _playerService.playMelody(notes, with: tempo)
        }
    }

    func onServiceKeyTap(_ key: ServiceKeyboardEvent) {
        switch key {
            case .addNewLine:
                _addMelodyNote(MelodyNote.newLine)
            case .addSpace:
                _addMelodyNote(MelodyNote.silence)
            case .removeLast:
                _removeNoteAtCursor()
            case .showSettings:
                activeSheet = .layout
        }
    }

    func onClearTap() {
        _playerService.stopPlayingMelody()
        notes.removeAll()
        _updateMelodyRows()
    }

    func onPasteTap() {
        defer {
            showAlert = true
        }

        guard let text = _pasteboard.string else {
            alertInfo = AlertInfo(
                title: "Nothing to paste",
                message: "Empty pasteboard",
                buttons: []
            )
            return
        }

        let notes = _melodyService.parseNotes(from: text, baseNotes: _layout.notes)
        guard !notes.isEmpty else {
            alertInfo = AlertInfo(
                title: "Invalid text",
                message: "Copied text cannot be parsed as a melody",
                buttons: []
            )
            return
        }

        alertInfo = AlertInfo(
            title: "Paste melody?",
            message: "This will discard your current changes",
            buttons: [
                AlertButton("Apply", role: .confirm) { [weak self] in
                    self?.notes = notes
                    self?._updateMelodyRows()
                },
                AlertButton("Cancel", role: .cancel) { [weak self] in
                    self?.showAlert = false
                }
            ]
        )
    }

    func onApplyTap() {
        guard _hasChanges else {
            dismiss?()
            return
        }

        alertInfo = AlertInfo(
            title: "Apply changes?",
            message: "Do you want to apply the changes you made?",
            buttons: [
                AlertButton("Apply", role: .confirm) { [weak self] in
                    self?._applyMelody()
                },
                AlertButton("Keep Editing", role: .none) { [weak self] in
                    self?.showAlert = false
                }
            ]
        )
        showAlert = true
    }

    func onCancelTap() {
        guard _hasChanges else {
            dismiss?()
            return
        }

        alertInfo = AlertInfo(
            title: "Discard changes?",
            message: "Your unsaved edits will be lost.",
            buttons: [
                AlertButton("Discard", role: .destructive) { [weak self] in
                    self?.dismiss?()
                },
                AlertButton("Keep Editing", role: .cancel) { [weak self] in
                    self?.showAlert = false
                }
            ]
        )
        showAlert = true
    }

    func applyConfiguration() {
        _updateNotesGrid()
    }

    // MARK: - Private
    private var _hasChanges: Bool {
        key != _initialMelody.key || tempo.bpm != _initialMelody.tempo.bpm || notes != _initialMelody.notes
    }

    private func _updateNotesGrid() {
        _notesGrid = _layout.layoutGrid(with: configuration)
        _updateLayoutViewProps()
    }

    private func _updateLayoutViewProps() {
        layoutViewProps = HarmonicaLayoutViewProps(
            configuration: configuration,
            notesGrid: _notesGrid,
            font: .title3,
            serviceKeyboardEvents: serviceKeyboardEvents
        ) { [weak self] note in
            let melodyNote = MelodyNote(note: note, value: NoteValue(type: .quarter))
            self?._addAndPlayNote(melodyNote)
        }
    }

    private func _addAndPlayNote(_ note: MelodyNote) {
        _playbackTask?.cancel()
        _playbackTask = Task {
            _addMelodyNote(note)
            await _playerService.playNote(note, with: tempo)
        }
    }

    private func _addMelodyNote(_ note: MelodyNote) {
        if let cursorIndex {
            notes.insert(note, at: cursorIndex + 1)
            self.cursorIndex = cursorIndex + 1
        } else {
            notes.append(note)
        }
        _updateMelodyRows()
    }

    private func _removeNoteAtCursor() {
        guard !notes.isEmpty, let cursorIndex
        else { return }

        notes.remove(at: cursorIndex)
        self.cursorIndex = cursorIndex - 1
        _updateMelodyRows()
    }

    private func _updateMelodyRows() {
        melodyRows = _melodyService.breakInRows(notes: notes)
    }

    private func _applyMelody() {
        let melody = Melody(
            key: key,
            tempo: tempo,
            notes: notes
        )
        _onApply(melody)
        dismiss?()
    }
}
