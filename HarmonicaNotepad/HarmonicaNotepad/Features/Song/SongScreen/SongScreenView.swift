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
    @Environment(\.currentRouter) private var _router: (any AppRouter)?
    @Environment(\.dismiss) private var _dismiss

    @State private var _modalRoute: ModalRoute?
    @State private var _hasUnsavedChanges = false
    @State private var _isListSelectionPresented = false

    @State private var _viewModel: SongScreenViewModel

    private let _buttonEditTitlesSize: CGFloat = 20
    private let _buttonEditTitlesInsets: CGFloat = 8
    private var _titlesMinHeight: CGFloat { _buttonEditTitlesSize + _buttonEditTitlesSize }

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
            .onFirstAppear {
                _hasUnsavedChanges = false
            }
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
    }

    // MARK: - Private
    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        SongToolbarContent(
            isApplyButtonVisible: _hasUnsavedChanges,
            onCloseTap: {
                _dismiss()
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
        .interactiveDismissDisabled(_hasUnsavedChanges)
    }

    @ViewBuilder
    private func _modalView(for route: SongScreenViewModel.Route) -> some View {
        switch route {
            case .editSong(let viewModel):
                SongEditScreenView(
                    viewModel: viewModel,
                    hasUnsavedChanges: $_hasUnsavedChanges
                )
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
        .background(Theme.colors.background.primary.color)
    }

    private func _bottomToolbar() -> some View {
        SongBottomToolbarView(
            isPlaying: _viewModel.isPlayingMelody,
            onPlayTap: {
                _viewModel.onPlayTap()
            },
            onEditTap: {
                _showMelodyEdit()
            }
        )
    }

    private func _showMelodyEdit() {
        guard let router = _router else { return }

        let melodyEditScreenViewModel = _viewModel.makeMelodyEditScreenViewModel()
        router.navigate(to: SongScreenRoute.editMelody(melodyEditScreenViewModel))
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
        CardContainer(
            cornerRadius: 20,
            borderWidth: 1,
            backgroundColor: Theme.colors.background.secondary.color,
            borderColor: Theme.colors.background.secondary.color
        ) {
            _songCardContentView()
        }
        .themeShadow()
    }

    private func _songCardContentView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            _songHeaderCardView()
                .shadow(
                    color: Theme.colors.background.shadow.color,
                    radius: 2,
                    x: 0,
                    y: 1
                )
            _songSummarySection()
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
    }

    private func _songHeaderCardView() -> some View {
        CardContainer(
            cornerRadius: 20,
            borderWidth: 0,
            backgroundColor: Theme.colors.background.accent.color,
            borderColor: Theme.colors.background.accent.color
        ) {
            _songHeaderView()
                .stretching()
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .padding(.vertical, 8)
        }
    }

    private func _songHeaderView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            _songTitlesRowView()
                .frame(minHeight: _titlesMinHeight)
            if !_viewModel.song.comments.isEmpty {
                CustomDivider.horizontal(
                    color: Theme.colors.background.secondary,
                    lineWidth: 0.5
                )
                .padding(.trailing, 8)
                Text(_viewModel.song.comments)
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
            }
        }
    }

    private func _songTitlesRowView() -> some View {
        let titlesAlignment: VerticalAlignment = _viewModel.song.artist.isEmpty ? .center : .top
        return HStack(alignment: titlesAlignment, spacing: .zero) {
            _songTitlesView()
            Spacer()
            _buttonEditTitles()
        }
    }

    private func _songTitlesView() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(_viewModel.song.title)
                .font(FontToken.title2.value)
                .foregroundStyle(Theme.colors.text.contrastSecondary.color)
            if !_viewModel.song.artist.isEmpty {
                Text(_viewModel.song.artist)
                    .font(FontToken.headline.value)
                    .foregroundStyle(Theme.colors.text.contrastSecondary.color)
            }
        }
    }

    private func _songSummarySection() -> some View {
        let keyText = Text("Key \(_viewModel.song.melody.key.description)")
        let tempoText = Text("\(String(format: "%d bpm", Int(_viewModel.song.melody.bpm)))")
        let durationText = Text(_viewModel.songDuration)
        let notesCountText = Text("\(String(_viewModel.songCount)) notes")
        return HStack(spacing: 8) {
            _summaryItemView(systemImage: "key", text: keyText)
                .frame(maxWidth: .infinity)
            _summaryItemView(systemImage: "metronome", text: tempoText)
                .frame(maxWidth: .infinity)
            _summaryItemView(systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90", text: durationText)
                .frame(maxWidth: .infinity)
            _summaryItemView(systemImage: "music.note.list", text: notesCountText)
                .frame(maxWidth: .infinity)
        }
        .font(FontToken.caption.value)
        .foregroundStyle(Theme.colors.text.contrast.color)
    }

    private func _summaryItemView(systemImage: String, text: Text) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
            text
        }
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

    private func _buttonEditTitles() -> some View {
        Button {
            _showSongEdit()
        } label: {
            Image(systemName: "square.and.pencil")
                .resizable()
                .foregroundStyle(Theme.colors.icon.secondary.color)
                .font(FontToken.body2.value)
                .frame(
                    width: _buttonEditTitlesSize,
                    height: _buttonEditTitlesSize,
                    alignment: .center
                )
                .padding(_buttonEditTitlesInsets)
        }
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
