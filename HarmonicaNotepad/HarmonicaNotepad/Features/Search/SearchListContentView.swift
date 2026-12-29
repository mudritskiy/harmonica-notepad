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
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(_songs) { song in
                    _songButton(song: song)
                }
            }
            .readableWidth()
        }
    }

    private func _songButton(song: HarmonicaSong) -> some View {
        Button {
            _router.navigate(to: SearchListRoute.showSong(song))
        } label: {
            SongListCardView(song: song)
                .padding(.horizontal, 16)
        }
    }
}
