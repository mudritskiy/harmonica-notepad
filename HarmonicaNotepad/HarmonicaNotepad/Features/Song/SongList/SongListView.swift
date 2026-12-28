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
    private let _router: MainRouter

    // MARK: - Init
    init(viewModel: SongListViewModel, router: MainRouter) {
        _viewModel = viewModel
        _router = router
    }

    var body: some View {
        ScrollView {
            _songsView()
        }
        .background(Theme.colors.background.page.color)
        .onAppear {
            _viewModel.fetchSongs()
        }
        .toolbar {
            _toolbarContent()
        }
    }

    // MARK: - Private
    private func _songsView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(_viewModel.songs) { song in
                _songButton(song: song)
            }
        }
        .padding(.horizontal, 16)
        .readableWidth()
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
            backgroundColor: Theme.colors.background.surface.color,
            borderColor: Theme.colors.background.surface.color
        ) {
            _songTitleView(song: song)
                .padding(.all, 16)
        }
    }

    private func _songTitleView(song: HarmonicaSong) -> some View {
        HStack(alignment: .center, spacing: .zero) {
            Text(song.title)
                .font(FontToken.body1.value)
                .foregroundStyle(Theme.colors.text.primary.color)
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
