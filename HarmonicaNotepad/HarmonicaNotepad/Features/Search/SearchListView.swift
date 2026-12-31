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

    // MARK: - Init
    init(router: SearchListRouter) {
        _router = router
    }

    var body: some View {
        SearchListContentView(searchText: _searchText, router: _router)
            .background(Theme.colors.background.page.color)
            .searchable(
                text: $_searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search harmonica songs"
            )
    }
}
