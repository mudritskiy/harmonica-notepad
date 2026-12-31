//
//  SearchListView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.11.2025.
//

import SwiftUI

struct SearchListView: View {
    // MARK: - Properties
    @State private var _searchText = String.empty

    private let _router: SearchListRouter
    private let _songsListsService: SongsListsService

    // MARK: - Init
    init(router: SearchListRouter, songsListsService: SongsListsService) {
        _router = router
        _songsListsService = songsListsService
    }

    var body: some View {
        SearchListContentView(
            searchText: _searchText,
            router: _router,
            songsListsService: _songsListsService
        )
        .background(Theme.colors.background.page.color)
        .searchable(
            text: $_searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search harmonica songs"
        )
    }
}
