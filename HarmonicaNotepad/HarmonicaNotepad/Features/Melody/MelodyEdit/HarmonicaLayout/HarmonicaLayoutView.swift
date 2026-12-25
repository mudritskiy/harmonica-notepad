//
//  HarmonicaLayoutView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 26.05.2025.
//

import SwiftUI

struct HarmonicaLayoutView: View {
    let props: HarmonicaLayoutViewProps

    var body: some View {
        _keyboardContainerView()
    }

    // MARK: - Private
    private func _keyboardContainerView() -> some View {
        CardContainer(
            cornerRadius: 24,
            borderWidth: 0,
            backgroundColor: Theme.colors.background.surface.color,
            borderColor: Theme.colors.background.surface.color
        ) {
            _keyboardWithServiceKeysView()
                .padding(.horizontal, 10)
                .padding(.vertical, 12)
        }
        .themeShadow()
    }

    private func _keyboardWithServiceKeysView() -> some View {
        VStack(alignment: .center, spacing: 6) {
            _keyboardView()
                .frame(maxWidth: .infinity)
            ServiceKeyboardView(props: props.serviceKeyboardProps)
                .padding(.horizontal, 2)
        }
    }

    private func _keyboardView() -> some View {
        VStack(spacing: .zero) {
            _notesGridView()
        }
    }

    private func _notesGridView() -> some View {
        Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            ForEach(1...props.notesGrid.rowsCount, id: \.self) { row in
                _notesGridRow(row: row)
            }
        }
    }

    private func _notesGridRow(row: Int) -> some View {
        GridRow {
            ForEach(props.notesGrid.holesRange, id: \.self) { hole in
                _cellContent(row: row, hole: hole)
                    .transition(_cellTransition(row: row))
            }
        }
    }

    private func _cellTransition(row: Int) -> AnyTransition {
        let edge: Edge = row < props.notesGrid.holesRowIndex ? .bottom : .top
        let transition = AnyTransition.move(edge: edge).combined(with: .opacity)
        return .asymmetric(insertion: transition, removal: transition)
    }

    @ViewBuilder
    private func _cellContent(row: Int, hole: Int) -> some View {
        if let note = props.notesGrid[row - 1, hole] {
            _noteView(with: note)
                .padding(2)
        } else if row == props.notesGrid.holesRowIndex {
            _holeView(with: hole)
                .padding(.vertical, 2)
        } else {
            _emptyKeyItem()
        }
    }

    private func _noteView(with note: HarmonicaNote) -> some View {
        HoleCellView(note: note, font: props.font, keySize: props.keySize) {
            props.onNoteTap(note)
        }
    }

    private func _holeView(with hole: Int) -> some View {
        Text("\(hole)")
            .font(props.font.value)
            .foregroundStyle(Theme.colors.text.onAccent.color)
            .frame(maxWidth: .infinity)
            .background(
                Theme.colors.background.accent.color
                    .clipShape(
                        RoundedCorner(
                            radius: 12,
                            corners: _corners(with: hole)
                        )
                    )
            )
    }

    private func _corners(with hole: Int) -> UIRectCorner {
        switch hole {
            case 1: [.topLeft, .bottomLeft]
            case 10: [.topRight, .bottomRight]
            default: []
        }
    }

    private func _emptyKeyItem() -> some View {
        Color.clear
            .frame(
                width: props.keySize.width,
                height: props.keySize.height
            )
            .padding(2)
    }
}
