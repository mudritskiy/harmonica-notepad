//
//  ReadableWidth.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 28.12.2026.
//

import SwiftUI

extension View {
    func readableWidth() -> some View {
        frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
    }
}
