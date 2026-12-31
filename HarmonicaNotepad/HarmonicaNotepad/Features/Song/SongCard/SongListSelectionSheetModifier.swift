//
//  SongListSelectionSheetModifier.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import SwiftData
import SwiftUI

private struct SongListSelectionSheetModifier: ViewModifier {
    // MARK: - Properties
    @Environment(\.modelContext) private var _modelContext
    @Binding private var _song: HarmonicaSong?

    private let _songsListsService: SongsListsService

    // MARK: - Init
    init(song: Binding<HarmonicaSong?>, songsListsService: SongsListsService) {
        __song = song
        _songsListsService = songsListsService
    }

    func body(content: Content) -> some View {
        content
            .sheet(item: $_song) { song in
                _sheetContentView(songId: song.id)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Theme.colors.background.page.color)
                    .presentationCornerRadius(24)
            }
    }

    // MARK: - Private
    private func _sheetContentView(songId: SongId) -> some View {
        VStack(alignment: .center, spacing: .zero) {
            Text("Select lists")
                .font(FontToken.title3.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
                .padding(.vertical, 16)
                .padding(.top, 4)
            CustomDivider.horizontal()
            ScrollView {
                ListSelectionView(
                    songId: songId,
                    onSelectedListTap: { songsList in
                        _songsListsService.removeSong(
                            songId,
                            from: songsList,
                            in: _modelContext
                        )
                    },
                    onAvailableListTap: { songsList in
                        _songsListsService.add(
                            songId,
                            to: songsList.id,
                            in: _modelContext
                        )
                    }
                )
                .padding(.all, 16)
            }
        }
        .background(Theme.colors.background.page.color)
    }
}

extension View {
    func songListSelectionSheet(song: Binding<HarmonicaSong?>, songsListsService: SongsListsService) -> some View {
        modifier(
            SongListSelectionSheetModifier(
                song: song,
                songsListsService: songsListsService
            )
        )
    }
}
