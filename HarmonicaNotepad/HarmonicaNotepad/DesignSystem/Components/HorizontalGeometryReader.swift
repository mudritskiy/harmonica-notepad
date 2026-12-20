//
//  HorizontalGeometryReader.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 18.03.2026.
//

import SwiftUI

public struct HorizontalGeometryReader<Content: View>: View {
    // MARK: - Properties
    private let _content: (CGFloat) -> Content
    @State private var _width: CGFloat = 0

    // MARK: - Init
    public init(@ViewBuilder content: @escaping (CGFloat) -> Content) {
        _content = content
    }

    public var body: some View {
        _content(_width)
            .frame(minWidth: 0, maxWidth: .infinity)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: WidthPreferenceKey.self, value: geometry.size.width)
                }
            )
            .onPreferenceChange(WidthPreferenceKey.self) { width in
                _width = width
            }
    }
}

// MARK: - WidthPreferenceKey
private nonisolated struct WidthPreferenceKey: PreferenceKey, Equatable {
    static let defaultValue: CGFloat = 0

    static func reduce(value _: inout CGFloat, nextValue _: () -> CGFloat) {}
}
