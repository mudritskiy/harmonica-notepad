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

    var body: some View {
        SearchListContentView(searchText: _searchText)
            .background(Theme.colors.background.primary.color)
            .searchable(
                text: $_searchText,
                placement: .navigationBarDrawer,
                prompt: "Search harmonica songs"
            )
    }
}
