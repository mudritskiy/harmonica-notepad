//
//  MelodyEditScreenViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.05.2025.
//

import Combine
import MusicTheory
import SwiftUI

enum MelodyEditScreenAssembly {
    static func makeViewModel(
        with melody: Melody
    ) -> MelodyEditScreenViewModel {
        MelodyEditScreenViewModel(
            melody: melody,
            playerService: .shared,
            melodyService: MelodyServiceImpl()
        )
    }
}

@Observable
final class MelodyEditScreenViewModel {
    enum ActiveSheet: Identifiable {
        case tempo
        case key
        case layout

        var id: Int { hashValue }
    }

    // MARK: Depenencies
    private let _playerService: PlayerService
    private let _melodyService: MelodyService
    private let _pasteboard: UIPasteboard

    // MARK: - Published properties
    var showAlert = false
    var activeSheet: ActiveSheet? {
        didSet {
            _stopPlayingMelody(activeSheet != nil)
        }
    }

    // MARK: - Properties
    @ObservationIgnored var key: Key = .default
    @ObservationIgnored var notes: [MelodyNote] = []
    @ObservationIgnored var tempo: Tempo
    @ObservationIgnored var dismiss: (() -> Void)?

    private(set) var alertInfo: AlertInfo = .empty()
    private(set) var melodyRows: [MelodyRow] = []
    var cursorIndex: Int?

    private var _configuration: HarmonicaLayoutConfiguration
    private var _layout: HarmonicaLayout
    private var _notesGrid: HarmonicaLayoutNotesGrid

    private var _playbackTask: Task<Void, Never>?
    private var _cancellables = Set<AnyCancellable>()
    private var _serviceKeyboardTask: Task<Void, Never>?

    @ObservationIgnored let serviceKeyboardEvents = EventStream<ServiceKeyboardEvent>()
    @ObservationIgnored let melodyPublisher = PassthroughSubject<Melody, Never>()
    @ObservationIgnored var layoutViewProps: HarmonicaLayoutViewProps?

    // MARK: - Init
    init(
        melody: Melody,
        playerService: PlayerService,
        melodyService: MelodyService,
        pasteboard: UIPasteboard = .general,
        configuration: HarmonicaLayoutConfiguration = HarmonicaLayoutConfiguration()
    ) {
        _playerService = playerService
        _melodyService = melodyService
        _pasteboard = pasteboard

        let melodyKey = melody.key
        let layout = HarmonicaLayout(key: melodyKey)

        _configuration = configuration
        let notesGrid = layout.layoutGrid(with: configuration)
        self._notesGrid = notesGrid

        _layout = layout
        key = melodyKey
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

    // MARK: - View Methods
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
        updateNoteGrid(with: _layout)
        activeSheet = nil
    }

    private func _stopPlayingMelody(_ shouldStop: Bool) {
        guard shouldStop else { return }
        _playerService.stopPlayingMelody()
    }

    // MARK: - Action Panel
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
                _removeLastNote()
            case .showSettings:
                activeSheet = .layout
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

    private func _removeLastNote() {
        guard !notes.isEmpty, let cursorIndex else { return }
        notes.remove(at: cursorIndex)
        self.cursorIndex = cursorIndex - 1
        _updateMelodyRows()
    }

    func onClearTap() {
        _playerService.stopPlayingMelody()
        notes.removeAll()
        _updateMelodyRows()
    }

    // MARK: - Toolbar actions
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

    private func _applyMelody() {
        _updateMelody()
        dismiss?()
    }

    private func _updateMelody() {
        let melody = Melody(
            key: key,
            tempo: tempo,
            notes: notes
        )
        melodyPublisher.send(melody)
    }

    func onCancelTap() {
        alertInfo = AlertInfo(
            title: "Discard changes?",
            message: "Your unsaved edits will be lost.",
            buttons: [
                AlertButton("Discard", role: .destructive) {
                    self.dismiss?()
                },
                AlertButton("Keep Editing", role: .cancel) {
                    self.showAlert = false
                }
            ]
        )
        showAlert = true
    }

    private func _updateMelodyRows() {
        melodyRows = _melodyService.breakInRows(notes: notes)
    }

    // MARK: -
    func applyConfiguration(with congif: HarmonicaLayoutConfiguration) {
        _configuration = congif
        updateNoteGrid(with: _layout)
    }

    // MARK: - Layout Actions
    func updateNoteGrid(with layout: HarmonicaLayout) {
        _notesGrid = layout.layoutGrid(with: _configuration)
        _updateLayoutViewProps()
    }

    private func _updateLayoutViewProps() {
        let layoutViewProps = HarmonicaLayoutViewProps(
            congif: _configuration,
            notesGrid: _notesGrid,
            font: .title3,
            serviceKeyboardEvents: serviceKeyboardEvents
        )  { [weak self] note in
            let melodyNote = MelodyNote(note: note, value: NoteValue(type: .quarter))
            self?._addAndPlayNote(melodyNote)
        }
        self.layoutViewProps = layoutViewProps
    }

    private func _addAndPlayNote(_ note: MelodyNote) {
        _playbackTask?.cancel()
        _playbackTask = Task {
            await _addNote(note)
            await _playerService.playNote(note, with: tempo)
        }
    }

    @MainActor
    private func _addNote(_ note: MelodyNote) {
        _addMelodyNote(note)
    }
}
