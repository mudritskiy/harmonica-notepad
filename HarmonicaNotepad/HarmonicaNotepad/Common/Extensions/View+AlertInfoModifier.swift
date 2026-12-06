//
//  View+AlertInfoModifier.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 19.10.2025.
//

import SwiftUI

extension View {
    func alertInfo(isPresented: Binding<Bool>, _ alert: AlertInfo) -> some View {
        modifier(
            AlertInfoModifier(
                isPresented: isPresented,
                alert: alert
            )
        )
    }
}

// MARK: - AlertInfoModifier
struct AlertInfoModifier: ViewModifier {
    @Binding var isPresented: Bool
    let alert: AlertInfo

    func body(content: Content) -> some View {
        content.alert(alert.title, isPresented: $isPresented) {
            ForEach(0..<alert.buttons.count, id: \.self) { index in
                let button = alert.buttons[index]
                Button(button.title, role: button.role, action: button.action)
            }
        } message: {
            if let message = alert.message {
                Text(message)
            }
        }
    }
}
