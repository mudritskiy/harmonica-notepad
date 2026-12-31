//
//  SongCardActionsModifier.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import SwiftData
import SwiftUI

enum SongCardRemoval {
    case delete
    case removeFromList(SongsList)
}

private struct SongCardActionsModifier: ViewModifier {
    // MARK: - Properties
    @Environment(\.modelContext) private var _modelContext
    @State private var _isAlertPresented = false

    private let _song: HarmonicaSong
    private let _removal: SongCardRemoval
    private let _songsListsService: SongsListsService
    private let _onAddToList: Action

    private var _removalTitle: String {
        switch _removal {
            case .delete: "Delete"
            case .removeFromList: "Remove from List"
        }
    }

    private var _removalImageName: String {
        switch _removal {
            case .delete: "trash"
            case .removeFromList: "minus.circle"
        }
    }

    private var _alertInfo: AlertInfo {
        switch _removal {
            case .delete:
                AlertInfo(
                    title: "Delete song?",
                    message: "Song will be lost.",
                    buttons: [
                        AlertButton("Confirm", role: .destructive) { _deleteSong() },
                        AlertButton("Cancel", role: .cancel)
                    ]
                )
            case .removeFromList(let songsList):
                AlertInfo(
                    title: "Remove from “\(songsList.name)”?",
                    message: nil,
                    buttons: [
                        AlertButton("Remove", role: .destructive) { _removeSong(from: songsList) },
                        AlertButton("Cancel", role: .cancel)
                    ]
                )
        }
    }

    // MARK: - Init
    init(
        song: HarmonicaSong,
        removal: SongCardRemoval,
        songsListsService: SongsListsService,
        onAddToList: @escaping Action
    ) {
        _song = song
        _removal = removal
        _songsListsService = songsListsService
        _onAddToList = onAddToList
    }

    func body(content: Content) -> some View {
        content
            .swipeActions(edge: .leading) {
                _favoriteButton()
                    .tint(Theme.colors.text.favorite.color)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                _removalButton()
                    .tint(.red)
            }
            .contextMenu {
                _favoriteButton()
                _addToListButton()
                Divider()
                _removalButton(role: .destructive)
            }
            .alertInfo(
                isPresented: $_isAlertPresented,
                _alertInfo
            )
    }

    // MARK: - Private
    private func _favoriteButton() -> some View {
        let title = _song.isFavorite ? "Unfavorite" : "Favorite"
        let imageName = _song.isFavorite ? "heart.slash" : "heart"
        return Button {
            _song.isFavorite.toggle()
            try? _modelContext.save()
        } label: {
            Label(
                title,
                systemImage: imageName
            )
        }
    }

    private func _addToListButton() -> some View {
        Button {
            _onAddToList()
        } label: {
            Label("Add to List…", systemImage: "text.badge.plus")
        }
    }

    private func _removalButton(role: ButtonRole? = nil) -> some View {
        Button(role: role) {
            _isAlertPresented = true
        } label: {
            Label(
                _removalTitle,
                systemImage: _removalImageName
            )
        }
    }

    private func _deleteSong() {
        _songsListsService.deleteSong(
            _song,
            in: _modelContext
        )
    }

    private func _removeSong(from songsList: SongsList) {
        _songsListsService.removeSong(
            _song.id,
            from: songsList,
            in: _modelContext
        )
    }
}

extension View {
    func songCardActions(
        song: HarmonicaSong,
        removal: SongCardRemoval,
        songsListsService: SongsListsService,
        onAddToList: @escaping Action
    ) -> some View {
        modifier(
            SongCardActionsModifier(
                song: song,
                removal: removal,
                songsListsService: songsListsService,
                onAddToList: onAddToList
            )
        )
    }
}
