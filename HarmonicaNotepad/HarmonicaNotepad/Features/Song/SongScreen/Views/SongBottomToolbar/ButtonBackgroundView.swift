//
//  ButtonBackgroundView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 23.03.2026.
//

import SwiftUI

struct ButtonBackgroundView: View {
    // MARK: - Properties
    private let _innerStrokeWidth: CGFloat = 1
    private let _innerStrokePadding: CGFloat = 0.5

    var body: some View {
        ZStack {
            Circle()
                .foregroundStyle(Theme.colors.background.accent.color)
                .themeShadow()
            Circle()
                .stroke(
                    Theme.colors.background.secondary.color,
                    lineWidth: _innerStrokeWidth
                )
                .padding(_innerStrokePadding)
        }
    }
}
