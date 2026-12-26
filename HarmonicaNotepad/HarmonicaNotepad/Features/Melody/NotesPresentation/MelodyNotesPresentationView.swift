//
//  MelodyNotesPresentationView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 29.03.2026.
//

import SwiftUI

struct MelodyNotesPresentationView: View {
    // MARK: - Properties
    let props: MelodyNotesPresentationViewProps

    @State private var _playingNoteIndex: Int?
    @Binding private var _cursorIndex: Int?

    private let _gridColumns: [GridItem]

    // MARK: - Init
    init(props: MelodyNotesPresentationViewProps, cursorIndex: Binding<Int?>) {
        self.props = props
        __cursorIndex = cursorIndex
        let size: GridItem.Size = .adaptive(minimum: props.itemWidth)
        _gridColumns = [GridItem(size, spacing: 2)]
    }

    var body: some View {
        _contentView()
            .task {
                await _observePlayerEvents()
            }
    }

    // MARK: - Private
    private func _contentView() -> some View {
        ScrollView(.vertical) {
            ForEach(Array(props.melodyRows.enumerated()), id: \.offset) { _, row in
                _rowContent(items: row.items)
                    .padding(4)
            }
            Spacer()
                .frame(height: props.rowHeight * 4)
        }
    }

    private func _rowContent(items: [MelodyRow.Item]) -> some View {
        LazyVGrid(
            columns: _gridColumns,
            alignment: .leading,
            spacing: .zero
        ) {
            if items.isEmpty {
                _emptyRowContent()
            }
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                _notesCellContentView(item: item, isRowBeginning: index == 0)
            }
        }
    }

    private func _emptyRowContent() -> some View {
        Spacer()
            .frame(height: props.rowHeight)
    }

    @ViewBuilder
    private func _notesCellContentView(item: MelodyRow.Item, isRowBeginning: Bool) -> some View {
        let leadingInset: CGFloat = isRowBeginning ? 4 : 0
        let isCursorVisible = _isCursorVisible(at: item.indexInMelody, isRowBeginning: isRowBeginning)

        if isCursorVisible {
            let alignment: Alignment = item.indexInMelody == _cursorIndex ? .trailing : .leading
            ZStack(alignment: alignment) {
                _tappableNotePresentation(item: item, leadingInset: leadingInset)
                TextCursorView()
            }
        } else {
            _tappableNotePresentation(item: item, leadingInset: leadingInset)
        }
    }

    private func _tappableNotePresentation(item: MelodyRow.Item, leadingInset: CGFloat) -> some View {
        _notePresentation(item: item)
            .padding(.leading, leadingInset)
            .overlay {
                GeometryReader { geometry in
                    _cursorTapZones(item: item, width: geometry.size.width)
                }
            }
    }

    private func _cursorTapZones(item: MelodyRow.Item, width: CGFloat) -> some View {
        HStack(spacing: 0) {
            Color.clear
                .frame(width: width / 3)
                .contentShape(Rectangle())
                .onTapGesture {
                    _cursorIndex = item.indexInMelody - 1
                }
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    _cursorIndex = item.indexInMelody
                }
        }
    }

    private func _notePresentation(item: MelodyRow.Item) -> some View {
        let state = MelodyNotePresentationState(
            note: item.note.note,
            type: item.note.type,
            isPlaying: item.indexInMelody == _playingNoteIndex
        )
        return MelodyNotePresentationStyle.numbersPrimary.makeView(state: state)
    }

    private func _isCursorVisible(at index: Int, isRowBeginning: Bool) -> Bool {
        guard let cursorIndex = _cursorIndex else { return false }

        let isCurrent = index == cursorIndex
        let isBeforeRowStart = isRowBeginning && cursorIndex == index - 1

        return isCurrent || isBeforeRowStart
    }

    private func _observePlayerEvents() async {
        let stream = props.playerEventStream()
        for await event in stream {
            switch event {
                case .play(let index):
                    _playingNoteIndex = index
                case .stop:
                    _playingNoteIndex = nil
            }
        }
    }
}
