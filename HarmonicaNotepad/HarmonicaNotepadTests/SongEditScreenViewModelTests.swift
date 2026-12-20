//
//  SongEditScreenViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

@testable import HarmonicaNotepad
import Testing

@Suite("SongEditScreenViewModel")
struct SongEditScreenViewModelTests {
    @Test("init copies title, artist and comments from the song")
    func initWithSong() {
        let song = Preview().sampleSong()

        let viewModel = SongEditScreenViewModel(song: song, onSave: { _ in })

        #expect(viewModel.songProperties.title == song.title)
        #expect(viewModel.songProperties.artist == song.artist)
        #expect(viewModel.songProperties.comments == song.comments)
        #expect(viewModel.songId == song.id)
        #expect(viewModel.isMelodyAvailable())
    }

    @Test("init without a song gives empty properties and no melody")
    func initWithoutSong() {
        let viewModel = SongEditScreenViewModel(song: nil, onSave: { _ in })

        #expect(viewModel.songProperties.title == .empty)
        #expect(viewModel.songProperties.artist == .empty)
        #expect(viewModel.songProperties.comments == .empty)
        #expect(!viewModel.isMelodyAvailable())
    }

    @Test("bindings write through to the properties, an identical artist is ignored")
    func bindings() {
        let song = Preview().sampleSong()
        let viewModel = SongEditScreenViewModel(song: song, onSave: { _ in })

        viewModel.binding(for: .title).wrappedValue = "X"
        #expect(viewModel.songProperties.title == "X")

        viewModel.binding(for: .artist).wrappedValue = song.artist
        #expect(viewModel.songProperties.artist == song.artist)

        viewModel.binding(for: .artist).wrappedValue = "Y"
        #expect(viewModel.songProperties.artist == "Y")

        viewModel.binding(for: .comments).wrappedValue = "Z"
        #expect(viewModel.songProperties.comments == "Z")
    }

    @Test("saveProperties passes the current properties to onSave")
    func saveProperties() {
        var savedTitles: [String] = []
        let viewModel = SongEditScreenViewModel(song: nil) { savedTitles.append($0.title) }

        viewModel.songProperties.title = "Published"
        viewModel.saveProperties()

        #expect(savedTitles == ["Published"])
    }
}
