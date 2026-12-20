//
//  WrappedTextListItemViewProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct WrappedTextListItemViewProps {
    // MARK: - Properties
    let itemLineLimit: Int
    let font: FontToken
    let color: ColorToken
    let backgroundColor: ColorToken
    let borderColor: ColorToken?
    let cornerRadius: CGFloat
    let insets: EdgeInsets

    // MARK: - Init
    init(
        itemLineLimit: Int = 1,
        font: FontToken = .body2,
        color: ColorToken = Theme.colors.text.primary,
        backgroundColor: ColorToken = Theme.colors.background.secondary,
        borderColor: ColorToken? = nil,
        cornerRadius: CGFloat = 24,
        insets: EdgeInsets
    ) {
        self.itemLineLimit = itemLineLimit
        self.font = font
        self.color = color
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.cornerRadius = cornerRadius
        self.insets = insets
    }
}
