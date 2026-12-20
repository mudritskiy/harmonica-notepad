//
//  WrappedTextListItemView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI

public struct WrappedTextListItemView: View {
    let item: WrappedTextListView.Item
    let props: WrappedTextListItemViewProps

    public var body: some View {
        _element()
    }

    // MARK: - Private
    private func _element() -> some View {
        Button(action: item.action) {
            if let borderColor = props.borderColor {
                _elementInnerContent()
                    .overlay {
                        RoundedRectangle(cornerRadius: props.cornerRadius)
                            .strokeBorder(
                                borderColor.color,
                                lineWidth: 1
                            )
                    }
            } else {
                _elementInnerContent()
            }
        }
    }

    private func _elementInnerContent() -> some View {
        Text(item.text)
            .font(props.font.value)
            .foregroundStyle(props.color.color)
            .lineLimit(props.itemLineLimit)
            .padding(props.insets)
            .background(props.backgroundColor.color)
            .cornerRadius(props.cornerRadius)
    }
}
