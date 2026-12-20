//
//  UIColor+Hex.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import UIKit

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)

        let red, green, blue: UInt64
        switch hex.count {
            case 6:
                (red, green, blue) = (rgb >> 16, rgb >> 8 & 0xFF, rgb & 0xFF)
            default:
                (red, green, blue) = (1, 1, 1)
        }

        self.init(
            red: CGFloat(red) / 255,
            green: CGFloat(green) / 255,
            blue: CGFloat(blue) / 255,
            alpha: 1
        )
    }
}
