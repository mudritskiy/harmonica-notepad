//
//  MelodyEditScreenView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.05.2025.
//

import SwiftUI

struct MelodyEditScreenView: View {
    // MARK: - Properties
    @Bindable private var _viewModel: MelodyEditScreenViewModel
    @Environment(\.dismiss) private var _dismiss
    @State private var _contentSize: CGSize = .zero

    // MARK: - Init
    init(viewModel: MelodyEditScreenViewModel) {
        _viewModel = viewModel
    }

    var body: some View {
        _contentView()
            .background(Theme.colors.background.page.color)
            .toolbarVisibility(.hidden, for: .tabBar)
            .navigationBarBackButtonHidden()
            .toolbar { _toolbarContent() }
            .onFirstAppear {
                let dismiss = _dismiss
                _viewModel.dismiss = { dismiss() }
            }
            .task {
                await _observeServiceKeyboardEvents()
            }
            .alertInfo(isPresented: $_viewModel.showAlert, _viewModel.alertInfo)
            .sheet(item: $_viewModel.activeSheet, content: _sheetView)
            .onChange(of: _configurationSnapshot) { _, _ in
                _viewModel.applyConfiguration()
            }
    }

    // MARK: - Private
    private var _configurationSnapshot: HarmonicaLayoutConfiguration.ConfigSnapshot {
        let configuration = _viewModel.configuration
        return HarmonicaLayoutConfiguration.ConfigSnapshot(
            bendsLevel: configuration.bendsLevel,
            isOverbandsOn: configuration.isOverbandsOn,
            isDrawBendsOn: configuration.isDrawBendsOn,
            isBlowBendsOn: configuration.isBlowBendsOn
        )
    }

    private func _contentView() -> some View {
        Group {
            if let layoutViewProps = _viewModel.layoutViewProps, _isSideBySide(layoutViewProps) {
                _sideBySideContentView(layoutViewProps)
            } else {
                _verticalContentView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: CGSize.self) { geometry in
            geometry.size
        } action: { size in
            _contentSize = size
        }
        .animation(.snappy, value: _viewModel.layoutViewProps)
    }

    private func _isSideBySide(_ layoutViewProps: HarmonicaLayoutViewProps) -> Bool {
        let isLandscape = _contentSize.width > _contentSize.height
        let requiredWidth = 320 + layoutViewProps.cardWidth + 16 + 32
        return isLandscape && _contentSize.width >= requiredWidth
    }

    private func _verticalContentView() -> some View {
        VStack {
            _notesAndMelodyToolbarView()
                .padding(.horizontal, 16)

            if let layoutViewProps = _viewModel.layoutViewProps {
                HarmonicaLayoutView(props: layoutViewProps)
                    .padding(.horizontal, 8)
                    .padding(.top, 8)
            }
        }
        .readableWidth()
    }

    private func _sideBySideContentView(_ layoutViewProps: HarmonicaLayoutViewProps) -> some View {
        HStack(alignment: .bottom, spacing: 16) {
            _notesAndMelodyToolbarView()
            HarmonicaLayoutView(props: layoutViewProps)
                .frame(width: layoutViewProps.cardWidth)
        }
        .padding(.horizontal, 16)
    }

    private func _notesAndMelodyToolbarView() -> some View {
        ZStack(alignment: .bottom) {
            _melodyNotesView()
                .stretching(.vertical)

            _melodyToolbarView()
        }
    }

    private func _melodyNotesView() -> some View {
        let props = MelodyNotesPresentationViewProps(
            melodyRows: _viewModel.melodyRows,
            playerEventStream: _viewModel.playerEventStream
        )
        return MelodyNotesPresentationView(props: props, cursorIndex: $_viewModel.cursorIndex)
    }

    private func _melodyToolbarView() -> some View {
        let props = _viewModel.melodyToolbarViewProps()
        return MelodyToolbarView(props: props)
    }

    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(action: _viewModel.onCancelTap) {
                Text("Cancel")
                    .foregroundStyle(Theme.colors.text.primary.color)
            }
        }
        ToolbarItem(placement: .principal) {
            Text("Melody")
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.primary.color)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: _viewModel.onPasteTap) {
                Image(systemName: "rectangle.portrait.badge.plus")
                    .foregroundStyle(Theme.colors.text.primary.color)
            }
            .accessibilityLabel("Paste")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button(action: _viewModel.onApplyTap) {
                Text("Apply")
                    .foregroundStyle(Theme.colors.text.onAccent.color)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.colors.background.accent.color)
        }
    }

    private func _sheetView(_ sheet: MelodyEditScreenViewModel.ActiveSheet) -> some View {
        Group {
            switch sheet {
                case .tempo:
                    TempoSetupView(tempo: _viewModel.tempo.bpm) { tempo in
                        _viewModel.onTempoChange(to: tempo)
                    }
                    .presentationDetents([.large])
                case .key:
                    KeySetupView(key: _viewModel.key) { key in
                        _viewModel.onKeyChange(to: key)
                    }
                    .presentationDetents([.medium])
                case .layout:
                    HarmonicaLayoutConfigurationView(configuration: _viewModel.configuration)
                        .presentationDetents([.fraction(0.6)])
            }
        }
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(false)
        .presentationBackgroundInteraction(.disabled)
        .presentationContentInteraction(.resizes)
    }

    private func _observeServiceKeyboardEvents() async {
        for await event in _viewModel.serviceKeyboardEvents.stream {
            _viewModel.onServiceKeyTap(event)
        }
    }
}
