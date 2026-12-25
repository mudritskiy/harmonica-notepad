//
//  ServiceKeyboardView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.03.2026.
//

import SwiftUI

struct ServiceKeyboardView: View {
    let props: ServiceKeyboardProps

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            _keyButton(event: .showSettings, accessibilityLabel: "Keyboard settings") {
                Image(systemName: "gearshape")
            }
            .frame(width: props.keySize.width * 1.3)

            _keyButton(event: .addSpace, accessibilityLabel: "Space") {
                Text("space")
            }

            _keyButton(event: .removeLast, accessibilityLabel: "Delete") {
                Image(systemName: "delete.left")
            }
            .frame(width: props.keySize.width * 1.6)

            _keyButton(event: .addNewLine, accessibilityLabel: "New line") {
                Image(systemName: "return")
            }
            .frame(width: props.keySize.width * 1.6)
        }
        .font(props.font.value)
        .foregroundStyle(Theme.colors.text.primary.color)
    }

    // MARK: - Private
    private func _keyButton(
        event: ServiceKeyboardEvent,
        accessibilityLabel: String,
        @ViewBuilder label: () -> some View
    ) -> some View {
        Button {
            props.events.send(event)
        } label: {
            label()
                .frame(maxWidth: .infinity)
                .frame(height: props.keySize.height)
                .background(
                    Theme.colors.background.header.color,
                    in: RoundedRectangle(cornerRadius: props.cornerRadius)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}
