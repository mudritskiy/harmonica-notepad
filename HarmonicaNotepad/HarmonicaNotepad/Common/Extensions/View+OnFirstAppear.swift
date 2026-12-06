//
//  View+OnFirstAppear.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 05.07.2025.
//

import SwiftUI

extension View {
    public func onFirstAppear(action: @escaping Action) -> some View {
        modifier(OnFirstAppear(action: action))
    }

    @ViewBuilder
    public func `if`<Content: View>(_ conditional: Bool, content: (Self) -> Content) -> some View {
        if conditional {
            content(self)
        } else {
            self
        }
    }
}

// MARK: - OnFirstAppear
private struct OnFirstAppear: ViewModifier {
    @State private var _isAppeared = false

    let action: Action

    func body(content: Content) -> some View {
        content
            .onAppear {
                if !_isAppeared {
                    action()
                    _isAppeared = true
                }
            }
    }
}
