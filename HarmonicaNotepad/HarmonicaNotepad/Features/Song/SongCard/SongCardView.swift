//
//  SongCardView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import SwiftUI

struct SongCardView: View {
    // MARK: - Properties
    private let _song: HarmonicaSong
    private let _listNames: [String]
    private let _visibleListsLimit = 2
    private let _cornerRadius: CGFloat = 16

    // MARK: - Init
    init(song: HarmonicaSong, listNames: [String]) {
        _song = song
        _listNames = listNames
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            _titlesView()
            if !_listNames.isEmpty {
                _listChipsView()
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.colors.background.surface.color,
            in: RoundedRectangle(cornerRadius: _cornerRadius)
        )
        .themeShadow()
        .contentShape(
            [.interaction, .contextMenuPreview],
            RoundedRectangle(cornerRadius: _cornerRadius)
        )
    }

    // MARK: - Private
    private func _titlesView() -> some View {
        VStack(alignment: .leading, spacing: 2) {
            _titleRowView()
            if !_song.artist.isEmpty {
                Text(_song.artist)
                    .font(FontToken.subheadline.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
                    .multilineTextAlignment(.leading)
            }
        }
    }

    private func _titleRowView() -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            _titleView()
            Spacer(minLength: 12)
            Text(_song.melody.key.description)
                .font(FontToken.calloutEmphasized.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
                .fixedSize()
                .accessibilityLabel("Key \(_song.melody.key.description)")
        }
    }

    private func _titleView() -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(_song.title)
                .font(FontToken.bodyEmphasized.value)
                .foregroundStyle(Theme.colors.text.primary.color)
                .multilineTextAlignment(.leading)
            if _song.isFavorite {
                Image(systemName: "heart.fill")
                    .font(FontToken.body2.value)
                    .foregroundStyle(Theme.colors.text.favorite.color)
                    .accessibilityLabel("Favorite")
            }
        }
    }

    private func _listChipsView() -> some View {
        let visibleNames = Array(_listNames.prefix(_visibleListsLimit))
        let hiddenCount = _listNames.count - visibleNames.count
        return HStack(alignment: .center, spacing: 4) {
            ForEach(Array(visibleNames.enumerated()), id: \.offset) { _, name in
                _listChipView(name: name)
            }
            if hiddenCount > 0 {
                Text("+\(hiddenCount)")
                    .font(FontToken.captionEmphasized.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
                    .padding(.horizontal, 4)
            }
        }
    }

    private func _listChipView(name: String) -> some View {
        Text(name)
            .font(FontToken.captionEmphasized.value)
            .foregroundStyle(Theme.colors.text.primary.color)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(
                Theme.colors.background.header.color,
                in: Capsule()
            )
    }
}
