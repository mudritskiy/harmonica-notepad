//
//  SwiftUI+Debug.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.06.2025.
//

import SwiftUI

extension View {
    public func debugBorder() -> some View {
        modifier(RandomColorBorder())
    }
}

// MARK: - RandomColorBorder
private struct RandomColorBorder: ViewModifier {
    @State private var _color = Color._randomVisible()
    @State private var _isBackgroundActive = false

    func body(content: Content) -> some View {
        content
            .background(_backgroundColor)
            .border(_color, width: 1)
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    _isBackgroundActive.toggle()
                }
            }
    }

    // MARK: - Private
    private var _backgroundColor: Color { _isBackgroundActive ? _color.opacity(0.25) : Color.clear }
}

// MARK: - Color
extension Color {
    fileprivate static func _randomVisible() -> Color {
        let hue = Double.random(in: 0...1)
        let saturation = Double.random(in: 0.5...1)
        let brightness = Double.random(in: 0.7...1)
        return Color(hue: hue, saturation: saturation, brightness: brightness)
    }
}
