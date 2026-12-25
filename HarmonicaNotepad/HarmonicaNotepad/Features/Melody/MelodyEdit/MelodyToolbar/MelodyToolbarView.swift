//
//  MelodyToolbarView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.03.2026.
//

import SwiftUI

struct MelodyToolbarView: View {
    let props: MelodyToolbarViewProps

    @State private var _isPlaying = false

    var body: some View {
        _content()
            .task {
                await _observePlayerEvents()
            }
    }

    // MARK: - Private
    private func _content() -> some View {
        VStack(
            alignment: .center,
            spacing: .zero
        ) {
            _buttonsRow()
        }
    }

    private func _buttonsRow() -> some View {
        HStack(alignment: .center, spacing: 8) {
            _playButton()
            _tempoButton()
            _keyButton()
            Spacer()
            _clearButton()
        }
    }

    private func _playButton() -> some View {
        ToolbarButtonPlayView(
            isPlaying: _isPlaying,
            diameter: 44,
            backgroundColor: Theme.colors.background.header,
            iconColor: Theme.colors.text.primary,
            onTap: props.onPlayTap
        )
    }

    private func _tempoButton() -> some View {
        let title = "Tempo \(props.tempoTitle)"
        return MelodyToolbarChipView(title: title, onTap: props.onTempoTap)
    }

    private func _keyButton() -> some View {
        let keyTitle = props.keyTitle.uppercased()
        let title = "Key \(keyTitle)"
        return MelodyToolbarChipView(title: title, onTap: props.onKeyTap)
    }

    private func _clearButton() -> some View {
        Button(action: props.onClearTap) {
            Image(systemName: "eraser.line.dashed.fill")
                .font(FontToken.body1.value)
                .foregroundStyle(Theme.colors.text.primary.color)
                .frame(width: 44, height: 44)
                .background(Theme.colors.background.surface.color, in: Circle())
                .overlay {
                    Circle()
                        .strokeBorder(Theme.colors.separator.color, lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Clear")
    }

    private func _observePlayerEvents() async {
        let stream = props.playerEventStream()
        for await event in stream {
            let isPlaying = _isPlayEvent(event)
            if _isPlaying != isPlaying {
                _isPlaying = isPlaying
            }
        }
    }

    private func _isPlayEvent(_ event: PlayerEvent) -> Bool {
        if case .play = event { return true }
        return false
    }
}
