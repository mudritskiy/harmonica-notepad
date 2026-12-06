//
//  SongListCardView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct SongListCardView: View {
    // MARK: - Properties
    let song: HarmonicaSong

    var body: some View {
        CardContainer(
            cornerRadius: 12,
            borderWidth: 0,
            backgroundColor: Theme.colors.background.accent.color,
            borderColor: Theme.colors.background.primaryTinted.color
        ) {
            _cardContentView()
        }
        .shadow(
            color: Theme.colors.background.shadow.color,
            radius: 1,
            x: 1,
            y: 1
        )
    }

    // MARK: - Private
    private func _cardContentView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            _titleRowView()
        }
        .stretching()
        .padding(.leading, 8)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
    }

    private func _titleRowView() -> some View {
        HStack(alignment: .center, spacing: .zero) {
            _titlesView()
            Spacer()
            _chevronButton()
        }
    }

    private func _titlesView() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(song.title)
                .font(FontToken.body0.value)
                .foregroundStyle(Theme.colors.text.contrastSecondary.color)
                .multilineTextAlignment(.leading)
            if !song.artist.isEmpty {
                Text(song.artist)
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.contrastSecondary.color)
            }
        }
    }

    private func _chevronButton() -> some View {
        Button {} label: {
            Image(systemName: "chevron.right")
                .foregroundStyle(Theme.colors.icon.secondary.color)
                .font(FontToken.body2.value)
                .padding(.horizontal, 8)
        }
    }
}
