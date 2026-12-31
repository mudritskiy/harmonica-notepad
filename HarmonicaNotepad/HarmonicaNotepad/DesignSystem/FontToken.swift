//
//  FontToken.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import SwiftUI
import UIKit

public enum FontToken: Sendable {
    private enum Weight {
        case regular
        case medium
        case semibold
        case bold
    }

    case largeTitle
    case title1
    case title2
    case title3
    case headline
    case body0
    case body1
    case body2
    case bodyEmphasized
    case calloutEmphasized
    case subheadline
    case captionEmphasized
    case caption
    case button

    public var uiFont: UIFont { _scaledFont() }

    public var value: SwiftUI.Font { SwiftUI.Font(uiFont) }

    public func size(with text: String) -> CGFloat {
        text
            .size(withAttributes: [.font: uiFont])
            .width
    }

    // MARK: - Private
    private func _scaledFont() -> UIFont {
        let metrics = UIFontMetrics(forTextStyle: _fontInfo.textStyle)
        return metrics.scaledFont(for: _fontInfo.font)
    }

    private var _fontInfo: FontInfo {
        switch self {
            case .largeTitle: FontInfo(.largeTitle, font: _font(.bold, 34))
            case .title1: FontInfo(.title1, font: _font(.bold, 28))
            case .title2: FontInfo(.title2, font: _font(.medium, 22))
            case .title3: FontInfo(.title3, font: _font(.medium, 20))
            case .headline: FontInfo(.headline, font: _font(.medium, 18))
            case .body0: FontInfo(.body, font: _font(.regular, 18))
            case .body1: FontInfo(.body, font: _font(.regular, 16))
            case .body2: FontInfo(.body, font: _font(.regular, 14))
            case .bodyEmphasized: FontInfo(.body, font: _font(.semibold, 17))
            case .calloutEmphasized: FontInfo(.callout, font: _font(.semibold, 16))
            case .subheadline: FontInfo(.subheadline, font: _font(.regular, 15))
            case .captionEmphasized: FontInfo(.caption1, font: _font(.semibold, 12))
            case .caption: FontInfo(.caption1, font: _font(.regular, 12))
            case .button: FontInfo(.callout, font: _font(.medium, 16))
        }
    }

    private func _font(_ weight: Weight, _ size: CGFloat) -> UIFont {
        let uiWeight: UIFont.Weight = switch weight {
            case .regular: .regular
            case .medium: .medium
            case .semibold: .semibold
            case .bold: .bold
        }
        return UIFont.systemFont(ofSize: size, weight: uiWeight)
    }
}
