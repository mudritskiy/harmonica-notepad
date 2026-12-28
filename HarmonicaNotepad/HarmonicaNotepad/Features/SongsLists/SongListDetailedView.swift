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
    @State private var _sortOption: SortOption = .addedDate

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
    init(songsListId: SongsListId) {
        let predicate = #Predicate<SongsListData> { $0.songsList?.id == songsListId }
        __entries = Query(filter: predicate, sort: \.addedDate, order: .reverse)
    }

    var body: some View {
        List {
            ForEach(_sortedItems, id: \.song.id) { item in
                _songRowView(song: item.song, addedDate: item.addedDate)
            }
        }
        .scrollContentBackground(.hidden)
        .readableWidth()
        .background(Color(.systemGroupedBackground))
        .navigationTitle(_entries.first?.songsList?.name ?? "Song List")
        .toolbar {
            _toolbarContent()
        }
    }

    // MARK: - Private
    private func _songRowView(song: HarmonicaSong, addedDate: Date) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(song.title)
                .font(.headline)
            _songDetailsView(artist: song.artist, addedDate: addedDate)
        }
        .padding(.vertical, 4)
    }

    private func _songDetailsView(artist: String, addedDate: Date) -> some View {
        HStack {
            Text(artist)
                .foregroundStyle(.secondary)
            Spacer()
            Text(addedDate, style: .relative)
                .font(.caption)
                .foregroundStyle(.tertiary)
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
