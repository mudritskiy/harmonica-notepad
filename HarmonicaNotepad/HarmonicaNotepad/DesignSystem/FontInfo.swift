//
//  FontInfo.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import UIKit

struct FontInfo {
    // MARK: - Properties
    let textStyle: UIFont.TextStyle
    let font: UIFont

    // MARK: - Init
    init(_ textStyle: UIFont.TextStyle, font: UIFont) {
        self.textStyle = textStyle
        self.font = font
    }
}
