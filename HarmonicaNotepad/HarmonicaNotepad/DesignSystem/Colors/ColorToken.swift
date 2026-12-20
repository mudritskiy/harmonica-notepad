//
//  ColorToken.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import SwiftUI

nonisolated struct ColorToken {
    // MARK: - Properties
    private let _uiColor: UIColor

    // MARK: - Init
    init(light: UIColor, dark: UIColor) {
        _uiColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        }
    }

    var color: Color { Color(_uiColor) }
}

extension ColorToken {
    static func from(
        light: KeyPath<Palette, UIColor>,
        dark: KeyPath<Palette, UIColor>
    ) -> ColorToken {
        ColorToken(
            light: Palette.light[keyPath: light],
            dark: Palette.dark[keyPath: dark]
        )
    }
}
