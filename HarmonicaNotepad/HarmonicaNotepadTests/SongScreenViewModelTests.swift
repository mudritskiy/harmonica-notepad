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

    @Test("saved properties update the song and mark unsaved changes")
    func savedProperties() async {
        let song = _makeSong(noteCount: 1)
        let viewModel = _makeViewModel(song: song).viewModel

        viewModel.songEditScreenViewModel.songProperties.title = "New"
        viewModel.songEditScreenViewModel.saveProperties()
        try? await TestWaiting.until { viewModel.hasUnsavedChanges }

        #expect(song.title == "New")
        #expect(viewModel.hasUnsavedChanges)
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

    private func _makeViewModel(song: HarmonicaSong) -> (viewModel: SongScreenViewModel, player: FakePlayerService) {
        let player = FakePlayerService()
        let melodyService = MelodyServiceImpl(melodyNotesParser: MelodyNotesParserImpl())
        let listsService = SongsListsServiceImpl()
        let dependencies = AppDependencies(
            modelContainer: _container,
            playerService: player,
            melodyService: melodyService,
            songsListsService: listsService,
            backupService: BackupServiceImpl()
        )
        let viewModel = SongScreenViewModel(
            song: song,
            modelContext: _container.mainContext,
            playerService: player,
            melodyService: melodyService,
            listsService: listsService,
            melodyEditScreenAssembly: MelodyEditScreenAssembly(dependencies: dependencies),
            songEditScreenAssembly: SongEditScreenAssembly(dependencies: dependencies)
        )
        return (viewModel, player)
    }
}
