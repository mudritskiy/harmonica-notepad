//
//  HoleCellView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.06.2025.
//

import SwiftUI

struct HoleCellView: View {
    // MARK: - Properties
    let note: HarmonicaNote
    let font: FontToken
    let keySize: CGSize
    let onTap: Action

    private let _cornerRadius: CGFloat = 9

    var body: some View {
        Button(action: onTap) {
            _cellContent()
        }
        .buttonStyle(.plain)
    }

    // MARK: - Private
    private var _isOverblowOrOverdraw: Bool { note.technique == .overblow || note.technique == .overdraw }

    private var _backgroundColor: Color {
        switch note.technique {
            case .natural: Theme.colors.background.key.color
            case .bend: Theme.colors.background.bend.color
            case .overblow,
                 .overdraw: Color.clear
        }
    }

    private func _cellContent() -> some View {
        Text(note.basePitch.key.description)
            .font(font.value)
            .foregroundStyle(Theme.colors.text.primary.color)
            .frame(width: keySize.width, height: keySize.height)
            .background(_backgroundColor, in: RoundedRectangle(cornerRadius: _cornerRadius))
            .overlay {
                _overblowBorder()
            }
    }

    @ViewBuilder
    private func _overblowBorder() -> some View {
        if _isOverblowOrOverdraw {
            RoundedRectangle(cornerRadius: _cornerRadius)
                .strokeBorder(
                    Theme.colors.text.secondary.color,
                    style: StrokeStyle(lineWidth: 1.5, dash: [3, 2])
                )
        }
    }
}
