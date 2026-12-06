//
//  SongEditScreenViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Combine
@testable import HarmonicaNotepad
import SwiftData
import Testing

@Suite("SongEditScreenViewModel")
struct SongEditScreenViewModelTests {
    private let _container = Preview().container

    @Test("init copies title, artist and comments from the song")
    func initWithSong() {
        let song = Preview().sampleSong()

        let viewModel = SongEditScreenViewModel(song: song, modelContext: _container.mainContext)

        #expect(viewModel.songProperties.title == song.title)
        #expect(viewModel.songProperties.artist == song.artist)
        #expect(viewModel.songProperties.comments == song.comments)
        #expect(viewModel.songId == song.id)
        #expect(viewModel.isMelodyAvailable())
    }

    @Test("init without a song gives empty properties and no melody")
    func initWithoutSong() {
        let viewModel = SongEditScreenViewModel(song: nil, modelContext: _container.mainContext)

        #expect(viewModel.songProperties.title == .empty)
        #expect(viewModel.songProperties.artist == .empty)
        #expect(viewModel.songProperties.comments == .empty)
        #expect(!viewModel.isMelodyAvailable())
    }

    @Test("bindings write through to the properties, an identical artist is ignored")
    func bindings() {
        let song = Preview().sampleSong()
        let viewModel = SongEditScreenViewModel(song: song, modelContext: _container.mainContext)

        viewModel.binding(for: .title).wrappedValue = "X"
        #expect(viewModel.songProperties.title == "X")

        viewModel.binding(for: .artist).wrappedValue = song.artist
        #expect(viewModel.songProperties.artist == song.artist)

        viewModel.binding(for: .artist).wrappedValue = "Y"
        #expect(viewModel.songProperties.artist == "Y")

        viewModel.binding(for: .comments).wrappedValue = "Z"
        #expect(viewModel.songProperties.comments == "Z")
    }

    @Test("saveProperties publishes the current properties")
    func saveProperties() {
        let viewModel = SongEditScreenViewModel(song: nil, modelContext: _container.mainContext)
        var publishedTitles: [String] = []
        let cancellable = viewModel.songProperiesPublisher.sink { publishedTitles.append($0.title) }

        viewModel.songProperties.title = "Published"
        viewModel.saveProperties()

        #expect(publishedTitles == ["Published"])
        cancellable.cancel()
    }
}
