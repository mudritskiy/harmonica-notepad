//
//  ListSelectionView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 19.03.2026.
//

import SwiftData
import SwiftUI

struct ListSelectionView: View {
    // MARK: - Properties
    @Query private var _listsWithSong: [SongsList]
    @Query private var _listsWithoutSong: [SongsList]

    private let _onSelectedListTap: (SongsList) -> Void
    private let _onAvailableListTap: (SongsList) -> Void

    private let _listTapAnimation = Animation.spring(response: 0.38, dampingFraction: 0.82)
    private let _selectedListsProps = WrappedTextListItemViewProps(
        font: .body1,
        color: Theme.colors.songList.textSelected,
        backgroundColor: Theme.colors.songList.backgroundSelected,
        borderColor: Theme.colors.songList.borderSelected,
        cornerRadius: 20,
        insets: EdgeInsets(
            top: 8,
            leading: 12,
            bottom: 8,
            trailing: 12
        )
    )

    // MARK: - Init
    init(
        songId: SongId,
        onSelectedListTap: @escaping (SongsList) -> Void,
        onAvailableListTap: @escaping (SongsList) -> Void
    ) {
        _onSelectedListTap = onSelectedListTap
        _onAvailableListTap = onAvailableListTap

        let containsPredicate = #Predicate<SongsList> { list in
            list.songsData.contains { $0.songId == songId }
        }

        let notContainsPredicate = #Predicate<SongsList> { list in
            !list.songsData.contains { $0.songId == songId }
        }

        __listsWithSong = Query(filter: containsPredicate, sort: \SongsList.name)
        __listsWithoutSong = Query(filter: notContainsPredicate, sort: \SongsList.name)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if !_listsWithSong.isEmpty {
                _selectedLists()
            }
            _availableLists()
        }
        .background(Theme.colors.background.primary.color)
        .animation(.linear, value: _listsWithSong.count)
    }

    // MARK: - Private
    private func _selectedLists() -> some View {
        let items = _listsWithSong.map { list in
            WrappedTextListView.Item(text: list.name) {
                withAnimation(_listTapAnimation) {
                    _onSelectedListTap(list)
                }
            }
        }
        return WrappedTextListView(items: items, itemProps: _selectedListsProps)
    }

    private func _availableLists() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(_listsWithoutSong) { list in
                _availableListRow(list: list)
            }
        }
    }

    private func _availableListRow(list: SongsList) -> some View {
        let props = ChipsProps(
            title: list.name,
            count: list.songsData.count
        ) {
            withAnimation(_listTapAnimation) {
                _onAvailableListTap(list)
            }
        }
        return HStack(alignment: .center, spacing: .zero) {
            ChipsView(props: props, cornerRadius: 20)
            Spacer()
        }
    }
}
