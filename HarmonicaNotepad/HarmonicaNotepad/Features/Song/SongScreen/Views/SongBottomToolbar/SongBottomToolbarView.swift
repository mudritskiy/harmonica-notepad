//
//  SongBottomToolbarView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.03.2026.
//

import SwiftUI

struct SongBottomToolbarView: View {
    // MARK: - Properties
    let isPlaying: Bool
    let melody: Melody
    let playerEventStream: () -> AsyncStream<PlayerEvent>
    let onPlayTap: Action
    let onEditTap: Action

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ToolbarButtonPlayView(
                isPlaying: isPlaying,
                diameter: 56,
                backgroundColor: Theme.colors.background.play,
                iconColor: Theme.colors.text.onPlay,
                onTap: onPlayTap
            )
            SongPlaybackProgressView(
                melody: melody,
                playerEventStream: playerEventStream
            )
            _editMelodyButton()
        }
        .padding(8)
        .frame(height: 72)
        .background(Theme.colors.background.surface.color, in: Capsule())
        .themeShadow()
    }

    // MARK: - Private
    private func _editMelodyButton() -> some View {
        Button(action: onEditTap) {
            Label("Edit melody", systemImage: "pencil")
                .font(FontToken.button.value)
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Theme.colors.text.primary.color)
                .padding(.horizontal, 20)
                .frame(height: 56)
                .background(Theme.colors.background.header.color, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
