//
//  HarmonicaTextEditFieldRounded.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.10.2025.
//

import SwiftUI

struct HarmonicaTextEditFieldRounded: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let limit: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            _titleView
            _textFieldCard
        }
    }

    // MARK: - Private
    private var _titleView: some View {
        Text(title)
            .font(FontToken.body2.value)
            .foregroundColor(Theme.colors.text.tertiary.color)
            .padding(.leading, 8)
    }

    private var _textFieldCard: some View {
        CardContainer {
            TextField(placeholder, text: $text, axis: .vertical)
                .font(FontToken.headline.value)
                .foregroundColor(Theme.colors.text.primary.color)
                .multilineTextAlignment(.leading)
                .textFieldStyle(.plain)
                .onChange(of: text) { _, newValue in
                    if limit > 0, newValue.count > limit {
                        text = String(newValue.prefix(limit))
                    }
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
        }
    }
}

#Preview {
    HarmonicaEditFieldPreview()
}

// MARK: - HarmonicaEditFieldPreview
private struct HarmonicaEditFieldPreview: View {
    @State private var _text = "Sample text"

    var body: some View {
        HarmonicaTextEditFieldRounded(
            title: "Title",
            placeholder: "Input song title",
            text: $_text,
            limit: 30
        )
        .previewLayout(.sizeThatFits)
        .padding()
    }
}
