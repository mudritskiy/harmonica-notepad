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
        _serviceKeys()
            .font(props.font.value)
            .foregroundColor(props.fontColor)
            .shadow(
                color: Theme.colors.background.shadow.color,
                radius: 1,
                x: 0,
                y: 0
            )
    }

    // MARK: - Private
    private func _serviceKeys() -> some View {
        VStack(
            alignment: .trailing,
            spacing: 0
        ) {
            _keyButton(event: .removeLast, widthMultiplier: 1.5) {
                Image(systemName: "delete.left.fill")
            }
            .padding(2)

            _bottomKeysRow()
                .padding(2)
        }
    }

    private func _bottomKeysRow() -> some View {
        HStack(
            alignment: .center,
            spacing: 4
        ) {
            _keyButton(event: .showSettings, widthMultiplier: 1) {
                Image(systemName: "gearshape.fill")
            }
            _keyButton(event: .addSpace, widthMultiplier: 5) {
                Text("space")
            }
            _keyButton(event: .addNewLine, widthMultiplier: 2) {
                Image(systemName: "return")
            }
        }
    }

    private func _keyButton(
        event: ServiceKeyboardEvent,
        widthMultiplier: CGFloat,
        @ViewBuilder label: () -> some View
    ) -> some View {
        Button {
            props.events.send(event)
        } label: {
            label()
                .frame(
                    width: props.keySize.width * widthMultiplier,
                    height: props.keySize.height
                )
                .background(props.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: props.cornerRadius)
                        .stroke(props.borderColor, lineWidth: 1)
                )
                .cornerRadius(props.cornerRadius)
        }
    }
}
