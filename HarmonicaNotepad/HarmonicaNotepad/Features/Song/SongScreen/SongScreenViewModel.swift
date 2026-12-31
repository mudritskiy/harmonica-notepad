//
//  SongScreenViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 23.11.2025.
//

import MusicTheory
import SwiftData
import SwiftUI

@Observable
final class SongScreenViewModel {
    enum Route {
        case editSong(SongEditScreenViewModel)
    }

    // MARK: - Dependencies
    private let _modelContext: ModelContext
    private let _playerService: PlayerService
    private let _melodyService: MelodyService
    private let _listsService: SongsListsService
    private let _melodyEditScreenAssembly: MelodyEditScreenAssembly
    private let _songEditScreenAssembly: SongEditScreenAssembly
    private let _router: any AppRouter

    // MARK: - Properties
    let song: HarmonicaSong
    private(set) var properties: SongEditableProperties
    private(set) var melody: MelodyWrapper
    var notes: [MelodyNote]
    private(set) var melodyRows: [MelodyRow]
    var isPlayingMelody = false
    var showAlert = false
    let listSelectionProps = AutoSizingBottomSheetProps(
        title: "Select lists",
        backgroundColor: Theme.colors.background.page,
        dragIndicatorVisibility: .visible
    )

    var songDuration: String {
        let duration = melody.value.duration()
        let result = _formattedDuration(from: duration)
        return result
    }

    var songCount: Int { melody.value.count }

    private(set) var isSongListVisible = false
    private(set) var listsWithSong: [SongsList] = []
    private(set) var listsWithSongWrappedItems: [WrappedTextListView.Item] = []
    private(set) var listsWithSongProps = WrappedTextListItemViewProps(
        color: Theme.colors.text.primary,
        backgroundColor: Theme.colors.background.surface,
        borderColor: Theme.colors.separator,
        cornerRadius: 16,
        insets: EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14)
    )

    private(set) var alertInfo: AlertInfo = .empty
    private(set) var hasUnsavedChanges = false

    @ObservationIgnored private var _hasStartedPlayback = false

    // MARK: - Init
    init(
        song: HarmonicaSong?,
        modelContext: ModelContext,
        playerService: PlayerService,
        melodyService: MelodyService,
        listsService: SongsListsService,
        melodyEditScreenAssembly: MelodyEditScreenAssembly,
        songEditScreenAssembly: SongEditScreenAssembly,
        router: any AppRouter
    ) {
        _modelContext = modelContext
        _playerService = playerService
        _melodyService = melodyService
        _listsService = listsService
        _melodyEditScreenAssembly = melodyEditScreenAssembly
        _songEditScreenAssembly = songEditScreenAssembly
        _router = router

        let song = song ?? .new()
        self.song = song
        properties = SongEditableProperties(with: song)
        melody = song.melody
        notes = song.melody.notes
        melodyRows = melodyService.breakInRows(notes: song.melody.notes)
    }

    isolated deinit {
        guard _hasStartedPlayback else { return }

        _playerService.stopPlayingMelody()
    }

    func observePlayingState() async {
        let isPlayingMelodyStream = _playerService.isPlayingMelodyStream
        _updatePlayingState(_playerService.isPlayingMelody)

        for await isPlaying in isPlayingMelodyStream {
            _updatePlayingState(isPlaying)
        }
    }

    func playerEventStream() -> AsyncStream<PlayerEvent> {
        _playerService.playerEvents.stream()
    }

    func makeMelodyEditScreenViewModel() -> MelodyEditScreenViewModel {
        _melodyEditScreenAssembly.makeViewModel(melody: melody.value) { [weak self] melody in
            self?._updateMelody(melody)
        }
    }

    func showMelodyEdit() {
        let melodyEditScreenViewModel = makeMelodyEditScreenViewModel()
        _router.navigate(to: SongScreenRoute.editMelody(melodyEditScreenViewModel))
    }

    func makeSongEditScreenViewModel() -> SongEditScreenViewModel {
        _songEditScreenAssembly.makeViewModel(
            songId: song.id,
            properties: properties,
            melody: melody.value
        ) { [weak self] songProperties in
            self?._updateSong(with: songProperties)
        }
    }

    func fetchLists() {
        let songId = song.id
        let predicate = #Predicate<SongsListData> { data in
            data.songId == songId
        }

        let descriptor = FetchDescriptor<SongsListData>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.addedDate)]
        )

        let result = (try? _modelContext.fetch(descriptor)) ?? []

        listsWithSong = result.compactMap(\.songsList)
        listsWithSongWrappedItems = listsWithSong.map {
            WrappedTextListView.Item(text: $0.name) {}
        }
        isSongListVisible = !listsWithSong.isEmpty
    }

    func addSong(to list: SongsList) {
        _listsService.add(song.id, to: list.id, in: _modelContext)
        fetchLists()
    }

    func removeSong(from list: SongsList) {
        _listsService.removeSong(song.id, from: list, in: _modelContext)
        fetchLists()
    }

    func onPlayTap() {
        guard !notes.isEmpty else { return }

        if _playerService.isPlayingMelody {
            _playerService.stopPlayingMelody()
            _hasStartedPlayback = false
        } else {
            let tempo = Tempo(bpm: melody.bpm)
            _playerService.playMelody(notes, with: tempo)
            _hasStartedPlayback = true
        }
    }

    func save(completion: Action) {
        song.title = properties.title
        song.artist = properties.artist
        song.comments = properties.comments
        song.melody = melody
        _modelContext.insert(song)
        try? _modelContext.save()
        hasUnsavedChanges = false
        completion()
    }

    func onCloseTap(dismiss: @escaping Action) {
        guard hasUnsavedChanges else {
            dismiss()
            return
        }

        alertInfo = AlertInfo(
            title: "Discard changes?",
            message: "Your unsaved edits will be lost.",
            buttons: [
                AlertButton("Discard", role: .destructive) {
                    dismiss()
                },
                AlertButton("Keep Editing", role: .cancel) { [weak self] in
                    self?.showAlert = false
                }
            ]
        )
        showAlert = true
    }

    func onDelete(completion: @escaping Action) {
        alertInfo = AlertInfo(
            title: "Delete song?",
            message: "Song will be lost.",
            buttons: [
                AlertButton("Confirm", role: .destructive) { [weak self] in
                    guard let self else { return }

                    _listsService.deleteSong(
                        song,
                        in: _modelContext
                    )
                    completion()
                },
                AlertButton("Cancel", role: .cancel) { [weak self] in
                    self?.showAlert = false
                }
            ]
        )
        showAlert = true
    }

    // MARK: - Private
    private func _updatePlayingState(_ isPlaying: Bool) {
        isPlayingMelody = isPlaying
        if !isPlaying {
            _hasStartedPlayback = false
        }
    }

    private func _updateMelody(_ newMelody: Melody) {
        melody = MelodyWrapper(newMelody)
        notes = melody.notes
        melodyRows = _melodyService.breakInRows(notes: notes)
        hasUnsavedChanges = true
    }

    private func _updateSong(with songProperties: HarmonicaSongProperties) {
        properties = SongEditableProperties(with: songProperties)
        hasUnsavedChanges = true
    }

    private func _formattedDuration(from time: TimeInterval) -> String {
        let totalSeconds = Int(time.rounded())

        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        var parts: [String] = []

        if hours > 0 {
            let hoursSuffix = hours == 1 ? String.empty : "s"
            parts.append("\(hours) hour" + hoursSuffix)
        }

        if minutes > 0 {
            parts.append("\(minutes) m")
        }

        if seconds > 0 {
            let secondsUnit = minutes > 0 ? "s" : "sec"
            parts.append("\(seconds) " + secondsUnit)
        }

        return parts.isEmpty ? "0 sec" : parts.joined(separator: " ")
    }
}
