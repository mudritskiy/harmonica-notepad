//
//  CardContainer.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.10.2025.
//

import SwiftUI

public struct CardContainer<Content: View>: View {
    // MARK: - Properties
    private let _cornerRadius: CGFloat
    private let _borderWidth: CGFloat
    private let _backgroundColor: Color
    private let _borderColor: Color
    private let _content: Content

    // MARK: - Init
    public init(
        cornerRadius: CGFloat = 16,
        borderWidth: CGFloat = 1,
        backgroundColor: Color = .clear,
        borderColor: Color = .gray,
        @ViewBuilder content: () -> Content
    ) {
        _cornerRadius = cornerRadius
        _borderWidth = borderWidth
        _backgroundColor = backgroundColor
        _borderColor = borderColor
        _content = content()
    }

    public var body: some View {
        _contentView()
            .background(_backgroundColor)
            .clipShape(
                RoundedRectangle(cornerRadius: _cornerRadius)
            )
    }

    // MARK: - Private
    @ViewBuilder
    private func _contentView() -> some View {
        if _borderWidth > 0 {
            _content
                .overlay(
                    RoundedRectangle(cornerRadius: _cornerRadius)
                        .strokeBorder(
                            _borderColor,
                            lineWidth: _borderWidth
                        )
                )
        } else {
            _content
        }
    }
}
