//
//  SongListView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 05.07.2025.
//

import SwiftData
import SwiftUI

struct SongListView: View {
    // MARK: - Properties
    @Bindable private var _viewModel: SongListViewModel
    @Environment(MainRouter.self) private var _router

    // MARK: - Init
    init(viewModel: SongListViewModel) {
        _viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            _songsView()
        }
        .onAppear {
            _viewModel.fetchSongs()
        }
        .toolbar {
            _toolbarContent()
        }
        .environment(_router)
    }

    // MARK: - Private
    private func _songsView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(_viewModel.songs) { song in
                _songButton(song: song)
            }
        }
        .padding(.horizontal, 16)
    }

    private func _songButton(song: HarmonicaSong) -> some View {
        Button {
            _router.navigate(to: SongListRoute.showSong(song))
        } label: {
            _songCardView(song: song)
        }
    }

    private func _songCardView(song: HarmonicaSong) -> some View {
        CardContainer(
            backgroundColor: Theme.colors.background.highlight.color,
            borderColor: Theme.colors.background.highlight.color
        ) {
            _songTitleView(song: song)
                .padding(.all, 16)
        }
    }

    private func _songTitleView(song: HarmonicaSong) -> some View {
        HStack(alignment: .center, spacing: .zero) {
            Text(song.title)
                .font(FontToken.body1.value)
                .foregroundStyle(Theme.colors.text.highlight.color)
            Spacer()
        }
    }

    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                _router.navigate(to: SongListRoute.settings)
            } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                let newSong: HarmonicaSong = .new()
                _router.navigate(to: SongListRoute.showSong(newSong))
            } label: {
                Text("Add")
            }
        }
    }
}
