//
//  SongScreenViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation
@testable import HarmonicaNotepad
import MusicTheory
import SwiftData
import Testing

@Suite("SongScreenViewModel")
struct SongScreenViewModelTests {
    private let _container = Preview().container

    @Test(
        "song duration is formatted from the melody duration",
        arguments: [
            (0, "0 sec"),
            (45, "45 sec"),
            (125, "2 m 5 s"),
            (3725, "1 hour 2 m 5 s")
        ]
    )
    func songDuration(seconds: Int, expected: String) {
        let song = _makeSong(noteCount: seconds)
        let viewModel = _makeViewModel(song: song).viewModel

        #expect(viewModel.songDuration == expected)
    }

    @Test("fetchLists returns the lists containing the song in added order")
    func fetchLists() {
        let context = _container.mainContext
        let song = _makeSong(noteCount: 1)
        let firstList = SongsList(name: "First")
        let secondList = SongsList(name: "Second")
        context.insert(firstList)
        context.insert(secondList)
        let listsService = SongsListsServiceImpl()
        listsService.add(song.id, to: firstList.id, in: context)
        listsService.add(song.id, to: secondList.id, in: context)
        let viewModel = _makeViewModel(song: song).viewModel

        viewModel.fetchLists()

        #expect(viewModel.listsWithSong.map(\.name) == ["First", "Second"])
        #expect(viewModel.listsWithSongWrappedItems.count == 2)
        #expect(viewModel.isSongListVisible)
    }

    @Test("fetchLists hides the list section when the song is in no list")
    func fetchListsEmpty() {
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 1)).viewModel

        viewModel.fetchLists()

        #expect(viewModel.listsWithSong.isEmpty)
        #expect(!viewModel.isSongListVisible)
    }

    @Test("play starts the melody with the song notes")
    func play() {
        let (viewModel, player) = _makeViewModel(song: _makeSong(noteCount: 3))

        viewModel.onPlayTap()

        #expect(player.playedMelodies.count == 1)
        #expect(player.playedMelodies.first?.count == 3)
    }

    @Test("play while playing stops the melody")
    func playWhilePlaying() {
        let (viewModel, player) = _makeViewModel(song: _makeSong(noteCount: 3))
        player.isPlayingMelody = true

        viewModel.onPlayTap()

        #expect(player.stopCallCount == 1)
        #expect(player.playedMelodies.isEmpty)
    }

    @Test("saved properties update the draft, not the song, and mark unsaved changes")
    func savedProperties() {
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel
        let songEditScreenViewModel = viewModel.makeSongEditScreenViewModel()

        songEditScreenViewModel.songProperties.title = "New"
        songEditScreenViewModel.saveProperties()

        #expect(viewModel.properties.title == "New")
        #expect(song.title == "Song")
        #expect(viewModel.hasUnsavedChanges)
    }

    @Test("an applied melody stays out of the song until save")
    func melodyStaysInDraftUntilSave() throws {
        let song = _makeSong(noteCount: 3)
        let viewModel = _makeViewModel(song: song).viewModel
        let melodyEditScreenViewModel = viewModel.makeMelodyEditScreenViewModel()
        melodyEditScreenViewModel.onServiceKeyTap(.addSpace)
        melodyEditScreenViewModel.onApplyTap()
        let apply = try #require(melodyEditScreenViewModel.alertInfo.buttons.first { $0.title == "Apply" })
        apply.action()

        #expect(song.melody.notes.count == 3)
        #expect(viewModel.notes.count == 4)

        viewModel.save {}

        #expect(song.melody.notes.count == 4)
        #expect(!viewModel.hasUnsavedChanges)
    }

    @Test("save writes the draft properties into the song")
    func saveWritesDraft() {
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel
        let songEditScreenViewModel = viewModel.makeSongEditScreenViewModel()
        songEditScreenViewModel.songProperties.title = "New"
        songEditScreenViewModel.saveProperties()

        viewModel.save {}

        #expect(song.title == "New")
    }

    @Test("close without changes dismisses without asking")
    func closeWithoutChanges() {
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 1)).viewModel
        var dismissCount = 0

        viewModel.onCloseTap { dismissCount += 1 }

        #expect(dismissCount == 1)
        #expect(!viewModel.showAlert)
    }

    @Test("close with changes asks, Discard dismisses and leaves the song unchanged")
    func closeWithChangesDiscard() throws {
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel
        let songEditScreenViewModel = viewModel.makeSongEditScreenViewModel()
        songEditScreenViewModel.songProperties.title = "New"
        songEditScreenViewModel.saveProperties()
        var dismissCount = 0

        viewModel.onCloseTap { dismissCount += 1 }
        #expect(viewModel.alertInfo.title == "Discard changes?")
        #expect(dismissCount == 0)
        let discard = try #require(viewModel.alertInfo.buttons.first { $0.title == "Discard" })
        discard.action()

        #expect(dismissCount == 1)
        #expect(song.title == "Song")
    }

    @Test("save inserts the song into the context and calls completion")
    func save() async throws {
        let context = _container.mainContext
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel
        var isCompleted = false

        viewModel.save { isCompleted = true }
        try await TestWaiting.until { isCompleted }

        let songId = song.id
        let fetched = try context.fetch(FetchDescriptor<HarmonicaSong>(predicate: #Predicate { $0.id == songId }))
        #expect(isCompleted)
        #expect(fetched.count == 1)
    }

    @Test("delete asks for confirmation and Confirm removes the song")
    func delete() async throws {
        let context = _container.mainContext
        let song = _makeSong(noteCount: 1)
        context.insert(song)
        try context.save()
        let viewModel = _makeViewModel(song: song).viewModel
        var isCompleted = false

        viewModel.onDelete { isCompleted = true }
        #expect(viewModel.alertInfo.title == "Delete song?")
        #expect(viewModel.showAlert)

        let confirm = try #require(viewModel.alertInfo.buttons.first { $0.title == "Confirm" })
        confirm.action()
        try await TestWaiting.until { isCompleted }

        let remaining = try context.fetch(FetchDescriptor<HarmonicaSong>())
        #expect(isCompleted)
        #expect(remaining.isEmpty)
    }

    @Test("applying an edited melody refreshes the notes and rows and marks unsaved changes")
    func applyMelodyRefreshesNotesAndRows() throws {
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 3)).viewModel
        let melodyEditScreenViewModel = viewModel.makeMelodyEditScreenViewModel()
        melodyEditScreenViewModel.onServiceKeyTap(.addSpace)
        melodyEditScreenViewModel.onApplyTap()
        let apply = try #require(melodyEditScreenViewModel.alertInfo.buttons.first { $0.title == "Apply" })
        apply.action()

        let melodyService = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl())
        #expect(viewModel.notes.count == 4)
        #expect(viewModel.melodyRows == melodyService.breakInRows(notes: viewModel.notes))
        #expect(viewModel.hasUnsavedChanges)
    }

    @Test("a melody edit view model made after a discarded edit starts from the saved notes")
    func melodyEditAfterDiscardStartsFromSavedNotes() throws {
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 3)).viewModel
        let discardedEditViewModel = viewModel.makeMelodyEditScreenViewModel()
        discardedEditViewModel.onServiceKeyTap(.addSpace)
        discardedEditViewModel.onCancelTap()
        let discard = try #require(discardedEditViewModel.alertInfo.buttons.first { $0.title == "Discard" })
        discard.action()

        let melodyEditScreenViewModel = viewModel.makeMelodyEditScreenViewModel()

        #expect(discardedEditViewModel.notes.count == 4)
        #expect(melodyEditScreenViewModel.notes.count == 3)
    }

    @Test("a song edit view model made after closing without save starts from the saved properties")
    func songEditAfterCloseStartsFromSavedProperties() {
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel
        let closedEditViewModel = viewModel.makeSongEditScreenViewModel()
        closedEditViewModel.songProperties.title = "Unsaved"

        let songEditScreenViewModel = viewModel.makeSongEditScreenViewModel()

        #expect(songEditScreenViewModel.songProperties.title == "Song")
        #expect(song.title == "Song")
    }

    @Test("service keyboard events reach a second melody edit view model")
    func serviceKeyboardEventsReachSecondEditor() async throws {
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 3)).viewModel
        let firstEditViewModel = viewModel.makeMelodyEditScreenViewModel()
        let firstListening = _listenToServiceKeyboard(of: firstEditViewModel)
        firstListening.cancel()

        let secondEditViewModel = viewModel.makeMelodyEditScreenViewModel()
        let secondListening = _listenToServiceKeyboard(of: secondEditViewModel)
        await Task.yield()
        secondEditViewModel.serviceKeyboardEvents.send(.addSpace)
        try await TestWaiting.until { secondEditViewModel.notes.count == 4 }
        secondListening.cancel()

        #expect(secondEditViewModel !== firstEditViewModel)
        #expect(secondEditViewModel.notes.count == 4)
    }

    @Test("applying in the melody editor while playing stops the playback when the editor is released")
    func applyWhilePlayingStopsOnEditorRelease() async throws {
        let (viewModel, player) = _makeViewModel(song: _makeSong(noteCount: 3))
        var melodyEditScreenViewModel: MelodyEditScreenViewModel? = viewModel.makeMelodyEditScreenViewModel()
        melodyEditScreenViewModel?.onPlayTap()
        melodyEditScreenViewModel?.onServiceKeyTap(.addSpace)
        melodyEditScreenViewModel?.onApplyTap()
        let apply = try #require(melodyEditScreenViewModel?.alertInfo.buttons.first { $0.title == "Apply" })
        apply.action()
        #expect(player.stopCallCount == 0)

        melodyEditScreenViewModel = nil
        try await TestWaiting.until { player.stopCallCount == 1 }

        #expect(player.stopCallCount == 1)
    }

    @Test("show melody edit pushes the melody editor on the injected router")
    func showMelodyEditPushesEditor() {
        let router = SearchListRouter()
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 3), router: router).viewModel

        viewModel.showMelodyEdit()

        #expect(router.path.count == 1)
    }

    @Test("adding and removing the song updates the lists with the song immediately")
    func addAndRemoveSongUpdatesListsImmediately() {
        let context = _container.mainContext
        let list = SongsList(name: "First")
        context.insert(list)
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 1)).viewModel

        viewModel.addSong(to: list)
        #expect(viewModel.listsWithSong.map(\.name) == ["First"])
        #expect(viewModel.isSongListVisible)

        viewModel.removeSong(from: list)
        #expect(viewModel.listsWithSong.isEmpty)
        #expect(!viewModel.isSongListVisible)
    }

    @Test("releasing the song screen while playing stops the playback")
    func releaseWhilePlayingStops() async throws {
        let player = FakePlayerService()
        var viewModel: SongScreenViewModel? = _makeViewModel(song: _makeSong(noteCount: 3), player: player).viewModel
        viewModel?.onPlayTap()

        viewModel = nil
        try await TestWaiting.until { player.stopCallCount == 1 }

        #expect(player.stopCallCount == 1)
    }

    @Test("releasing a discarded second song screen does not stop the first one's playback")
    func releaseOfDiscardedScreenKeepsPlayback() async throws {
        let player = FakePlayerService()
        let playingViewModel = _makeViewModel(song: _makeSong(noteCount: 3), player: player).viewModel
        playingViewModel.onPlayTap()

        _ = _makeViewModel(song: _makeSong(noteCount: 3), player: player)
        try await TestWaiting.until(timeout: .milliseconds(200)) { player.stopCallCount > 0 }

        #expect(player.stopCallCount == 0)
        #expect(player.isPlayingMelody)
    }

    @Test("a song screen view model made and released later does not take playback updates from the shown one")
    func discardedViewModelKeepsPlaybackUpdates() async throws {
        let player = FakePlayerService()
        let shownViewModel = _makeViewModel(song: _makeSong(noteCount: 3), player: player).viewModel
        let observation = Task { await shownViewModel.observePlayingState() }
        defer { observation.cancel() }
        try await Task.sleep(for: .milliseconds(50))
        shownViewModel.onPlayTap()
        try await TestWaiting.until { shownViewModel.isPlayingMelody }
        try #require(shownViewModel.isPlayingMelody)

        let discardedViewModel = _makeViewModel(song: _makeSong(noteCount: 3), player: player).viewModel
        try await Task.sleep(for: .milliseconds(50))
        withExtendedLifetime(discardedViewModel) {}
        player.stopPlayingMelody()
        try await TestWaiting.until { !shownViewModel.isPlayingMelody }

        #expect(!shownViewModel.isPlayingMelody)
    }

    @Test("observing the playing state starts from the player's current state")
    func observationStartsFromCurrentState() async throws {
        let player = FakePlayerService()
        let viewModel = _makeViewModel(song: _makeSong(noteCount: 3), player: player).viewModel
        let firstObservation = Task { await viewModel.observePlayingState() }
        try await Task.sleep(for: .milliseconds(50))
        viewModel.onPlayTap()
        try await TestWaiting.until { viewModel.isPlayingMelody }
        try #require(viewModel.isPlayingMelody)
        firstObservation.cancel()

        player.stopPlayingMelody()
        let secondObservation = Task { await viewModel.observePlayingState() }
        defer { secondObservation.cancel() }
        try await TestWaiting.until { !viewModel.isPlayingMelody }

        #expect(!viewModel.isPlayingMelody)
    }

    // MARK: - Private
    private func _makeSong(noteCount: Int) -> HarmonicaSong {
        let note = HarmonicaLayout(key: .default).notes[0]
        let melody = Melody(
            key: .default,
            tempo: Tempo(bpm: 60),
            notes: Array(repeating: MelodyNote(note: note), count: noteCount)
        )
        return HarmonicaSong(id: UUID(), title: "Song", melody: MelodyWrapper(melody))
    }

    private func _makeViewModel(
        song: HarmonicaSong,
        player: FakePlayerService = FakePlayerService(),
        router: any AppRouter = MainRouter()
    ) -> (viewModel: SongScreenViewModel, player: FakePlayerService) {
        let melodyService = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl())
        let listsService = SongsListsServiceImpl()
        let dependencies = AppDependencies(
            modelContainer: _container,
            playerService: player,
            melodyService: melodyService,
            songsListsService: listsService,
            backupService: BackupServiceImpl(),
            appNavigation: AppNavigationModel(),
            layoutConfiguration: HarmonicaLayoutConfiguration()
        )
        let viewModel = SongScreenViewModel(
            song: song,
            modelContext: _container.mainContext,
            playerService: player,
            melodyService: melodyService,
            listsService: listsService,
            melodyEditScreenAssembly: MelodyEditScreenAssembly(dependencies: dependencies),
            songEditScreenAssembly: SongEditScreenAssembly(),
            router: router
        )
        return (viewModel, player)
    }

    private func _listenToServiceKeyboard(of viewModel: MelodyEditScreenViewModel) -> Task<Void, Never> {
        Task {
            for await event in viewModel.serviceKeyboardEvents.stream {
                viewModel.onServiceKeyTap(event)
            }
        }
    }
}
