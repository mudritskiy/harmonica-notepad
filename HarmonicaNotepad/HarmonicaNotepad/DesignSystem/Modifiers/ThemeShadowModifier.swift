//
//  ThemeShadowModifier.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 23.03.2026.
//

import SwiftUI

enum ThemeShadowStyle {
    case primary
    case secondary

    fileprivate var _props: ThemeShadowModifier.Props {
        switch self {
            case .primary:
                ThemeShadowModifier.Props(
                    radius: 2,
                    offset: CGPoint(x: 2, y: 2)
                )
            case .secondary:
                ThemeShadowModifier.Props(
                    radius: 4,
                    offset: CGPoint(x: 3, y: 3)
                )
        }
    }
}

// MARK: - ThemeShadowModifier
private struct ThemeShadowModifier: ViewModifier {
    struct Props {
        let radius: CGFloat
        let offset: CGPoint
    }

    let props: Props

    func body(content: Content) -> some View {
        content
            .compositingGroup()
            .shadow(
                color: Theme.colors.background.shadow.color,
                radius: props.radius
            )
            .shadow(
                color: Theme.colors.background.shadow.color,
                radius: props.radius,
                x: props.offset.x,
                y: props.offset.y
            )
    }
}

// MARK: - View
extension View {
    func themeShadow(_ style: ThemeShadowStyle = .primary) -> some View {
        modifier(
            ThemeShadowModifier(props: style._props)
        )
    }
}
