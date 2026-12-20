//
//  TextCursorView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 02.04.2026.
//

import SwiftUI

struct TextCursorView: View {
    // MARK: - Properties
    @State private var _isVisible = true

    private let _color: Color = Theme.colors.text.secondary.color
    private let _width: CGFloat = 2
    private let _height: CGFloat = 16
    private let _tailWidth: CGFloat = 6
    private let _tailHeight: CGFloat = 2
    private let _blinkDuration = 0.8

    var body: some View {
        VStack(spacing: 0) {
            _tailView()

            Rectangle()
                .fill(_color)
                .frame(width: _width, height: _height)

            _tailView()
        }
        .opacity(_isVisible ? 1 : 0)
        .onAppear {
            withAnimation(
                .easeOut(duration: _blinkDuration)
                    .repeatForever(autoreverses: true)
            ) {
                _isVisible.toggle()
            }
        }
    }

    // MARK: - Private
    private func _tailView() -> some View {
        Rectangle()
            .fill(_color)
            .frame(width: _tailWidth, height: _tailHeight)
    }
}
