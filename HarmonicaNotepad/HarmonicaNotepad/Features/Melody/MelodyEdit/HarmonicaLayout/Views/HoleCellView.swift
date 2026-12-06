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

    var body: some View {
        Button(action: onTap) {
            _cellContent()
        }
    }

    // MARK: - Private
    private var _isOverblowOrOverdraw: Bool { note.technique == .overblow || note.technique == .overdraw }

    private var _color: Color {
        switch note.technique {
            case .natural:
                switch note.direction {
                    case .blow: Theme.colors.background.blow.color
                    case .draw: Theme.colors.background.draw.color
                }
            case .bend:
                switch note.direction {
                    case .blow: Theme.colors.background.blow.color.opacity(0.7)
                    case .draw: Theme.colors.background.draw.color.opacity(0.7)
                }
            case .overblow,
                 .overdraw: Theme.colors.text.tertiary.color
        }
    }

    private var _foregroundColor: Color { _isOverblowOrOverdraw ? _color : Theme.colors.text.contrastSecondary.color }
    private var _backgroundColor: Color { _isOverblowOrOverdraw ? Theme.colors.background.primaryTinted.color : _color }

    private func _cellContent() -> some View {
        Text(note.basePitch.key.description)
            .font(font.value)
            .foregroundColor(_foregroundColor)
            .frame(width: keySize.width, height: keySize.height)
            .background(_backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(_color, lineWidth: 1)
            )
            .cornerRadius(8)
    }
}
