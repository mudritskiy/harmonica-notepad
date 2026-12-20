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
    let onPlayTap: Action
    let onEditTap: Action

    var body: some View {
        VStack(
            alignment: .center,
            spacing: .zero
        ) {
            _buttonsView()
        }
    }

    // MARK: - Private
    private func _buttonsView() -> some View {
        HStack(
            alignment: .center,
            spacing: .zero
        ) {
            ToolbarButtonPlayView(
                isPlaying: isPlaying,
                onTap: onPlayTap
            )
            Spacer()
            ToolbarButtonView(
                icon: Image(systemName: "music.quarternote.3"),
                onTap: onEditTap
            )
        }
    }
}
