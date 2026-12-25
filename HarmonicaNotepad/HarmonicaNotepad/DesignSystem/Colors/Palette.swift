//
//  Palette.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import UIKit

struct Palette {
    struct Neutral {
        let page: UIColor
        let surface: UIColor
        let separator: UIColor
        let textSecondary: UIColor
        let textPrimary: UIColor
        let shadow: UIColor
    }

    struct Accent {
        let tint: UIColor
        let key: UIColor
        let bend: UIColor
        let fill: UIColor
        let onFill: UIColor
        let text: UIColor
    }

    struct Warm {
        let fill: UIColor
        let onFill: UIColor
        let text: UIColor
    }

    struct Ramps {
        let neutral: Neutral
        let accent: Accent
        let warm: Warm
    }

    let light: Ramps
    let dark: Ramps
}

extension Palette {
    static let d4d = Palette(
        light: Ramps(
            neutral: Neutral(
                page: UIColor(hex: "FAF6F1"),
                surface: UIColor(hex: "FFFFFF"),
                separator: UIColor(hex: "E5E1D9"),
                textSecondary: UIColor(hex: "52596B"),
                textPrimary: UIColor(hex: "17203A"),
                shadow: UIColor(hex: "1A1A1A").withAlphaComponent(0.25)
            ),
            accent: Accent(
                tint: UIColor(hex: "CED4E4"),
                key: UIColor(hex: "D7DEEF"),
                bend: UIColor(hex: "EBEEF6"),
                fill: UIColor(hex: "343F5B"),
                onFill: UIColor(hex: "FFFFFF"),
                text: UIColor(hex: "4B6AC8")
            ),
            warm: Warm(
                fill: UIColor(hex: "DD7849"),
                onFill: UIColor(hex: "FFFFFF"),
                text: UIColor(hex: "A85B38")
            )
        ),
        dark: Ramps(
            neutral: Neutral(
                page: UIColor(hex: "16130E"),
                surface: UIColor(hex: "211D17"),
                separator: UIColor(hex: "343029"),
                textSecondary: UIColor(hex: "9DA3B0"),
                textPrimary: UIColor(hex: "EBEEF7"),
                shadow: UIColor(hex: "5A5A5A").withAlphaComponent(0.25)
            ),
            accent: Accent(
                tint: UIColor(hex: "2E374F"),
                key: UIColor(hex: "2D3F72"),
                bend: UIColor(hex: "1E2A48"),
                fill: UIColor(hex: "8CA3DE"),
                onFill: UIColor(hex: "16130E"),
                text: UIColor(hex: "6784D1")
            ),
            warm: Warm(
                fill: UIColor(hex: "DD7645"),
                onFill: UIColor(hex: "FFFFFF"),
                text: UIColor(hex: "BF7350")
            )
        )
    )
}
