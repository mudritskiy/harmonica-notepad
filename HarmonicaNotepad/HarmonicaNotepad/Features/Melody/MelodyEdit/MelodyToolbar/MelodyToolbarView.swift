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
        HStack(
            alignment: .bottom,
            spacing: .zero
        ) {
            _playButton()
            Spacer()
            _tempoAndKeyButtons()
            Spacer()
            _clearButton()
        }
    }

    private func _tempoAndKeyButtons() -> some View {
        HStack(
            alignment: .center,
            spacing: 12
        ) {
            _tempoButton()
            _keyButton()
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
        MelodyToolbarButtonTempoView(
            subtitle: props.tempoTitle,
            onTap: props.onTempoTap
        )
    }

    private func _keyButton() -> some View {
        MelodyToolbarButtonKeyView(
            subtitle: props.keyTitle,
            onTap: props.onKeyTap
        )
    }

    private func _clearButton() -> some View {
        ToolbarButtonView(
            icon: Image(systemName: "eraser.line.dashed.fill"),
            onTap: props.onClearTap
        )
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
