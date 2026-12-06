//
//  MelodyNotePresentationNumberPrimaryView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 31.03.2026.
//

import SwiftUI

struct MelodyNotePresentationNumberPrimaryView: View {
    let state: MelodyNotePresentationState
    let props: MelodyNotePresentationNumberPrimaryViewProps

    var body: some View {
        if state.type == .silence {
            _silentNoteContent()
        } else {
            _noteContent()
        }
    }

    // MARK: - Private
    private var _background: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(Theme.colors.background.accent.color)
            .opacity(state.isPlaying ? 1 : 0)
            .animation(.easeOut(duration: 0.4), value: state.isPlaying)
    }

    private func _silentNoteContent() -> some View {
        HStack(alignment: .top, spacing: .zero) {
            _noteDirectionContent(with: .empty)
            _noteHoleContent(with: .space)
            _noteTechniqueContent(with: .empty)
        }
    }

    private func _noteContent() -> some View {
        HStack(alignment: .top, spacing: .zero) {
            _noteDirectionContent(with: state.note.direction.presentation)
            _noteHoleContent(with: state.note.hole.description)
            _noteTechniqueContent(with: state.note.technique.presentation)
        }
        .foregroundStyle(Theme.colors.text.secondary.color)
    }

    private func _noteDirectionContent(with text: String) -> some View {
        Text(text)
            .font(props.baseFont.value)
            .frame(width: props.directionWidth)
    }

    private func _noteHoleContent(with text: String) -> some View {
        Text(text)
            .font(props.baseFont.value)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .frame(width: props.holeWidth)
            .background(_background)
    }

    private func _noteTechniqueContent(with text: String) -> some View {
        Text(text)
            .font(props.techniqueFont.value)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .frame(width: props.techniqueWidth)
    }
}
