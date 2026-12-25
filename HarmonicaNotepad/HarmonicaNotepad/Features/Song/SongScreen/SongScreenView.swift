//
//  SongScreenView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 06.07.2025.
//

import SwiftData
import SwiftUI

struct SongScreenView: View {
    struct ModalRoute: Identifiable {
        let id = UUID()
        let route: SongScreenViewModel.Route
    }

    // MARK: - Properties
    @Environment(\.dismiss) private var _dismiss

    @State private var _modalRoute: ModalRoute?
    @State private var _isListSelectionPresented = false

    @State private var _viewModel: SongScreenViewModel

    // MARK: - Init
    init(viewModel: SongScreenViewModel) {
        __viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        _screenView()
            .toolbar {
                _toolbarContent()
            }
            .toolbar(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden()
            .alertInfo(isPresented: $_viewModel.showAlert, _viewModel.alertInfo)
            .sheet(item: $_modalRoute, content: _modalSheetView)
            .autoSizingBottomSheet(
                isPresented: $_isListSelectionPresented,
                props: _viewModel.listSelectionProps
            ) {
                _listSelectionView()
            }
            .task(id: _isListSelectionPresented) {
                guard !_isListSelectionPresented else { return }

                _viewModel.fetchLists()
            }
            .task {
                await _viewModel.observePlayingState()
            }
    }

    // MARK: - Private
    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        SongToolbarContent(
            isApplyButtonVisible: _viewModel.hasUnsavedChanges,
            onCloseTap: {
                let dismiss = _dismiss
                _viewModel.onCloseTap {
                    dismiss()
                }
            },
            onDeleteTap: {
                let dismiss = _dismiss
                _viewModel.onDelete {
                    dismiss()
                }
            },
            onListsTap: {
                _isListSelectionPresented = true
            },
            onSaveTap: {
                _viewModel.save {
                    _dismiss()
                }
            }
        )
    }

    private func _modalSheetView(modalRoute: ModalRoute) -> some View {
        NavigationStack {
            _modalView(for: modalRoute.route)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(.thinMaterial)
        .interactiveDismissDisabled(_viewModel.hasUnsavedChanges)
    }

    @ViewBuilder
    private func _modalView(for route: SongScreenViewModel.Route) -> some View {
        switch route {
            case .editSong(let viewModel):
                SongEditScreenView(viewModel: viewModel)
        }
    }

    private func _listSelectionView() -> some View {
        ListSelectionView(
            songId: _viewModel.song.id,
            onSelectedListTap: _viewModel.removeSong(from:),
            onAvailableListTap: _viewModel.addSong(to:)
        )
        .padding(.all, 16)
    }

    private func _screenView() -> some View {
        ZStack(alignment: .bottom) {
            _contentView()
                .padding(.bottom, 16)
            _bottomToolbar()
        }
        .padding(.horizontal, 16)
        .background(Theme.colors.background.page.color)
    }

    private func _bottomToolbar() -> some View {
        let melody = _viewModel.melody.value
        let playerEventStream = _viewModel.playerEventStream()
        return SongBottomToolbarView(
            isPlaying: _viewModel.isPlayingMelody,
            melody: melody,
            playerEventStream: playerEventStream,
            onPlayTap: {
                _viewModel.onPlayTap()
            },
            onEditTap: {
                _viewModel.showMelodyEdit()
            }
        )
    }

    private func _contentView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            _songCardView()
            if _viewModel.isSongListVisible {
                _songListsView()
            }
            _melodyNotesView()
                .stretching(.vertical)
        }
    }

    private func _songCardView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            _songHeaderView()
            _songSummarySection()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.colors.background.header.color, in: RoundedRectangle(cornerRadius: 24))
        .themeShadow()
    }

    private func _songHeaderView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            _songTitlesRowView()
            if !_viewModel.properties.comments.isEmpty {
                CustomDivider.horizontal(
                    color: Theme.colors.separator,
                    lineWidth: 0.5
                )
                Text(_viewModel.properties.comments)
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
        }
    }

    private func _songTitlesRowView() -> some View {
        HStack(alignment: .top, spacing: 12) {
            _songTitlesView()
            Spacer(minLength: 0)
            _buttonEditTitles()
        }
    }

    private func _songTitlesView() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(_viewModel.properties.title)
                .font(FontToken.title1.value)
                .foregroundStyle(Theme.colors.text.primary.color)
            if !_viewModel.properties.artist.isEmpty {
                Text(_viewModel.properties.artist)
                    .font(FontToken.body1.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
        }
    }

    private func _songSummarySection() -> some View {
        let keyValue = _viewModel.melody.key.description
        let tempoValue = String(Int(_viewModel.melody.bpm))
        let lengthValue = _viewModel.songDuration
        let notesValue = String(_viewModel.songCount)
        return HStack(alignment: .top, spacing: 8) {
            _summaryItemView(label: "Key", value: keyValue)
            _summaryItemView(label: "Tempo", value: tempoValue)
            _summaryItemView(label: "Length", value: lengthValue)
            _summaryItemView(label: "Notes", value: notesValue)
        }
    }

    private func _summaryItemView(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(FontToken.caption.value)
                .textCase(.uppercase)
                .tracking(1)
                .foregroundStyle(Theme.colors.text.secondary.color)
            Text(value)
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.primary.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func _buttonEditTitles() -> some View {
        Button {
            _showSongEdit()
        } label: {
            Image(systemName: "pencil")
                .font(FontToken.title3.value)
                .foregroundStyle(Theme.colors.text.primary.color)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Edit song details")
    }

    private func _songListsView() -> some View {
        WrappedTextListView(
            items: _viewModel.listsWithSongWrappedItems,
            itemProps: _viewModel.listsWithSongProps,
            rowsCount: 3,
            minimumRowCount: 3,
            rowSpacing: 4,
            elementSpacing: 8
        )
        .stretching()
    }

    private func _showSongEdit() {
        let songEditScreenViewModel = _viewModel.makeSongEditScreenViewModel()
        _modalRoute = ModalRoute(route: .editSong(songEditScreenViewModel))
    }

    private func _melodyNotesView() -> some View {
        let props = MelodyNotesPresentationViewProps(
            melodyRows: _viewModel.melodyRows,
            playerEventStream: _viewModel.playerEventStream()
        )
        return MelodyNotesPresentationView(
            props: props,
            cursorIndex: Binding.constant(nil)
        )
    }
}
