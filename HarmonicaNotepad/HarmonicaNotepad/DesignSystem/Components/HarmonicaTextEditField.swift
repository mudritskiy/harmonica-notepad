//
//  HarmonicaTextEditField.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.10.2025.
//

import SwiftUI

struct HarmonicaTextEditField: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        Rectangle()
            .frame(
                width: _titleWidth + 32,
                height: 0.5
            )
            .foregroundColor(.gray)
            .animation(.easeInOut, value: _titleWidth)
        VStack(spacing: 4) {
            TextField(placeholder, text: $text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .textFieldStyle(.plain)
            Rectangle()
                .frame(
                    width: _titleWidth + 32,
                    height: 0.5
                )
                .foregroundColor(.gray)
                .animation(.easeInOut, value: _titleWidth)
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.top, 4)
        }
    }

    // MARK: - Private
    private var _titleWidth: CGFloat {
        let displayText = text.isEmpty ? placeholder : text
        let font = UIFont.systemFont(ofSize: 17)
        let attributes = [NSAttributedString.Key.font: font]
        let size = (displayText as NSString).size(withAttributes: attributes)
        return size.width
    }
}
