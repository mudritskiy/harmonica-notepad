//
//  ReadableWidth.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 28.12.2026.
//

import SwiftUI

extension View {
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}
