//
//  SearchListContentView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData
import SwiftUI

struct SearchListContentView: View {
    // MARK: - Properties
    @Query private var _songs: [HarmonicaSong]
    @Query private var _listEntries: [SongsListData]
    @State private var _listSelectionSong: HarmonicaSong?

    private let _router: SearchListRouter
    private let _songsListsService: SongsListsService

    // MARK: - Init
    init(searchText: String, router: SearchListRouter, songsListsService: SongsListsService) {
        _router = router
        _songsListsService = songsListsService

        let predicate = #Predicate<HarmonicaSong> { song in
            searchText.isEmpty ||
                song.title.localizedStandardContains(searchText) ||
                song.artist.localizedStandardContains(searchText)
        }

        __songs = Query(
            filter: predicate,
            sort: [SortDescriptor(\HarmonicaSong.title)],
            animation: .default
        )
    }

    var body: some View {
        if _songs.isEmpty {
            Theme.colors.background.page.color
        } else {
            _contentView
        }
    }

    // MARK: - Private
    private var _contentView: some View {
        let listNamesBySongId = _listEntries.listNamesBySongId()
        return List {
            ForEach(_songs) { song in
                let listNames = listNamesBySongId[song.id] ?? []
                _songRow(
                    song: song,
                    listNames: listNames
                )
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .readableWidth()
        .songListSelectionSheet(
            song: $_listSelectionSong,
            songsListsService: _songsListsService
        )
    }

    private func _songRow(song: HarmonicaSong, listNames: [String]) -> some View {
        Button {
            _router.navigate(to: SearchListRoute.showSong(song))
        } label: {
            SongCardView(
                song: song,
                listNames: listNames
            )
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .songCardActions(
            song: song,
            removal: .delete,
            songsListsService: _songsListsService
        ) {
            _listSelectionSong = song
        }
    }
}
