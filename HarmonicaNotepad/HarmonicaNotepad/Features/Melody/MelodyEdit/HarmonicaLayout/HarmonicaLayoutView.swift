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
            borderWidth: 1,
            backgroundColor: props.backgroundColor.color,
            borderColor: props.backgroundColor.color
        ) {
            _keyboardWithServiceKeysView()
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
        }
        .themeShadow()
    }

    private func _keyboardWithServiceKeysView() -> some View {
        ZStack(alignment: .bottomTrailing) {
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
            if props.systemKeyboardRowsCount > 0 {
                _serviceKeysFakeSpace()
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
            Spacer()
        }
    }

    private func _noteView(with note: HarmonicaNote) -> some View {
        HoleCellView(note: note, font: props.font, keySize: props.keySize) {
            props.onNoteTap(note)
        }
        .shadow(
            color: Theme.colors.background.shadow.color,
            radius: 1,
            x: 0,
            y: 0
        )
    }

    private func _holeView(with hole: Int) -> some View {
        Text("\(hole)")
            .font(props.font.value)
            .foregroundStyle(props.fontColor.color)
            .frame(maxWidth: .infinity)
            .background(
                Theme.colors.background.accent.color
                    .clipShape(
                        RoundedCorner(
                            radius: 8,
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

    private func _serviceKeysFakeSpace() -> some View {
        ForEach(1...props.systemKeyboardRowsCount, id: \.self) { _ in
            GridRow {
                ForEach(props.notesGrid.holesRange, id: \.self) { _ in
                    _serviceKeyFakeSpaceItem()
                }
            }
        }
    }

    private func _serviceKeyFakeSpaceItem() -> some View {
        Color.clear
            .frame(
                width: props.keySize.width,
                height: props.keySize.height
            )
            .padding(2)
    }
}
