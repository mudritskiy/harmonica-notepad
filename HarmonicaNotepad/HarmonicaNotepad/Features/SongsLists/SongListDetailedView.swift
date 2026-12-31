//
//  SongListDetailedView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import SwiftData
import SwiftUI

struct SongListDetailedView: View {
    enum SortOption: String, CaseIterable, Identifiable {
        case name = "Song Name"
        case addedDate = "Added Date"
        case artist = "Artist"

        var id: Self { self }
    }

    // MARK: - Properties
    @Environment(\.modelContext) private var _modelContext
    @Query private var _entries: [SongsListData]
    @Query private var _allEntries: [SongsListData]
    @Query private var _songsLists: [SongsList]
    @State private var _sortOption: SortOption = .addedDate
    @State private var _listSelectionSong: HarmonicaSong?

    private let _songsListId: SongsListId
    private let _router: SongsListsRouter
    private let _songsListsService: SongsListsService

    private var _songsList: SongsList? { _songsLists.first }

    private var _removal: SongCardRemoval {
        guard let songsList = _songsList else { return .delete }

        return .removeFromList(songsList)
    }

    private var _songs: [HarmonicaSong] {
        let songIds = Set(_entries.map(\.songId))
        let descriptor = FetchDescriptor<HarmonicaSong>(
            predicate: #Predicate { songIds.contains($0.id) }
        )
        return (try? _modelContext.fetch(descriptor)) ?? []
    }

    private var _sortedItems: [(song: HarmonicaSong, addedDate: Date)] {
        let entryBySongId = Dictionary(grouping: _entries, by: \.songId).compactMapValues { $0.first }

        return _songs.compactMap { song in
            guard let entry = entryBySongId[song.id] else { return nil }

            return (song: song, addedDate: entry.addedDate)
        }
        .sorted { left, right in
            switch _sortOption {
                case .name:
                    left.song.title.localizedCaseInsensitiveCompare(right.song.title) == .orderedAscending
                case .artist:
                    left.song.artist.localizedCaseInsensitiveCompare(right.song.artist) == .orderedAscending
                case .addedDate:
                    left.addedDate > right.addedDate
            }
        }
    }

    // MARK: - Init
    init(songsListId: SongsListId, router: SongsListsRouter, songsListsService: SongsListsService) {
        _songsListId = songsListId
        _router = router
        _songsListsService = songsListsService
        let predicate = #Predicate<SongsListData> { $0.songsList?.id == songsListId }
        __entries = Query(filter: predicate, sort: \.addedDate, order: .reverse)
        __songsLists = Query(filter: #Predicate<SongsList> { $0.id == songsListId })
    }

    var body: some View {
        let listNamesBySongId = _allEntries.listNamesBySongId(excluding: _songsListId)
        return List {
            ForEach(_sortedItems, id: \.song.id) { item in
                let listNames = listNamesBySongId[item.song.id] ?? []
                _songRow(
                    song: item.song,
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
        .background(Theme.colors.background.page.color)
        .navigationTitle(_songsList?.name ?? "Song List")
        .toolbar {
            _toolbarContent()
        }
    }

    // MARK: - Private
    private func _songRow(song: HarmonicaSong, listNames: [String]) -> some View {
        Button {
            _router.navigate(to: SongsListsRoute.showSong(song))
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
            removal: _removal,
            songsListsService: _songsListsService
        ) {
            _listSelectionSong = song
        }
    }

    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            _sortMenu()
        }
    }

    private func _sortMenu() -> some View {
        Menu {
            ForEach(SortOption.allCases) { option in
                Button {
                    withAnimation { _sortOption = option }
                } label: {
                    Label(option.rawValue, systemImage: _sortIconName(for: option))
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
    }

    private func _sortIconName(for option: SortOption) -> String {
        _sortOption == option ? "checkmark" : .empty
    }
}
