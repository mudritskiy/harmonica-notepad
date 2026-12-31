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

    private let _router: SearchListRouter

    // MARK: - Init
    init(searchText: String, router: SearchListRouter) {
        _router = router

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
                _songRow(song: song, listNames: listNamesBySongId[song.id] ?? [])
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .readableWidth()
    }

    private func _songRow(song: HarmonicaSong, listNames: [String]) -> some View {
        Button {
            _router.navigate(to: SearchListRoute.showSong(song))
        } label: {
            SongCardView(song: song, listNames: listNames)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}
