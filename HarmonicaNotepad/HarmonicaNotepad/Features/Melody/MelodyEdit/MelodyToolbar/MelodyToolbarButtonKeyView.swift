//
//  MelodyToolbarButtonKeyView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.03.2026.
//

import SwiftUI

struct MelodyToolbarButtonKeyView: View {
    // MARK: - Properties
    let subtitle: String
    let onTap: Action

    private let _title = "Key:"
    private let _size = MelodyToolbarButtonConstants.size

    var body: some View {
        _button()
    }

    // MARK: - Private
    private func _button() -> some View {
        Button(action: onTap) {
            _buttonContent()
                .frame(
                    width: _size.width,
                    height: _size.height,
                    alignment: .center
                )
                .background {
                    MelodyToolbarButtonBackgroundView()
                }
        }
        .buttonStyle(.plain)
    }

    private func _buttonContent() -> some View {
        HStack(
            alignment: .bottom,
            spacing: 4
        ) {
            Text(_title)
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
            Text(subtitle.uppercased())
                .font(FontToken.body2.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
        }
    }
}
