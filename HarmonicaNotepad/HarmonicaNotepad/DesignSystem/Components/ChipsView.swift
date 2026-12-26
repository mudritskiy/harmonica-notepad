//
//  ChipsView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import SwiftUI

public struct ChipsView: View {
    // MARK: - Properties
    private let _props: ChipsProps
    private let _cornerRadius: CGFloat
    private let _backgroundColor: ColorToken
    private let _borderColor: ColorToken
    private let _textColor: ColorToken

    // MARK: - Init
    public init(
        props: ChipsProps,
        cornerRadius: CGFloat = 20
    ) {
        _props = props
        _cornerRadius = cornerRadius
        _backgroundColor = _props.isActive ?
            Theme.colors.background.accent :
            Theme.colors.background.surface
        _borderColor = Theme.colors.separator
        _textColor = _props.isActive ? Theme.colors.text.onAccent : Theme.colors.text.primary
    }

    public var body: some View {
        Button(action: _props.onTap) {
            _titleContent()
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(_backgroundColor.color)
                .clipShape(
                    RoundedRectangle(cornerRadius: _cornerRadius)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: _cornerRadius)
                        .strokeBorder(
                            _borderColor.color,
                            lineWidth: 1
                        )
                }
        }
    }

    // MARK: - Private
    private func _titleContent() -> some View {
        HStack(
            alignment: .center,
            spacing: 8
        ) {
            Text(_props.title)
                .font(FontToken.body1.value)
                .foregroundStyle(_textColor.color)
            if let count = _props.count {
                Text(String(count))
                    .font(FontToken.body1.value)
                    .foregroundStyle(_textColor.color)
            }
            if _props.isAccessoryVisible {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .fontWeight(.medium)
                    .tint(Theme.colors.text.onAccent.color)
            }
        }
    }
}
