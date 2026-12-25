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
    init(_ palette: Palette, _ step: KeyPath<Palette.Ramps, UIColor>) {
        let light = palette.light[keyPath: step]
        let dark = palette.dark[keyPath: step]
        self.init(light: light, dark: dark)
    }
}
