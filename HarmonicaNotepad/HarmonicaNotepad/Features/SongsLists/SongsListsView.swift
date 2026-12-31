//
//  SongsListsView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import SwiftData
import SwiftUI

struct SongsListsView: View {
    // MARK: - Dependencies
    private let _songsListDetailsAssembly: SongsListDetailsAssembly

    // MARK: - Properties
    @Query(sort: \SongsList.name) private var _songsLists: [SongsList]
    @State private var _sortOption: SongsListsSortOption = .name
    @State private var _isNewListPresented = false

    private var _sortedLists: [SongsList] {
        switch _sortOption {
            case .name:
                _songsLists.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            case .count:
                _songsLists.sorted { $0.songsData.count > $1.songsData.count }
            case .lastAdded:
                _songsLists.sorted { $0.lastAddedDate > $1.lastAddedDate }
        }
    }

    // MARK: - Init
    init(songsListDetailsAssembly: SongsListDetailsAssembly) {
        _songsListDetailsAssembly = songsListDetailsAssembly
    }

    var body: some View {
        _listView()
            .navigationTitle("My Harmonica Lists")
            .toolbar {
                _toolbarContent()
            }
            .sheet(isPresented: $_isNewListPresented) {
                _newListView()
            }
    }

    // MARK: - Private
    private func _listView() -> some View {
        List {
            ForEach(_sortedLists) { list in
                NavigationLink(value: SongsListsRoute.showList(list.id)) {
                    SongsListRowView(songsList: list)
                }
                .listRowBackground(list.isDefault ? Color.blue.opacity(0.1) : Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .readableWidth()
        .background(Color(.systemGroupedBackground))
    }

    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItemGroup(placement: .navigationBarTrailing) {
            _addListButton()
            _sortMenu()
        }
    }

    private func _addListButton() -> some View {
        Button {
            _isNewListPresented = true
        } label: {
            Image(systemName: "plus")
                .font(.title2)
                .fontWeight(.semibold)
        }
        .accessibilityLabel("New List")
    }

    private func _newListView() -> some View {
        let viewModel = _songsListDetailsAssembly.makeViewModel(songsList: nil)
        return SongsListDetailsView(viewModel: viewModel)
    }

    private func _sortMenu() -> some View {
        Menu {
            ForEach(SongsListsSortOption.allCases) { option in
                Button {
                    withAnimation {
                        _sortOption = option
                    }
                } label: {
                    Label(option.rawValue, systemImage: _sortIconName(for: option))
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
    }

    private func _sortIconName(for option: SongsListsSortOption) -> String {
        _sortOption == option ? "checkmark" : .empty
    }
}
