//
//  AutoSizingBottomSheetProps.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

struct AutoSizingBottomSheetProps {
    // MARK: - Properties
    let title: String
    let titleFont: FontToken = .title3
    let titleColor: ColorToken = Theme.colors.text.secondary
    let backgroundColor: ColorToken
    let cornerRadius: CGFloat = 24
    let dragIndicatorVisibility: Visibility

    // MARK: - Init
    init(
        title: String = .empty,
        backgroundColor: ColorToken = Theme.colors.background.primary,
        dragIndicatorVisibility: Visibility = .visible
    ) {
        self.title = title
        self.backgroundColor = backgroundColor
        self.dragIndicatorVisibility = dragIndicatorVisibility
    }
}
