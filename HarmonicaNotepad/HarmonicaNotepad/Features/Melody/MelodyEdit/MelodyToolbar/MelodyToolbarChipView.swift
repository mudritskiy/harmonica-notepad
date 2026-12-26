//
//  MelodyToolbarChipView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.12.2026.
//

import SwiftUI

struct MelodyToolbarChipView: View {
    // MARK: - Properties
    let title: String
    let onTap: Action

    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(FontToken.body2.value)
                .fontWeight(.semibold)
                .foregroundStyle(Theme.colors.text.primary.color)
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(Theme.colors.background.surface.color, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(Theme.colors.separator.color, lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
    }
}
